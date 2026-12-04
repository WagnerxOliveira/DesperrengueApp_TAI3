-- =============================================================================
-- Migration: 20261204200000_ceo_marketplace_dual_domain_coexistence.sql
-- Descrição:
--   Coexistência Dual-Domain e Isolamento Soberano entre `Desperrengue CEO`
--   (`br.com.desperrengue.app.founder`) e `Desperrengue (Cliente/Profissional)`
--   (`br.com.desperrengue.app`) para `wagneroliveira2395@gmail.com`:
--   1. Máquina de estados formal `CEO_SHADOW_ONLY` vs. `MARKETPLACE_REGISTERED`
--      em `public.profiles.marketplace_registered` + `private.is_sovereign_ceo_user(uuid)`;
--   2. FKs compatíveis com retenção/anonimização LGPD em `warranty_pool_ledger`,
--      `escrow_maturation_entries`, `forensic_certificates`, `job_fiscal_documents`
--      e `job_mediations`, além de trava de disjunção `client_id <> provider_id` em `jobs`;
--   3. Blindagem de `public.handle_new_user()` contra perfil fantasma no bootstrap
--      interno do Cofre CEO (`sovereign_ceo_only = true` sem `marketplace_registered = true`)
--      e auto-provisionamento seguro pós-OAuth/pós-reset via `public.ensure_marketplace_profile`;
--   4. Refatoração de `public.service_evaluate_signup_email_guard` (Zero Side-Channel)
--      + Cerimônia Anti-Takeover `private.marketplace_shadow_signup_challenges` (senha
--      efêmera cifrada em AES-256 + OTP CSPRNG 6 dígitos SHA-256 salgado/apimentado,
--      jamais gravando credenciais antes da confirmação criptográfica do OTP);
--   5. Offboarding LGPD (`public.purge_account`) e Reset Soberano (`private.ceo_reset_marketplace`
--      + `public.service_detach_marketplace_credentials_for_ceo`) preservando 100% do
--      Cofre CEO (`private.ceo_*`) e da cadeia WORM `private.founder_audit_log`.
-- =============================================================================

begin;

create extension if not exists pgcrypto with schema extensions;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 1. Máquina de Estados Formal `CEO_SHADOW_ONLY` vs. `MARKETPLACE_REGISTERED`
-- -----------------------------------------------------------------------------
alter table public.profiles
  add column if not exists marketplace_registered boolean not null default true;

