-- =============================================================================
-- DESPERRENGUE — Suíte Forense & Invariantes SQL: Coexistência Dual-Domain
-- (`Desperrengue CEO` × `Desperrengue Cliente/Profissional`) para
-- `wagneroliveira2395@gmail.com`
--
-- Alvo: supabase/migrations/20261204200000_ceo_marketplace_dual_domain_coexistence.sql
-- Cobre integralmente T1..T7 em transação isolada com ROLLBACK ao final.
-- =============================================================================

begin;

create or replace function pg_temp.t(cond boolean, msg text)
returns void
language plpgsql
as $$
begin
  if not coalesce(cond, false) then
    raise exception 'ASSERTION_FAILED: %', msg;
  end if;
end;
$$;

-- Executa RPCs executivas somente-leitura (`SET LOCAL transaction_read_only = on`)
-- dentro de uma subtransação isolada (emulando uma chamada HTTP PostgREST independente).
create or replace function pg_temp.call_ceo_snapshot(
  p_stepup_token text,
  p_device_hash text,
  p_window_key text default '30d'
)
returns jsonb
language plpgsql
as $$
declare
  v_out jsonb;
begin
  begin
    v_out := public.ceo_get_live_cockpit_snapshot(p_stepup_token, p_device_hash, p_window_key);
    raise exception 'SUBTX_RELEASE_RO' using errcode = 'P9998';
  exception when sqlstate 'P9998' then
    null;
  end;
  return v_out;
end;
$$;

create or replace function pg_temp.call_ceo_directory(
  p_stepup_token text,
  p_device_hash text,
  p_search text default '',
  p_role_filter text default 'all',
  p_limit integer default 20
)
returns jsonb
language plpgsql
as $$
declare
  v_out jsonb;
begin
  begin
    v_out := public.ceo_list_real_users_directory(p_stepup_token, p_device_hash, p_search, p_role_filter, p_limit);
    raise exception 'SUBTX_RELEASE_RO' using errcode = 'P9998';
  exception when sqlstate 'P9998' then
    null;
  end;
  return v_out;
end;
$$;

do $smoke$
declare
  v_ceo_uid           uuid;
  v_intruder_uid      uuid := '88888888-1111-4000-8000-000000000999'::uuid;
  v_other_client_uid  uuid := '77777777-2222-4000-8000-000000000888'::uuid;
  v_self_job_id       uuid := '66666666-3333-4000-8000-000000000777'::uuid;
  v_done_job_id       uuid := '55555555-4444-4000-8000-000000000666'::uuid;
  v_dev_hash          text := repeat('c3', 32);
  v_ip_hash           text := repeat('2b', 32);
  v_ek_v1             text := repeat('a7', 32);
  v_ek_v2             text := repeat('b8', 32);
  v_grant_hex         text := repeat('9e', 32);
  v_rate_key_a        text := repeat('11', 32) || '.' || repeat('22', 32);
  v_rate_key_b        text := repeat('33', 32) || '.' || repeat('44', 32);
  v_canaries_before   bigint;
  v_canaries_after    bigint;
  v_expenses_before   bigint;
  v_devices_before    bigint;
  v_audit_before      bigint;
  v_res               jsonb;
  v_snap              jsonb;
  v_dir               jsonb;
  v_ch_id             uuid;
  v_shadow_ch_id      uuid;
  v_ticket            text;
  v_stepup_tok        text;
  v_link_id           uuid;
  v_pw_before         text;
  v_pw_mkt_v1         text;
  v_pw_mkt_v2         text;
  v_vault_cipher_v1   bytea;
  v_vault_salt_v1     char(64);
  v_vault_ver_v1      integer;
  v_blocked           boolean;
  i                   integer;
