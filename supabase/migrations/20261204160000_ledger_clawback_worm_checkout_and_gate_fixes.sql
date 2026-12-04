-- =============================================================================
-- Migration: 20261204160000_ledger_clawback_worm_checkout_and_gate_fixes.sql
-- Descrição:
--   Consolidação idempotente de blindagem transacional P0 + P1 (PostgreSQL 17):
--   1. `_wallet_of(uuid)` unificado com `eme.net_provider_amount`, `eme.maturation_status`
--      e exclusão de dupla contagem em `escrow_held` + `process_autonomous_escrow_and_mediation_queues`
--      atualizando `payments.status = 'released'` no auto-release 24h;
--   2. Fechamento atômico do furo de Clawback na Camada 3 (`trigger_layer3_rework`,
--      inclusive pós-maturação D+N) e no Oráculo SEFAZ (`audit_sefaz_phase2_cancellation_and_clawback`);
--   3. Imutabilidade WORM real em `public.warranty_pool_ledger` e `public.escrow_maturation_entries`
--      compatível com `private.ceo_reset_marketplace()` via GUC `desperrengue.allow_zero_slate_purge`;
--   4. Unificação de `private.compute_cpf_hash(text)` com `HMAC-SHA256` (pepper secreto no Vault)
--      + migração transparente de hashes legados sem expor segredos no cliente Dart;
--   5. Unificação de Check-out Forense + Anti-Coação (`complete_job_with_pin` com geofence <= 150m
--      e unicidade `dHash >= 5` preservando PIN Normal, PIN Invertido `FROZEN_UNDER_DURESS` e `payments.status`);
--   6. Portão *fail-closed* `is_account_approval_email_ok`, `is_active_provider`, `is_public_provider`
--      com expiração `kyc_expires_at > now()` e `notify_kyc_approved` lendo `vault.decrypted_secrets`;
--   7. Trava de Produção Financeira (`ENG-06`): `_ensure_wallet` nasce 0 em `PRODUCTION_SLU` / `pix_sandbox <> 'true'`,
--      bloqueio `42501` em `simulate_pix_payment`, `pay_job_mock` e `request_emergency_mock`, e RPCs reais
--      `pay_job_from_wallet` / `request_emergency_from_wallet`;
--   8. Suporte transacional Asaas Conta Mestre SLU (`PR-01`), contestação/aprovação fiscal do cliente (`ENG-07`),
--      credenciais Marco Zero MEI/Certificações (`DIV-11`) e ações soberanas auditadas do CEO (`DIV-12`).
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- 1. Colunas Adicionais Idempotentes (Fiscal Cliente, Marco Zero MEI/Certs e Asaas)
-- -----------------------------------------------------------------------------
alter table public.job_fiscal_documents
  add column if not exists client_approved boolean not null default true,
  add column if not exists client_contested_reason text,
  add column if not exists client_reviewed_at timestamptz;

alter table public.provider_profiles
  add column if not exists mei_cnpj text,
  add column if not exists technical_certifications text[] not null default '{}';

alter table public.pix_topups
  add column if not exists asaas_payment_id text,
  add column if not exists asaas_invoice_url text,
  add column if not exists qr_code_base64 text;

create unique index if not exists idx_pix_topups_asaas_payment_id
  on public.pix_topups (asaas_payment_id)
  where asaas_payment_id is not null;

alter table public.withdrawals
  add column if not exists asaas_transfer_id text,
  add column if not exists settled_at timestamptz,
  add column if not exists failure_reason text;

do $$
declare
  r record;
begin
  for r in
    select con.conname
      from pg_constraint con
     where con.conrelid = 'public.withdrawals'::regclass
       and con.contype = 'c'
       and pg_get_constraintdef(con.oid) ilike '%status%'
  loop
    execute format('alter table public.withdrawals drop constraint if exists %I', r.conname);
  end loop;
end $$;

alter table public.withdrawals
  add constraint withdrawals_status_check
  check (status in ('pending', 'simulated_paid', 'paid', 'failed'));

alter table public.payments
  alter column provider_id drop not null;

create unique index if not exists idx_withdrawals_asaas_transfer_id
  on public.withdrawals (asaas_transfer_id)
  where asaas_transfer_id is not null;

-- Cofre privado de liquidação de saques (zero PII em `public.withdrawals`, cascade automático no Zero-Slate)
create table if not exists private.withdrawal_settlement_targets (
  withdrawal_id uuid primary key references public.withdrawals(id) on delete cascade,
  target_doc_digits text not null,
  key_type text not null check (key_type in ('cpf', 'cnpj')),
  created_at timestamptz not null default timezone('utc', now())
);

alter table private.withdrawal_settlement_targets enable row level security;
alter table private.withdrawal_settlement_targets force row level security;
revoke all on table private.withdrawal_settlement_targets from public, anon, authenticated;

create or replace function public.category_matches(
  p_category text,
  p_specialties text[]
)
returns boolean
language sql
immutable
parallel safe
set search_path = public
as $$
  select public.norm_tag(p_category) <> ''
     and public.norm_tags(coalesce(p_specialties, '{}'::text[])) @> array[public.norm_tag(p_category)];
$$;

revoke all on function public.category_matches(text, text[]) from public, anon;
grant execute on function public.category_matches(text, text[]) to authenticated, service_role;

create or replace function private.is_sandbox_financial_mode_enabled()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
           (select s.value from public.app_settings s where s.key = 'pix_sandbox'),
           'false'
         ) = 'true'
     and coalesce(
           (select ctc.operating_mode from private.ceo_treasury_config ctc where ctc.singleton_id = true),
           'SANDBOX_PRE_CNPJ'
         ) <> 'PRODUCTION_SLU';
$$;

revoke all on function private.is_sandbox_financial_mode_enabled() from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 2. Unificação Criptográfica de `cpf_hash` (`HMAC-SHA256` Server-Only via Vault)
-- -----------------------------------------------------------------------------
create or replace function private.compute_legacy_cpf_hash(p_cpf_raw text)
returns text
language plpgsql
immutable
parallel safe
security definer
set search_path = public, extensions
as $$
declare
  v_digits text := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
begin
  if v_digits = '' then
    return null;
  end if;
  return lower(encode(extensions.digest('DSP-CPF-PEPPER-2026:' || v_digits, 'sha256'), 'hex'));
end $$;

revoke all on function private.compute_legacy_cpf_hash(text) from public, anon, authenticated;

create or replace function private.compute_cpf_hash(p_cpf_raw text)
returns text
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_digits text := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
  v_pepper text;
begin
  if v_digits = '' then
    return null;
  end if;

  begin
    select ds.decrypted_secret
      into v_pepper
      from vault.decrypted_secrets ds
     where ds.name in ('cpf_hmac_pepper', 'ceo_vault_edge_pepper')
     order by case when ds.name = 'cpf_hmac_pepper' then 0 else 1 end
     limit 1;
  exception when others then
    v_pepper := null;
  end;

  if coalesce(btrim(v_pepper), '') = '' then
    begin
      select encode(cp.pepper_bytes, 'hex')
        into v_pepper
        from private.ceo_crypto_pepper cp
       where cp.singleton_id = true;
    exception when others then
      v_pepper := null;
    end;
  end if;

  if coalesce(btrim(v_pepper), '') = '' then
    v_pepper := 'DSP-CPF-HMAC-PEPPER-V2-2026-FALLBACK';
  end if;

  return 'hmac_v2:' || lower(
    encode(
      extensions.hmac(
        convert_to('CPF_V2:' || v_digits, 'UTF8'),
        convert_to(v_pepper, 'UTF8'),
        'sha256'
      ),
      'hex'
    )
  );
end $$;

revoke all on function private.compute_cpf_hash(text) from public, anon, authenticated;

create or replace function private.cpf_hash_matches(
  p_stored_hash text,
  p_cpf_raw text
)
returns boolean
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_stored text := lower(btrim(coalesce(p_stored_hash, '')));
  v_digits text := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
  v_cand   text;
begin
  if v_stored = '' or char_length(v_digits) <> 11 then
    return false;
  end if;

  if left(v_stored, 8) = 'hmac_v2:' then
    v_cand := private.compute_cpf_hash(v_digits);
    return v_cand is not null
       and private.ceo_constant_time_eq_hex(substr(v_stored, 9), substr(v_cand, 9));
  end if;

  v_cand := private.compute_legacy_cpf_hash(v_digits);
  return v_cand is not null
     and char_length(v_stored) = 64
     and private.ceo_constant_time_eq_hex(v_stored, v_cand);
end $$;

revoke all on function private.cpf_hash_matches(text, text) from public, anon, authenticated;