create or replace function private.is_sovereign_ceo_user(p_user_id uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_email text := lower(btrim(private.ceo_owner_canonical_email()));
begin
  if p_user_id is null then
    return false;
  end if;

  if exists (
    select 1
      from private.ceo_sovereign_vault csv
     where csv.singleton_id = true
       and csv.owner_user_id = p_user_id
  ) then
    return true;
  end if;

  return exists (
    select 1
      from auth.users au
     where au.id = p_user_id
       and au.deleted_at is null
       and lower(btrim(coalesce(au.email, ''))) = v_ceo_email
  );
end $$;

revoke all on function private.is_sovereign_ceo_user(uuid) from public, anon, authenticated;

create or replace function private.resolve_ceo_marketplace_identity_state(
  p_user_id uuid default null
)
returns text
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_ceo_email text := lower(btrim(private.ceo_owner_canonical_email()));
  v_uid       uuid := p_user_id;
begin
  if v_uid is null then
    select coalesce(
      (select csv.owner_user_id from private.ceo_sovereign_vault csv where csv.singleton_id = true),
      (
        select au.id
          from auth.users au
         where au.deleted_at is null
           and lower(btrim(coalesce(au.email, ''))) = v_ceo_email
         order by au.created_at asc
         limit 1
      )
    )
      into v_uid;
  end if;

  if v_uid is null or not exists (
    select 1 from auth.users au where au.id = v_uid and au.deleted_at is null
  ) then
    return 'UNPROVISIONED';
  end if;

  if exists (
    select 1
      from public.profiles p
     where p.id = v_uid
       and p.marketplace_registered = true
  ) then
    return 'MARKETPLACE_REGISTERED';
  end if;

  return 'CEO_SHADOW_ONLY';
end $$;

revoke all on function private.resolve_ceo_marketplace_identity_state(uuid) from public, anon, authenticated;

create or replace function private.sanitize_marketplace_full_name(
  p_raw text,
  p_fallback text default 'Usuário'
)
returns text
language plpgsql
immutable
parallel safe
set search_path = public
as $$
declare
  v_clean text;
begin
  v_clean := regexp_replace(coalesce(p_raw, ''), '[\x00-\x1F\x7F]', '', 'g');
  v_clean := regexp_replace(v_clean, '\s*\(ceo\)\s*', ' ', 'gi');
  v_clean := btrim(regexp_replace(v_clean, '\s{2,}', ' ', 'g'));
  if v_clean = '' or position('@' in v_clean) > 0 then
    return coalesce(nullif(btrim(p_fallback), ''), 'Usuário');
  end if;
  return left(v_clean, 80);
end $$;

revoke all on function private.sanitize_marketplace_full_name(text, text) from public, anon, authenticated;

-- Expurga eventual perfil fantasma criado apenas pelo bootstrap interno do Cofre CEO
-- (sem papéis, sem KYC e sem aceite contratual de Marketplace)
delete from public.profiles p
 where private.is_sovereign_ceo_user(p.id)
   and coalesce(p.is_client, false) = false
   and coalesce(p.is_provider, false) = false
   and p.cpf_hash is null
   and not exists (
     select 1
       from public.legal_mandate_acceptances lma
      where lma.user_id = p.id
   )
   and exists (
     select 1
       from auth.users au
      where au.id = p.id
        and lower(btrim(coalesce(au.raw_user_meta_data ->> 'sovereign_ceo_only', ''))) in ('true', 't', '1')
        and lower(btrim(coalesce(au.raw_user_meta_data ->> 'marketplace_registered', ''))) not in ('true', 't', '1')
   );

-- Protege `marketplace_registered` no trigger SECURITY INVOKER `profiles_protect_columns()`
create or replace function public.profiles_protect_columns()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if new.role is distinct from old.role then
      raise exception 'O papel do usuário não pode ser alterado.' using errcode = '42501';
    end if;
    if new.verification_status is distinct from old.verification_status then
      raise exception 'O status de verificação é controlado pelo sistema.' using errcode = '42501';
    end if;
    if new.marketplace_registered is distinct from old.marketplace_registered then
      raise exception 'O estado de registro da conta é controlado pelo sistema.' using errcode = '42501';
    end if;
    if new.is_client is distinct from old.is_client
       or new.is_provider is distinct from old.is_provider
       or new.client_setup_done is distinct from old.client_setup_done
       or new.provider_setup_done is distinct from old.provider_setup_done
       or new.last_mode is distinct from old.last_mode then
      raise exception 'Modo de uso controlado pelo sistema.' using errcode = '42501';
    end if;
    if new.cpf_hash is distinct from old.cpf_hash
       or new.cpf_masked is distinct from old.cpf_masked
       or new.face_liveness_hash is distinct from old.face_liveness_hash
       or new.kyc_biometric_verified is distinct from old.kyc_biometric_verified
       or new.liveness_verified is distinct from old.liveness_verified
       or new.ocr_verified is distinct from old.ocr_verified
       or new.client_kyc_status is distinct from old.client_kyc_status
       or new.kyc_verified_at is distinct from old.kyc_verified_at
       or new.kyc_expires_at is distinct from old.kyc_expires_at
       or new.kyc_validation_cycle is distinct from old.kyc_validation_cycle
       or new.kyc_billing_lock_until is distinct from old.kyc_billing_lock_until
       or new.criminal_record_verified is distinct from old.criminal_record_verified
       or new.criminal_record_verified_at is distinct from old.criminal_record_verified_at
       or new.criminal_record_expires_at is distinct from old.criminal_record_expires_at
       or new.criminal_certificate_number_masked is distinct from old.criminal_certificate_number_masked
       or new.criminal_certificate_sha256 is distinct from old.criminal_certificate_sha256
       or new.client_terms_accepted is distinct from old.client_terms_accepted
       or new.client_terms_accepted_at is distinct from old.client_terms_accepted_at
       or new.client_terms_version is distinct from old.client_terms_version
       or new.provider_terms_accepted is distinct from old.provider_terms_accepted
       or new.provider_terms_accepted_at is distinct from old.provider_terms_accepted_at
       or new.provider_terms_version is distinct from old.provider_terms_version
       or new.approval_email_confirmed is distinct from old.approval_email_confirmed
       or new.approval_email_sent_at is distinct from old.approval_email_sent_at
       or new.approval_email_confirmed_at is distinct from old.approval_email_confirmed_at
       or new.kyc_expiry_reminder_15d_sent_at is distinct from old.kyc_expiry_reminder_15d_sent_at
       or new.kyc_expiry_reminder_5d_sent_at is distinct from old.kyc_expiry_reminder_5d_sent_at
       or new.kyc_expiry_reminder_expired_sent_at is distinct from old.kyc_expiry_reminder_expired_sent_at
       or new.trust_tier is distinct from old.trust_tier
       or new.external_trust_score is distinct from old.external_trust_score
       or new.waterfall_tier_rank is distinct from old.waterfall_tier_rank
       or new.available_wallet_balance is distinct from old.available_wallet_balance
       or new.maturing_wallet_balance is distinct from old.maturing_wallet_balance
       or new.clawback_debt_balance is distinct from old.clawback_debt_balance
       or new.has_open_dispute is distinct from old.has_open_dispute then
      raise exception 'Atributos forenses, biométricos, criminais, contratuais e financeiros são controlados exclusivamente pelo servidor.'
        using errcode = '42501';
    end if;
  end if;
  return new;
end $$;

revoke all on function public.profiles_protect_columns() from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 2. Invariantes Bilaterais & FKs Retenção-Amigáveis (ADR-0013 / LGPD Art. 16 & 18)
--    - Desacopla FKs de `warranty_pool_ledger` para `profiles(id)` (preservando WORM
--      imutável e `chk_invariant_2_identity_disjunction` sem bloquear offboarding LGPD);
--    - Converte FKs de `escrow_maturation_entries`, `forensic_certificates`,
--      `job_fiscal_documents` e `job_mediations` para `ON DELETE SET NULL`;
--    - Reforça disjunção `client_id <> provider_id` diretamente em `public.jobs`.
-- -----------------------------------------------------------------------------
do $$
declare
  r record;
  c record;
begin
  -- `warranty_pool_ledger` é WORM (bloqueia UPDATE/DELETE): mantém UUIDs opacos pseudônimos
  -- e `job_id REFERENCES public.jobs(id) ON DELETE RESTRICT`, sem bloquear DELETE em `profiles`.
  if to_regclass('public.warranty_pool_ledger') is not null then
    for c in
      select con.conname
        from pg_constraint con
       where con.conrelid = 'public.warranty_pool_ledger'::regclass
         and con.contype = 'f'
         and con.confrelid = 'public.profiles'::regclass
    loop
      execute format('alter table public.warranty_pool_ledger drop constraint if exists %I', c.conname);
    end loop;
  end if;

  for r in
    select * from (values
      ('escrow_maturation_entries', 'provider_id'),
      ('forensic_certificates',     'client_id'),
      ('forensic_certificates',     'provider_id'),
      ('job_fiscal_documents',      'provider_id'),
      ('job_mediations',            'client_id'),
      ('job_mediations',            'original_provider_id'),
      ('job_mediations',            'rescuer_provider_id')
    ) as t(tbl, col)
  loop
    if to_regclass(format('public.%I', r.tbl)) is not null then
      for c in
        select con.conname
          from pg_constraint con
          join pg_attribute a on a.attrelid = con.conrelid and a.attnum = any (con.conkey)
         where con.contype = 'f'
           and con.conrelid = format('public.%I', r.tbl)::regclass
           and con.confrelid = 'public.profiles'::regclass
           and a.attname = r.col
      loop
        execute format('alter table public.%I drop constraint if exists %I', r.tbl, c.conname);
      end loop;
      execute format('alter table public.%I alter column %I drop not null', r.tbl, r.col);
      execute format(
        'alter table public.%I add constraint %I foreign key (%I) references public.profiles(id) on delete set null',
        r.tbl,
        r.tbl || '_' || r.col || '_fkey',
        r.col
      );
    end if;
  end loop;
end $$;

alter table public.jobs
  drop constraint if exists chk_jobs_client_provider_disjoint;

alter table public.jobs
  add constraint chk_jobs_client_provider_disjoint
  check (client_id is null or provider_id is null or client_id <> provider_id);

-- Harmoniza `jobs_enforce_post_completion_immutability` e `job_evidence_enforce_post_completion_immutability`
-- com o expurgo LGPD (`purge_account`) e o Marco Zero Soberano (`ceo_reset_marketplace`)
-- em todos os escopos (`client`, `provider` e `all`), mesmo quando invocados sob contexto
-- `SECURITY DEFINER` com `request.jwt.claims` autenticado, mantendo bloqueio `42501`
-- para qualquer sessão comum (`authenticated`/`anon`) ou mutação fora das rotinas internas.
create or replace function public.jobs_enforce_post_completion_immutability()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_is_lgpd_purge_ctx boolean := (
    current_user not in ('authenticated', 'anon')
    and (
      coalesce(current_setting('desperrengue.allow_lgpd_purge', true), '') = 'authorized_purge_account'
      or coalesce(current_setting('desperrengue.allow_zero_slate_purge', true), '') = 'authorized_ceo_reset'
    )
  );
  v_is_privileged boolean := (
    (
      coalesce(auth.role(), '') not in ('authenticated', 'anon')
      and coalesce(current_setting('role', true), '') not in ('authenticated', 'anon')
    )
    or v_is_lgpd_purge_ctx
  );
  v_is_lgpd_client_purge boolean := (
    v_is_privileged
    and old.client_id is not null
    and new.description = '[conteúdo removido a pedido do titular]'
    and (new.client_id is null or v_is_lgpd_purge_ctx)
  );
  v_is_lgpd_provider_purge boolean := (
    v_is_privileged
    and new.provider_report is null
    and old.provider_report is not null
  );
begin
  if old.status = 'completed' then
    if new.description is distinct from old.description and not v_is_lgpd_client_purge then
      raise exception 'IMMUTABLE_CLIENT_REQUEST: A descrição original solicitada pelo cliente não pode ser alterada após a conclusão.' using errcode = '42501';
    end if;
    if old.provider_report is not null
       and new.provider_report is distinct from old.provider_report
       and not v_is_lgpd_provider_purge then
      raise exception 'IMMUTABLE_CONCLUSION_REPORT: O laudo técnico original da conclusão é imutável por segurança. Utilize as Notas Técnicas Complementares.' using errcode = '42501';
    end if;
    if new.photo_paths is distinct from old.photo_paths and not v_is_lgpd_client_purge then
      raise exception 'IMMUTABLE_JOB_PHOTOS: As fotos originais do chamado concluído não podem ser alteradas ou excluídas.' using errcode = '42501';
    end if;
  end if;
  return new;
end $$;

revoke all on function public.jobs_enforce_post_completion_immutability() from public, anon, authenticated;

create or replace function public.job_evidence_enforce_post_completion_immutability()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_status text;
  v_is_lgpd_or_reset_ctx boolean := (
    current_user not in ('authenticated', 'anon')
    and (
      coalesce(current_setting('desperrengue.allow_lgpd_purge', true), '') = 'authorized_purge_account'
      or coalesce(current_setting('desperrengue.allow_zero_slate_purge', true), '') = 'authorized_ceo_reset'
    )
  );
  v_is_privileged boolean := (
    (
      coalesce(auth.role(), '') not in ('authenticated', 'anon')
      and coalesce(current_setting('role', true), '') not in ('authenticated', 'anon')
    )
    or v_is_lgpd_or_reset_ctx
  );
begin
  if tg_op = 'DELETE' and v_is_privileged then
    return old;
  end if;

  select j.status into v_status from public.jobs j where j.id = coalesce(old.job_id, new.job_id);
  if v_status = 'completed' then
    raise exception 'IMMUTABLE_EVIDENCE_PHOTOS: As fotos registradas na conclusão do serviço são imutáveis e não podem ser removidas ou alteradas.' using errcode = '42501';
  end if;
  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end $$;

revoke all on function public.job_evidence_enforce_post_completion_immutability() from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 3. Blindagem de `public.handle_new_user()` & Auto-Provisionamento `ensure_marketplace_profile`
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_sovereign_only boolean := lower(btrim(coalesce(new.raw_user_meta_data ->> 'sovereign_ceo_only', ''))) in ('true', 't', '1');
  v_mkt_explicit   boolean := lower(btrim(coalesce(new.raw_user_meta_data ->> 'marketplace_registered', ''))) in ('true', 't', '1');
  v_fallback_local text;
  v_full_name      text;
begin
  -- Bootstrap exclusivo do Cofre Soberano CEO permanece em estado `CEO_SHADOW_ONLY`
  -- (zero perfil fantasma em `public.profiles` até cadastro/login real no Marketplace).
  if v_sovereign_only and not v_mkt_explicit then
    return new;
  end if;

  v_fallback_local := nullif(split_part(coalesce(new.email, ''), '@', 1), '');
  v_full_name := private.sanitize_marketplace_full_name(
    coalesce(
      nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''),
      nullif(btrim(new.raw_user_meta_data ->> 'name'), ''),
      v_fallback_local
    ),
    coalesce(v_fallback_local, 'Usuário')
  );

  insert into public.profiles (id, full_name, marketplace_registered)
  values (new.id, v_full_name, true)
  on conflict (id) do nothing;

  return new;