begin
  -- Garante modo service_role para chamadas administrativas iniciais
  perform set_config(
    'request.jwt.claims',
    json_build_object('role', 'service_role')::text,
    true
  );

  -- Limpa estado transitório de rate-limit/challenges na transação
  delete from private.ceo_password_reset_links;
  delete from private.ceo_security_challenges;
  delete from private.ceo_password_history;
  delete from private.ceo_rate_limits;
  delete from private.ceo_stepup_sessions;
  delete from private.signup_guard_rate_limits;
  delete from private.marketplace_shadow_signup_challenges;

  -- Prepara ou localiza o UID canônico de wagneroliveira2395@gmail.com
  select coalesce(
    (select csv.owner_user_id from private.ceo_sovereign_vault csv where csv.singleton_id = true),
    (select au.id from auth.users au where lower(btrim(coalesce(au.email, ''))) = 'wagneroliveira2395@gmail.com' and au.deleted_at is null limit 1)
  ) into v_ceo_uid;

  if v_ceo_uid is null then
    v_ceo_uid := '99999999-0000-4000-8000-00000000ce01'::uuid;
    insert into auth.users (
      id, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at
    ) values (
      v_ceo_uid,
      'wagneroliveira2395@gmail.com',
      '',
      now(),
      '{"sovereign_ceo_only": true}'::jsonb,
      now(),
      now()
    );
  end if;

  perform public.ceo_edge_bind_owner_uid(v_ceo_uid);

  -- Garante ao menos 1 despesa executiva soberana para validar preservação em T7
  insert into private.ceo_expense_entries (
    expense_kind, category, description, amount_cents, created_by
  ) values (
    'FIXED_OPEX', 'INFRA_CLOUD', 'Supabase Pro Cluster', 12500, v_ceo_uid
  );

  -- Executa Marco Zero inicial para partir exatamente de `CEO_SHADOW_ONLY` limpo
  v_res := private.ceo_reset_marketplace();
  perform pg_temp.t((v_res ->> 'ok')::boolean = true, 'ceo_reset_marketplace inicial deve concluir com sucesso');
  perform pg_temp.t(
    (v_res ->> 'ceo_marketplace_state') = 'CEO_SHADOW_ONLY',
    'ceo_reset_marketplace deve posicionar o titular em CEO_SHADOW_ONLY'
  );

  -- Configura Senha Mestra Forte v1 no Cofre Soberano CEO e obtém sessão Step-Up ativa
  update private.ceo_sovereign_vault
     set password_configured      = false,
         password_verifier_cipher = null,
         password_salt_hex        = null,
         password_version         = 0,
         failed_password_attempts = 0,
         locked_until             = null
   where singleton_id = true;

  v_res := public.ceo_edge_issue_bootstrap_otp(v_ceo_uid, v_dev_hash, v_ip_hash, '314159');
  v_ch_id := (v_res ->> 'challenge_id')::uuid;
  v_res := public.ceo_edge_verify_bootstrap_otp(v_ceo_uid, v_ch_id, '314159', v_dev_hash);
  v_ticket := v_res ->> 'enrollment_ticket';
  v_res := public.ceo_edge_set_initial_master_password(
    v_ceo_uid, v_ticket, v_ek_v1, v_dev_hash, 'Android Blindado · Wagner CEO'
  );
  perform pg_temp.t((v_res ->> 'ok')::boolean = true, 'bootstrap da Senha Mestra CEO v1 deve aprovar');
  v_stepup_tok := v_res ->> 'stepup_token';

  -- ===========================================================================
  -- T1: Exclusividade Monocrática CEO Intacta (`42501` + `INTRUSION_CANARY`)
  -- ===========================================================================
  insert into auth.users (
    id, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at
  ) values (
    v_intruder_uid,
    'intruso.externo@example.com',
    extensions.crypt('SenhaForte#1234', extensions.gen_salt('bf', 10)),
    now(),
    '{"full_name": "Intruso Externo"}'::jsonb,
    now(),
    now()
  );

  select count(*) into v_canaries_before
    from private.founder_audit_log
   where is_intrusion_canary is true;

  v_res := public.ceo_edge_inspect_vault_gate('intruso.externo@example.com', v_dev_hash, v_ip_hash);
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = false and (v_res ->> 'error_code') = 'ERR_MONOCRATIC_OWNER_ONLY_42501',
    'T1.1: inspect_gate deve bloquear qualquer e-mail != wagneroliveira2395@gmail.com'
  );

  v_res := public.ceo_edge_bind_owner_uid(v_intruder_uid);
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = false and (v_res ->> 'error_code') = 'ERR_MONOCRATIC_OWNER_ONLY_42501',
    'T1.2: ceo_edge_bind_owner_uid deve rejeitar UID não-titular'
  );

  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_intruder_uid::text,
      'role', 'authenticated',
      'email', 'intruso.externo@example.com'
    )::text,
    true
  );

  v_blocked := false;
  begin
    perform public.ceo_get_live_cockpit_snapshot(v_stepup_tok, v_dev_hash, '30d');
  exception when insufficient_privilege then
    v_blocked := true;
  end;
  perform pg_temp.t(v_blocked = true, 'T1.3: ceo_get_live_cockpit_snapshot deve lançar 42501 para intruso autenticado');

  select count(*) into v_canaries_after
    from private.founder_audit_log
   where is_intrusion_canary is true;
  perform pg_temp.t(v_canaries_after >= v_canaries_before + 2, 'T1.4: tentativas de intrusão devem gravar INTRUSION_CANARY na cadeia WORM');

  -- Remove o usuário intruso de teste para restaurar vitrine vazia para T2
  perform set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true);
  delete from public.profiles where id = v_intruder_uid;
  delete from auth.users where id = v_intruder_uid;

  -- ===========================================================================
  -- T2: Estado Inicial `CEO_SHADOW_ONLY` (Zero Perfil Fantasma + `'AVAILABLE'`)
  -- ===========================================================================
  perform pg_temp.t(
    exists (
      select 1 from auth.users au
       where au.id = v_ceo_uid
         and lower(btrim(au.email)) = 'wagneroliveira2395@gmail.com'
         and au.deleted_at is null
    ),
    'T2.1: wagneroliveira2395@gmail.com deve existir em auth.users'
  );

  perform pg_temp.t(
    not exists (select 1 from public.profiles p where p.id = v_ceo_uid),
    'T2.2: não deve existir perfil fantasma em public.profiles em CEO_SHADOW_ONLY'
  );

  -- Testa também que `handle_new_user()` ignora INSERT com `sovereign_ceo_only = true`
  insert into auth.users (
    id, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at
  ) values (
    '88888888-9999-4000-8000-000000000111'::uuid,
    'bootstrap.interno@example.com',
    '',
    now(),
    '{"sovereign_ceo_only": true}'::jsonb,
    now(),
    now()
  );
  perform pg_temp.t(
    not exists (select 1 from public.profiles where id = '88888888-9999-4000-8000-000000000111'::uuid),
    'T2.3: handle_new_user() não pode criar linha fantasma quando sovereign_ceo_only = true'
  );
  delete from auth.users where id = '88888888-9999-4000-8000-000000000111'::uuid;

  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_ceo_uid::text,
      'role', 'authenticated',
      'email', 'wagneroliveira2395@gmail.com'
    )::text,
    true
  );
  v_snap := pg_temp.call_ceo_snapshot(v_stepup_tok, v_dev_hash, '30d');
  perform pg_temp.t(
    coalesce((v_snap -> 'user_demographics' ->> 'total_users_count')::integer, -1) = 0,
    'T2.4: ceo_get_live_cockpit_snapshot deve reportar total_users_count = 0 em CEO_SHADOW_ONLY'
  );

  perform set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true);
  v_res := public.service_evaluate_signup_email_guard('wagneroliveira2395@gmail.com', v_rate_key_a);
  perform pg_temp.t(
    (v_res ->> 'status') = 'AVAILABLE',
    'T2.5: service_evaluate_signup_email_guard deve retornar AVAILABLE em CEO_SHADOW_ONLY'
  );

  -- ===========================================================================
  -- T3: Defesa Red-Team Anti-Pre-Planting (Zero mutação pré-OTP + Max 5 Tentativas)
  -- ===========================================================================
  select coalesce(au.encrypted_password, '')
    into v_pw_before
    from auth.users au
   where au.id = v_ceo_uid;

  v_res := public.service_initiate_marketplace_shadow_signup(
    'wagneroliveira2395@gmail.com',
    'Atacante Tentando Pre-Plant',
    'Ataque@9876543',
    '654321',
    v_rate_key_a
  );
  perform pg_temp.t((v_res ->> 'ok')::boolean = true, 'T3.1: abertura de desafio sombra válido deve emitir challenge_id');
  v_shadow_ch_id := (v_res ->> 'challenge_id')::uuid;

  perform pg_temp.t(
    (select coalesce(au.encrypted_password, '') from auth.users au where au.id = v_ceo_uid) = v_pw_before,
    'T3.2: iniciar cadastro sombra SEM validar OTP jamais pode alterar auth.users.encrypted_password'
  );
  perform pg_temp.t(
    not exists (select 1 from public.profiles p where p.id = v_ceo_uid),
    'T3.3: iniciar cadastro sombra SEM validar OTP jamais pode criar linha em public.profiles'
  );

  -- Mesma sessão com desafio pendente não expirado recebe PENDING_EMAIL_VERIFICATION;
  -- sessão externa diferente recebe AVAILABLE (zero side-channel / zero pre-auth takeover)!
  v_res := public.service_evaluate_signup_email_guard('wagneroliveira2395@gmail.com', v_rate_key_a);
  perform pg_temp.t(
    (v_res ->> 'status') = 'PENDING_EMAIL_VERIFICATION',
    'T3.3b: sessão autora com desafio sombra pendente não expirado deve receber PENDING_EMAIL_VERIFICATION'
  );
  v_res := public.service_evaluate_signup_email_guard('wagneroliveira2395@gmail.com', v_rate_key_b);
  perform pg_temp.t(
    (v_res ->> 'status') = 'AVAILABLE',
    'T3.3c: outra sessão não pode enxergar desafio sombra alheio nem sofrer pre-auth fixation'
  );

  for i in 1..4 loop
    v_res := public.service_verify_marketplace_shadow_signup_otp(
      'wagneroliveira2395@gmail.com',
      v_shadow_ch_id,
      '00000' || i::text,
      v_rate_key_a
    );
    perform pg_temp.t(
      (v_res ->> 'ok')::boolean = false and (v_res ->> 'error_code') = 'ERR_OTP_CODE_INCORRECT',
      'T3.4: tentativas erradas 1..4 devem retornar ERR_OTP_CODE_INCORRECT'
    );
  end loop;

  v_res := public.service_verify_marketplace_shadow_signup_otp(
    'wagneroliveira2395@gmail.com',
    v_shadow_ch_id,
    '000005',
    v_rate_key_a
  );
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = false and (v_res ->> 'error_code') = 'ERR_SHADOW_OTP_MAX_ATTEMPTS',
    'T3.5: 5ª tentativa errada deve invalidar o desafio com ERR_SHADOW_OTP_MAX_ATTEMPTS'
  );
  perform pg_temp.t(
    exists (
      select 1
        from private.marketplace_shadow_signup_challenges c
       where c.challenge_id = v_shadow_ch_id
         and c.invalidated_at is not null
         and c.encrypted_password_payload is null
    ),
    'T3.6: 5ª falha deve zerar fisicamente encrypted_password_payload do desafio invalidado'
  );

  -- Mesmo enviando o código original '654321' após invalidação, deve continuar negado
  v_res := public.service_verify_marketplace_shadow_signup_otp(
    'wagneroliveira2395@gmail.com',
    v_shadow_ch_id,
    '654321',
    v_rate_key_a
  );
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = false,
    'T3.7: desafio invalidado após 5 falhas jamais pode aceitar o código posteriormente'
  );

  -- ===========================================================================
  -- T4: Cadastro Comum Completo + Transição para `MARKETPLACE_REGISTERED`
  -- ===========================================================================
  v_res := public.service_initiate_marketplace_shadow_signup(
    'wagneroliveira2395@gmail.com',
    'Wagner Oliveira',
    'MktWagner#2026!',
    '829401',
    v_rate_key_b
  );
  perform pg_temp.t((v_res ->> 'ok')::boolean = true, 'T4.1: emissão do desafio legítimo do titular deve aprovar');
  v_shadow_ch_id := (v_res ->> 'challenge_id')::uuid;

  v_res := public.service_verify_marketplace_shadow_signup_otp(
    'wagneroliveira2395@gmail.com',
    v_shadow_ch_id,
    '829401',
    v_rate_key_b
  );
  perform pg_temp.t((v_res ->> 'ok')::boolean = true, 'T4.2: confirmação dos 6 dígitos legítimos deve concluir ativação Marketplace');
  perform pg_temp.t((v_res ->> 'user_id')::uuid = v_ceo_uid, 'T4.3: ativação Marketplace deve preservar exatamente o mesmo auth.users.id do Cofre CEO');

  -- Retry idempotente em até 2 minutos na mesma sessão com o mesmo OTP válido (ex.: queda de 4G pós-commit)
  v_res := public.service_verify_marketplace_shadow_signup_otp(
    'wagneroliveira2395@gmail.com',
    v_shadow_ch_id,
    '829401',
    v_rate_key_b
  );
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = true
    and coalesce((v_res ->> 'idempotent_retry')::boolean, false) = true
    and coalesce(v_res ->> 'ephemeral_password', '') = '',
    'T4.3b: retry idempotente na mesma sessão deve retornar ok=true sem reter senha em disco'
  );

  perform pg_temp.t(
    (select csv.owner_user_id from private.ceo_sovereign_vault csv where csv.singleton_id = true) = v_ceo_uid,
    'T4.4: private.ceo_sovereign_vault.owner_user_id deve permanecer idêntico a v_ceo_uid'
  );
  perform pg_temp.t(
    exists (
      select 1
        from public.profiles p
       where p.id = v_ceo_uid
         and p.full_name = 'Wagner Oliveira'
         and p.marketplace_registered = true
         and p.is_client = false
         and p.is_provider = false
    ),
    'T4.5: public.profiles deve nascer com marketplace_registered = true e papéis iniciais limpos'
  );
  perform pg_temp.t(
    exists (
      select 1
        from auth.identities ai
       where ai.user_id = v_ceo_uid
         and ai.provider = 'email'
    ),
    'T4.6: identidade provider=email deve existir em auth.identities'
  );

  v_res := public.service_evaluate_signup_email_guard('wagneroliveira2395@gmail.com', v_rate_key_b);
  perform pg_temp.t(
    (v_res ->> 'status') = 'ALREADY_REGISTERED_CONFIRMED',
    'T4.7: após ativação Marketplace, service_evaluate_signup_email_guard deve retornar ALREADY_REGISTERED_CONFIRMED'
  );

  -- ===========================================================================
  -- T5: Independência Total de Senhas (Marketplace bcrypt × Cofre CEO AES-256)
  -- ===========================================================================
  select password_verifier_cipher, password_salt_hex, password_version
    into v_vault_cipher_v1, v_vault_salt_v1, v_vault_ver_v1
    from private.ceo_sovereign_vault
   where singleton_id = true;

  select encrypted_password into v_pw_mkt_v1 from auth.users where id = v_ceo_uid;
  perform pg_temp.t(length(coalesce(v_pw_mkt_v1, '')) > 20, 'T5.1: senha bcrypt do Marketplace deve estar gravada após OTP');

  -- 5A: Recuperação/troca de senha pública do Marketplace em `auth.users.encrypted_password`
  update auth.users
     set encrypted_password = extensions.crypt('NovaMkt#2026$Ok', extensions.gen_salt('bf', 10)),
         updated_at = now()
   where id = v_ceo_uid;

  select encrypted_password into v_pw_mkt_v2 from auth.users where id = v_ceo_uid;
  perform pg_temp.t(v_pw_mkt_v2 <> v_pw_mkt_v1, 'T5.2: senha do Marketplace deve ter sido atualizada');
  perform pg_temp.t(
    exists (
      select 1
        from private.ceo_sovereign_vault csv
       where csv.singleton_id = true
         and csv.password_verifier_cipher = v_vault_cipher_v1
         and csv.password_salt_hex = v_vault_salt_v1
         and csv.password_version = v_vault_ver_v1
    ),
    'T5.3: alterar auth.users.encrypted_password deve manter password_verifier_cipher, password_salt_hex e password_version 100% intactos'
  );

  -- 5B: Rotação da Senha Mestra no Cofre CEO mantém intacta `auth.users.encrypted_password`
  delete from private.ceo_rate_limits;
  v_res := public.ceo_edge_request_profile_password_change_otp(v_ceo_uid, v_stepup_tok, v_dev_hash, v_ip_hash, '519283');
  v_ch_id := (v_res ->> 'challenge_id')::uuid;
  v_res := public.ceo_edge_verify_profile_otp_and_issue_reset_link(
    v_ceo_uid, v_stepup_tok, v_dev_hash, v_ch_id, '519283', v_grant_hex
  );
  v_link_id := (v_res ->> 'link_id')::uuid;
  v_res := public.ceo_edge_commit_password_reset_from_link(
    v_ceo_uid, v_link_id, v_grant_hex, v_ek_v2, v_dev_hash, 'Android Blindado · Wagner CEO'
  );
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = true and (v_res ->> 'password_version')::integer = v_vault_ver_v1 + 1,
    'T5.4: rotação da Senha Mestra CEO deve incrementar password_version'
  );
  perform pg_temp.t(
    (select encrypted_password from auth.users where id = v_ceo_uid) = v_pw_mkt_v2,
    'T5.5: rotacionar a Senha Mestra CEO deve manter auth.users.encrypted_password do Marketplace 100% intacta'
  );

  -- Reautentica Step-Up com a nova Senha Mestra v2 para as leituras executivas de T6
  delete from private.ceo_rate_limits;
  v_res := public.ceo_edge_verify_password_and_issue_login_otp(v_ceo_uid, v_ek_v2, v_dev_hash, v_ip_hash, '704812', false);
  v_ch_id := (v_res ->> 'challenge_id')::uuid;
  v_res := public.ceo_edge_complete_login_2fa(v_ceo_uid, v_ch_id, '704812', v_dev_hash, 'Android Blindado · Wagner CEO');
  v_stepup_tok := v_res ->> 'stepup_token';

  -- ===========================================================================
  -- T6: Jornada Completa Cliente + Profissional + Visibilidade CEO + Anti-Autoconflito
  -- ===========================================================================
  update public.profiles
     set is_client                     = true,
         is_provider                   = true,
         client_setup_done             = true,
         provider_setup_done           = true,
         last_mode                     = 'provider',
         verification_status           = 'ACTIVE',
         client_kyc_status             = 'APPROVED',
         cpf_hash                      = private.compute_cpf_hash('52998224725'),
         cpf_masked                    = '***.982.247-**',
         kyc_biometric_verified        = true,
         liveness_verified             = true,
         ocr_verified                  = true,
         kyc_verified_at               = now(),
         kyc_expires_at                = now() + interval '90 days',
         criminal_record_verified      = true,
         criminal_record_verified_at   = now(),
         criminal_record_expires_at    = now() + interval '90 days',
         client_terms_accepted         = true,
         client_terms_accepted_at      = now(),
         client_terms_version          = 'v2026.11-CLIENT',
         provider_terms_accepted       = true,
         provider_terms_accepted_at     = now(),
         provider_terms_version        = 'v2026.11-PROVIDER',
         approval_email_confirmed      = true,
         approval_email_confirmed_at   = now()
   where id = v_ceo_uid;

  insert into public.provider_profiles (user_id, headline, specialties)
  values (v_ceo_uid, 'Engenheiro Eletricista', array['eletrica'])
  on conflict (user_id) do update set headline = excluded.headline;

  insert into public.legal_mandate_acceptances (
    user_id, role_scope, mandate_version, document_sha256
  ) values
    (v_ceo_uid, 'CLIENT', 'v2026.11-CLIENT', repeat('c', 64)),
    (v_ceo_uid, 'PROVIDER', 'v2026.11-PROVIDER', repeat('d', 64));

  -- Verifica visibilidade executiva no Cockpit CEO (`ceo_get_live_cockpit_snapshot` & `ceo_list_real_users_directory`)
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_ceo_uid::text,
      'role', 'authenticated',
      'email', 'wagneroliveira2395@gmail.com'
    )::text,
    true
  );

  v_snap := pg_temp.call_ceo_snapshot(v_stepup_tok, v_dev_hash, '30d');
  perform pg_temp.t(
    coalesce((v_snap -> 'user_demographics' ->> 'total_users_count')::integer, 0) = 1
    and coalesce((v_snap -> 'user_demographics' ->> 'dual_mode_both_count')::integer, 0) = 1,
    'T6.1: com cadastro ativo no Marketplace, wagneroliveira2395@gmail.com deve aparecer em ceo_get_live_cockpit_snapshot'
  );

  v_dir := pg_temp.call_ceo_directory(v_stepup_tok, v_dev_hash, 'wagner', 'all', 20);
  perform pg_temp.t(
    (v_dir ->> 'ok')::boolean = true
    and jsonb_typeof(v_dir -> 'users') = 'array'
    and jsonb_array_length(v_dir -> 'users') = 1
    and (v_dir -> 'users' -> 0 ->> 'user_id')::uuid = v_ceo_uid,
    'T6.2: ceo_list_real_users_directory deve listar o perfil ativo de wagneroliveira2395@gmail.com'
  );

  -- Verifica travas anti-autoconflito: o titular NÃO pode orçar, assumir nem socorrer na Camada 3 chamado dele mesmo
  insert into public.jobs (
    id, client_id, category, title, description, status
  ) values (
    v_self_job_id, v_ceo_uid, 'eletrica', 'Reparo quadro residencial', 'Disjuntor desarmando', 'open'
  );

  v_blocked := false;
  begin
    perform public.submit_quote(v_self_job_id, 250.00, 'Meu próprio orçamento', 2, now() + interval '1 day');
  exception when others then
    v_blocked := true;
  end;
  perform pg_temp.t(v_blocked = true, 'T6.3: submit_quote deve bloquear auto-orçamento (client_id = provider_id)');

  v_blocked := false;
  begin
    update public.jobs set provider_id = v_ceo_uid where id = v_self_job_id;
  exception when check_violation then
    v_blocked := true;
  end;
  perform pg_temp.t(v_blocked = true, 'T6.4: chk_jobs_client_provider_disjoint deve bloquear provider_id = client_id');

  v_blocked := false;
  begin
    insert into public.warranty_pool_ledger (
      job_id, entry_type, amount, labor_reference_cap, original_provider_id, rescuer_provider_id, client_id, notes
    ) values (
      v_self_job_id, 'LAYER3_RESCUER_PAYOUT', -120.00, 200.00, v_other_client_uid, v_ceo_uid, v_ceo_uid, 'Auto-socorro vedado'
    );
  exception when check_violation then
    v_blocked := true;
  end;
  perform pg_temp.t(v_blocked = true, 'T6.5: chk_invariant_2_identity_disjunction deve bloquear auto-socorro na Camada 3');

  delete from public.jobs where id = v_self_job_id;

  -- Cria um histórico concluído com terceiros (incluindo WORM `warranty_pool_ledger` e `escrow_maturation_entries` liquidado)
  -- para provar que `purge_account(..., 'all')` funciona sem violar WORM nem FKs!
  perform set_config('request.jwt.claims', json_build_object('role', 'service_role')::text, true);
  insert into auth.users (
    id, email, encrypted_password, email_confirmed_at, raw_user_meta_data, created_at, updated_at
  ) values (
    v_other_client_uid,
    'cliente.real.parceiro@example.com',
    extensions.crypt('Cliente#2026Ok', extensions.gen_salt('bf', 10)),
    now(),
    '{"full_name": "Cliente Parceiro"}'::jsonb,
    now(),
    now()
  );
  update public.profiles set is_client = true, client_setup_done = true where id = v_other_client_uid;

  insert into public.jobs (
    id, client_id, provider_id, category, title, description, status, payment_status, agreed_price, labor_amount, finished_at
  ) values (
    v_done_job_id, v_other_client_uid, v_ceo_uid, 'eletrica', 'Instalação concluída', 'Serviço finalizado', 'completed', 'released', 200.00, 200.00, now() - interval '10 days'
  );

  insert into public.warranty_pool_ledger (
    job_id, entry_type, amount, labor_reference_cap, original_provider_id, client_id, notes
  ) values (
    v_done_job_id, 'CARVEOUT_CONTRIBUTION_1_5_PCT', 3.00, 200.00, v_ceo_uid, v_other_client_uid, 'Retenção 1,5% concluída'
  );

  insert into public.escrow_maturation_entries (
    job_id, provider_id, gross_labor_amount, materials_reimbursement_amount,
    platform_operational_fee, warranty_carveout_fee, net_provider_amount,
    maturation_status, available_at, released_at
  ) values (
    v_done_job_id, v_ceo_uid, 200.00, 0.00, 27.00, 3.00, 0.00,
    'AVAILABLE_FOR_PIX', now() - interval '5 days', now() - interval '4 days'
  );

  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method, status
  ) values (
    v_done_job_id, v_other_client_uid, v_ceo_uid, 200.00, 15, 30.00, 170.00, 'pix', 'escrow'
  );
  update public.payments
     set status = 'released',
         released_at = now() - interval '4 days'
   where job_id = v_done_job_id;

  insert into public.job_evidence (job_id, provider_id, slot, path)
  values (v_done_job_id, v_ceo_uid, 'overview', v_ceo_uid::text || '/ev_done_ceo.jpg');

  insert into public.withdrawals (id, provider_id, amount, pix_key_type, pix_key_hint)
  values ('22222222-4444-4000-8000-000000000999'::uuid, v_ceo_uid, 170.00, 'cpf', '***4725');
  insert into private.withdrawal_settlement_targets (withdrawal_id, target_doc_digits, key_type)
  values ('22222222-4444-4000-8000-000000000999'::uuid, '52998224725', 'cpf');

  -- Também cria um serviço concluído e pago em que o titular atuou como CLIENTE,
  -- validando que `purge_account` anonimiza pedidos concluídos sem esbarrar em `IMMUTABLE_CLIENT_REQUEST`!
  insert into public.jobs (
    id, client_id, provider_id, category, title, description, status, payment_status, agreed_price, labor_amount, finished_at
  ) values (
    '44444444-5555-4000-8000-000000000555'::uuid,
    v_ceo_uid,
    v_other_client_uid,
    'hidraulica',
    'Troca de registro na cozinha',
    'Registro pingando na bancada',
    'completed',
    'released',
    160.00,
    160.00,
    now() - interval '7 days'
  );
  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method, status, released_at
  ) values (
    '44444444-5555-4000-8000-000000000555'::uuid,
    v_ceo_uid,
    v_other_client_uid,
    160.00,
    15,
    24.00,
    136.00,
    'pix',
    'released',
    now() - interval '6 days'
  );

  -- ===========================================================================
  -- T7: Offboarding LGPD Parcial (`client`, `provider`) e Total (`all`)
  --     sem Destruir `auth.users(v_ceo_uid)` nem o Cofre CEO (`private.ceo_*`)
  -- ===========================================================================
  select count(*) into v_expenses_before from private.ceo_expense_entries;
  select count(*) into v_devices_before from private.ceo_trusted_devices;
  select count(*) into v_audit_before from private.founder_audit_log;

  -- 7A: Exclusão parcial do papel `client` (mantendo `provider`)
  v_res := public.purge_account(v_ceo_uid, 'client');
  perform pg_temp.t(
    (v_res ->> 'scope') = 'client' and (v_res ->> 'account_removed')::boolean = false,
    'T7.1: purge_account(client) em conta dual deve manter a conta e remover apenas papel client'
  );
  perform pg_temp.t(
    exists (select 1 from public.profiles where id = v_ceo_uid and is_client = false and is_provider = true),
    'T7.2: após purge_account(client), is_provider deve seguir ativo'
  );

  -- Reativa `is_client = true` para testar também exclusão parcial `provider`
  update public.profiles set is_client = true, client_setup_done = true where id = v_ceo_uid;
  v_res := public.purge_account(v_ceo_uid, 'provider');
  perform pg_temp.t(
    (v_res ->> 'scope') = 'provider' and (v_res ->> 'account_removed')::boolean = false,
    'T7.3: purge_account(provider) em conta dual deve remover apenas papel provider'
  );
  perform pg_temp.t(
    exists (select 1 from public.profiles where id = v_ceo_uid and is_client = true and is_provider = false),
    'T7.4: após purge_account(provider), is_client deve seguir ativo'
  );

  -- 7B: Exclusão integral (`all`) + `service_detach_marketplace_credentials_for_ceo`
  v_res := public.purge_account(v_ceo_uid, 'all');
  perform pg_temp.t(
    (v_res ->> 'scope') = 'all'
    and (v_res ->> 'account_removed')::boolean = true
    and (v_res ->> 'preserve_sovereign_auth_user')::boolean = true,
    'T7.5: purge_account(all) para titular soberano deve retornar preserve_sovereign_auth_user = true'
  );

  v_res := public.service_detach_marketplace_credentials_for_ceo(v_ceo_uid);
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = true and (v_res ->> 'identity_state') = 'CEO_SHADOW_ONLY',
    'T7.6: service_detach_marketplace_credentials_for_ceo deve restaurar estado CEO_SHADOW_ONLY'
  );

  perform pg_temp.t(
    not exists (select 1 from public.profiles where id = v_ceo_uid)
    and not exists (select 1 from public.provider_profiles where user_id = v_ceo_uid)
    and not exists (select 1 from public.legal_mandate_acceptances where user_id = v_ceo_uid)
    and not exists (select 1 from public.kyc_submissions where user_id = v_ceo_uid)
    and not exists (select 1 from public.job_evidence where provider_id = v_ceo_uid)
    and not exists (select 1 from private.withdrawal_settlement_targets where withdrawal_id = '22222222-4444-4000-8000-000000000999'::uuid),
    'T7.7: 100% dos registros públicos e PII de liquidação PIX do titular devem ter sido removidos'
  );

  v_res := public.service_evaluate_signup_email_guard('wagneroliveira2395@gmail.com', v_rate_key_b);
  perform pg_temp.t(
    (v_res ->> 'status') = 'AVAILABLE',
    'T7.8: após offboarding LGPD total, service_evaluate_signup_email_guard deve voltar a retornar AVAILABLE'
  );

  perform pg_temp.t(
    exists (select 1 from auth.users where id = v_ceo_uid and lower(btrim(email)) = 'wagneroliveira2395@gmail.com' and deleted_at is null)
    and exists (select 1 from private.ceo_sovereign_vault where singleton_id = true and owner_user_id = v_ceo_uid and password_configured = true)
    and (select count(*) from private.ceo_expense_entries) = v_expenses_before
    and (select count(*) from private.ceo_trusted_devices) = v_devices_before
    and (select count(*) from private.founder_audit_log) >= v_audit_before
    and private.verify_founder_audit_chain() = true,
    'T7.9: auth.users(v_ceo_uid), private.ceo_sovereign_vault, devices, despesas e cadeia WORM SHA-256 devem seguir 100% intactos'
  );

  -- 7C: Auto-provisionamento pós-OAuth / pós-reset via `public.ensure_marketplace_profile`
  perform set_config(
    'request.jwt.claims',
    json_build_object(
      'sub', v_ceo_uid::text,
      'role', 'authenticated',
      'email', 'wagneroliveira2395@gmail.com'
    )::text,
    true
  );
  v_res := public.ensure_marketplace_profile('Wagner Oliveira (CEO)');
  perform pg_temp.t(
    (v_res ->> 'id')::uuid = v_ceo_uid
    and (v_res ->> 'full_name') = 'Wagner Oliveira'
    and (v_res ->> 'marketplace_registered')::boolean = true
    and (v_res ->> 'is_client')::boolean = false
    and (v_res ->> 'is_provider')::boolean = false,
    'T7.10: ensure_marketplace_profile deve criar perfil limpo sem sufixo (CEO) após login OAuth/reset'
  );

  -- 7D: `ceo_reset_marketplace()` sob contexto JWT `authenticated` com fotos de evidência em chamado concluído
  update public.profiles set is_provider = true, provider_setup_done = true, verification_status = 'ACTIVE' where id = v_other_client_uid;
  insert into public.job_evidence (job_id, provider_id, slot, path)
  values ('44444444-5555-4000-8000-000000000555'::uuid, v_other_client_uid, 'overview', v_other_client_uid::text || '/ev_done_other.jpg');
  v_res := private.ceo_reset_marketplace();
  perform pg_temp.t(
    (v_res ->> 'ok')::boolean = true
    and (v_res ->> 'ceo_marketplace_state') = 'CEO_SHADOW_ONLY'
    and (select count(*) from public.job_evidence) = 0,
    'T7.11: ceo_reset_marketplace() sob JWT autenticado deve expurgar job_evidence de chamados concluídos sem erro 42501'
  );
end;
$smoke$;

rollback;