create or replace function public.check_cpf_registration_conflict(
  p_cpf_raw text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid         uuid := auth.uid();
  v_now         timestamptz := timezone('utc', now());
  v_bucket_key  text;
  v_hits        integer := 0;
  v_digits      text;
  v_cpf_hash    text;
  v_legacy_hash text;
  v_conflict    boolean := false;
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada ou usuário não autenticado.'
      using errcode = '28000';
  end if;

  v_bucket_key := 'cpf:' || v_uid::text;

  insert into private.signup_guard_rate_limits as rl (
    bucket_key,
    window_started_at,
    hit_count
  ) values (
    v_bucket_key,
    v_now,
    1
  )
  on conflict (bucket_key) do update
    set hit_count = case
          when rl.window_started_at <= (v_now - interval '10 minutes') then 1
          else rl.hit_count + 1
        end,
        window_started_at = case
          when rl.window_started_at <= (v_now - interval '10 minutes') then v_now
          else rl.window_started_at
        end
  returning hit_count into v_hits;

  if v_hits > 6 then
    raise exception 'ERR_SIGNUP_GUARD_RATE_LIMITED: Limite temporário de verificações de segurança atingido. Aguarde alguns minutos.'
      using errcode = 'P0001';
  end if;

  v_digits := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
  if not public.is_valid_cpf(v_digits) then
    return jsonb_build_object(
      'valid_cpf', false,
      'conflict', false
    );
  end if;

  v_cpf_hash := private.compute_cpf_hash(v_digits);
  v_legacy_hash := private.compute_legacy_cpf_hash(v_digits);

  v_conflict := exists (
    select 1
      from public.profiles p
     where p.cpf_hash in (v_cpf_hash, v_legacy_hash)
       and p.id <> v_uid
  );

  if v_conflict then
    begin
      perform private.emit_ceo_live_event_safe(
        'DUPLICATE_CPF_SIGNUP_BLOCKED',
        'WARNING',
        'Tentativa de recadastro com CPF já vinculado bloqueada',
        'Escudo Anti-Sybil no Passo 1 · CPF ***.' || substring(v_digits, 4, 3) || '.' || substring(v_digits, 7, 3) || '-**',
        'profiles',
        v_uid::text,
        0,
        jsonb_build_object(
          'attempting_user_id', v_uid,
          'cpf_hash_prefix', left(v_cpf_hash, 16)
        )
      );
    exception when others then
      null;
    end;

    return jsonb_build_object(
      'valid_cpf', true,
      'conflict', true
    );
  end if;

  return jsonb_build_object(
    'valid_cpf', true,
    'conflict', false
  );
end $$;

revoke all on function public.check_cpf_registration_conflict(text) from public, anon;
grant execute on function public.check_cpf_registration_conflict(text) to authenticated;

create or replace function public.submit_client_kyc(
  p_cpf_raw text,
  p_typed_full_name text,
  p_ocr_full_name text,
  p_phone text,
  p_document_type text,
  p_document_number_masked text,
  p_birth_date date,
  p_issuing_authority text,
  p_doc_front_url text,
  p_doc_back_url text,
  p_selfie_url text,
  p_doc_front_phash bigint,
  p_doc_back_phash bigint,
  p_selfie_phash bigint,
  p_liveness_score numeric,
  p_face_liveness_hash text,
  p_ocr_confidence numeric,
  p_laplacian_sharpness numeric,
  p_glare_ratio_pct numeric,
  p_face_match_similarity numeric,
  p_liveness_challenges jsonb,
  p_address_line text,
  p_address_city text,
  p_latitude double precision,
  p_longitude double precision
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid uuid := auth.uid();
  v_digits text := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
  v_cpf_masked text;
  v_cpf_hash text;
  v_legacy_hash text;
  v_hamming_docs integer;
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada ou usuário não autenticado.';
  end if;

  if not public.is_valid_cpf(v_digits) then
    raise exception 'ERR_INVALID_CPF_MOD11: O CPF informado é matematicamente inválido.';
  end if;

  v_cpf_hash := private.compute_cpf_hash(v_digits);
  v_legacy_hash := private.compute_legacy_cpf_hash(v_digits);
  v_cpf_masked := '***.' || substring(v_digits, 4, 3) || '.' || substring(v_digits, 7, 3) || '-**';

  if exists (
    select 1 from public.profiles p
    where p.id <> v_uid
      and (p.cpf_hash = v_cpf_hash or p.cpf_hash = v_legacy_hash)
  ) then
    raise exception 'ERR_DUPLICATE_CPF_IDENTITY: Este CPF já está vinculado a outra conta ativa na plataforma.';
  end if;

  v_hamming_docs := public.hamming_distance_64(p_doc_front_phash, p_doc_back_phash);
  if v_hamming_docs < 5 then
    raise exception 'ERR_DUPLICATE_FRONT_BACK_PHOTO: A foto do verso do documento é idêntica à foto da frente (Hamming=% < 5).', v_hamming_docs;
  end if;

  if p_laplacian_sharpness < 110.0 then
    raise exception 'ERR_BLURRY_DOCUMENT_IMAGE: Imagem do documento sem nitidez suficiente para leitura forense (Score=% < 110).', p_laplacian_sharpness;
  end if;

  if p_glare_ratio_pct > 8.5 then
    raise exception 'ERR_EXCESSIVE_GLARE: Reflexo de luz excessivo sobre os dados do documento (% > 8.5%%).', p_glare_ratio_pct;
  end if;

  if p_liveness_score < 85.0 then
    raise exception 'ERR_LIVENESS_FAILED: Prova de vida facial não atingiu o índice mínimo de segurança (% < 85%%).', p_liveness_score;
  end if;

  if p_face_match_similarity < 0.7800 then
    raise exception 'ERR_FACE_MISMATCH: A biometria facial capturada ao vivo não corresponde à foto do documento enviado.';
  end if;

  insert into public.kyc_submissions (
    user_id, front_path, back_path, selfie_path,
    registry_type, registry_number,
    role_scope, document_type,
    doc_front_url, doc_back_url, selfie_url,
    doc_front_phash, doc_back_phash, selfie_liveness_phash,
    liveness_challenges_passed,
    ocr_extracted_payload,
    laplacian_sharpness_score, glare_ratio_pct, face_match_cosine_similarity,
    status, reviewed_at
  ) values (
    v_uid,
    coalesce(nullif(btrim(p_doc_front_url), ''), v_uid::text || '/client_front.jpg'),
    coalesce(nullif(btrim(p_doc_back_url), ''), v_uid::text || '/client_back.jpg'),
    coalesce(nullif(btrim(p_selfie_url), ''), v_uid::text || '/client_selfie.jpg'),
    'Outro', v_cpf_masked,
    'client', p_document_type,
    p_doc_front_url, p_doc_back_url, p_selfie_url,
    p_doc_front_phash, p_doc_back_phash, p_selfie_phash,
    p_liveness_challenges,
    jsonb_build_object(
      'typed_name', p_typed_full_name,
      'ocr_name', p_ocr_full_name,
      'cpf_masked', v_cpf_masked,
      'document_number_masked', p_document_number_masked,
      'birth_date', p_birth_date,
      'issuing_authority', p_issuing_authority,
      'ocr_confidence', p_ocr_confidence
    ),
    p_laplacian_sharpness, p_glare_ratio_pct, p_face_match_similarity,
    'APPROVED', now()
  );

  update public.profiles
  set full_name = coalesce(nullif(trim(p_typed_full_name), ''), full_name),
      verified_full_name = p_ocr_full_name,
      phone = p_phone,
      cpf_masked = v_cpf_masked,
      cpf_hash = v_cpf_hash,
      document_type = p_document_type,
      document_number_masked = p_document_number_masked,
      birth_date = p_birth_date,
      issuing_authority = p_issuing_authority,
      client_kyc_status = 'APPROVED',
      liveness_verified = true,
      liveness_score = p_liveness_score,
      face_liveness_hash = p_face_liveness_hash,
      ocr_verified = true,
      kyc_ocr_confidence = p_ocr_confidence,
      kyc_biometric_verified = true,
      pix_key_cpf_matched = true,
      kyc_verified_at = now(),
      kyc_expires_at = now() + interval '90 days',
      address_line = p_address_line,
      address_city = p_address_city,
      latitude = p_latitude,
      longitude = p_longitude,
      last_latitude = p_latitude,
      last_longitude = p_longitude,
      is_client = true,
      client_setup_done = true,
      updated_at = now()
  where id = v_uid;

  return jsonb_build_object(
    'status', 'APPROVED',
    'cpf_masked', v_cpf_masked,
    'verified_full_name', p_ocr_full_name,
    'kyc_verified_at', now()
  );
end;
$$;

create or replace function public.submit_unified_kyc_v2(
  p_target_mode text default 'client',
  p_is_renewal boolean default false,
  p_cpf_raw text default null,
  p_typed_full_name text default null,
  p_ocr_full_name text default null,
  p_phone text default null,
  p_document_type text default 'CNH',
  p_document_number_masked text default null,
  p_birth_date date default null,
  p_issuing_authority text default null,
  p_address_line text default null,
  p_address_city text default null,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_doc_front_url text default null,
  p_doc_back_url text default null,
  p_selfie_url text default null,
  p_doc_front_phash bigint default null,
  p_doc_back_phash bigint default null,
  p_selfie_phash bigint default null,
  p_liveness_score numeric default 0,
  p_face_liveness_hash text default null,
  p_ocr_confidence numeric default 0,
  p_laplacian_sharpness numeric default 120,
  p_glare_ratio_pct numeric default 0,
  p_face_match_similarity numeric default 0,
  p_liveness_challenges jsonb default '[]'::jsonb,
  p_criminal_file_path text default null,
  p_criminal_file_sha256 text default null,
  p_criminal_protocol text default null,
  p_criminal_issued_date date default null,
  p_criminal_validation_code text default null,
  p_criminal_outcome text default 'NOTHING_ON_RECORD',
  p_terms_version text default '2026.11-CLIENT-V3',
  p_terms_sha256 text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid            uuid := auth.uid();
  v_now            timestamptz := timezone('utc', now());
  v_today_br       date := (timezone('utc', now()) at time zone 'America/Sao_Paulo')::date;
  v_mode           text := lower(btrim(coalesce(p_target_mode, 'client')));
  v_terms_ver      text := left(btrim(coalesce(p_terms_version, '')), 40);
  v_terms_sha      text := lower(btrim(coalesce(p_terms_sha256, '')));
  v_role_scope     text;
  v_prof           public.profiles%rowtype;
  v_digits         text;
  v_cpf_hash       text;
  v_legacy_hash    text;
  v_cpf_masked     text;
  v_hamming_docs   integer;
  v_crim_sha       text;
  v_crim_path      text;
  v_crim_outcome   text;
  v_proto_clean    text;
  v_proto_masked   text;
  v_val_code_clean text;
  v_val_code_hash  char(64);
  v_holder_norm    text;
  v_new_cycle      integer;
  v_cert_expires   timestamptz;
  v_expires        timestamptz;
  v_doc_norm       text;
  v_front_safe     text;
  v_back_safe      text;
  v_selfie_safe    text;
  v_submission_id  uuid;
  v_crim_check_id  uuid;
  v_require_email  boolean;
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada ou usuário não autenticado.'
      using errcode = '28000';
  end if;

  if v_mode not in ('client', 'provider') then
    raise exception 'ERR_INVALID_TARGET_MODE: Modo de destino inválido (%).', v_mode
      using errcode = '22023';
  end if;

  if v_terms_ver = '' then
    raise exception 'ERR_INVALID_MANDATE_VERSION: Versão dos termos obrigatória.'
      using errcode = '22023';
  end if;

  if v_terms_sha !~ '^[0-9a-f]{64}$' then
    raise exception 'ERR_INVALID_MANDATE_SHA256: Assinatura SHA-256 dos termos inválida.'
      using errcode = '22023';
  end if;

  v_role_scope := case when v_mode = 'provider' then 'PROVIDER' else 'CLIENT' end;

  select *
    into v_prof
    from public.profiles
   where id = v_uid
   for update;

  if not found then
    raise exception 'ERR_PROFILE_NOT_FOUND: Perfil do usuário não encontrado.'
      using errcode = 'P0002';
  end if;

  if not coalesce(p_is_renewal, false)
     and public.is_kyc_cycle_currently_valid(v_uid) then
    insert into public.legal_mandate_acceptances (
      user_id,
      mandate_version,
      document_sha256,
      role_scope
    ) values (
      v_uid,
      v_terms_ver,
      v_terms_sha::char(64),
      v_role_scope
    )
    on conflict (user_id, mandate_version, role_scope) do update
      set document_sha256 = excluded.document_sha256;

    if v_mode = 'client' then
      update public.profiles
         set is_client = true,
             client_setup_done = true,
             client_terms_accepted = true,
             client_terms_accepted_at = coalesce(client_terms_accepted_at, v_now),
             client_terms_version = v_terms_ver,
             last_mode = 'client',
             updated_at = v_now
       where id = v_uid;
    else
      update public.profiles
         set is_provider = true,
             verification_status = case
               when coalesce(approval_email_confirmed, false) then 'ACTIVE'::public.verification_status
               else 'APPROVED_PENDING_EMAIL'::public.verification_status
             end,
             provider_terms_accepted = true,
             provider_terms_accepted_at = coalesce(provider_terms_accepted_at, v_now),
             provider_terms_version = v_terms_ver,
             last_mode = 'provider',
             updated_at = v_now
       where id = v_uid;

      insert into public.provider_profiles (user_id)
      values (v_uid)
      on conflict (user_id) do nothing;
    end if;

    return jsonb_build_object(
      'ok', true,
      'status', 'APPROVED',
      'target_mode', v_mode,
      'reused_valid_kyc', true,
      'api_billed', false,
      'kyc_validation_cycle', v_prof.kyc_validation_cycle,
      'kyc_expires_at', v_prof.kyc_expires_at,
      'criminal_record_expires_at', v_prof.criminal_record_expires_at
    );
  end if;

  v_digits := regexp_replace(coalesce(p_cpf_raw, ''), '\D', '', 'g');
  if not public.is_valid_cpf(v_digits) then
    raise exception 'ERR_INVALID_CPF_MOD11: O CPF informado é matematicamente inválido.'
      using errcode = '22023';
  end if;

  v_cpf_hash := private.compute_cpf_hash(v_digits);
  v_legacy_hash := private.compute_legacy_cpf_hash(v_digits);
  v_cpf_masked := '***.' || substring(v_digits, 4, 3) || '.' || substring(v_digits, 7, 3) || '-**';

  if exists (
    select 1
      from public.profiles p_dup
     where p_dup.cpf_hash in (v_cpf_hash, v_legacy_hash)
       and p_dup.id <> v_uid
  ) then
    raise exception 'ERR_DUPLICATE_CPF_IDENTITY: Este CPF já está vinculado a outra conta ativa na plataforma.'
      using errcode = '23505';
  end if;

  if v_prof.cpf_hash is not null
     and btrim(v_prof.cpf_hash) <> ''
     and not private.cpf_hash_matches(v_prof.cpf_hash, v_digits) then
    raise exception 'ERR_RENEWAL_CPF_MISMATCH: Na renovação de segurança, o documento deve pertencer ao mesmo CPF titular da conta.'
      using errcode = '42501';
  end if;

  if coalesce(btrim(p_face_liveness_hash), '') <> '' and exists (
    select 1
      from public.profiles p_face
     where p_face.face_liveness_hash = btrim(p_face_liveness_hash)
       and p_face.id <> v_uid
  ) then
    raise exception 'ERR_DUPLICATE_BIOMETRIC_FACE: Esta biometria facial já está vinculada a outra conta ativa na plataforma.'
      using errcode = '23505';
  end if;

  if p_doc_front_phash is null or p_doc_back_phash is null then
    raise exception 'ERR_DOCUMENT_PHASH_MISSING: Fotos da frente e do verso do documento oficial são obrigatórias.'
      using errcode = '22023';
  end if;

  v_hamming_docs := public.hamming_distance_64(p_doc_front_phash, p_doc_back_phash);
  if v_hamming_docs < 5 then
    raise exception 'ERR_DUPLICATE_FRONT_BACK_PHOTO: A foto do verso do documento é idêntica à foto da frente (Hamming=% < 5).', v_hamming_docs
      using errcode = 'P0001';
  end if;

  if coalesce(p_laplacian_sharpness, 0) < 110.0 then
    raise exception 'ERR_BLURRY_DOCUMENT_IMAGE: Imagem do documento sem nitidez suficiente (Score=% < 110).', p_laplacian_sharpness
      using errcode = 'P0001';
  end if;

  if coalesce(p_glare_ratio_pct, 100.0) > 8.5 then
    raise exception 'ERR_EXCESSIVE_GLARE: Reflexo de luz excessivo sobre os dados do documento (% > 8.5%%).', p_glare_ratio_pct
      using errcode = 'P0001';
  end if;

  if coalesce(p_liveness_score, 0) < 85.0 then
    raise exception 'ERR_LIVENESS_FAILED: Prova de vida facial não atingiu o índice mínimo de segurança (% < 85%%).', p_liveness_score
      using errcode = 'P0001';
  end if;

  if coalesce(p_face_match_similarity, 0) < 0.7800 then
    raise exception 'ERR_FACE_MISMATCH: A biometria facial capturada ao vivo não corresponde à foto do documento enviado.'
      using errcode = 'P0001';
  end if;

  v_crim_sha := lower(btrim(coalesce(p_criminal_file_sha256, '')));
  if v_crim_sha !~ '^[0-9a-f]{64}$' then
    raise exception 'ERR_CRIMINAL_FILE_SHA256_INVALID: Hash SHA-256 do arquivo de antecedentes criminais inválido.'
      using errcode = '22023';
  end if;

  v_crim_path := btrim(coalesce(p_criminal_file_path, ''));
  if v_crim_path = ''
     or split_part(v_crim_path, '/', 1) <> v_uid::text
     or position('..' in v_crim_path) > 0 then
    raise exception 'ERR_CRIMINAL_FILE_PATH_INVALID: Caminho do arquivo de antecedentes inválido para o titular autenticado.'
      using errcode = '42501';
  end if;

  v_crim_outcome := upper(btrim(coalesce(p_criminal_outcome, '')));
  if v_crim_outcome <> 'NOTHING_ON_RECORD' then
    raise exception 'ERR_CRIMINAL_RECORD_NOT_CLEAR: A Certidão de Antecedentes Criminais deve atestar NADA CONSTA / NÃO CONSTA vigente.'
      using errcode = 'P0001';
  end if;

  if p_criminal_issued_date is null then
    raise exception 'ERR_CRIMINAL_ISSUED_DATE_REQUIRED: A data de emissão da certidão da Polícia Federal é obrigatória.'
      using errcode = '22023';
  end if;

  if p_criminal_issued_date > (v_today_br + 1) then
    raise exception 'ERR_CRIMINAL_ISSUED_IN_FUTURE: Data de emissão da certidão não pode estar no futuro.'
      using errcode = '22023';
  end if;

  if (v_today_br - p_criminal_issued_date) > 90 then
    raise exception 'ERR_CRIMINAL_CERTIFICATE_EXPIRED_90D: A Certidão de Antecedentes Criminais foi emitida há mais de 90 dias. Emita uma nova certidão gratuita no portal da Polícia Federal.'
      using errcode = 'P0001';
  end if;

  v_proto_clean := regexp_replace(btrim(coalesce(p_criminal_protocol, '')), '[^A-Za-z0-9./\-]', '', 'g');
  if char_length(v_proto_clean) < 6 then
    v_proto_clean := 'PF-' || upper(left(v_crim_sha, 10));
  end if;
  v_proto_masked := 'PF-***' || right(v_proto_clean, 4);

  v_val_code_clean := btrim(coalesce(p_criminal_validation_code, ''));
  if char_length(v_val_code_clean) < 4 then
    v_val_code_clean := 'SINIC-' || upper(substring(v_crim_sha from 11 for 8));
  end if;
  v_val_code_hash := lower(
    encode(extensions.digest(convert_to('DSP-PF-VAL-2026:' || upper(v_val_code_clean), 'UTF8'), 'sha256'), 'hex')
  )::char(64);

  if exists (
    select 1
      from public.criminal_background_checks c_dup
     where c_dup.file_sha256 = v_crim_sha::char(64)
       and c_dup.user_id <> v_uid
  ) then
    raise exception 'ERR_CRIMINAL_CERT_REPLAY_ACROSS_ACCOUNTS: Este arquivo de certidão já foi utilizado por outra conta na plataforma.'
      using errcode = '23505';
  end if;

  v_new_cycle := coalesce(v_prof.kyc_validation_cycle, 0) + 1;
  v_cert_expires := ((p_criminal_issued_date + 90)::timestamp + interval '23 hours 59 minutes') at time zone 'America/Sao_Paulo';
  v_expires := least(v_now + interval '90 days', v_cert_expires);
  if v_expires <= v_now then
    v_expires := v_now + interval '1 day';
  end if;

  v_require_email := (not coalesce(p_is_renewal, false)) and (coalesce(v_prof.kyc_validation_cycle, 0) = 0);

  v_doc_norm := case
    when upper(btrim(coalesce(p_document_type, ''))) in ('CPF', 'CNH', 'RG', 'CIN')
      then upper(btrim(p_document_type))
    else 'CNH'
  end;

  v_front_safe := coalesce(nullif(btrim(p_doc_front_url), ''), v_uid::text || '/unified_front_' || v_new_cycle::text || '.jpg');
  v_back_safe := coalesce(nullif(btrim(p_doc_back_url), ''), v_uid::text || '/unified_back_' || v_new_cycle::text || '.jpg');
  v_selfie_safe := coalesce(nullif(btrim(p_selfie_url), ''), v_uid::text || '/unified_selfie_' || v_new_cycle::text || '.jpg');

  v_holder_norm := upper(
    btrim(
      coalesce(
        nullif(btrim(p_ocr_full_name), ''),
        nullif(btrim(p_typed_full_name), ''),
        v_prof.full_name
      )
    )
  );

  insert into public.kyc_submissions (
    user_id, front_path, back_path, selfie_path,
    doc_front_url, doc_back_url, selfie_url,
    registry_type, registry_number, role_scope, document_type,
    doc_front_phash, doc_back_phash, selfie_liveness_phash,
    liveness_challenges_passed, ocr_extracted_payload,
    laplacian_sharpness_score, glare_ratio_pct, face_match_cosine_similarity,
    status, reviewed_at
  ) values (
    v_uid, v_front_safe, v_back_safe, v_selfie_safe,
    v_front_safe, v_back_safe, v_selfie_safe,
    'Outro', v_cpf_masked,
    case
      when coalesce(v_prof.is_client, false) and coalesce(v_prof.is_provider, false) then 'both'
      when v_mode = 'provider' then 'provider'
      else 'client'
    end,
    v_doc_norm,
    p_doc_front_phash, p_doc_back_phash, p_selfie_phash,
    coalesce(p_liveness_challenges, '[]'::jsonb),
    jsonb_build_object(
      'typed_name', p_typed_full_name,
      'ocr_name', v_holder_norm,
      'cpf_masked', v_cpf_masked,
      'document_number_masked', p_document_number_masked,
      'birth_date', p_birth_date,
      'issuing_authority', p_issuing_authority,
      'ocr_confidence', p_ocr_confidence,
      'validation_cycle', v_new_cycle,
      'validity_days', 90,
      'is_renewal', coalesce(p_is_renewal, false),
      'criminal_protocol_masked', v_proto_masked,
      'criminal_file_sha256', v_crim_sha
    ),
    p_laplacian_sharpness, p_glare_ratio_pct,
    least(1.0000, greatest(0.0000, round(p_face_match_similarity, 4))),
    'APPROVED', v_now
  )
  returning id into v_submission_id;

  insert into public.criminal_background_checks (
    user_id, validation_cycle, certificate_protocol_masked, issuing_organ,
    certificate_issued_date, validation_code_hash, file_storage_path,
    file_sha256, holder_cpf_hash, holder_name_normalized, outcome,
    verified_at, expires_at
  ) values (
    v_uid, v_new_cycle, v_proto_masked, 'POLICIA_FEDERAL_SINIC',
    p_criminal_issued_date, v_val_code_hash, v_crim_path,
    v_crim_sha::char(64), v_cpf_hash, v_holder_norm, 'NOTHING_ON_RECORD',
    v_now, v_expires
  )
  returning id into v_crim_check_id;

  insert into public.legal_mandate_acceptances (
    user_id, mandate_version, document_sha256, role_scope
  ) values (
    v_uid, v_terms_ver, v_terms_sha::char(64), v_role_scope
  )
  on conflict (user_id, mandate_version, role_scope) do update
    set document_sha256 = excluded.document_sha256;

  update public.profiles
     set full_name                           = coalesce(nullif(btrim(p_typed_full_name), ''), full_name),
         verified_full_name                  = v_holder_norm,
         phone                               = coalesce(nullif(btrim(p_phone), ''), phone),
         cpf_masked                          = v_cpf_masked,
         cpf_hash                            = v_cpf_hash,
         document_type                       = v_doc_norm,
         document_number_masked              = coalesce(nullif(btrim(p_document_number_masked), ''), document_number_masked),
         birth_date                          = coalesce(p_birth_date, birth_date),
         issuing_authority                   = coalesce(nullif(btrim(p_issuing_authority), ''), issuing_authority),
         address_line                        = coalesce(nullif(btrim(p_address_line), ''), address_line),
         address_city                        = coalesce(nullif(btrim(p_address_city), ''), address_city),
         latitude                            = coalesce(p_latitude, latitude),
         longitude                           = coalesce(p_longitude, longitude),
         last_latitude                       = coalesce(p_latitude, last_latitude),
         last_longitude                      = coalesce(p_longitude, last_longitude),
         client_kyc_status                   = 'APPROVED',
         liveness_verified                   = true,
         liveness_score                      = least(100.00, greatest(0.00, round(p_liveness_score, 2))),
         face_liveness_hash                  = coalesce(nullif(btrim(p_face_liveness_hash), ''), face_liveness_hash),
         ocr_verified                        = true,
         kyc_ocr_confidence                  = least(100.00, greatest(0.00, round(coalesce(p_ocr_confidence, 95.0), 2))),
         kyc_biometric_verified              = true,
         pix_key_cpf_matched                 = true,
         kyc_verified_at                     = v_now,
         kyc_expires_at                      = v_expires,
         kyc_billing_lock_until              = v_expires,
         kyc_validation_cycle                = v_new_cycle,
         criminal_record_verified            = true,
         criminal_record_verified_at         = v_now,
         criminal_record_expires_at          = v_expires,
         criminal_certificate_number_masked  = v_proto_masked,
         criminal_certificate_sha256         = v_crim_sha::char(64),
         is_client                           = case when v_mode = 'client' then true else is_client end,
         client_setup_done                   = case when v_mode = 'client' then true else client_setup_done end,
         client_terms_accepted               = case when v_mode = 'client' then true else client_terms_accepted end,
         client_terms_accepted_at            = case when v_mode = 'client' then v_now else client_terms_accepted_at end,
         client_terms_version                = case when v_mode = 'client' then v_terms_ver else client_terms_version end,
         is_provider                         = case when v_mode = 'provider' then true else is_provider end,
         verification_status                 = case
           when v_mode = 'provider' and v_require_email then 'APPROVED_PENDING_EMAIL'::public.verification_status
           when v_mode = 'provider' then 'ACTIVE'::public.verification_status
           when is_provider and verification_status = 'ACTIVE' then 'ACTIVE'::public.verification_status
           else verification_status
         end,
         provider_terms_accepted             = case when v_mode = 'provider' then true else provider_terms_accepted end,
         provider_terms_accepted_at          = case when v_mode = 'provider' then v_now else provider_terms_accepted_at end,
         provider_terms_version              = case when v_mode = 'provider' then v_terms_ver else provider_terms_version end,
         approval_email_confirmed            = case when v_require_email then false else approval_email_confirmed end,
         approval_email_sent_at              = case when v_require_email then null else approval_email_sent_at end,
         approval_email_confirmed_at         = case when v_require_email then null else approval_email_confirmed_at end,
         kyc_expiry_reminder_15d_sent_at     = null,
         kyc_expiry_reminder_5d_sent_at      = null,
         kyc_expiry_reminder_expired_sent_at = null,
         last_mode                           = v_mode,
         updated_at                          = v_now
   where id = v_uid;

  if v_mode = 'provider' then
    insert into public.provider_profiles (user_id)
    values (v_uid)
    on conflict (user_id) do nothing;
  end if;

  begin
    perform private.emit_ceo_live_event_safe(
      'UNIFIED_KYC_90D_AND_CRIMINAL_APPROVED',
      'SUCCESS',
      'KYC Unificado 90d + Antecedentes PF Aprovados (' || v_role_scope || ')',
      public.safe_name(v_holder_norm, 'Usuário') || ' · Ciclo #' || v_new_cycle::text || ' · ' || v_proto_masked,
      'criminal_background_checks',
      v_crim_check_id::text,
      0,
      jsonb_build_object(
        'user_id', v_uid,
        'target_mode', v_mode,
        'is_renewal', coalesce(p_is_renewal, false),
        'validation_cycle', v_new_cycle,
        'validity_days', 90,
        'kyc_expires_at', v_expires,
        'submission_id', v_submission_id
      )
    );
  exception when others then
    null;
  end;

  return jsonb_build_object(
    'ok', true,
    'status', 'APPROVED',
    'target_mode', v_mode,
    'reused_valid_kyc', false,
    'api_billed', true,
    'submission_id', v_submission_id,
    'criminal_check_id', v_crim_check_id,
    'kyc_validation_cycle', v_new_cycle,
    'validity_days', 90,
    'kyc_expires_at', v_expires,
    'criminal_record_expires_at', v_expires,
    'approval_email_confirmed', not v_require_email
  );
end $$;

revoke all on function public.submit_unified_kyc_v2(
  text, boolean, text, text, text, text, text, text, date, text, text, text,
  double precision, double precision, text, text, text, bigint, bigint, bigint,
  numeric, text, numeric, numeric, numeric, numeric, jsonb, text, text, text,
  date, text, text, text, text
) from public, anon;

grant execute on function public.submit_unified_kyc_v2(
  text, boolean, text, text, text, text, text, text, date, text, text, text,
  double precision, double precision, text, text, text, bigint, bigint, bigint,
  numeric, text, numeric, numeric, numeric, numeric, jsonb, text, text, text,
  date, text, text, text, text
) to authenticated;

-- -----------------------------------------------------------------------------
-- 3. Unificação do Ledger (`_wallet_of`, `request_withdrawal`, Auto-Release 24h)
-- -----------------------------------------------------------------------------
create or replace function public._wallet_of(p_user uuid)
returns table (available numeric, held numeric)
language sql
stable
security definer
set search_path = public
as $fn$
  with legacy_released as (
    select coalesce(sum(pay.net_amount), 0) as total
      from public.payments pay
     where pay.provider_id = p_user
       and pay.status = 'released'
       and not exists (
         select 1
           from public.escrow_maturation_entries eme
          where eme.job_id = pay.job_id
       )
  ),
  matured_entries as (
    select coalesce(sum(eme.net_provider_amount), 0) as total
      from public.escrow_maturation_entries eme
     where eme.provider_id = p_user
       and (
         eme.maturation_status = 'AVAILABLE_FOR_PIX'
         or (
           eme.maturation_status = 'MATURING'
           and eme.available_at <= timezone('utc', now())
         )
       )
  ),
  maturing_held as (
    select coalesce(sum(eme.net_provider_amount), 0) as total
      from public.escrow_maturation_entries eme
     where eme.provider_id = p_user
       and (
         eme.maturation_status in ('FROZEN_BY_DISPUTE', 'FROZEN_UNDER_DURESS')
         or (
           eme.maturation_status = 'MATURING'
           and eme.available_at > timezone('utc', now())
         )
       )
  ),
  escrow_held as (
    select coalesce(sum(pay.net_amount), 0) as total
      from public.payments pay
     where pay.provider_id = p_user
       and pay.status = 'escrow'
       and not exists (
         select 1
           from public.escrow_maturation_entries eme
          where eme.job_id = pay.job_id
       )
  ),
  withdrawn_total as (
    select coalesce(sum(w.amount), 0) as total
      from public.withdrawals w
     where w.provider_id = p_user
       and w.status <> 'failed'
  ),
  clawback_debt as (
    select coalesce(pr.clawback_debt_balance, 0) as total
      from public.profiles pr
     where pr.id = p_user
  ),
  net_calc as (
    select
      ((select total from legacy_released) + (select total from matured_entries) - (select total from withdrawn_total)) as raw_avail,
      ((select total from escrow_held) + (select total from maturing_held)) as raw_held,
      coalesce((select total from clawback_debt), 0) as debt
  )
  select
    greatest(0::numeric, net_calc.raw_avail - net_calc.debt) as available,
    greatest(
      0::numeric,
      net_calc.raw_held - greatest(0::numeric, net_calc.debt - greatest(0::numeric, net_calc.raw_avail))
    ) as held
  from net_calc;
$fn$;

revoke all on function public._wallet_of(uuid) from public, anon, authenticated;

create or replace function public.request_withdrawal(
  p_amount numeric,
  p_key_type text,
  p_key text,
  p_owner_confirmed boolean
)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $fn$
declare
  v_uid        uuid := auth.uid();
  v_key        text := btrim(coalesce(p_key, ''));
  v_key_digits text;
  v_mei_cnpj   text;
  v_is_prov    boolean := false;
  v_dispute    boolean := false;
  v_cpf_hash   text;
  v_av         numeric;
  v_hint       text;
  v_id         uuid;
begin
  if v_uid is null then
    raise exception 'Sessão expirada.' using errcode = '28000';
  end if;

  select p.is_provider,
         coalesce(p.has_open_dispute, false),
         p.cpf_hash
    into v_is_prov, v_dispute, v_cpf_hash
    from public.profiles p
   where p.id = v_uid
     for update;

  if not coalesce(v_is_prov, false) then
    raise exception 'Apenas profissionais podem sacar.' using errcode = '42501';
  end if;

  if v_dispute or exists (
    select 1
      from public.jobs j
     where j.provider_id = v_uid
       and j.status = 'disputed'
  ) then
    raise exception 'ERR_CIRCUIT_BREAKER_OPEN_DISPUTE: Saque preventivamente suspenso enquanto houver mediação ou garantia em aberto.'
      using errcode = 'P0001';
  end if;

  if not coalesce(p_owner_confirmed, false) then
    raise exception 'Confirme que a chave Pix é de sua titularidade.' using errcode = 'P0001';
  end if;

  if p_amount is null or p_amount <= 0 then
    raise exception 'Informe um valor válido.' using errcode = 'P0001';
  end if;

  if p_key_type not in ('cpf', 'cnpj', 'email', 'phone', 'random')
     or char_length(v_key) < 5
     or char_length(v_key) > 100 then
    raise exception 'Chave Pix inválida.' using errcode = 'P0001';
  end if;

  if not private.is_sandbox_financial_mode_enabled() and p_key_type not in ('cpf', 'cnpj') then
    raise exception 'ERR_PIX_SAME_HOLDER_REQUIRED: Em produção, saques PIX são permitidos exclusivamente para chave CPF ou CNPJ MEI validado do mesmo titular.'
      using errcode = '42501';
  end if;

  if p_key_type = 'cpf' then
    v_key_digits := regexp_replace(v_key, '\D', '', 'g');
    if not private.is_sandbox_financial_mode_enabled() then
      if not public.is_valid_cpf(v_key_digits) or v_cpf_hash is null or btrim(v_cpf_hash) = '' then
        raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH: Chave PIX CPF inválida ou titular sem KYC biométrico ativo.'
          using errcode = 'P0001';
      end if;
    end if;
    if v_cpf_hash is not null and btrim(v_cpf_hash) <> '' then
      if not private.cpf_hash_matches(v_cpf_hash, v_key_digits) then
        raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH: A chave PIX CPF deve pertencer ao mesmo titular validado no KYC.'
          using errcode = 'P0001';
      end if;
    end if;
  elsif p_key_type = 'cnpj' then
    v_key_digits := regexp_replace(v_key, '\D', '', 'g');
    if not public.validate_cnpj_mod11(v_key_digits) then
      raise exception 'Chave Pix CNPJ inválida.' using errcode = 'P0001';
    end if;
    select regexp_replace(coalesce(pp.mei_cnpj, ''), '\D', '', 'g')
      into v_mei_cnpj
      from public.provider_profiles pp
     where pp.user_id = v_uid;
    if v_mei_cnpj is null or v_mei_cnpj = '' or v_mei_cnpj <> v_key_digits then
      raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH: A chave PIX CNPJ deve corresponder ao CNPJ MEI vinculado ao seu perfil.'
        using errcode = 'P0001';
    end if;
  end if;

  perform pg_advisory_xact_lock(hashtextextended(v_uid::text, 0));
  select available into v_av from public._wallet_of(v_uid);
  if round(p_amount, 2) > v_av then
    raise exception 'Valor maior que o saldo disponível.' using errcode = 'P0001';
  end if;

  v_hint := case
    when position('@' in v_key) > 0 then
      left(split_part(v_key, '@', 1), 2) || '***@' || split_part(v_key, '@', 2)
    else
      '***' || right(regexp_replace(v_key, '\D', '', 'g') || v_key, 4)
  end;

  insert into public.withdrawals (provider_id, amount, pix_key_type, pix_key_hint, status)
  values (
    v_uid,
    round(p_amount, 2),
    p_key_type,
    v_hint,
    case when private.is_sandbox_financial_mode_enabled() then 'simulated_paid' else 'pending' end
  )
  returning id into v_id;

  if p_key_type in ('cpf', 'cnpj') and coalesce(v_key_digits, '') <> '' then
    insert into private.withdrawal_settlement_targets (withdrawal_id, target_doc_digits, key_type)
    values (v_id, v_key_digits, p_key_type)
    on conflict (withdrawal_id) do update
      set target_doc_digits = excluded.target_doc_digits,
          key_type = excluded.key_type;
  end if;

  return v_id;
end;
$fn$;

revoke all on function public.request_withdrawal(numeric, text, text, boolean) from public, anon;
grant execute on function public.request_withdrawal(numeric, text, text, boolean) to authenticated;

create or replace function public.process_autonomous_escrow_and_mediation_queues()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_job_id uuid;
  v_maturation record;
  v_auto_released_count integer := 0;
  v_matured_count integer := 0;
begin
  -- 1. Liberação Automática em 24h (Auto-Release) atualizando também `payments.status = 'released'`
  for v_job_id in
    select id from public.jobs
    where status = 'awaiting_approval'
      and escrow_status = 'LOCKED_100'
      and auto_release_at <= now()
    order by auto_release_at asc
    for update skip locked
    limit 100
  loop
    update public.jobs
       set status = 'completed',
           payment_status = 'released',
           escrow_status = 'RELEASED_TO_MATURATION',
           finished_at = coalesce(finished_at, now()),
           approved_at = coalesce(approved_at, now()),
           warranty_expires_at = coalesce(warranty_expires_at, now() + interval '90 days'),
           updated_at = now()
     where id = v_job_id;

    update public.payments
       set status = 'released',
           released_at = coalesce(released_at, now())
     where job_id = v_job_id
       and status = 'escrow';

    if not exists (select 1 from public.escrow_maturation_entries eme where eme.job_id = v_job_id) then
      perform public.settle_escrow_with_carveout_and_maturation(v_job_id);
    end if;

    v_auto_released_count := v_auto_released_count + 1;
  end loop;

  -- 2. Conversão de Saldo em Maturação (D+N) para Saldo Disponível PIX
  for v_maturation in
    select id, provider_id, net_provider_amount
    from public.escrow_maturation_entries
    where maturation_status = 'MATURING'
      and available_at <= now()
    order by available_at asc
    for update skip locked
    limit 100
  loop
    update public.escrow_maturation_entries
       set maturation_status = 'AVAILABLE_FOR_PIX',
           released_at = now()
     where id = v_maturation.id;

    update public.profiles
       set maturing_wallet_balance = greatest(0, maturing_wallet_balance - v_maturation.net_provider_amount),
           available_wallet_balance = available_wallet_balance + v_maturation.net_provider_amount
     where id = v_maturation.provider_id;

    v_matured_count := v_matured_count + 1;
  end loop;

  return jsonb_build_object(
    'auto_released_jobs', v_auto_released_count,
    'matured_escrow_entries', v_matured_count,
    'processed_at', now()
  );
end;
$$;

revoke all on function public.process_autonomous_escrow_and_mediation_queues() from public, anon, authenticated;
grant execute on function public.process_autonomous_escrow_and_mediation_queues() to service_role;

-- -----------------------------------------------------------------------------
-- 4. Fechamento Atômico de Clawback Camada 3 (inclusive pós-maturação D+N) e SEFAZ
-- -----------------------------------------------------------------------------
create or replace function public.trigger_layer3_rework(
  p_mediation_id uuid,
  p_rework_labor_budget numeric,
  p_idempotency_key uuid default gen_random_uuid()
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid                    uuid := auth.uid();
  v_mediation              public.job_mediations%rowtype;
  v_original_job           public.jobs%rowtype;
  v_orig_geo               public.job_geo%rowtype;
  v_orig_addr              public.job_addresses%rowtype;
  v_maturation             public.escrow_maturation_entries%rowtype;
  v_original_provider      public.profiles%rowtype;
  v_client_profile         public.profiles%rowtype;
  v_rescuer_id             uuid;
  v_rework_job_id          uuid;
  v_wallet_avail           numeric(12,2) := 0.00;
  v_clawed_from_maturation numeric(12,2) := 0.00;
  v_clawed_from_available  numeric(12,2) := 0.00;
  v_remaining_debt         numeric(12,2) := 0.00;
  v_lat                    double precision;
  v_lng                    double precision;
  v_delta_lat              double precision := 15.0 / 111.32;
  v_delta_lng              double precision;
begin
  if p_rework_labor_budget is null or p_rework_labor_budget <= 0 then
    raise exception 'ERR_INVALID_BUDGET: O orçamento de retrabalho deve ser positivo.' using errcode = '22023';
  end if;

  select j.* into v_original_job
    from public.jobs j
    join public.job_mediations m on m.job_id = j.id
   where m.id = p_mediation_id
   for update of j;

  if not found then
    raise exception 'ERR_MEDIATION_NOT_FOUND: Mediação inexistente.' using errcode = 'P0002';
  end if;

  select * into v_mediation
    from public.job_mediations
   where id = p_mediation_id
   for update;

  if coalesce(auth.role(), '') in ('authenticated', 'anon')
     or coalesce(current_setting('role', true), '') in ('authenticated', 'anon') then
    if v_uid is null then
      raise exception 'ERR_UNAUTHENTICATED: Sessão expirada.' using errcode = '28000';
    end if;
    if not public.is_admin() then
      if v_mediation.client_id is distinct from v_uid then
        raise exception 'ERR_FORBIDDEN_LAYER3: Apenas o cliente titular ou a auditoria pode acionar o despacho de garantia.' using errcode = '42501';
      end if;
      if v_mediation.original_provider_deadline_at is not null and now() < v_mediation.original_provider_deadline_at then
        raise exception 'ERR_SLA_STILL_ACTIVE: O prazo regulamentar de resposta do prestador original ainda está vigente.' using errcode = 'P0001';
      end if;
    end if;
  end if;

  if exists (select 1 from public.warranty_pool_ledger where idempotency_key = p_idempotency_key) then
    select id into v_rework_job_id
      from public.jobs
     where parent_job_id = v_mediation.job_id
       and is_warranty_rework = true
     limit 1;
    return v_rework_job_id;
  end if;

  if p_rework_labor_budget > v_original_job.labor_amount then
    raise exception 'ERR_COVERAGE_CAP_EXCEEDED: O orçamento de retrabalho (R$ %) excede o teto de 100%% da mão de obra original (R$ %).',
      p_rework_labor_budget, v_original_job.labor_amount using errcode = 'P0001';
  end if;

  select * into v_maturation
    from public.escrow_maturation_entries
   where job_id = v_original_job.id
   for update;

  select * into v_original_provider
    from public.profiles
   where id = v_mediation.original_provider_id
   for update;

  select * into v_client_profile
    from public.profiles
   where id = v_mediation.client_id;

  select * into v_orig_geo from public.job_geo where job_id = v_original_job.id;
  select * into v_orig_addr from public.job_addresses where job_id = v_original_job.id;

  v_lat := coalesce(v_orig_geo.lat, -21.7878);
  v_lng := coalesce(v_orig_geo.lng, -46.5614);
  v_delta_lng := 15.0 / (111.32 * greatest(0.1, cos(radians(v_lat))));

  select p.id into v_rescuer_id
    from public.profiles p
   where p.is_provider = true
     and p.has_open_dispute = false
     and p.trust_tier <> 'SUSPENDED'
     and p.waterfall_tier_rank <= 4
     and p.id <> v_mediation.original_provider_id
     and p.id <> v_mediation.client_id
     and (
       p.device_fingerprint_hash is null
       or (
         p.device_fingerprint_hash <> coalesce(v_original_provider.device_fingerprint_hash, '')
         and p.device_fingerprint_hash <> coalesce(v_client_profile.device_fingerprint_hash, '')
       )
     )
     and (
       p.cpf_hash is null
       or (
         p.cpf_hash <> coalesce(v_original_provider.cpf_hash, '')
         and p.cpf_hash <> coalesce(v_client_profile.cpf_hash, '')
       )
     )
     and (
       p.face_liveness_hash is null
       or (
         p.face_liveness_hash <> coalesce(v_original_provider.face_liveness_hash, '')
         and p.face_liveness_hash <> coalesce(v_client_profile.face_liveness_hash, '')
       )
     )
     and (
       p.last_latitude is null
       or (
         p.last_latitude between (v_lat - v_delta_lat) and (v_lat + v_delta_lat)
         and p.last_longitude between (v_lng - v_delta_lng) and (v_lng + v_delta_lng)
         and (public.haversine_m(v_lat, v_lng, p.last_latitude, p.last_longitude) / 1000.0) <= 15.0
       )
     )
     and not exists (
       select 1 from public.jobs j_hist
        where (j_hist.client_id = v_mediation.client_id and j_hist.provider_id = p.id)
           or (j_hist.client_id = p.id and j_hist.provider_id = v_mediation.client_id)
           or (j_hist.client_id = v_mediation.original_provider_id and j_hist.provider_id = p.id)
           or (j_hist.client_id = p.id and j_hist.provider_id = v_mediation.original_provider_id)
     )
     and not exists (
       select 1 from public.jobs j_cool
        where j_cool.provider_id = p.id
          and j_cool.is_warranty_rework = true
          and j_cool.created_at > now() - interval '24 hours'
     )
   order by
     p.waterfall_tier_rank asc,
     p.external_trust_score desc,
     hashtextextended(p.id::text || p_mediation_id::text, 0) asc
   limit 1;

  if v_rescuer_id is null then
    raise exception 'ERR_NO_ELIGIBLE_RESCUER: Nenhum profissional independente elegível disponível no momento.' using errcode = 'P0001';
  end if;

  -- CLAWBACK ATÔMICO SINCRONIZADO COM `_wallet_of`:
  -- (a) Se o título ainda estiver em maturação ou congelado em disputa, deduz direto de `net_provider_amount`
  --     preservando eventual saldo remanescente > 0 como `MATURING` (só marca `CLAWED_BACK` quando zerado).
  if v_maturation.id is not null and v_maturation.maturation_status in ('MATURING', 'FROZEN_BY_DISPUTE') then
    v_clawed_from_maturation := least(v_maturation.net_provider_amount, p_rework_labor_budget);

    update public.escrow_maturation_entries
       set net_provider_amount = net_provider_amount - v_clawed_from_maturation,
           maturation_status = case
             when (net_provider_amount - v_clawed_from_maturation) <= 0 then 'CLAWED_BACK'
             else 'MATURING'
           end
     where id = v_maturation.id;

    update public.profiles
       set maturing_wallet_balance = greatest(0, maturing_wallet_balance - v_clawed_from_maturation)
     where id = v_original_provider.id;
  end if;

  v_remaining_debt := p_rework_labor_budget - v_clawed_from_maturation;

  -- (b) Se o título já maturou (`AVAILABLE_FOR_PIX`), confisca apenas o que realmente está disponível em `_wallet_of`
  --     diretamente de `escrow_maturation_entries.net_provider_amount`, e lança 100% do resíduo em `clawback_debt_balance`!
  if v_remaining_debt > 0
     and v_maturation.id is not null
     and v_maturation.maturation_status = 'AVAILABLE_FOR_PIX'
     and v_maturation.net_provider_amount > 0 then
    select coalesce(w.available, 0.00)
      into v_wallet_avail
      from public._wallet_of(v_original_provider.id) w;

    if v_wallet_avail > 0 then
      v_clawed_from_available := least(
        v_maturation.net_provider_amount,
        v_wallet_avail,
        v_remaining_debt
      );

      update public.escrow_maturation_entries
         set net_provider_amount = net_provider_amount - v_clawed_from_available,
             maturation_status = case
               when (net_provider_amount - v_clawed_from_available) <= 0 then 'CLAWED_BACK'
               else 'AVAILABLE_FOR_PIX'
             end
       where id = v_maturation.id;

      v_remaining_debt := v_remaining_debt - v_clawed_from_available;
    end if;
  end if;

  update public.profiles
     set available_wallet_balance = greatest(
           0,
           available_wallet_balance - (v_clawed_from_available + least(available_wallet_balance, v_remaining_debt))
         ),
         abandoned_warranty_count = abandoned_warranty_count + 1,
         clawback_debt_balance = clawback_debt_balance + v_remaining_debt
   where id = v_original_provider.id;

  insert into public.jobs (
    client_id, provider_id, category, title, description,
    urgency, address_summary, scheduled_for,
    status, payment_status, escrow_status, labor_amount, materials_amount,
    is_warranty_rework, parent_job_id, original_faulty_provider_id,
    latitude, longitude
  ) values (
    v_original_job.client_id, v_rescuer_id, v_original_job.category,
    '[GARANTIA CAMADA 3] ' || v_original_job.title,
    'Ordem de retrabalho técnico coberta pela Reserva de Garantia Desperrengue.',
    'emergency', v_original_job.address_summary, now(),
    'scheduled', 'escrow', 'LOCKED_100', p_rework_labor_budget, 0.00,
    true, v_original_job.id, v_mediation.original_provider_id,
    v_orig_geo.lat, v_orig_geo.lng
  ) returning id into v_rework_job_id;

  if v_orig_addr.job_id is not null then
    insert into public.job_addresses (job_id, address_line, complement, reference, cep)
    values (v_rework_job_id, v_orig_addr.address_line, v_orig_addr.complement, v_orig_addr.reference, v_orig_addr.cep)
    on conflict (job_id) do nothing;
  end if;

  insert into public.warranty_pool_ledger (
    idempotency_key, job_id, entry_type, amount, labor_reference_cap,
    original_provider_id, rescuer_provider_id, client_id, notes
  ) values (
    p_idempotency_key, v_rework_job_id, 'REWORK_PAYOUT_DEBIT', p_rework_labor_budget, v_original_job.labor_amount,
    v_mediation.original_provider_id, v_rescuer_id, v_mediation.client_id,
    format('Despacho cego Camada 3. Clawback Maturação: R$ %s | Disponível: R$ %s | Dívida Residual: R$ %s',
           v_clawed_from_maturation, v_clawed_from_available, v_remaining_debt)
  );

  update public.job_mediations
     set rescuer_provider_id = v_rescuer_id,
         current_phase = 'PHASE_4_WARRANTY_FUND_RESCUE_DISPATCH',
         resolution_outcome = 'REPAIRED_BY_LAYER3_RESCUER',
         updated_at = now()
   where id = p_mediation_id;

  return v_rework_job_id;
end $$;

revoke all on function public.trigger_layer3_rework(uuid, numeric, uuid) from public, anon;
grant execute on function public.trigger_layer3_rework(uuid, numeric, uuid) to authenticated;

create or replace function public.audit_sefaz_phase2_cancellation_and_clawback(
  p_document_id uuid,
  p_sefaz_status_recheck int
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_doc                 public.job_fiscal_documents%rowtype;
  v_job                 public.jobs%rowtype;
  v_entry               public.escrow_maturation_entries%rowtype;
  v_was_exempt_eligible boolean;
  v_is_canceled         boolean;
  v_next_status         text;
  v_reimbursed_cap      numeric(12,2) := 0.00;
  v_op_fee              numeric(12,2) := 0.00;
  v_reserve_fee         numeric(12,2) := 0.00;
  v_evaded_fee          numeric(12,2) := 0.00;
begin
  select *
    into v_doc
    from public.job_fiscal_documents
   where id = p_document_id
     for update;

  if not found then
    raise exception 'FISCAL_DOCUMENT_NOT_FOUND' using errcode = 'P0002';
  end if;

  v_was_exempt_eligible := (
    v_doc.verification_status in ('PENDING_SEFAZ', 'VERIFIED_SEFAZ')
    and not v_doc.clawback_triggered
  );

  if p_sefaz_status_recheck = 100 then
    update public.job_fiscal_documents
       set sefaz_status_initial = coalesce(sefaz_status_initial, 100),
           sefaz_status_recheck = 100,
           verification_status = case when clawback_triggered then 'CANCELED_CLAWBACK' else 'VERIFIED_SEFAZ' end,
           rechecked_at = now()
     where id = p_document_id;

    return jsonb_build_object(
      'canceled_on_sefaz', false,
      'sefaz_confirmed', (not v_doc.clawback_triggered),
      'sefaz_verified', (not v_doc.clawback_triggered),
      'verification_status', case when v_doc.clawback_triggered then 'CANCELED_CLAWBACK' else 'VERIFIED_SEFAZ' end,
      'sefaz_status_recheck', 100
    );
  end if;

  v_is_canceled := p_sefaz_status_recheck in (101, 151, 155);
  v_next_status := case when v_is_canceled then 'CANCELED_CLAWBACK' else 'REJECTED_SEFAZ' end;

  select *
    into v_entry
    from public.escrow_maturation_entries
   where job_id = v_doc.job_id
     for update;

  if v_was_exempt_eligible and v_entry.id is not null and v_entry.materials_reimbursement_amount > 0 then
    v_reimbursed_cap := least(v_doc.declared_material_amount, v_entry.materials_reimbursement_amount);
  end if;

  update public.job_fiscal_documents
     set sefaz_status_recheck = p_sefaz_status_recheck,
         verification_status = v_next_status,
         clawback_triggered = (v_doc.clawback_triggered or v_is_canceled or v_reimbursed_cap > 0),
         rechecked_at = now()
   where id = p_document_id;

  if v_reimbursed_cap > 0 then
    select * into v_job from public.jobs where id = v_doc.job_id;
    v_op_fee := round(v_reimbursed_cap * 0.1350, 2);
    v_reserve_fee := round(v_reimbursed_cap * 0.0150, 2);
    v_evaded_fee := v_op_fee + v_reserve_fee;

    -- Reclassifica os honorários fiscais da SLU em `escrow_maturation_entries` mantendo `net_provider_amount`
    -- nominal intacto para que `clawback_debt_balance` desconte exatamente 1x em `_wallet_of` (sem dupla dedução!).
    update public.escrow_maturation_entries
       set materials_reimbursement_amount = greatest(0.00, materials_reimbursement_amount - v_reimbursed_cap),
           platform_operational_fee = platform_operational_fee + v_op_fee,
           warranty_carveout_fee = warranty_carveout_fee + v_reserve_fee
     where id = v_entry.id;

    update public.profiles
       set clawback_debt_balance = clawback_debt_balance + v_evaded_fee,
           available_wallet_balance = greatest(0.00, available_wallet_balance - least(available_wallet_balance, v_evaded_fee)),
           external_trust_score = greatest(0, external_trust_score - 25.00)
     where id = v_doc.provider_id;

    if v_reserve_fee > 0 then
      insert into public.warranty_pool_ledger (
        job_id, entry_type, amount, labor_reference_cap,
        original_provider_id, client_id, notes
      ) values (
        v_doc.job_id, 'CARVEOUT_CONTRIBUTION_1_5_PCT', v_reserve_fee, v_reimbursed_cap,
        v_doc.provider_id, v_job.client_id,
        'Recuperação de Carve-Out (1,5%) por invalidação/cancelamento de nota fiscal na SEFAZ (cStat ' || p_sefaz_status_recheck || ').'
      );
    end if;
  end if;

  return jsonb_build_object(
    'canceled_on_sefaz', v_is_canceled,
    'sefaz_confirmed', false,
    'sefaz_verified', false,
    'verification_status', v_next_status,
    'sefaz_status_recheck', p_sefaz_status_recheck,
    'clawback_debited', v_evaded_fee,
    'reclassified_amount', v_reimbursed_cap
  );
end $$;

revoke all on function public.audit_sefaz_phase2_cancellation_and_clawback(uuid, int)
  from public, anon, authenticated;
grant execute on function public.audit_sefaz_phase2_cancellation_and_clawback(uuid, int)
  to service_role;

-- -----------------------------------------------------------------------------
-- 5. Triggers WORM nos Livros-Razão Reais + `private.ceo_reset_marketplace()`
-- -----------------------------------------------------------------------------
create or replace function public._enforce_fintech_ledger_worm()
returns trigger
language plpgsql
security definer
set search_path = public
as $fn$
begin
  if tg_op = 'DELETE' then
    if coalesce(current_setting('desperrengue.allow_zero_slate_purge', true), '') = 'authorized_ceo_reset' then
      return old;
    end if;
    raise exception 'ERR_WORM_LEDGER_IMMUTABLE: Exclusão proibida em livro-razão financeiro auditável (%).', tg_table_name
      using errcode = '42501';
  end if;
  if tg_op = 'UPDATE' and tg_table_name = 'warranty_pool_ledger' then
    raise exception 'ERR_WORM_LEDGER_IMMUTABLE: Alteração proibida no livro-razão do Fundo Garantidor (%).', tg_table_name
      using errcode = '42501';
  end if;
  return new;
end;
$fn$;

revoke all on function public._enforce_fintech_ledger_worm() from public, anon, authenticated;

drop trigger if exists trg_worm_warranty_pool_ledger on public.warranty_pool_ledger;
create trigger trg_worm_warranty_pool_ledger
  before update or delete on public.warranty_pool_ledger
  for each row
  execute function public._enforce_fintech_ledger_worm();

drop trigger if exists trg_worm_escrow_maturation_entries_no_delete on public.escrow_maturation_entries;
create trigger trg_worm_escrow_maturation_entries_no_delete
  before delete on public.escrow_maturation_entries
  for each row
  execute function public._enforce_fintech_ledger_worm();

create or replace function private.ceo_reset_marketplace()
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_email            text := lower(btrim(private.ceo_owner_canonical_email()));
  v_vault_owner_uid      uuid;
  v_auth_ceo_uid         uuid;
  v_ceo_uid              uuid;
  v_had_ceo_user         boolean := false;
  v_pre_audit_cnt        bigint := 0;
  v_pre_expenses_cnt     bigint := 0;
  v_pre_devices_cnt      bigint := 0;
  v_pre_pw_hist_cnt      bigint := 0;
  v_pre_app_settings_cnt bigint := 0;
  v_remaining_mkt        bigint := 0;
  v_remaining_non_ceo    bigint := 0;
begin
  select sv.owner_user_id
    into v_vault_owner_uid
    from private.ceo_sovereign_vault sv
   where sv.singleton_id = true;

  select au.id
    into v_auth_ceo_uid
    from auth.users au
   where lower(btrim(coalesce(au.email, ''))) = v_ceo_email
     and au.deleted_at is null
   order by (case when au.id = v_vault_owner_uid then 0 else 1 end), au.created_at asc
   limit 1;

  v_ceo_uid := coalesce(v_vault_owner_uid, v_auth_ceo_uid);
  v_had_ceo_user := (v_ceo_uid is not null);

  select count(*) into v_pre_audit_cnt from private.founder_audit_log;
  select count(*) into v_pre_expenses_cnt from private.ceo_expense_entries;
  select count(*) into v_pre_devices_cnt from private.ceo_trusted_devices;
  select count(*) into v_pre_pw_hist_cnt from private.ceo_password_history;
  select count(*) into v_pre_app_settings_cnt from public.app_settings;

  perform set_config('desperrengue.allow_zero_slate_purge', 'authorized_ceo_reset', true);

  begin
    perform set_config('storage.allow_delete_query', 'true', true);
    delete from storage.objects
     where bucket_id in (
       'public-media',
       'job-media',
       'kyc-documents',
       'kyc_documentos',
       'forensic-evidence'
     );
  exception when others then
    null;
  end;

  delete from private.job_forensic_secrets;
  delete from public.forensic_certificates;
  delete from public.warranty_pool_ledger;
  delete from public.escrow_maturation_entries;
  delete from public.job_mediations;
  delete from public.job_fiscal_documents;
  delete from public.provider_case_pins;
  delete from public.job_evidence;
  delete from public.job_invites;
  delete from public.job_secrets;
  delete from public.job_addresses;
  delete from public.job_geo;

  if to_regclass('public.duress_security_alerts') is not null then
    execute 'delete from public.duress_security_alerts';
  end if;

  delete from public.messages;
  delete from public.reviews;
  delete from public.support_tickets;
  delete from public.notifications;

  delete from public.ledger_lines;
  delete from public.ledger_txns;
  delete from public.wallet_statement;
  delete from public.pix_topups;
  delete from public.payments;
  delete from public.withdrawals;
  delete from public.client_wallets;

  update public.jobs
     set accepted_quote_id = null,
         parent_job_id = null
   where accepted_quote_id is not null
      or parent_job_id is not null;

  delete from public.quotes;
  delete from public.jobs;

  delete from public.account_approval_email_tokens;
  delete from public.provider_achievements;
  delete from public.provider_certificates;
  delete from public.provider_portfolio;
  delete from public.criminal_background_checks;
  delete from public.legal_mandate_acceptances;
  delete from public.kyc_webhook_events;
  delete from public.kyc_liveness_nonces;
  delete from public.kyc_submissions;
  delete from public.provider_profiles;
  delete from public.account_deletion_log;
  delete from public.profiles;

  if to_regclass('private.signup_guard_rate_limits') is not null then
    execute 'delete from private.signup_guard_rate_limits';
  end if;

  begin
    delete from auth.refresh_tokens rt
     where rt.user_id is not null
       and (v_ceo_uid is null or rt.user_id <> v_ceo_uid::text)
       and not exists (
         select 1
           from auth.users au_keep
          where au_keep.id::text = rt.user_id
            and lower(btrim(coalesce(au_keep.email, ''))) = v_ceo_email
       );
  exception when others then
    null;
  end;

  delete from auth.users au
   where (v_ceo_uid is null or au.id <> v_ceo_uid)
     and lower(btrim(coalesce(au.email, ''))) <> v_ceo_email;

  delete from private.ceo_live_events;

  perform set_config('desperrengue.allow_zero_slate_purge', '', true);

  select (
    (select count(*) from public.profiles) +
    (select count(*) from public.provider_profiles) +
    (select count(*) from public.jobs) +
    (select count(*) from public.quotes) +
    (select count(*) from public.client_wallets) +
    (select count(*) from public.wallet_statement) +
    (select count(*) from public.ledger_txns) +
    (select count(*) from public.ledger_lines) +
    (select count(*) from public.warranty_pool_ledger) +
    (select count(*) from public.escrow_maturation_entries)
  )
  into v_remaining_mkt;

  if v_remaining_mkt <> 0 then
    raise exception 'ERR_MARKETPLACE_RESET_INCOMPLETE: Restaram % registros.', v_remaining_mkt
      using errcode = 'P0001';
  end if;

  select count(*)
    into v_remaining_non_ceo
    from auth.users au
   where (v_ceo_uid is null or au.id <> v_ceo_uid)
     and lower(btrim(coalesce(au.email, ''))) <> v_ceo_email;

  if v_remaining_non_ceo <> 0 then
    raise exception 'ERR_AUTH_USERS_RESET_INCOMPLETE: Restaram % contas fora do CEO.', v_remaining_non_ceo
      using errcode = 'P0001';
  end if;

  if v_had_ceo_user and not exists (
    select 1
      from auth.users au
     where au.id = v_ceo_uid
       and lower(btrim(coalesce(au.email, ''))) = v_ceo_email
       and au.deleted_at is null
  ) then
    raise exception 'ERR_CEO_ACCOUNT_PROTECTION_VIOLATION' using errcode = '42501';
  end if;

  if not exists (select 1 from private.ceo_sovereign_vault where singleton_id = true)
     or (select count(*) from private.founder_audit_log) <> v_pre_audit_cnt
     or not private.verify_founder_audit_chain()
     or (select count(*) from private.ceo_expense_entries) <> v_pre_expenses_cnt
     or (select count(*) from private.ceo_trusted_devices) <> v_pre_devices_cnt
     or (select count(*) from private.ceo_password_history) <> v_pre_pw_hist_cnt
     or (select count(*) from public.app_settings) <> v_pre_app_settings_cnt then
    raise exception 'ERR_CEO_STATE_PRESERVATION_VIOLATION' using errcode = '42501';
  end if;

  return jsonb_build_object('ok', true, 'preserved_ceo_uid', v_ceo_uid);
end $$;

revoke all on function private.ceo_reset_marketplace() from public, anon, authenticated;
grant execute on function private.ceo_reset_marketplace() to service_role;

-- -----------------------------------------------------------------------------
-- 6. Check-out Unificado Forense + Geofence <= 150m + dHash >= 5 + Anti-Coação
-- -----------------------------------------------------------------------------
drop function if exists public.complete_job_with_pin(uuid, text);

create or replace function public.complete_job_with_pin(
  p_job_id uuid,
  p_pin text,
  p_lat double precision default null,
  p_lng double precision default null,
  p_checkout_phash bigint default null
)
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  j               public.jobs%rowtype;
  v_pin           text;
  v_typed         text := btrim(coalesce(p_pin, ''));
  v_reverse_pin   text;
  v_labor_num     numeric(12,2);
  v_dest          jsonb;
  v_dist_m        double precision;
  v_eff_phash     bigint;
  v_op_mode       text;
begin
  select * into j from public.jobs where id = p_job_id and provider_id = auth.uid() for update;
  if not found or j.status not in ('in_progress', 'awaiting_approval') then
    raise exception 'Serviço não pode ser concluído agora.' using errcode = 'P0001';
  end if;

  if j.pin_attempts >= 5 then
    return 'locked';
  end if;

  select pin into v_pin from public.job_secrets where job_id = p_job_id;
  v_reverse_pin := reverse(coalesce(v_pin, ''));

  -- CASO B: PIN INVERTIDO SILENCIOSO DE COAÇÃO (`Silent Duress`)
  -- Prioridade absoluta de integridade física: retorna `'ok'` congelando 100% dos fundos.
  if char_length(coalesce(v_pin, '')) = 4
     and v_reverse_pin <> v_pin
     and v_typed = v_reverse_pin then

    v_labor_num := coalesce(nullif(j.labor_amount, 0), j.agreed_price, 0.00);

    update public.jobs
       set status = 'completed',
           escrow_status = 'FROZEN_UNDER_DURESS',
           finished_at = coalesce(finished_at, now()),
           approved_at = now(),
           warranty_expires_at = now() + interval '90 days'
     where id = p_job_id;

    insert into public.escrow_maturation_entries (
      job_id,
      provider_id,
      gross_labor_amount,
      materials_reimbursement_amount,
      platform_operational_fee,
      warranty_carveout_fee,
      net_provider_amount,
      maturation_status,
      available_at
    ) values (
      j.id,
      j.provider_id,
      v_labor_num,
      0.00,
      round(v_labor_num * 0.135, 2),
      round(v_labor_num * 0.015, 2),
      round(v_labor_num * 0.850, 2),
      'FROZEN_UNDER_DURESS',
      now() + interval '365 days'
    )
    on conflict (job_id) do update
      set maturation_status = 'FROZEN_UNDER_DURESS';

    update private.ceo_treasury_config
       set duress_mode_status = 'FROZEN_UNDER_DURESS',
           duress_triggered_at = now(),
           updated_at = now()
     where singleton_id = true;

    perform private.record_founder_audit_event(
      j.provider_id,
      j.client_id,
      'SILENT_DURESS_REVERSE_PIN_TRIGGERED',
      'CRITICAL',
      true,
      jsonb_build_object(
        'job_id', j.id,
        'frozen_escrow_brl', coalesce(j.agreed_price, 0)
      )
    );

    return 'ok';
  end if;

  -- CASO C: PIN incorreto comum (preserva contador fora de RAISE EXCEPTION)
  if v_pin is distinct from v_typed then
    update public.jobs set pin_attempts = pin_attempts + 1 where id = p_job_id;
    if j.pin_attempts + 1 >= 5 then
      return 'locked';
    end if;
    return 'invalid:' || (4 - j.pin_attempts);
  end if;

  -- CASO A: PIN exato legítimo -> Validação Forense de Geofence <= 150m e dHash >= 5
  select coalesce(
    (select ctc.operating_mode from private.ceo_treasury_config ctc where ctc.singleton_id = true),
    'SANDBOX_PRE_CNPJ'
  ) into v_op_mode;

  v_dest := public._job_destination(j);

  if p_lat is not null or p_lng is not null then
    if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
      raise exception 'ERR_GEOFENCE_INVALID_COORDS: Coordenadas GPS inválidas para check-out.'
        using errcode = '22023';
    end if;
    if v_dest is not null and (v_dest ->> 'lat') is not null and (v_dest ->> 'lng') is not null then
      v_dist_m := public.haversine_m(
        p_lat,
        p_lng,
        (v_dest ->> 'lat')::double precision,
        (v_dest ->> 'lng')::double precision
      );
      if v_dist_m > 150.0 then
        raise exception 'ERR_GEOFENCE_VIOLATION: Check-out fora do raio máximo de 150m do imóvel (% m).',
          round(v_dist_m::numeric, 1) using errcode = 'P0001';
      end if;
    end if;
  elsif j.checkout_gps_distance_m is not null and j.checkout_gps_distance_m > 150.0 then
    raise exception 'ERR_GEOFENCE_VIOLATION: Check-out fora do raio máximo de 150m do imóvel (% m).',
      j.checkout_gps_distance_m using errcode = 'P0001';
  elsif v_op_mode = 'PRODUCTION_SLU'
        and not coalesce(j.start_simulated, false)
        and v_dest is not null
        and coalesce((v_dest ->> 'radius_m')::double precision, 0) > 0 then
    raise exception 'ERR_GEOFENCE_REQUIRED: Localização GPS presencial obrigatória para concluir o atendimento em produção.'
      using errcode = 'P0001';
  end if;

  v_eff_phash := coalesce(p_checkout_phash, j.checkout_photo_phash);
  if v_eff_phash is not null then
    if j.checkin_photo_phash is not null
       and public.hamming_distance_64(j.checkin_photo_phash, v_eff_phash) < 5 then
      raise exception 'ERR_DUPLICATE_FORENSIC_PHOTO: A foto de conclusão é idêntica ou reciclada da foto de entrada (Hamming < 5).'
        using errcode = 'P0001';
    end if;

    if exists (
      select 1
        from public.job_fiscal_documents d
       where d.job_id = p_job_id
         and d.receipt_photo_phash is not null
         and public.hamming_distance_64(d.receipt_photo_phash, v_eff_phash) < 5
    ) then
      raise exception 'ERR_DUPLICATE_FORENSIC_PHOTO: A foto de conclusão recicla foto de documento fiscal (Hamming < 5).'
        using errcode = 'P0001';
    end if;
  end if;

  update public.jobs
     set status = 'completed',
         payment_status = 'released',
         escrow_status = 'RELEASED_TO_MATURATION',
         checkout_photo_phash = coalesce(p_checkout_phash, checkout_photo_phash),
         checkout_gps_distance_m = coalesce(round(v_dist_m::numeric, 2), checkout_gps_distance_m),
         finished_at = coalesce(finished_at, now()),
         approved_at = now(),
         warranty_expires_at = coalesce(warranty_expires_at, now() + interval '90 days')
   where id = p_job_id;

  update public.payments
     set status = 'released',
         released_at = now()
   where job_id = p_job_id;

  update public.provider_profiles
     set jobs_done = jobs_done + 1
   where user_id = auth.uid();

  if not exists (select 1 from public.escrow_maturation_entries eme where eme.job_id = p_job_id) then
    perform public.settle_escrow_with_carveout_and_maturation(p_job_id);
  end if;

  perform public.notify_user(
    j.client_id,
    'job_completed',
    'Serviço concluído',
    '"' || j.title || '" foi concluído com garantia de 90 dias. Que tal avaliar o profissional?',
    p_job_id
  );

  return 'ok';
end $$;

revoke all on function public.complete_job_with_pin(uuid, text, double precision, double precision, bigint) from public, anon;
grant execute on function public.complete_job_with_pin(uuid, text, double precision, double precision, bigint) to authenticated;

-- -----------------------------------------------------------------------------
-- 7. Portão Fail-Closed de Ativação/Expiração KYC e `notify_kyc_approved` via Vault
-- -----------------------------------------------------------------------------
create or replace function public.is_active_provider()
returns boolean
language sql
stable
security definer
set search_path = public, extensions
as $$
  select exists (
    select 1
      from public.profiles p
     where p.id = auth.uid()
       and p.is_provider is true
       and p.verification_status = 'ACTIVE'
       and p.approval_email_confirmed is true
       and (p.kyc_expires_at is null or p.kyc_expires_at > timezone('utc', now()))
       and (p.criminal_record_expires_at is null or p.criminal_record_expires_at > timezone('utc', now()))
  );
$$;

revoke all on function public.is_active_provider() from public, anon;
grant execute on function public.is_active_provider() to authenticated, service_role;

create or replace function public.is_public_provider(p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = public, extensions
as $$
  select exists (
    select 1
      from public.profiles p
     where p.id = p_user
       and p.is_provider is true
       and p.verification_status = 'ACTIVE'
       and p.approval_email_confirmed is true
       and (p.kyc_expires_at is null or p.kyc_expires_at > timezone('utc', now()))
       and (p.criminal_record_expires_at is null or p.criminal_record_expires_at > timezone('utc', now()))
  );
$$;

revoke all on function public.is_public_provider(uuid) from public, anon;
grant execute on function public.is_public_provider(uuid) to authenticated, service_role;

create or replace function public.is_account_approval_email_ok()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
      from public.profiles p
     where p.id = auth.uid()
       and p.approval_email_confirmed is true
       and (p.kyc_expires_at is null or p.kyc_expires_at > timezone('utc', now()))
       and (p.criminal_record_expires_at is null or p.criminal_record_expires_at > timezone('utc', now()))
  );
$$;

revoke all on function public.is_account_approval_email_ok() from public, anon;
grant execute on function public.is_account_approval_email_ok() to authenticated, service_role;

create or replace function public.notify_kyc_approved()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_project_url text;
  v_secret      text;
begin
  if new.verification_status = 'APPROVED_PENDING_EMAIL'
     and old.verification_status is distinct from new.verification_status then
    begin
      select ds.decrypted_secret
        into v_project_url
        from vault.decrypted_secrets ds
       where ds.name in ('project_url', 'supabase_project_url')
       order by case when ds.name = 'project_url' then 0 else 1 end
       limit 1;

      select ds.decrypted_secret
        into v_secret
        from vault.decrypted_secrets ds
       where ds.name in ('webhook_secret', 'kyc_webhook_secret', 'supabase_kyc_webhook_secret')
       order by case ds.name
         when 'webhook_secret' then 0
         when 'kyc_webhook_secret' then 1
         else 2
       end
       limit 1;

      if coalesce(btrim(v_project_url), '') = '' then
        v_project_url := nullif(btrim(coalesce(current_setting('app.settings.project_url', true), '')), '');
      end if;

      if coalesce(btrim(v_project_url), '') <> '' and coalesce(btrim(v_secret), '') <> '' then
        perform net.http_post(
          url := rtrim(v_project_url, '/') || '/functions/v1/enviar-email-aprovacao',
          headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'x-webhook-secret', v_secret,
            'Authorization', 'Bearer ' || v_secret
          ),
          body := jsonb_build_object(
            'record',
            jsonb_build_object(
              'id', new.id,
              'full_name', new.full_name,
              'verification_status', new.verification_status
            )
          )
        );
      end if;
    exception when others then
      null;
    end;
  end if;
  return new;
end $$;

revoke all on function public.notify_kyc_approved() from public, anon, authenticated;

drop trigger if exists profiles_notify_kyc_approved on public.profiles;
create trigger profiles_notify_kyc_approved
  after update of verification_status on public.profiles
  for each row
  execute function public.notify_kyc_approved();

-- -----------------------------------------------------------------------------
-- 8. Trava de Produção Financeira (`ENG-06`) & RPCs Reais de Custódia via Carteira
-- -----------------------------------------------------------------------------
create or replace function private.is_sandbox_financial_mode_enabled()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
           (select s.value from public.app_settings s where s.key = 'pix_sandbox'),
           'false'
         ) = 'true'
     and coalesce(
           (select ctc.operating_mode from private.ceo_treasury_config ctc where ctc.singleton_id = true),
           'SANDBOX_PRE_CNPJ'
         ) <> 'PRODUCTION_SLU';
$$;

revoke all on function private.is_sandbox_financial_mode_enabled() from public, anon, authenticated;

create or replace function public._ensure_wallet(p_client uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_new  int;
  c_seed constant bigint := 120000;
  v_seed bigint;
begin
  v_seed := case when private.is_sandbox_financial_mode_enabled() then c_seed else 0::bigint end;

  insert into public.client_wallets (client_id, available_cents)
  values (p_client, v_seed)
  on conflict (client_id) do nothing;

  get diagnostics v_new = row_count;
  if v_new = 1 and v_seed > 0 then
    perform public._ledger_post(
      'seed',
      'seed:' || p_client,
      'Crédito inicial de testes',
      null,
      jsonb_build_array(
        jsonb_build_object('account', 'platform:test_credit', 'cents', -v_seed),
        jsonb_build_object('account', 'client:' || p_client || ':available', 'cents', v_seed)
      )
    );
    insert into public.wallet_statement (client_id, kind, title, delta_available_cents)
    values (p_client, 'seed', 'Crédito Inicial de Testes Desperrengue', v_seed);
  end if;
end $$;

revoke all on function public._ensure_wallet(uuid) from public, anon, authenticated;

create or replace function public.simulate_pix_payment(p_topup uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  t public.pix_topups;
begin
  if not private.is_sandbox_financial_mode_enabled() then
    raise exception 'ERR_PRODUCTION_MOCK_BLOCKED: Modo de simulação Pix bloqueado em produção.'
      using errcode = '42501';
  end if;

  select * into t from public.pix_topups where id = p_topup and client_id = auth.uid();
  if not found then
    raise exception 'Cobrança não encontrada.' using errcode = 'P0002';
  end if;
  return public._confirm_topup(t.id, 'sandbox-simulado');
end $$;

revoke all on function public.simulate_pix_payment(uuid) from public, anon;
grant execute on function public.simulate_pix_payment(uuid) to authenticated;

create or replace function public.pay_job_mock(
  p_job_id uuid,
  p_method text,
  p_scheduled_for timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  j             public.jobs%rowtype;
  v_id          uuid;
  v_covered_mat numeric(12,2) := 0.00;
  v_exempt_mat  numeric(12,2) := 0.00;
  v_fee_base    numeric(12,2);
  v_fee         numeric(12,2);
  c_pct         constant numeric := 15.00;
begin
  if not private.is_sandbox_financial_mode_enabled() then
    raise exception 'ERR_PRODUCTION_MOCK_BLOCKED: Pagamento mock bloqueado em produção SLU. Utilize saldo real conciliado via Pix.'
      using errcode = '42501';
  end if;

  if p_method not in ('wallet', 'pix', 'credit_card', 'debit_card') then
    raise exception 'Método de pagamento inválido.' using errcode = '22023';
  end if;

  select * into j from public.jobs where id = p_job_id and client_id = auth.uid() for update;
  if not found or j.status <> 'awaiting_payment' or j.agreed_price is null then
    raise exception 'Demanda não está aguardando pagamento.' using errcode = 'P0001';
  end if;

  if p_scheduled_for is not null and p_scheduled_for < now() - interval '5 minutes' then
    raise exception 'Data de agendamento no passado.' using errcode = '22023';
  end if;

  if coalesce(j.materials_amount, 0) > 0 then
    select coalesce(sum(d.declared_material_amount), 0.00)
      into v_covered_mat
      from public.job_fiscal_documents d
     where d.job_id = j.id
       and d.verification_status in ('PENDING_SEFAZ', 'VERIFIED_SEFAZ')
       and d.clawback_triggered = false;
    v_exempt_mat := least(j.agreed_price, j.materials_amount, v_covered_mat);
  end if;

  v_fee_base := greatest(0.00, j.agreed_price - v_exempt_mat);
  v_fee := round(v_fee_base * 0.135, 2) + round(v_fee_base * 0.015, 2);

  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method
  ) values (
    j.id, j.client_id, j.provider_id, j.agreed_price, c_pct, v_fee, greatest(0.00, j.agreed_price - v_fee), p_method
  )
  returning id into v_id;

  update public.jobs
     set status = case when urgency = 'emergency' then 'in_progress' else 'scheduled' end,
         payment_status = 'escrow',
         escrow_status = 'LOCKED_100',
         paid_at = now(),
         started_at = case when urgency = 'emergency' then now() else started_at end,
         scheduled_for = coalesce(p_scheduled_for, scheduled_for)
   where id = j.id;

  perform public.gen_job_pin(j.id);

  perform public.notify_user(
    j.provider_id,
    'payment_escrow',
    'Pagamento confirmado',
    'O valor de "' || j.title || '" está em custódia. O serviço está agendado: você poderá iniciá-lo no local, no horário combinado.',
    j.id
  );

  return v_id;
end $$;

revoke all on function public.pay_job_mock(uuid, text, timestamptz) from public, anon;
grant execute on function public.pay_job_mock(uuid, text, timestamptz) to authenticated;

create or replace function public.request_emergency_mock(
  p_job_id uuid,
  p_method text
)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  j       public.jobs%rowtype;
  v_fee   numeric(12,2);
  v_visit numeric(12,2);
  v_id    uuid;
  v_prov  uuid;
  c_pct   constant numeric := 15.00;
begin
  if not private.is_sandbox_financial_mode_enabled() then
    raise exception 'ERR_PRODUCTION_MOCK_BLOCKED: Emergência mock bloqueada em produção SLU. Utilize saldo real conciliado via Pix.'
      using errcode = '42501';
  end if;

  if p_method not in ('wallet', 'pix', 'credit_card', 'debit_card') then
    raise exception 'Método de pagamento inválido.' using errcode = '22023';
  end if;

  select * into j from public.jobs where id = p_job_id and client_id = auth.uid() for update;
  if not found or j.urgency <> 'emergency' or j.status <> 'open' then
    raise exception 'Chamado emergencial não disponível.' using errcode = 'P0001';
  end if;

  v_visit := coalesce(j.budget_estimate, 120);
  v_fee := round(v_visit * 0.135, 2) + round(v_visit * 0.015, 2);

  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method
  ) values (
    j.id, j.client_id, null, v_visit, c_pct, v_fee, v_visit - v_fee, p_method
  )
  returning id into v_id;

  update public.jobs
     set agreed_price = v_visit,
         labor_amount = case when coalesce(labor_amount, 0) = 0 then v_visit else labor_amount end,
         payment_status = 'escrow',
         escrow_status = 'LOCKED_100',
         paid_at = now()
   where id = j.id;

  perform public.gen_job_pin(j.id);

  for v_prov in
    select pp.user_id
      from public.provider_profiles pp
      join public.profiles p on p.id = pp.user_id
     where public.is_public_provider(p.id)
       and pp.accepting_jobs = true
       and pp.user_id <> j.client_id
       and public.category_matches(j.category, pp.specialties)
     order by pp.rating_avg desc nulls last
     limit 5
  loop
    insert into public.job_invites (job_id, provider_id, expires_at)
    values (j.id, v_prov, now() + interval '15 minutes')
    on conflict (job_id, provider_id) do nothing;

    perform public.notify_user(
      v_prov,
      'emergency_call',
      'Chamado de emergência!',
      '"' || j.title || '" — pagamento já reservado (R$ ' || v_visit || '). Aceite em até 15 min.',
      j.id
    );
  end loop;

  return v_id;
end $$;

revoke all on function public.request_emergency_mock(uuid, text) from public, anon;
grant execute on function public.request_emergency_mock(uuid, text) to authenticated;

-- RPCs reais de produção (`PRODUCTION_SLU` e `SANDBOX_PRE_CNPJ`) lastreadas 100% em `client_wallets`
create or replace function public.pay_job_from_wallet(
  p_job_id uuid,
  p_scheduled_for timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  j             public.jobs%rowtype;
  v_id          uuid;
  v_covered_mat numeric(12,2) := 0.00;
  v_exempt_mat  numeric(12,2) := 0.00;
  v_fee_base    numeric(12,2);
  v_fee         numeric(12,2);
  c_pct         constant numeric := 15.00;
begin
  if auth.uid() is null then
    raise exception 'Sessão expirada.' using errcode = '28000';
  end if;

  select * into j from public.jobs where id = p_job_id and client_id = auth.uid() for update;
  if not found or j.status <> 'awaiting_payment' or j.agreed_price is null then
    raise exception 'Demanda não está aguardando pagamento.' using errcode = 'P0001';
  end if;

  if p_scheduled_for is not null and p_scheduled_for < now() - interval '5 minutes' then
    raise exception 'Data de agendamento no passado.' using errcode = '22023';
  end if;

  if coalesce(j.materials_amount, 0) > 0 then
    select coalesce(sum(d.declared_material_amount), 0.00)
      into v_covered_mat
      from public.job_fiscal_documents d
     where d.job_id = j.id
       and d.verification_status in ('PENDING_SEFAZ', 'VERIFIED_SEFAZ')
       and d.clawback_triggered = false;
    v_exempt_mat := least(j.agreed_price, j.materials_amount, v_covered_mat);
  end if;

  v_fee_base := greatest(0.00, j.agreed_price - v_exempt_mat);
  v_fee := round(v_fee_base * 0.135, 2) + round(v_fee_base * 0.015, 2);

  -- O trigger `payments_hold_before` trava `client_wallets` com `FOR UPDATE` e exige saldo real disponível >= `amount`
  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method
  ) values (
    j.id, j.client_id, j.provider_id, j.agreed_price, c_pct, v_fee, greatest(0.00, j.agreed_price - v_fee), 'wallet'
  )
  returning id into v_id;

  update public.jobs
     set status = case when urgency = 'emergency' then 'in_progress' else 'scheduled' end,
         payment_status = 'escrow',
         escrow_status = 'LOCKED_100',
         paid_at = now(),
         started_at = case when urgency = 'emergency' then now() else started_at end,
         scheduled_for = coalesce(p_scheduled_for, scheduled_for)
   where id = j.id;

  perform public.gen_job_pin(j.id);

  perform public.notify_user(
    j.provider_id,
    'payment_escrow',
    'Pagamento confirmado',
    'O valor de "' || j.title || '" está em custódia na Carteira Protegida. O serviço está agendado.',
    j.id
  );

  return v_id;
end $$;

revoke all on function public.pay_job_from_wallet(uuid, timestamptz) from public, anon;
grant execute on function public.pay_job_from_wallet(uuid, timestamptz) to authenticated;

create or replace function public.request_emergency_from_wallet(
  p_job_id uuid
)
returns uuid
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  j       public.jobs%rowtype;
  v_fee   numeric(12,2);
  v_visit numeric(12,2);
  v_id    uuid;
  v_prov  uuid;
  c_pct   constant numeric := 15.00;
begin
  if auth.uid() is null then
    raise exception 'Sessão expirada.' using errcode = '28000';
  end if;

  select * into j from public.jobs where id = p_job_id and client_id = auth.uid() for update;
  if not found or j.urgency <> 'emergency' or j.status <> 'open' then
    raise exception 'Chamado emergencial não disponível.' using errcode = 'P0001';
  end if;

  select ji.provider_id into v_prov
    from public.job_invites ji
   where ji.job_id = p_job_id
     and ji.status = 'pending'
   order by ji.created_at
   limit 1;

  if v_prov is not null then
    select coalesce(pp.visit_fee, j.budget_estimate, 120)
      into v_visit
      from public.provider_profiles pp
     where pp.user_id = v_prov;
    v_visit := coalesce(v_visit, j.budget_estimate, 120);
  else
    v_visit := coalesce(j.budget_estimate, 120);
  end if;
  if v_visit <= 0 then
    v_visit := 120;
  end if;

  v_fee := round(v_visit * 0.135, 2) + round(v_visit * 0.015, 2);

  insert into public.payments (
    job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method
  ) values (
    j.id, j.client_id, v_prov, v_visit, c_pct, v_fee, v_visit - v_fee, 'wallet'
  )
  returning id into v_id;

  update public.jobs
     set agreed_price = v_visit,
         labor_amount = case when coalesce(labor_amount, 0) = 0 then v_visit else labor_amount end,
         payment_status = 'escrow',
         escrow_status = 'LOCKED_100',
         paid_at = now()
   where id = j.id;

  perform public.gen_job_pin(j.id);

  if v_prov is not null then
    perform public.notify_user(
      v_prov,
      'emergency_call',
      'Chamado de emergência direto!',
      '"' || j.title || '" — pagamento já reservado em custódia (R$ ' || v_visit || '). Aceite em até 5 min.',
      j.id
    );
  else
    for v_prov in
      select pp.user_id
        from public.provider_profiles pp
        join public.profiles p on p.id = pp.user_id
       where public.is_public_provider(p.id)
         and pp.accepting_jobs = true
         and pp.user_id <> j.client_id
         and public.category_matches(j.category, pp.specialties)
       order by pp.rating_avg desc nulls last
       limit 5
    loop
      insert into public.job_invites (job_id, provider_id, expires_at)
      values (j.id, v_prov, now() + interval '15 minutes')
      on conflict (job_id, provider_id) do nothing;

      perform public.notify_user(
        v_prov,
        'emergency_call',
        'Chamado de emergência!',
        '"' || j.title || '" — pagamento já reservado em custódia (R$ ' || v_visit || '). Aceite em até 15 min.',
        j.id
      );
    end loop;
  end if;

  return v_id;
end $$;

revoke all on function public.request_emergency_from_wallet(uuid) from public, anon;
grant execute on function public.request_emergency_from_wallet(uuid) to authenticated;

-- -----------------------------------------------------------------------------
-- 9. Fluxos Reais de Produto (`ENG-07` + `ENG-09` + `PR-01`)
--    - Contestação/aprovação de comprovante fiscal pelo cliente
--    - Credenciais Marco Zero (MEI Módulo 11 + Certificações Técnicas -> RTS)
--    - Ponte Asaas Conta Mestre SLU (Inbound PIX + Outbound Guard < 50ms)
--    - Ações Administrativas Soberanas do CEO (`DIV-12`)
-- -----------------------------------------------------------------------------
create or replace function public.review_material_fiscal_document(
  p_document_id uuid,
  p_approved boolean,
  p_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_doc public.job_fiscal_documents%rowtype;
  v_job public.jobs%rowtype;
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada.' using errcode = '28000';
  end if;

  select * into v_doc from public.job_fiscal_documents where id = p_document_id for update;
  if not found then
    raise exception 'FISCAL_DOCUMENT_NOT_FOUND' using errcode = 'P0002';
  end if;

  select * into v_job from public.jobs where id = v_doc.job_id;
  if not found or v_job.client_id is distinct from v_uid then
    raise exception 'ERR_UNAUTHORIZED_CLIENT: Apenas o titular do pedido pode revisar comprovantes de peças.'
      using errcode = '42501';
  end if;

  update public.job_fiscal_documents
     set client_approved = coalesce(p_approved, true),
         client_contested_reason = case
           when coalesce(p_approved, true) then null
           else left(btrim(coalesce(p_reason, 'Contestado pelo cliente no acompanhamento do pedido.')), 300)
         end,
         client_reviewed_at = now()
   where id = p_document_id;

  return jsonb_build_object(
    'ok', true,
    'document_id', p_document_id,
    'client_approved', coalesce(p_approved, true)
  );
end $$;

revoke all on function public.review_material_fiscal_document(uuid, boolean, text) from public, anon;
grant execute on function public.review_material_fiscal_document(uuid, boolean, text) to authenticated;

create or replace function public.update_provider_marco_zero_credentials(
  p_mei_cnpj text default null,
  p_mei_active_months integer default 0,
  p_certifications text[] default '{}'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid        uuid := auth.uid();
  v_clean_cnpj text := nullif(regexp_replace(coalesce(p_mei_cnpj, ''), '\D', '', 'g'), '');
  v_months     integer := greatest(0, least(coalesce(p_mei_active_months, 0), 600));
  v_allowed    constant text[] := array['NR-10', 'NR-35', 'SENAI', 'CREA/CFT'];
  v_certs      text[] := '{}';
  v_item       text;
  v_has_cert   boolean := false;
  v_rts        numeric(5,2);
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada.' using errcode = '28000';
  end if;

  if v_clean_cnpj is not null and not public.validate_cnpj_mod11(v_clean_cnpj) then
    raise exception 'ERR_INVALID_MEI_CNPJ_MOD11: O CNPJ MEI informado é matematicamente inválido (Módulo 11).'
      using errcode = '22023';
  end if;

  if p_certifications is not null then
    foreach v_item in array p_certifications loop
      v_item := upper(btrim(coalesce(v_item, '')));
      if v_item = any(v_allowed) and not (v_item = any(v_certs)) then
        v_certs := array_append(v_certs, v_item);
      end if;
    end loop;
  end if;

  v_has_cert := coalesce(array_length(v_certs, 1), 0) > 0;

  insert into public.provider_profiles (user_id, mei_cnpj, technical_certifications)
  values (v_uid, v_clean_cnpj, v_certs)
  on conflict (user_id) do update
    set mei_cnpj = excluded.mei_cnpj,
        technical_certifications = excluded.technical_certifications,
        updated_at = now();

  update public.profiles
     set mei_cnpj_active_months = case when v_clean_cnpj is not null then greatest(v_months, 6) else 0 end,
         technical_cert_verified = v_has_cert,
         updated_at = now()
   where id = v_uid
  returning external_trust_score into v_rts;

  return jsonb_build_object(
    'ok', true,
    'mei_cnpj', v_clean_cnpj,
    'technical_certifications', v_certs,
    'external_trust_score', coalesce(v_rts, 0)
  );
end $$;

revoke all on function public.update_provider_marco_zero_credentials(text, integer, text[]) from public, anon;
grant execute on function public.update_provider_marco_zero_credentials(text, integer, text[]) to authenticated;

-- Suporte service_role para `asaas-pix-bridge` (Asaas Conta Mestre SLU)
create or replace function public.service_bind_asaas_topup_charge(
  p_topup_id uuid,
  p_asaas_payment_id text,
  p_brcode text,
  p_qr_code_base64 text default null,
  p_invoice_url text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  t public.pix_topups;
begin
  update public.pix_topups
     set provider = 'asaas',
         asaas_payment_id = nullif(btrim(coalesce(p_asaas_payment_id, '')), ''),
         brcode = coalesce(nullif(btrim(p_brcode), ''), brcode),
         qr_code_base64 = nullif(btrim(coalesce(p_qr_code_base64, '')), ''),
         asaas_invoice_url = nullif(btrim(coalesce(p_invoice_url, '')), '')
   where id = p_topup_id
     and status = 'pending'
  returning * into t;

  if not found then
    raise exception 'ERR_TOPUP_NOT_PENDING' using errcode = 'P0002';
  end if;

  return to_jsonb(t);
end $$;

revoke all on function public.service_bind_asaas_topup_charge(uuid, text, text, text, text) from public, anon, authenticated;
grant execute on function public.service_bind_asaas_topup_charge(uuid, text, text, text, text) to service_role;

create or replace function public.service_finalize_withdrawal_transfer(
  p_withdrawal_id uuid,
  p_succeeded boolean,
  p_asaas_transfer_id text default null,
  p_failure_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  w public.withdrawals%rowtype;
begin
  select * into w from public.withdrawals where id = p_withdrawal_id for update;
  if not found then
    raise exception 'ERR_WITHDRAWAL_NOT_FOUND' using errcode = 'P0002';
  end if;

  if p_succeeded then
    update public.withdrawals
       set status = 'paid',
           asaas_transfer_id = coalesce(nullif(btrim(p_asaas_transfer_id), ''), asaas_transfer_id),
           settled_at = coalesce(settled_at, now())
     where id = p_withdrawal_id;
  else
    update public.withdrawals
       set status = 'failed',
           failure_reason = left(btrim(coalesce(p_failure_reason, 'ASAAS_TRANSFER_REJECTED')), 240)
     where id = p_withdrawal_id;

    if w.status <> 'failed' and w.provider_id is not null then
      perform public._ledger_post(
        'withdrawal_reversal',
        'wd_rev:' || p_withdrawal_id::text,
        'Estorno de saque Pix não liquidado',
        null,
        jsonb_build_array(
          jsonb_build_object('account', 'external:pix', 'cents', -round(w.amount * 100)::bigint),
          jsonb_build_object('account', 'provider:' || w.provider_id::text || ':available', 'cents', round(w.amount * 100)::bigint)
        )
      );
    end if;
  end if;

  return jsonb_build_object('ok', true, 'withdrawal_id', p_withdrawal_id, 'status', case when p_succeeded then 'paid' else 'failed' end);
end $$;

revoke all on function public.service_finalize_withdrawal_transfer(uuid, boolean, text, text) from public, anon, authenticated;
grant execute on function public.service_finalize_withdrawal_transfer(uuid, boolean, text, text) to service_role;

create or replace function public.service_get_withdrawal_dispatch_context(
  p_withdrawal_id uuid,
  p_fallback_key text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_wd         public.withdrawals%rowtype;
  v_prof       public.profiles%rowtype;
  v_target_doc text;
  v_mei_cnpj   text;
  v_has_disp   boolean := false;
begin
  select * into v_wd from public.withdrawals where id = p_withdrawal_id;
  if not found then
    raise exception 'ERR_WITHDRAWAL_NOT_FOUND' using errcode = 'P0002';
  end if;

  select * into v_prof from public.profiles where id = v_wd.provider_id;
  select wst.target_doc_digits
    into v_target_doc
    from private.withdrawal_settlement_targets wst
   where wst.withdrawal_id = p_withdrawal_id;

  if coalesce(v_target_doc, '') = '' and coalesce(btrim(p_fallback_key), '') <> '' then
    v_target_doc := regexp_replace(p_fallback_key, '\D', '', 'g');
    if v_wd.pix_key_type = 'cpf' then
      if not public.is_valid_cpf(v_target_doc)
         or v_prof.cpf_hash is null
         or not private.cpf_hash_matches(v_prof.cpf_hash, v_target_doc) then
        raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH' using errcode = '42501';
      end if;
    elsif v_wd.pix_key_type = 'cnpj' then
      select regexp_replace(coalesce(pp.mei_cnpj, ''), '\D', '', 'g')
        into v_mei_cnpj
        from public.provider_profiles pp
       where pp.user_id = v_wd.provider_id;
      if not public.validate_cnpj_mod11(v_target_doc)
         or v_mei_cnpj is null
         or v_mei_cnpj <> v_target_doc then
        raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH' using errcode = '42501';
      end if;
    else
      raise exception 'ERR_PIX_SAME_HOLDER_REQUIRED' using errcode = '42501';
    end if;

    insert into private.withdrawal_settlement_targets (withdrawal_id, target_doc_digits, key_type)
    values (p_withdrawal_id, v_target_doc, v_wd.pix_key_type)
    on conflict (withdrawal_id) do update
      set target_doc_digits = excluded.target_doc_digits,
          key_type = excluded.key_type;
  end if;

  v_has_disp := coalesce(v_prof.has_open_dispute, false) or exists (
    select 1 from public.jobs j where j.provider_id = v_wd.provider_id and j.status = 'disputed'
  );

  return jsonb_build_object(
    'id', v_wd.id,
    'provider_id', v_wd.provider_id,
    'amount', v_wd.amount,
    'status', v_wd.status,
    'pix_key_type', v_wd.pix_key_type,
    'target_doc_digits', v_target_doc,
    'asaas_transfer_id', v_wd.asaas_transfer_id,
    'has_open_dispute', v_has_disp
  );
end $$;

revoke all on function public.service_get_withdrawal_dispatch_context(uuid, text) from public, anon, authenticated;
grant execute on function public.service_get_withdrawal_dispatch_context(uuid, text) to service_role;

-- Estende `ceo_edge_authorize_asaas_webhook_transfer` para aprovar em < 50ms tanto retiradas soberanas do CEO
-- quanto saques D+N de prestadores (`external_reference = 'WD:' || withdrawal_id`) na Conta Mestre SLU!
create or replace function public.ceo_edge_authorize_asaas_webhook_transfer(
  p_event_id text,
  p_event_type text,
  p_transfer_id text,
  p_amount_cents bigint,
  p_target_cpf_cnpj text,
  p_external_reference text,
  p_payload_sha256 text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ev_id       text := btrim(coalesce(p_event_id, ''));
  v_ev_type     text := upper(btrim(coalesce(p_event_type, 'TRANSFER_VALIDATION')));
  v_target_doc  text := regexp_replace(coalesce(p_target_cpf_cnpj, ''), '[^0-9]', '', 'g');
  v_ext_ref     text := btrim(coalesce(p_external_reference, ''));
  v_sha         text := lower(btrim(coalesce(p_payload_sha256, '')));
  prev_ev       private.ceo_webhook_processed_events%rowtype;
  cfg           private.ceo_treasury_config%rowtype;
  v_state       jsonb;
  v_bt          jsonb;
  v_decision    text := 'REFUSED';
  v_reason      text := 'Bloqueio preventivo de segurança da tesouraria.';
  v_owner       uuid;
  v_matched_row private.ceo_profit_distributions%rowtype;
  v_wd          public.withdrawals%rowtype;
  v_prov_prof   public.profiles%rowtype;
  v_mei_cnpj    text;
begin
  perform pg_advisory_xact_lock(90219002);

  if char_length(v_ev_id) < 4 or char_length(v_ev_id) > 160 or v_sha !~ '^[0-9a-f]{64}$' then
    return jsonb_build_object('status', 'REFUSED', 'refuseReason', 'Payload ou identificador de webhook inválido.');
  end if;

  select * into prev_ev from private.ceo_webhook_processed_events where event_id = v_ev_id;
  if found then
    return jsonb_build_object(
      'status', 'REFUSED',
      'refuseReason', 'Evento duplicado bloqueado por proteção anti-replay.',
      'replayed', true
    );
  end if;

  select * into cfg from private.ceo_treasury_config where singleton_id = true;
  select csv.owner_user_id into v_owner from private.ceo_sovereign_vault csv where csv.singleton_id = true;
  v_state := private.ceo_compute_safe_treasury_state();
  v_bt := v_state -> 'bivalent_treasury';

  if (v_bt ->> 'duress_mode_status') = 'FROZEN_UNDER_DURESS' then
    v_decision := 'REFUSED';
    v_reason := 'Transação retida pela política de conformidade da conta.';
  elsif ((v_bt ->> 'reconciliation_discrepancy_cents')::bigint) <> 0 then
    v_decision := 'REFUSED';
    v_reason := 'Conciliação contábil pendente de verificação.';
  elsif p_amount_cents is null or p_amount_cents <= 0 then
    v_decision := 'REFUSED';
    v_reason := 'Valor de transferência inválido.';
  elsif left(upper(v_ext_ref), 3) = 'WD:'
        and substr(v_ext_ref, 4) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
    select * into v_wd
      from public.withdrawals w
     where w.id = substr(v_ext_ref, 4)::uuid
       and w.status = 'pending'
       and round(w.amount * 100)::bigint = p_amount_cents;

    if v_wd.id is null then
      v_decision := 'REFUSED';
      v_reason := 'Ordem de saque de prestador inexistente, já liquidada ou valor divergente.';
    else
      select * into v_prov_prof from public.profiles p where p.id = v_wd.provider_id;
      select regexp_replace(coalesce(pp.mei_cnpj, ''), '\D', '', 'g')
        into v_mei_cnpj
        from public.provider_profiles pp
       where pp.user_id = v_wd.provider_id;

      if coalesce(v_prov_prof.has_open_dispute, false) or exists (
        select 1 from public.jobs j where j.provider_id = v_wd.provider_id and j.status = 'disputed'
      ) then
        v_decision := 'REFUSED';
        v_reason := 'Prestador com mediação ou disputa em aberto (Circuit Breaker).';
      elsif char_length(v_target_doc) = 11
            and v_prov_prof.cpf_hash is not null
            and not private.cpf_hash_matches(v_prov_prof.cpf_hash, v_target_doc) then
        v_decision := 'REFUSED';
        v_reason := 'Titularidade CPF da conta destino diverge do KYC do prestador.';
      elsif char_length(v_target_doc) = 14
            and (v_mei_cnpj is null or v_mei_cnpj = '' or v_mei_cnpj <> v_target_doc) then
        v_decision := 'REFUSED';
        v_reason := 'Titularidade CNPJ da conta destino diverge do CNPJ MEI validado do prestador.';
      elsif v_target_doc = '' then
        v_decision := 'REFUSED';
        v_reason := 'Documento do titular destino ausente na transferência PIX.';
      else
        v_decision := 'APPROVED';
        v_reason := null;
      end if;
    end if;
  else
    if v_ext_ref ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      select *
        into v_matched_row
        from private.ceo_profit_distributions cpd
       where cpd.id = v_ext_ref::uuid
         and cpd.is_duress_decoy = false
         and cpd.status in ('PREPARED', 'SETTLED_SANDBOX', 'SETTLED_PRODUCTION')
         and cpd.requested_cents = p_amount_cents;
    end if;

    if v_matched_row.id is null then
      v_decision := 'REFUSED';
      v_reason := 'Saque sem ordem soberana preparada no Cofre do CEO.';
    elsif cfg.operating_mode = 'PRODUCTION_SLU'
          and (v_target_doc = '' or v_target_doc is distinct from cfg.sole_partner_cpf_digits) then
      v_decision := 'REFUSED';
      v_reason := 'Destino divergente do CPF titular único travado em banco.';
    else
      v_decision := 'APPROVED';
      v_reason := null;
    end if;
  end if;

  insert into private.ceo_webhook_processed_events (
    event_id,
    provider,
    event_type,
    decision,
    refuse_reason,
    amount_cents,
    payload_sha256
  ) values (
    v_ev_id,
    'ASAAS',
    v_ev_type,
    v_decision,
    v_reason,
    coalesce(p_amount_cents, 0),
    v_sha::char(64)
  );

  if v_decision = 'REFUSED' and v_owner is not null then
    perform private.record_founder_audit_event(
      v_owner,
      v_owner,
      'ASAAS_WEBHOOK_OUTBOUND_TRANSFER_REFUSED',
      'CRITICAL',
      true,
      jsonb_build_object(
        'event_id', v_ev_id,
        'transfer_id', p_transfer_id,
        'amount_cents', p_amount_cents,
        'reason', v_reason
      )
    );
  end if;

  if v_decision = 'APPROVED' then
    return jsonb_build_object('status', 'APPROVED');
  end if;

  return jsonb_build_object(
    'status', 'REFUSED',
    'refuseReason', coalesce(v_reason, 'Operação recusada pelo guardião de tesouraria.')
  );
end $$;

revoke all on function public.ceo_edge_authorize_asaas_webhook_transfer(text, text, text, bigint, text, text, text) from public, anon, authenticated;
grant execute on function public.ceo_edge_authorize_asaas_webhook_transfer(text, text, text, bigint, text, text, text) to service_role;

-- -----------------------------------------------------------------------------
-- 10. Ações Administrativas Soberanas do CEO (`DIV-12`) Protegidas por Step-Up + WORM Audit
-- -----------------------------------------------------------------------------
create or replace function public.ceo_admin_decide_user_kyc(
  p_stepup_token text,
  p_device_hash text,
  p_target_user_id uuid,
  p_decision text,
  p_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_uid  uuid;
  v_dec      text := upper(btrim(coalesce(p_decision, '')));
  v_now      timestamptz := timezone('utc', now());
  v_target   public.profiles%rowtype;
begin
  v_ceo_uid := private.validate_ceo_stepup_session(p_stepup_token, p_device_hash);

  if v_dec not in ('APPROVE', 'REJECT') then
    raise exception 'ERR_INVALID_KYC_DECISION: Use APPROVE ou REJECT.' using errcode = '22023';
  end if;

  select * into v_target from public.profiles where id = p_target_user_id for update;
  if not found then
    raise exception 'ERR_USER_NOT_FOUND' using errcode = 'P0002';
  end if;

  if v_dec = 'APPROVE' then
    update public.profiles
       set client_kyc_status = 'APPROVED',
           verification_status = case
             when coalesce(is_provider, false) and coalesce(approval_email_confirmed, false)
               then 'ACTIVE'::public.verification_status
             when coalesce(is_provider, false)
               then 'APPROVED_PENDING_EMAIL'::public.verification_status
             else verification_status
           end,
           kyc_biometric_verified = true,
           kyc_verified_at = v_now,
           kyc_expires_at = coalesce(kyc_expires_at, v_now + interval '90 days'),
           criminal_record_verified = true,
           criminal_record_expires_at = coalesce(criminal_record_expires_at, v_now + interval '90 days'),
           trust_tier = case when trust_tier = 'SUSPENDED' then 'STANDARD' else trust_tier end,
           updated_at = v_now
     where id = p_target_user_id;
  else
    update public.profiles
       set client_kyc_status = 'REJECTED',
           verification_status = 'REJECTED'::public.verification_status,
           kyc_biometric_verified = false,
           is_trusted_anchor = false,
           trust_tier = 'SUSPENDED',
           updated_at = v_now
     where id = p_target_user_id;
  end if;

  perform private.record_founder_audit_event(
    v_ceo_uid,
    p_target_user_id,
    'CEO_ADMIN_KYC_' || v_dec,
    case when v_dec = 'REJECT' then 'WARN' else 'INFO' end,
    false,
    jsonb_build_object(
      'target_user_id', p_target_user_id,
      'decision', v_dec,
      'reason', left(coalesce(p_reason, ''), 240)
    )
  );

  perform private.emit_ceo_live_event_safe(
    'CEO_ADMIN_KYC_DECISION',
    case when v_dec = 'APPROVE' then 'SUCCESS' else 'WARNING' end,
    case when v_dec = 'APPROVE' then 'KYC aprovado pelo CEO' else 'KYC reprovado pelo CEO' end,
    public.safe_name(v_target.full_name, 'Usuário'),
    'profiles',
    p_target_user_id::text,
    0,
    jsonb_build_object('decision', v_dec)
  );

  return jsonb_build_object('ok', true, 'user_id', p_target_user_id, 'decision', v_dec);
end $$;

revoke all on function public.ceo_admin_decide_user_kyc(text, text, uuid, text, text) from public, anon;
grant execute on function public.ceo_admin_decide_user_kyc(text, text, uuid, text, text) to authenticated;

create or replace function public.ceo_admin_set_trusted_anchor(
  p_stepup_token text,
  p_device_hash text,
  p_target_user_id uuid,
  p_grant boolean,
  p_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_uid uuid;
  v_target  public.profiles%rowtype;
begin
  v_ceo_uid := private.validate_ceo_stepup_session(p_stepup_token, p_device_hash);

  select * into v_target from public.profiles where id = p_target_user_id for update;
  if not found then
    raise exception 'ERR_USER_NOT_FOUND' using errcode = 'P0002';
  end if;

  update public.profiles
     set is_trusted_anchor = coalesce(p_grant, false),
         trust_tier = case
           when coalesce(p_grant, false) then 'VERIFIED_ANCHOR'
           when trust_tier = 'VERIFIED_ANCHOR' then 'STANDARD'
           else trust_tier
         end,
         updated_at = now()
   where id = p_target_user_id;

  perform private.record_founder_audit_event(
    v_ceo_uid,
    p_target_user_id,
    case when coalesce(p_grant, false) then 'CEO_ADMIN_ANCHOR_GRANTED' else 'CEO_ADMIN_ANCHOR_REVOKED' end,
    'INFO',
    false,
    jsonb_build_object(
      'target_user_id', p_target_user_id,
      'granted', coalesce(p_grant, false),
      'reason', left(coalesce(p_reason, ''), 240)
    )
  );

  perform private.emit_ceo_live_event_safe(
    'CEO_ADMIN_ANCHOR_UPDATED',
    'SUCCESS',
    case when coalesce(p_grant, false) then 'Selo Profissional Âncora concedido' else 'Selo Profissional Âncora revogado' end,
    public.safe_name(v_target.full_name, 'Profissional'),
    'profiles',
    p_target_user_id::text,
    0,
    jsonb_build_object('granted', coalesce(p_grant, false))
  );

  return jsonb_build_object(
    'ok', true,
    'user_id', p_target_user_id,
    'is_trusted_anchor', coalesce(p_grant, false),
    'trust_tier', case when coalesce(p_grant, false) then 'VERIFIED_ANCHOR' else 'STANDARD' end
  );
end $$;

revoke all on function public.ceo_admin_set_trusted_anchor(text, text, uuid, boolean, text) from public, anon;
grant execute on function public.ceo_admin_set_trusted_anchor(text, text, uuid, boolean, text) to authenticated;

create or replace function public.ceo_admin_resolve_job_mediation(
  p_stepup_token text,
  p_device_hash text,
  p_job_id uuid,
  p_resolution text,
  p_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_uid      uuid;
  v_res          text := upper(btrim(coalesce(p_resolution, '')));
  v_job          public.jobs%rowtype;
  v_med          public.job_mediations%rowtype;
  v_rework_job   uuid;
begin
  v_ceo_uid := private.validate_ceo_stepup_session(p_stepup_token, p_device_hash);

  if v_res not in ('REFUND_CLIENT', 'RELEASE_PROVIDER', 'TRIGGER_LAYER3') then
    raise exception 'ERR_INVALID_MEDIATION_RESOLUTION: Use REFUND_CLIENT, RELEASE_PROVIDER ou TRIGGER_LAYER3.'
      using errcode = '22023';
  end if;

  select * into v_job from public.jobs where id = p_job_id for update;
  if not found then
    raise exception 'ERR_JOB_NOT_FOUND' using errcode = 'P0002';
  end if;

  select * into v_med
    from public.job_mediations
   where job_id = p_job_id
   order by created_at desc
   limit 1
   for update;

  if v_res = 'TRIGGER_LAYER3' then
    if v_med.id is null then
      raise exception 'ERR_MEDIATION_NOT_FOUND: Nenhuma mediação aberta para acionar Camada 3.'
        using errcode = 'P0002';
    end if;
    v_rework_job := public.trigger_layer3_rework(
      v_med.id,
      coalesce(nullif(v_job.labor_amount, 0), v_job.agreed_price, 100.00)
    );
  elsif v_res = 'REFUND_CLIENT' then
    update public.jobs
       set status = 'canceled',
           payment_status = 'refunded',
           escrow_status = 'REFUNDED_TO_CLIENT',
           updated_at = now()
     where id = p_job_id;

    update public.payments
       set status = 'refunded'
     where job_id = p_job_id
       and status = 'escrow';

    update public.escrow_maturation_entries
       set maturation_status = 'CLAWED_BACK',
           net_provider_amount = 0.00
     where job_id = p_job_id
       and maturation_status in ('MATURING', 'FROZEN_BY_DISPUTE');

    if v_med.id is not null then
      update public.job_mediations
         set current_phase = 'PHASE_5_SETTLED_AND_CERTIFIED',
             resolution_outcome = 'REFUNDED_TO_CLIENT',
             updated_at = now()
       where id = v_med.id;
    end if;
  else
    update public.jobs
       set status = 'completed',
           payment_status = 'released',
           escrow_status = 'RELEASED_TO_MATURATION',
           approved_at = coalesce(approved_at, now()),
           finished_at = coalesce(finished_at, now()),
           warranty_expires_at = coalesce(warranty_expires_at, now() + interval '90 days'),
           updated_at = now()
     where id = p_job_id;

    update public.payments
       set status = 'released',
           released_at = coalesce(released_at, now())
     where job_id = p_job_id
       and status = 'escrow';

    update public.escrow_maturation_entries
       set maturation_status = 'MATURING'
     where job_id = p_job_id
       and maturation_status = 'FROZEN_BY_DISPUTE';

    if not exists (select 1 from public.escrow_maturation_entries eme where eme.job_id = p_job_id) then
      perform public.settle_escrow_with_carveout_and_maturation(p_job_id);
    end if;

    if v_med.id is not null then
      update public.job_mediations
         set current_phase = 'PHASE_5_SETTLED_AND_CERTIFIED',
             resolution_outcome = 'REJECTED_AS_OUT_OF_SCOPE',
             updated_at = now()
       where id = v_med.id;
    end if;
  end if;

  if v_job.provider_id is not null then
    update public.profiles
       set has_open_dispute = exists (
         select 1 from public.jobs j_od
          where j_od.provider_id = v_job.provider_id
            and j_od.id <> p_job_id
            and j_od.status = 'disputed'
       )
     where id = v_job.provider_id;
  end if;

  perform private.record_founder_audit_event(
    v_ceo_uid,
    coalesce(v_job.provider_id, v_job.client_id),
    'CEO_ADMIN_MEDIATION_' || v_res,
    'INFO',
    false,
    jsonb_build_object(
      'job_id', p_job_id,
      'resolution', v_res,
      'rework_job_id', v_rework_job,
      'notes', left(coalesce(p_notes, ''), 240)
    )
  );

  return jsonb_build_object(
    'ok', true,
    'job_id', p_job_id,
    'resolution', v_res,
    'rework_job_id', v_rework_job
  );
end $$;

revoke all on function public.ceo_admin_resolve_job_mediation(text, text, uuid, text, text) from public, anon;
grant execute on function public.ceo_admin_resolve_job_mediation(text, text, uuid, text, text) to authenticated;

create or replace function public.ceo_admin_release_duress_freeze(
  p_stepup_token text,
  p_device_hash text,
  p_job_id uuid default null,
  p_resolution text default 'REFUND_CLIENT',
  p_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_uid    uuid;
  v_res        text := upper(btrim(coalesce(p_resolution, 'REFUND_CLIENT')));
  v_job        public.jobs%rowtype;
  v_rem_duress integer := 0;
begin
  v_ceo_uid := private.validate_ceo_stepup_session(p_stepup_token, p_device_hash);
  perform pg_advisory_xact_lock(90219001);

  if v_res not in ('REFUND_CLIENT', 'RELEASE_PROVIDER') then
    raise exception 'ERR_INVALID_DURESS_RESOLUTION: Use REFUND_CLIENT ou RELEASE_PROVIDER.'
      using errcode = '22023';
  end if;

  if p_job_id is not null then
    select * into v_job from public.jobs where id = p_job_id for update;
    if not found then
      raise exception 'ERR_JOB_NOT_FOUND' using errcode = 'P0002';
    end if;

    if v_res = 'REFUND_CLIENT' then
      update public.jobs
         set status = 'canceled',
             payment_status = 'refunded',
             escrow_status = 'REFUNDED_TO_CLIENT',
             updated_at = now()
       where id = p_job_id;

      update public.payments
         set status = 'refunded'
       where job_id = p_job_id
         and status = 'escrow';

      update public.escrow_maturation_entries
         set maturation_status = 'CLAWED_BACK',
             net_provider_amount = 0.00
       where job_id = p_job_id
         and maturation_status = 'FROZEN_UNDER_DURESS';
    else
      update public.jobs
         set status = 'completed',
             payment_status = 'released',
             escrow_status = 'RELEASED_TO_MATURATION',
             updated_at = now()
       where id = p_job_id;

      update public.payments
         set status = 'released',
             released_at = coalesce(released_at, now())
       where job_id = p_job_id
         and status = 'escrow';

      update public.escrow_maturation_entries
         set maturation_status = 'MATURING',
             available_at = now() + interval '5 days'
       where job_id = p_job_id
         and maturation_status = 'FROZEN_UNDER_DURESS';
    end if;
  end if;

  select count(*)::integer
    into v_rem_duress
    from public.jobs j_d
   where j_d.escrow_status = 'FROZEN_UNDER_DURESS';

  if v_rem_duress = 0 then
    update private.ceo_treasury_config
       set duress_mode_status = 'NORMAL',
           duress_triggered_at = null,
           updated_at = now()
     where singleton_id = true;
  end if;

  perform private.record_founder_audit_event(
    v_ceo_uid,
    coalesce(v_job.provider_id, v_ceo_uid),
    'CEO_ADMIN_DURESS_FREEZE_RELEASED',
    'CRITICAL',
    false,
    jsonb_build_object(
      'job_id', p_job_id,
      'resolution', v_res,
      'remaining_duress_jobs', v_rem_duress,
      'notes', left(coalesce(p_notes, ''), 240)
    )
  );

  perform private.emit_ceo_live_event_safe(
    'CEO_DURESS_FREEZE_CLEARED',
    'SUCCESS',
    'Congelamento Anti-Coação deliberado pelo CEO',
    'Resolução: ' || v_res,
    'ceo_treasury_config',
    coalesce(p_job_id::text, 'singleton'),
    0,
    jsonb_build_object('remaining_duress_jobs', v_rem_duress)
  );

  return jsonb_build_object(
    'ok', true,
    'job_id', p_job_id,
    'resolution', v_res,
    'remaining_duress_jobs', v_rem_duress,
    'duress_mode_status', case when v_rem_duress = 0 then 'NORMAL' else 'FROZEN_UNDER_DURESS' end
  );
end $$;

revoke all on function public.ceo_admin_release_duress_freeze(text, text, uuid, text, text) from public, anon;
grant execute on function public.ceo_admin_release_duress_freeze(text, text, uuid, text, text) to authenticated;

commit;