end $$;

revoke all on function public.handle_new_user() from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.ensure_marketplace_profile(
  p_preferred_full_name text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_uid            uuid := auth.uid();
  v_prof           public.profiles%rowtype;
  v_email          text;
  v_meta           jsonb;
  v_fallback_local text;
  v_candidate_raw  text;
  v_clean_name     text;
begin
  if v_uid is null then
    raise exception 'ERR_UNAUTHENTICATED: Sessão expirada ou usuário não autenticado.'
      using errcode = '28000';
  end if;

  select *
    into v_prof
    from public.profiles
   where id = v_uid;

  if found and coalesce(v_prof.marketplace_registered, false) = true then
    return to_jsonb(v_prof);
  end if;

  select au.email, coalesce(au.raw_user_meta_data, '{}'::jsonb)
    into v_email, v_meta
    from auth.users au
   where au.id = v_uid
     and au.deleted_at is null;

  if not found then
    raise exception 'ERR_AUTH_USER_NOT_FOUND: Conta de autenticação não localizada.'
      using errcode = 'P0002';
  end if;

  v_fallback_local := nullif(split_part(coalesce(v_email, ''), '@', 1), '');
  v_candidate_raw := coalesce(
    nullif(btrim(coalesce(p_preferred_full_name, '')), ''),
    nullif(btrim(coalesce(v_meta ->> 'full_name', '')), ''),
    nullif(btrim(coalesce(v_meta ->> 'name', '')), ''),
    nullif(btrim(coalesce(v_meta ->> 'display_name', '')), ''),
    v_fallback_local
  );

  v_clean_name := private.sanitize_marketplace_full_name(
    v_candidate_raw,
    coalesce(v_fallback_local, 'Usuário')
  );

  insert into public.profiles (
    id,
    full_name,
    role,
    is_client,
    is_provider,
    client_setup_done,
    provider_setup_done,
    verification_status,
    marketplace_registered
  ) values (
    v_uid,
    v_clean_name,
    null,
    false,
    false,
    false,
    false,
    'NOT_SUBMITTED'::public.verification_status,
    true
  )
  on conflict (id) do update
    set full_name = case
          when coalesce(public.profiles.marketplace_registered, false) = false then excluded.full_name
          else public.profiles.full_name
        end,
        marketplace_registered = true,
        updated_at = timezone('utc', now())
  returning * into v_prof;

  update auth.users
     set raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object(
           'full_name', v_prof.full_name,
           'marketplace_registered', true
         ),
         updated_at = timezone('utc', now())
   where id = v_uid
     and deleted_at is null;

  return to_jsonb(v_prof);
end $$;

revoke all on function public.ensure_marketplace_profile(text) from public, anon;
grant execute on function public.ensure_marketplace_profile(text) to authenticated, service_role;

comment on function public.ensure_marketplace_profile(text) is
  'Provisiona atomicamente e de forma idempotente o perfil público inicial em public.profiles após login OAuth ou reset do Marketplace, higienizando sufixos internos.';

-- -----------------------------------------------------------------------------
-- 4. Cerimônia Zero-Trust Anti-Takeover para Cadastro Inicial em `CEO_SHADOW_ONLY`
--    (`private.marketplace_shadow_signup_challenges`) + `service_evaluate_signup_email_guard`
-- -----------------------------------------------------------------------------
create table if not exists private.marketplace_shadow_signup_challenges (
  challenge_id               uuid primary key default gen_random_uuid(),
  user_id                    uuid not null references auth.users(id) on delete cascade,
  sanitized_full_name        text not null check (char_length(btrim(sanitized_full_name)) between 3 and 80),
  encrypted_password_payload bytea,
  otp_salt_hex               char(64) not null check (otp_salt_hex ~ '^[0-9a-f]{64}$'),
  otp_sha256_hash            char(64) not null check (otp_sha256_hash ~ '^[0-9a-f]{64}$'),
  session_bucket_key         text not null check (btrim(session_bucket_key) <> ''),
  attempts                   integer not null default 0 check (attempts between 0 and 5),
  max_attempts               integer not null default 5 check (max_attempts = 5),
  expires_at                 timestamptz not null,
  last_sent_at               timestamptz not null default timezone('utc', now()),
  verified_at                timestamptz,
  invalidated_at             timestamptz,
  created_at                 timestamptz not null default timezone('utc', now()),
  constraint chk_mkt_shadow_signup_cipher_lifecycle check (
    (verified_at is null and invalidated_at is null and encrypted_password_payload is not null and octet_length(encrypted_password_payload) >= 32)
    or (verified_at is not null or invalidated_at is not null)
  )
);

create index if not exists idx_mkt_shadow_signup_user_created
  on private.marketplace_shadow_signup_challenges (user_id, created_at desc);

alter table private.marketplace_shadow_signup_challenges enable row level security;
alter table private.marketplace_shadow_signup_challenges force row level security;
revoke all on table private.marketplace_shadow_signup_challenges from public, anon, authenticated;

create or replace function private.compute_shadow_signup_otp_sha256(
  p_challenge_id uuid,
  p_user_id uuid,
  p_otp_salt_hex text,
  p_otp_code text
)
returns char(64)
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  v_pepper  bytea;
  v_payload bytea;
begin
  select cp.pepper_bytes
    into v_pepper
    from private.ceo_crypto_pepper cp
   where cp.singleton_id = true;

  if v_pepper is null then
    raise exception 'ERR_CEO_PEPPER_MISSING' using errcode = 'P0001';
  end if;

  v_payload := v_pepper
    || decode(lower(btrim(p_otp_salt_hex)), 'hex')
    || convert_to(
      'MKT_SHADOW_SIGNUP_OTP_V1|' ||
      coalesce(p_challenge_id::text, '') || '|' ||
      coalesce(p_user_id::text, '') || '|' ||
      btrim(coalesce(p_otp_code, '')),
      'UTF8'
    );

  return lower(encode(extensions.digest(v_payload, 'sha256'), 'hex'))::char(64);
end $$;

revoke all on function private.compute_shadow_signup_otp_sha256(uuid, uuid, text, text)
  from public, anon, authenticated;

-- Refatoração de `public.service_evaluate_signup_email_guard`:
-- Remove bloqueio cego de `private.ceo_owner_canonical_email()` e avalia estado real
-- no Marketplace (`CEO_SHADOW_ONLY` -> `'AVAILABLE'`, `MARKETPLACE_REGISTERED` -> `'ALREADY_REGISTERED_CONFIRMED'`)
-- mantendo rate-limit 8 req/10min (sessão) e 20 req/10min (IP) e zero vazamento de PII.
create or replace function public.service_evaluate_signup_email_guard(
  p_email text,
  p_rate_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_now                timestamptz := timezone('utc', now());
  v_raw_rate_key       text;
  v_session_part       text;
  v_ip_part            text;
  v_bucket_key         text;
  v_ip_bucket_key      text;
  v_hits               integer := 0;
  v_ip_hits            integer := 0;
  v_email              text;
  v_user_id            uuid;
  v_email_confirmed_at timestamptz;
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    raise exception 'ERR_FORBIDDEN_ROLE: Acesso restrito ao motor interno de elegibilidade.'
      using errcode = '42501';
  end if;

  v_raw_rate_key := btrim(coalesce(p_rate_key, ''));
  v_session_part := left(coalesce(nullif(btrim(split_part(v_raw_rate_key, '.', 1)), ''), 'global'), 128);
  v_ip_part := left(btrim(split_part(v_raw_rate_key, '.', 2)), 128);
  v_bucket_key := 'email:' || v_session_part;

  if random() < 0.02 then
    delete from private.signup_guard_rate_limits
     where window_started_at < (v_now - interval '24 hours');
  end if;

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

  if v_ip_part <> '' then
    v_ip_bucket_key := 'ip:' || v_ip_part;

    insert into private.signup_guard_rate_limits as rl_ip (
      bucket_key,
      window_started_at,
      hit_count
    ) values (
      v_ip_bucket_key,
      v_now,
      1
    )
    on conflict (bucket_key) do update
      set hit_count = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then 1
            else rl_ip.hit_count + 1
          end,
          window_started_at = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then v_now
            else rl_ip.window_started_at
          end
    returning hit_count into v_ip_hits;
  end if;

  if v_hits > 8 or v_ip_hits > 20 then
    return jsonb_build_object('status', 'RATE_LIMITED');
  end if;

  v_email := lower(btrim(coalesce(p_email, '')));
  if v_email = '' or position('@' in v_email) <= 1 or char_length(v_email) > 254 then
    return jsonb_build_object('status', 'AVAILABLE');
  end if;

  select au.id, au.email_confirmed_at
    into v_user_id, v_email_confirmed_at
    from auth.users au
   where lower(btrim(coalesce(au.email, ''))) = v_email
     and au.deleted_at is null
   order by (case when au.email_confirmed_at is not null then 0 else 1 end), au.created_at asc
   limit 1;

  if v_user_id is null then
    return jsonb_build_object('status', 'AVAILABLE');
  end if;

  if private.is_sovereign_ceo_user(v_user_id) then
    if exists (
      select 1
        from public.profiles p
       where p.id = v_user_id
         and p.marketplace_registered = true
    ) then
      return jsonb_build_object('status', 'ALREADY_REGISTERED_CONFIRMED');
    end if;

    if exists (
      select 1
        from private.marketplace_shadow_signup_challenges c
       where c.user_id = v_user_id
         and c.session_bucket_key = v_session_part
         and c.verified_at is null
         and c.invalidated_at is null
         and c.expires_at > v_now
    ) then
      return jsonb_build_object('status', 'PENDING_EMAIL_VERIFICATION');
    end if;

    return jsonb_build_object('status', 'AVAILABLE');
  end if;

  if v_email_confirmed_at is not null or exists (
    select 1
      from auth.identities ai
     where ai.user_id = v_user_id
       and lower(btrim(coalesce(ai.provider, ''))) <> 'email'
  ) then
    return jsonb_build_object('status', 'ALREADY_REGISTERED_CONFIRMED');
  end if;

  return jsonb_build_object('status', 'PENDING_EMAIL_VERIFICATION');
end $$;

revoke all on function public.service_evaluate_signup_email_guard(text, text) from public, anon, authenticated;
grant execute on function public.service_evaluate_signup_email_guard(text, text) to service_role;

create or replace function public.service_initiate_marketplace_shadow_signup(
  p_email text,
  p_full_name text,
  p_password text,
  p_otp_code text,
  p_rate_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_now            timestamptz := timezone('utc', now());
  v_raw_rate_key   text := btrim(coalesce(p_rate_key, ''));
  v_session_part   text := left(coalesce(nullif(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 1)), ''), 'global'), 128);
  v_ip_part        text := left(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 2)), 128);
  v_hits           integer := 0;
  v_ip_hits        integer := 0;
  v_email          text := lower(btrim(coalesce(p_email, '')));
  v_clean_name     text;
  v_pw             text := coalesce(p_password, '');
  v_otp            text := btrim(coalesce(p_otp_code, ''));
  v_user_id        uuid;
  v_challenge_id   uuid := gen_random_uuid();
  v_salt_hex       char(64);
  v_otp_hash       char(64);
  v_pw_cipher      bytea;
  v_expires_at     timestamptz := v_now + interval '10 minutes';
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    raise exception 'ERR_FORBIDDEN_ROLE: Acesso restrito ao motor interno de cadastro.'
      using errcode = '42501';
  end if;

  insert into private.signup_guard_rate_limits as rl (
    bucket_key, window_started_at, hit_count
  ) values (
    'shadow_init:' || v_session_part, v_now, 1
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

  if v_ip_part <> '' then
    insert into private.signup_guard_rate_limits as rl_ip (
      bucket_key, window_started_at, hit_count
    ) values (
      'shadow_ip:' || v_ip_part, v_now, 1
    )
    on conflict (bucket_key) do update
      set hit_count = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then 1
            else rl_ip.hit_count + 1
          end,
          window_started_at = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then v_now
            else rl_ip.window_started_at
          end
    returning hit_count into v_ip_hits;
  end if;

  if v_hits > 6 or v_ip_hits > 15 then
    return jsonb_build_object('ok', false, 'error_code', 'RATE_LIMITED');
  end if;

  v_clean_name := private.sanitize_marketplace_full_name(p_full_name, '');
  if char_length(v_clean_name) < 3 or char_length(v_clean_name) > 80 then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_INVALID_FULL_NAME');
  end if;

  if char_length(v_pw) < 12
     or char_length(v_pw) > 16
     or v_pw !~ '[A-Za-z]'
     or v_pw !~ '[0-9]'
     or v_pw !~ '[^A-Za-z0-9]' then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_INVALID_PASSWORD_POLICY');
  end if;

  if v_otp !~ '^[0-9]{6}$' then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_INVALID_OTP_FORMAT');
  end if;

  select au.id
    into v_user_id
    from auth.users au
   where lower(btrim(coalesce(au.email, ''))) = v_email
     and au.deleted_at is null
   order by au.created_at asc
   limit 1;

  if v_user_id is null or not private.is_sovereign_ceo_user(v_user_id) then
    return jsonb_build_object('ok', false, 'error_code', 'NOT_SHADOW_ELIGIBLE');
  end if;

  if exists (
    select 1
      from public.profiles p
     where p.id = v_user_id
       and p.marketplace_registered = true
  ) then
    return jsonb_build_object('ok', false, 'error_code', 'ALREADY_REGISTERED_CONFIRMED');
  end if;

  -- Higiene de desafios expirados + invalidação apenas de desafios anteriores da MESMA sessão
  -- (impede que terceiros em outro IP cancelem um código OTP legítimo em andamento do titular).
  delete from private.marketplace_shadow_signup_challenges
   where user_id = v_user_id
     and (expires_at < v_now - interval '1 hour' or invalidated_at is not null or verified_at is not null);

  update private.marketplace_shadow_signup_challenges
     set invalidated_at             = v_now,
         encrypted_password_payload = null
   where user_id = v_user_id
     and session_bucket_key = v_session_part
     and verified_at is null
     and invalidated_at is null;

  v_salt_hex := lower(encode(extensions.gen_random_bytes(32), 'hex'))::char(64);
  v_otp_hash := private.compute_shadow_signup_otp_sha256(v_challenge_id, v_user_id, v_salt_hex, v_otp);
  v_pw_cipher := extensions.pgp_sym_encrypt_bytea(
    convert_to(v_pw, 'UTF8'),
    private.ceo_aes256_wrap_key(),
    'cipher-algo=aes256, compress-algo=0, s2k-mode=3, s2k-digest-algo=sha512'
  );

  -- REGRA RED-TEAM: NENHUMA escrita em `auth.users.encrypted_password` nem em `public.profiles` antes do OTP!
  insert into private.marketplace_shadow_signup_challenges (
    challenge_id,
    user_id,
    sanitized_full_name,
    encrypted_password_payload,
    otp_salt_hex,
    otp_sha256_hash,
    session_bucket_key,
    attempts,
    expires_at,
    last_sent_at
  ) values (
    v_challenge_id,
    v_user_id,
    v_clean_name,
    v_pw_cipher,
    v_salt_hex,
    v_otp_hash,
    v_session_part,
    0,
    v_expires_at,
    v_now
  );

  return jsonb_build_object(
    'ok', true,
    'challenge_id', v_challenge_id,
    'user_id', v_user_id,
    'full_name', v_clean_name,
    'expires_at', v_expires_at
  );
end $$;

revoke all on function public.service_initiate_marketplace_shadow_signup(text, text, text, text, text)
  from public, anon, authenticated;
grant execute on function public.service_initiate_marketplace_shadow_signup(text, text, text, text, text)
  to service_role;

create or replace function public.service_resend_marketplace_shadow_signup_otp(
  p_email text,
  p_challenge_id uuid,
  p_otp_code text,
  p_rate_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_now          timestamptz := timezone('utc', now());
  v_session_part text := left(coalesce(nullif(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 1)), ''), 'global'), 128);
  v_ip_part      text := left(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 2)), 128);
  v_hits         integer := 0;
  v_ip_hits      integer := 0;
  v_email        text := lower(btrim(coalesce(p_email, '')));
  v_otp          text := btrim(coalesce(p_otp_code, ''));
  v_user_id      uuid;
  v_ch           private.marketplace_shadow_signup_challenges%rowtype;
  v_new_salt     char(64);
  v_new_hash     char(64);
  v_expires_at   timestamptz := v_now + interval '10 minutes';
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    raise exception 'ERR_FORBIDDEN_ROLE: Acesso restrito ao motor interno de cadastro.'
      using errcode = '42501';
  end if;

  if v_otp !~ '^[0-9]{6}$' then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_INVALID_OTP_FORMAT');
  end if;

  insert into private.signup_guard_rate_limits as rl (
    bucket_key, window_started_at, hit_count
  ) values (
    'shadow_resend:' || v_session_part, v_now, 1
  )
  on conflict (bucket_key) do update
    set hit_count = case
          when rl.window_started_at <= (v_now - interval '15 minutes') then 1
          else rl.hit_count + 1
        end,
        window_started_at = case
          when rl.window_started_at <= (v_now - interval '15 minutes') then v_now
          else rl.window_started_at
        end
  returning hit_count into v_hits;

  if v_ip_part <> '' then
    insert into private.signup_guard_rate_limits as rl_ip (
      bucket_key, window_started_at, hit_count
    ) values (
      'shadow_resend_ip:' || v_ip_part, v_now, 1
    )
    on conflict (bucket_key) do update
      set hit_count = case
            when rl_ip.window_started_at <= (v_now - interval '15 minutes') then 1
            else rl_ip.hit_count + 1
          end,
          window_started_at = case
            when rl_ip.window_started_at <= (v_now - interval '15 minutes') then v_now
            else rl_ip.window_started_at
          end
    returning hit_count into v_ip_hits;
  end if;

  if v_hits > 6 or v_ip_hits > 15 then
    return jsonb_build_object('ok', false, 'error_code', 'RATE_LIMITED');
  end if;

  select au.id
    into v_user_id
    from auth.users au
   where lower(btrim(coalesce(au.email, ''))) = v_email
     and au.deleted_at is null
   limit 1;

  if v_user_id is null or not private.is_sovereign_ceo_user(v_user_id) then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_CHALLENGE_NOT_FOUND');
  end if;

  if p_challenge_id is not null then
    select *
      into v_ch
      from private.marketplace_shadow_signup_challenges c
     where c.challenge_id = p_challenge_id
       and c.user_id = v_user_id
       for update;
  else
    select *
      into v_ch
      from private.marketplace_shadow_signup_challenges c
     where c.user_id = v_user_id
       and c.session_bucket_key = v_session_part
       and c.verified_at is null
       and c.invalidated_at is null
     order by c.created_at desc
     limit 1
     for update;
  end if;

  if not found
     or v_ch.verified_at is not null
     or v_ch.invalidated_at is not null
     or v_ch.encrypted_password_payload is null then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_CHALLENGE_EXPIRED_OR_INVALID');
  end if;

  if v_ch.last_sent_at > (v_now - interval '18 seconds') then
    return jsonb_build_object('ok', false, 'error_code', 'RATE_LIMITED');
  end if;

  v_new_salt := lower(encode(extensions.gen_random_bytes(32), 'hex'))::char(64);
  v_new_hash := private.compute_shadow_signup_otp_sha256(v_ch.challenge_id, v_user_id, v_new_salt, v_otp);

  update private.marketplace_shadow_signup_challenges
     set otp_salt_hex    = v_new_salt,
         otp_sha256_hash = v_new_hash,
         attempts        = 0,
         expires_at      = v_expires_at,
         last_sent_at    = v_now
   where challenge_id = v_ch.challenge_id;

  return jsonb_build_object(
    'ok', true,
    'challenge_id', v_ch.challenge_id,
    'full_name', v_ch.sanitized_full_name,
    'expires_at', v_expires_at
  );
end $$;

revoke all on function public.service_resend_marketplace_shadow_signup_otp(text, uuid, text, text)
  from public, anon, authenticated;
grant execute on function public.service_resend_marketplace_shadow_signup_otp(text, uuid, text, text)
  to service_role;

create or replace function public.service_verify_marketplace_shadow_signup_otp(
  p_email text,
  p_challenge_id uuid,
  p_otp_code text,
  p_rate_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_now            timestamptz := timezone('utc', now());
  v_session_part   text := left(coalesce(nullif(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 1)), ''), 'global'), 128);
  v_ip_part        text := left(btrim(split_part(btrim(coalesce(p_rate_key, '')), '.', 2)), 128);
  v_hits           integer := 0;
  v_ip_hits        integer := 0;
  v_email          text := lower(btrim(coalesce(p_email, '')));
  v_otp            text := btrim(coalesce(p_otp_code, ''));
  v_user_id        uuid;
  v_ch             private.marketplace_shadow_signup_challenges%rowtype;
  v_candidate_hash char(64);
  v_new_attempts   integer;
  v_plain_pw       text;
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    raise exception 'ERR_FORBIDDEN_ROLE: Acesso restrito ao motor interno de cadastro.'
      using errcode = '42501';
  end if;

  if v_otp !~ '^[0-9]{6}$' then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_INVALID_OTP_FORMAT');
  end if;

  insert into private.signup_guard_rate_limits as rl (
    bucket_key, window_started_at, hit_count
  ) values (
    'shadow_verify:' || v_session_part, v_now, 1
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

  if v_ip_part <> '' then
    insert into private.signup_guard_rate_limits as rl_ip (
      bucket_key, window_started_at, hit_count
    ) values (
      'shadow_verify_ip:' || v_ip_part, v_now, 1
    )
    on conflict (bucket_key) do update
      set hit_count = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then 1
            else rl_ip.hit_count + 1
          end,
          window_started_at = case
            when rl_ip.window_started_at <= (v_now - interval '10 minutes') then v_now
            else rl_ip.window_started_at
          end
    returning hit_count into v_ip_hits;
  end if;

  if v_hits > 20 or v_ip_hits > 40 then
    return jsonb_build_object('ok', false, 'error_code', 'RATE_LIMITED');
  end if;

  select au.id
    into v_user_id
    from auth.users au
   where lower(btrim(coalesce(au.email, ''))) = v_email
     and au.deleted_at is null
   limit 1;

  if v_user_id is null or not private.is_sovereign_ceo_user(v_user_id) then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_CHALLENGE_NOT_FOUND');
  end if;

  if p_challenge_id is not null then
    select *
      into v_ch
      from private.marketplace_shadow_signup_challenges c
     where c.challenge_id = p_challenge_id
       and c.user_id = v_user_id
       for update;
  else
    select *
      into v_ch
      from private.marketplace_shadow_signup_challenges c
     where c.user_id = v_user_id
       and c.session_bucket_key = v_session_part
     order by c.created_at desc
     limit 1
     for update;
  end if;

  if not found then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_CHALLENGE_NOT_FOUND');
  end if;

  if v_ch.verified_at is not null then
    -- Idempotência de 2 minutos para retry de rede móvel na mesma sessão com o mesmo OTP válido
    -- (sem jamais reter senha em texto plano: `encrypted_password_payload` já foi zerado na 1ª validação).
    if v_ch.verified_at > (v_now - interval '2 minutes')
       and v_ch.session_bucket_key = v_session_part then
      v_candidate_hash := private.compute_shadow_signup_otp_sha256(
        v_ch.challenge_id,
        v_user_id,
        v_ch.otp_salt_hex,
        v_otp
      );
      if private.ceo_constant_time_eq_hex(v_candidate_hash, v_ch.otp_sha256_hash) then
        return jsonb_build_object(
          'ok', true,
          'idempotent_retry', true,
          'user_id', v_user_id,
          'email', v_email,
          'full_name', v_ch.sanitized_full_name,
          'ephemeral_password', ''
        );
      end if;
    end if;
    return jsonb_build_object('ok', false, 'error_code', 'ERR_OTP_ALREADY_USED');
  end if;

  if v_ch.invalidated_at is not null or v_ch.attempts >= v_ch.max_attempts then
    return jsonb_build_object('ok', false, 'error_code', 'ERR_SHADOW_OTP_MAX_ATTEMPTS', 'remaining_attempts', 0);
  end if;

  if v_ch.expires_at <= v_now or v_ch.encrypted_password_payload is null then
    update private.marketplace_shadow_signup_challenges
       set invalidated_at             = v_now,
           encrypted_password_payload = null
     where challenge_id = v_ch.challenge_id;
    return jsonb_build_object('ok', false, 'error_code', 'ERR_OTP_EXPIRED');
  end if;

  if exists (
    select 1
      from public.profiles p
     where p.id = v_user_id
       and p.marketplace_registered = true
  ) then
    update private.marketplace_shadow_signup_challenges
       set invalidated_at             = v_now,
           encrypted_password_payload = null
     where challenge_id = v_ch.challenge_id;
    return jsonb_build_object('ok', false, 'error_code', 'ALREADY_REGISTERED_CONFIRMED');
  end if;

  v_candidate_hash := private.compute_shadow_signup_otp_sha256(
    v_ch.challenge_id,
    v_user_id,
    v_ch.otp_salt_hex,
    v_otp
  );

  if not private.ceo_constant_time_eq_hex(v_candidate_hash, v_ch.otp_sha256_hash) then
    v_new_attempts := v_ch.attempts + 1;
    update private.marketplace_shadow_signup_challenges
       set attempts                   = v_new_attempts,
           invalidated_at             = case when v_new_attempts >= v_ch.max_attempts then v_now else null end,
           encrypted_password_payload = case when v_new_attempts >= v_ch.max_attempts then null else encrypted_password_payload end
     where challenge_id = v_ch.challenge_id;

    return jsonb_build_object(
      'ok', false,
      'error_code', case when v_new_attempts >= v_ch.max_attempts then 'ERR_SHADOW_OTP_MAX_ATTEMPTS' else 'ERR_OTP_CODE_INCORRECT' end,
      'remaining_attempts', greatest(0, v_ch.max_attempts - v_new_attempts)
    );
  end if;

  -- OTP validado criptograficamente em tempo constante: decifra senha efêmera, zera ciphertext em disco e ativa Marketplace!
  v_plain_pw := convert_from(
    extensions.pgp_sym_decrypt_bytea(v_ch.encrypted_password_payload, private.ceo_aes256_wrap_key()),
    'UTF8'
  );

  update private.marketplace_shadow_signup_challenges
     set verified_at                = v_now,
         encrypted_password_payload = null
   where challenge_id = v_ch.challenge_id;

  update private.marketplace_shadow_signup_challenges
     set invalidated_at             = v_now,
         encrypted_password_payload = null
   where user_id = v_user_id
     and challenge_id <> v_ch.challenge_id
     and verified_at is null
     and invalidated_at is null;

  update auth.users
     set encrypted_password = extensions.crypt(v_plain_pw, extensions.gen_salt('bf', 10)),
         email_confirmed_at = coalesce(email_confirmed_at, v_now),
         raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object(
           'full_name', v_ch.sanitized_full_name,
           'marketplace_registered', true
         ),
         updated_at = v_now
   where id = v_user_id
     and deleted_at is null;

  if not exists (
    select 1
      from auth.identities ai
     where ai.user_id = v_user_id
       and lower(btrim(coalesce(ai.provider, ''))) = 'email'
  ) then
    insert into auth.identities (
      provider_id,
      user_id,
      identity_data,
      provider,
      last_sign_in_at,
      created_at,
      updated_at
    ) values (
      v_user_id::text,
      v_user_id,
      jsonb_build_object(
        'sub', v_user_id::text,
        'email', v_email,
        'email_verified', true,
        'phone_verified', false
      ),
      'email',
      v_now,
      v_now,
      v_now
    );
  end if;

  insert into public.profiles (
    id,
    full_name,
    role,
    is_client,
    is_provider,
    client_setup_done,
    provider_setup_done,
    verification_status,
    marketplace_registered
  ) values (
    v_user_id,
    v_ch.sanitized_full_name,
    null,
    false,
    false,
    false,
    false,
    'NOT_SUBMITTED'::public.verification_status,
    true
  )
  on conflict (id) do update
    set full_name              = excluded.full_name,
        role                   = null,
        is_client              = false,
        is_provider            = false,
        client_setup_done      = false,
        provider_setup_done    = false,
        verification_status    = 'NOT_SUBMITTED'::public.verification_status,
        marketplace_registered = true,
        updated_at             = v_now;

  return jsonb_build_object(
    'ok', true,
    'user_id', v_user_id,
    'email', v_email,
    'full_name', v_ch.sanitized_full_name,
    'ephemeral_password', v_plain_pw
  );
end $$;

revoke all on function public.service_verify_marketplace_shadow_signup_otp(text, uuid, text, text)
  from public, anon, authenticated;
grant execute on function public.service_verify_marketplace_shadow_signup_otp(text, uuid, text, text)
  to service_role;

-- -----------------------------------------------------------------------------
-- 5. Offboarding LGPD (`purge_account`), Desacoplamento de Credenciais Marketplace
--    (`service_detach_marketplace_credentials_for_ceo`) e `private.ceo_reset_marketplace()`
-- -----------------------------------------------------------------------------
create or replace function private.detach_marketplace_credentials_for_ceo_internal(
  p_user uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_now timestamptz := timezone('utc', now());
begin
  if p_user is null or not private.is_sovereign_ceo_user(p_user) then
    raise exception 'ERR_MONOCRATIC_OWNER_ONLY_42501: Operação restrita à identidade soberana.'
      using errcode = '42501';
  end if;

  delete from private.marketplace_shadow_signup_challenges
   where user_id = p_user;

  delete from public.legal_mandate_acceptances
   where user_id = p_user;

  delete from public.profiles
   where id = p_user;

  update auth.users
     set encrypted_password = '',
         confirmation_token = '',
         recovery_token     = '',
         raw_user_meta_data = (
           coalesce(raw_user_meta_data, '{}'::jsonb)
           - 'full_name'
           - 'name'
           - 'phone'
           - 'avatar_url'
           - 'picture'
           - 'marketplace_registered'
         ) || jsonb_build_object('sovereign_ceo_only', true),
         updated_at         = v_now
   where id = p_user
     and deleted_at is null;

  return jsonb_build_object(
    'ok', true,
    'user_id', p_user,
    'identity_state', private.resolve_ceo_marketplace_identity_state(p_user)
  );
end $$;

revoke all on function private.detach_marketplace_credentials_for_ceo_internal(uuid)
  from public, anon, authenticated;

create or replace function public.service_detach_marketplace_credentials_for_ceo(
  p_user uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  if coalesce(auth.role(), '') in ('anon', 'authenticated') then
    raise exception 'ERR_FORBIDDEN_ROLE: Acesso restrito ao serviço interno de offboarding.'
      using errcode = '42501';
  end if;

  return private.detach_marketplace_credentials_for_ceo_internal(p_user);
end $$;

revoke all on function public.service_detach_marketplace_credentials_for_ceo(uuid)
  from public, anon, authenticated;
grant execute on function public.service_detach_marketplace_credentials_for_ceo(uuid)
  to service_role;

comment on function public.service_detach_marketplace_credentials_for_ceo(uuid) is
  'Uso exclusivo service_role (Edge Function excluir-conta): remove credenciais e metadados públicos de Marketplace da conta auth.users do titular soberano sem tocar em auth.users.id/email, private.ceo_* ou private.founder_audit_log.';

create or replace function public.purge_account(p_user uuid, p_scope text default 'all')
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_b      jsonb;
  v_prof   record;
  v_scope  text;
  v_do_c   boolean;
  v_do_p   boolean;
  v_part   boolean;
  v_is_ceo boolean := private.is_sovereign_ceo_user(p_user);
  v_deleted  int := 0;
  v_retained int := 0;
  v_cjobs  uuid[] := '{}';
  v_token  text;
  v_acc    record;
  v_pub    text[] := '{}';
  v_job    text[] := '{}';
  v_tmp    text[];
begin
  select is_client, is_provider, last_mode into v_prof from public.profiles where id = p_user;
  if not found then
    raise exception 'Conta inexistente.' using errcode = 'P0002';
  end if;

  v_scope := public._normalize_deletion_scope(p_user, p_scope);
  v_do_c := v_scope in ('client', 'all');
  v_do_p := v_scope in ('provider', 'all');
  v_part := v_scope <> 'all';

  perform pg_advisory_xact_lock(hashtextextended(p_user::text, 0));

  v_b := public._deletion_blockers(p_user, v_scope);
  if not (v_b ->> 'can_delete')::boolean then
    raise exception 'Exclusão bloqueada: %', v_b ->> 'blockers' using errcode = 'P0001';
  end if;

  perform set_config('desperrengue.allow_lgpd_purge', 'authorized_purge_account', true);

  -- ============================ CLIENTE ============================
  if v_do_c then
    select coalesce(array_agg(id), '{}') into v_cjobs from public.jobs where client_id = p_user;

    select coalesce(array_agg(distinct ph), '{}') into v_tmp
      from public.jobs j, unnest(j.photo_paths) ph where j.client_id = p_user;
    v_job := v_job || v_tmp;
    select coalesce(array_agg(distinct ph), '{}') into v_tmp
      from public.reviews r join public.jobs j on j.id = r.job_id, unnest(r.photo_paths) ph
     where r.reviewer_id = p_user and (not v_part or j.client_id = p_user);
    v_pub := v_pub || v_tmp;

    if v_part or v_is_ceo then
      select coalesce(array_agg(distinct ph), '{}') into v_tmp
        from public.support_tickets t, unnest(t.evidence_paths) ph
       where t.user_id = p_user and (not v_part or t.job_id is null or t.job_id = any (v_cjobs));
      v_job := v_job || v_tmp;
      delete from public.support_tickets where user_id = p_user and (not v_part or job_id is null or job_id = any (v_cjobs));
      delete from public.messages where sender_id = p_user and (not v_part or job_id = any (v_cjobs));
      delete from public.notifications where user_id = p_user and (not v_part or job_id = any (v_cjobs));
      delete from public.reviews where reviewee_id = p_user and (not v_part or job_id = any (v_cjobs));
    end if;

    with d as (
      delete from public.jobs j where j.client_id = p_user
         and not exists (select 1 from public.payments p where p.job_id = j.id)
      returning 1)
    select count(*) into v_deleted from d;

    select count(*) into v_retained from public.jobs where client_id = p_user;
    delete from public.job_addresses where job_id in (select id from public.jobs where client_id = p_user);
    delete from public.job_secrets   where job_id in (select id from public.jobs where client_id = p_user);
    update public.jobs
       set title = 'Serviço', description = '[conteúdo removido a pedido do titular]',
           photo_paths = '{}', address_summary = null, address_cep = null,
           latitude = null, longitude = null
     where client_id = p_user;

    update public.reviews r set photo_paths = '{}'
     where r.reviewer_id = p_user
       and (not v_part or r.job_id in (select id from public.jobs where client_id = p_user));

    v_token := substr(replace(gen_random_uuid()::text, '-', ''), 1, 16);
    update public.ledger_lines
       set account = replace(account, 'client:' || p_user::text || ':', 'client:removed-' || v_token || ':')
     where account like 'client:' || p_user::text || ':%';
    update public.ledger_txns set idempotency_key = 'seed:removed-' || v_token
     where idempotency_key = 'seed:' || p_user::text;
    for v_acc in
      select l.account, sum(l.cents)::bigint as bal
        from public.ledger_lines l
       where l.account like 'client:removed-' || v_token || ':%'
       group by l.account having sum(l.cents) <> 0
    loop
      perform public._ledger_post('closure', 'closure:' || v_token || ':' || v_acc.account,
        'Encerramento da conta contábil (cliente removido)', null,
        jsonb_build_array(
          jsonb_build_object('account', v_acc.account, 'cents', -v_acc.bal),
          jsonb_build_object('account', 'platform:account_closure', 'cents', v_acc.bal)));
    end loop;
    delete from public.wallet_statement where client_id = p_user;
    delete from public.pix_topups       where client_id = p_user;
    delete from public.client_wallets   where client_id = p_user;

    if v_part then
      delete from public.legal_mandate_acceptances where user_id = p_user and role_scope = 'CLIENT';
      update public.forensic_certificates set client_id = null where client_id = p_user;
      update public.job_mediations set client_id = null where client_id = p_user;
      update public.payments set client_id = null where client_id = p_user;
      update public.reviews  set reviewer_id = null
       where reviewer_id = p_user and job_id in (select id from public.jobs where client_id = p_user);
      update public.jobs set canceled_by = null where client_id = p_user and canceled_by = p_user;
      update public.jobs set client_id = null where client_id = p_user;
      update public.profiles
         set is_client = false, client_setup_done = false, address_line = null,
             client_terms_accepted = false, client_terms_accepted_at = null, client_terms_version = null,
             last_mode = case when last_mode = 'client' then 'provider' else last_mode end
       where id = p_user;
    end if;
  end if;

  -- ============================ PROFISSIONAL ============================
  if v_do_p then
    update public.jobs set provider_report = null where provider_id = p_user;

    -- Expurga destino PII bruto de liquidação PIX (`target_doc_digits`) mantendo registro contábil anônimo em `public.withdrawals`
    if to_regclass('private.withdrawal_settlement_targets') is not null then
      delete from private.withdrawal_settlement_targets wst
       where wst.withdrawal_id in (
         select w.id from public.withdrawals w where w.provider_id = p_user
       );
    end if;

    if v_part then
      select coalesce(array_agg(image_path), '{}') into v_tmp from public.provider_portfolio where provider_id = p_user;
      v_pub := v_pub || v_tmp;
      select coalesce(array_agg(path), '{}') into v_tmp from public.job_evidence where provider_id = p_user;
      v_job := v_job || v_tmp;
      select coalesce(array_agg(distinct ph), '{}') into v_tmp
        from public.reviews r join public.jobs j on j.id = r.job_id, unnest(r.photo_paths) ph
       where r.reviewer_id = p_user and j.provider_id = p_user;
      v_pub := v_pub || v_tmp;

      delete from public.job_evidence          where provider_id = p_user;
      delete from public.provider_case_pins    where provider_id = p_user;
      delete from public.provider_achievements where provider_id = p_user;
      delete from public.provider_certificates where provider_id = p_user;
      delete from public.provider_portfolio    where provider_id = p_user;
      delete from public.job_invites           where provider_id = p_user;
      delete from public.messages              where provider_id = p_user;
      delete from public.notifications
       where user_id = p_user and job_id in (select id from public.jobs where provider_id = p_user);

      update public.jobs j set quote_count = greatest(j.quote_count - q.n, 0)
        from (select job_id, count(*)::int as n from public.quotes
               where provider_id = p_user and status = 'pending' group by job_id) q
       where j.id = q.job_id;
      delete from public.quotes where provider_id = p_user and status = 'pending';

      update public.reviews r set photo_paths = '{}', reviewer_id = null
       where r.reviewer_id = p_user and r.job_id in (select id from public.jobs where provider_id = p_user);
      update public.reviews r set reply = null, reply_at = null
       where r.reviewee_id = p_user and r.job_id in (select id from public.jobs where provider_id = p_user);

      delete from public.legal_mandate_acceptances where user_id = p_user and role_scope = 'PROVIDER';
      delete from public.kyc_submissions where user_id = p_user;
      delete from public.provider_profiles where user_id = p_user;
      update public.profiles
         set is_provider = false, provider_setup_done = false, verification_status = 'NOT_SUBMITTED',
             provider_terms_accepted = false, provider_terms_accepted_at = null, provider_terms_version = null,
             bio = null,
             last_mode = case when last_mode = 'provider' then 'client' else last_mode end
       where id = p_user;
    else
      v_token := substr(replace(gen_random_uuid()::text, '-', ''), 1, 16);
      update public.ledger_lines
         set account = replace(account, 'provider:' || p_user::text || ':', 'provider:removed-' || v_token || ':')
       where account like 'provider:' || p_user::text || ':%';
    end if;
  end if;

  -- ============================ ESCOPO 'all' DO TITULAR SOBERANO CEO ============================
  -- Para usuários comuns, `excluir-conta` executa `auth.admin.deleteUser(p_user)` em seguida.
  -- Para `wagneroliveira2395@gmail.com`, `auth.users` é preservado intacto para o Cofre CEO,
  -- portanto removemos explicitamente 100% dos registros públicos residuais na própria transação!
  if v_scope = 'all' and v_is_ceo then
    select coalesce(array_agg(image_path), '{}') into v_tmp from public.provider_portfolio where provider_id = p_user;
    v_pub := v_pub || v_tmp;
    select coalesce(array_agg(path), '{}') into v_tmp from public.job_evidence where provider_id = p_user;
    v_job := v_job || v_tmp;

    update public.jobs j set quote_count = greatest(j.quote_count - q.n, 0)
      from (select job_id, count(*)::int as n from public.quotes
             where provider_id = p_user and status = 'pending' group by job_id) q
     where j.id = q.job_id;

    delete from public.account_approval_email_tokens where user_id = p_user;
    delete from public.job_evidence                  where provider_id = p_user;
    delete from public.provider_case_pins            where provider_id = p_user;
    delete from public.provider_achievements         where provider_id = p_user;
    delete from public.provider_certificates         where provider_id = p_user;
    delete from public.provider_portfolio            where provider_id = p_user;
    delete from public.job_invites                   where provider_id = p_user;
    delete from public.messages                      where provider_id = p_user or sender_id = p_user;
    delete from public.notifications                 where user_id = p_user;
    delete from public.support_tickets               where user_id = p_user;
    delete from public.quotes                        where provider_id = p_user;
    delete from public.reviews                       where reviewee_id = p_user;
    update public.reviews set reviewer_id = null, photo_paths = '{}' where reviewer_id = p_user;
    update public.jobs    set canceled_by = null where canceled_by = p_user;

    delete from public.criminal_background_checks    where user_id = p_user;
    delete from public.legal_mandate_acceptances     where user_id = p_user;
    delete from public.kyc_webhook_events            where user_id = p_user;
    delete from public.kyc_liveness_nonces           where user_id = p_user;
    delete from public.kyc_submissions               where user_id = p_user;
    delete from public.provider_profiles             where user_id = p_user;
    delete from private.marketplace_shadow_signup_challenges where user_id = p_user;
    delete from public.profiles                      where id = p_user;
  end if;

    insert into public.account_deletion_log (user_hash, was_client, was_provider, jobs_deleted, jobs_retained, scope)
  values (encode(extensions.digest(p_user::text, 'sha256'), 'hex'),
          v_do_c and coalesce(v_prof.is_client, false), v_do_p and coalesce(v_prof.is_provider, false),
          v_deleted, v_retained, v_scope);

  perform set_config('desperrengue.allow_lgpd_purge', '', true);

  return jsonb_build_object(
    'scope', v_scope,
    'account_removed', v_scope = 'all',
    'preserve_sovereign_auth_user', (v_scope = 'all' and v_is_ceo),
    'jobs_deleted', v_deleted,
    'jobs_retained', v_retained,
    'storage', jsonb_build_object('public_media', to_jsonb(v_pub), 'job_media', to_jsonb(v_job))
  );
end $$;

revoke all on function public.purge_account(uuid, text) from public, anon, authenticated;
grant execute on function public.purge_account(uuid, text) to service_role;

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
  delete from private.marketplace_shadow_signup_challenges;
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

  -- Desacopla credencial pública de Marketplace em `v_ceo_uid` retornando-o a `CEO_SHADOW_ONLY`,
  -- permitindo recadastro comum imediato do zero sem tocar em `private.ceo_*`!
  if v_ceo_uid is not null then
    perform private.detach_marketplace_credentials_for_ceo_internal(v_ceo_uid);
  end if;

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

  return jsonb_build_object(
    'ok', true,
    'preserved_ceo_uid', v_ceo_uid,
    'ceo_marketplace_state', private.resolve_ceo_marketplace_identity_state(v_ceo_uid)
  );
end $$;

revoke all on function private.ceo_reset_marketplace() from public, anon, authenticated;
grant execute on function private.ceo_reset_marketplace() to service_role;

commit;
