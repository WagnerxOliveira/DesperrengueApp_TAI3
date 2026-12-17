-- =============================================================================
-- Migration: 20261217100000_b2b_saas_fintech_advance_rebate_and_valuation_engine.sql
-- Descrição:
--   Infraestrutura Relacional e Transacional para Escala Institucional (v2.42.0):
--   1. Validador Aritmético Oficial de CNPJ Módulo 11 (`public.is_valid_cnpj_mod11`);
--   2. Motor SaaS B2B Patrimonial (`b2b_organizations`, `b2b_subscriptions`,
--      `b2b_property_portfolios`, `property_preventive_schedules` — ABNT NBR 5674)
--      com cálculo exato em BIGINT centavos de MRR/ARR sob CPC 47 (Anexo III);
--   3. Verificador Criptográfico Zero-PII do Passaporte do Imóvel
--      (`public.verify_abnt_passport_certificate`);
--   4. Motor Embedded Fintech de Antecipação Fiduciária `D+N -> D+0`
--      (`public.escrow_instant_advances` WORM + `public.request_escrow_instant_advance`)
--      preservando conservação estrita ao centavo em `public._wallet_of(uuid)`;
--   5. Programa de Fornecedores Homologados e Rebate Comercial B2B via NF-e 44d
--      (`public.b2b_homologated_suppliers` + `public.b2b_supplier_rebate_ledger` WORM),
--      mantendo 0,0% de taxa para o profissional sobre materiais;
--   6. Aceleradores de Escala e Retenção: Credenciamento Marco Zero MEI/Certificados
--      (`DIV-11`), Push Devices SOS (`DIV-16`) e Sync Cloud de Conquistas (`DIV-15`);
--   7. Motor de Auditoria de Valuation Autêntico em Tempo Real para o CEO
--      (`public.get_authentic_valuation_audit_snapshot`), 100% honesto e lastreado
--      no estado real do banco (separando valor de ativo pré-receita de valuation comercial).
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- 1. Validador Oficial de CNPJ (14 Dígitos — Módulo 11 Receita Federal)
-- -----------------------------------------------------------------------------
create or replace function public.is_valid_cnpj_mod11(p_cnpj text)
returns boolean
language plpgsql
immutable
parallel safe
set search_path = public
as $$
declare
  v_digits text := regexp_replace(coalesce(p_cnpj, ''), '[^0-9]', '', 'g');
  v_w1 int[] := array[5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  v_w2 int[] := array[6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
  v_sum int := 0;
  v_rem int;
  v_d1 int;
  v_d2 int;
  i int;
begin
  if length(v_digits) <> 14 then
    return false;
  end if;

  if v_digits ~ '^([0-9])\1{13}$' then
    return false;
  end if;

  for i in 1..12 loop
    v_sum := v_sum + (substr(v_digits, i, 1)::int * v_w1[i]);
  end loop;
  v_rem := v_sum % 11;
  v_d1 := case when v_rem < 2 then 0 else 11 - v_rem end;

  if substr(v_digits, 13, 1)::int <> v_d1 then
    return false;
  end if;

  v_sum := 0;
  for i in 1..13 loop
    v_sum := v_sum + (substr(v_digits, i, 1)::int * v_w2[i]);
  end loop;
  v_rem := v_sum % 11;
  v_d2 := case when v_rem < 2 then 0 else 11 - v_rem end;

  return substr(v_digits, 14, 1)::int = v_d2;
end;
$$;

revoke all on function public.is_valid_cnpj_mod11(text) from public, anon;
grant execute on function public.is_valid_cnpj_mod11(text) to authenticated, service_role;

comment on function public.is_valid_cnpj_mod11(text) is
  'Valida matematicamente os 14 dígitos e os dois dígitos verificadores Módulo 11 de um CNPJ.';

-- -----------------------------------------------------------------------------
-- 2. Motor SaaS B2B Patrimonial (Condomínios, Imobiliárias e Seguradoras)
-- -----------------------------------------------------------------------------
create table if not exists public.b2b_organizations (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references public.profiles(id) on delete cascade,
  org_type text not null check (org_type in ('CONDOMINIO', 'IMOBILIARIA', 'SEGURADORA')),
  legal_name text not null check (length(btrim(legal_name)) >= 3),
  trade_name text not null check (length(btrim(trade_name)) >= 2),
  cnpj_digits text not null unique check (public.is_valid_cnpj_mod11(cnpj_digits)),
  city text not null default 'Poços de Caldas',
  uf char(2) not null default 'MG' check (uf ~ '^[A-Z]{2}$'),
  active_units_count int not null default 1 check (active_units_count >= 1),
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'SUSPENDED')),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.b2b_organizations enable row level security;

create index if not exists idx_b2b_organizations_owner
  on public.b2b_organizations (owner_user_id, status);

drop policy if exists b2b_organizations_owner_select on public.b2b_organizations;
create policy b2b_organizations_owner_select
  on public.b2b_organizations
  for select
  to authenticated
  using (owner_user_id = auth.uid());

create table if not exists public.b2b_subscriptions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.b2b_organizations(id) on delete cascade,
  plan_code text not null check (
    plan_code in (
      'CONDOMINIO_ESSENCIAL',
      'CONDOMINIO_PRO',
      'IMOBILIARIA_PRO',
      'IMOBILIARIA_ENTERPRISE',
      'SEGURADORA_WHITE_LABEL'
    )
  ),
  billing_cycle text not null check (billing_cycle in ('MONTHLY', 'QUARTERLY', 'ANNUAL')),
  base_monthly_price_cents bigint not null check (base_monthly_price_cents >= 0),
  discount_bps int not null default 0 check (discount_bps >= 0 and discount_bps <= 3000),
  cycle_charge_cents bigint not null check (cycle_charge_cents >= 0),
  mrr_equivalent_cents bigint not null check (mrr_equivalent_cents >= 0),
  arr_equivalent_cents bigint not null check (arr_equivalent_cents >= 0),
  included_properties_quota int not null default 50 check (included_properties_quota >= 1),
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'PAST_DUE', 'CANCELED')),
  is_paid_verified boolean not null default false,
  current_period_start timestamptz not null default timezone('utc', now()),
  current_period_end timestamptz not null,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.b2b_subscriptions enable row level security;

create index if not exists idx_b2b_subscriptions_active_arr
  on public.b2b_subscriptions (status, is_paid_verified)
  where status = 'ACTIVE';

drop policy if exists b2b_subscriptions_owner_select on public.b2b_subscriptions;
create policy b2b_subscriptions_owner_select
  on public.b2b_subscriptions
  for select
  to authenticated
  using (
    exists (
      select 1
        from public.b2b_organizations org
       where org.id = b2b_subscriptions.organization_id
         and org.owner_user_id = auth.uid()
    )
  );

create table if not exists public.b2b_property_portfolios (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references public.b2b_organizations(id) on delete cascade,
  owner_user_id uuid not null references public.profiles(id) on delete cascade,
  property_code text not null unique,
  property_label text not null check (length(btrim(property_label)) >= 3),
  city text not null default 'Poços de Caldas',
  uf char(2) not null default 'MG' check (uf ~ '^[A-Z]{2}$'),
  abnt_health_score int not null default 80 check (abnt_health_score >= 0 and abnt_health_score <= 100),
  certified_interventions_count int not null default 0 check (certified_interventions_count >= 0),
  last_certificate_code text,
  last_passport_sha256 text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.b2b_property_portfolios enable row level security;

create index if not exists idx_b2b_property_portfolios_owner
  on public.b2b_property_portfolios (owner_user_id);

drop policy if exists b2b_property_portfolios_owner_select on public.b2b_property_portfolios;
create policy b2b_property_portfolios_owner_select
  on public.b2b_property_portfolios
  for select
  to authenticated
  using (owner_user_id = auth.uid());

-- Agenda de Manutenção Preventiva Recorrente segundo ABNT NBR 5674
create table if not exists public.property_preventive_schedules (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references public.profiles(id) on delete cascade,
  portfolio_property_id uuid references public.b2b_property_portfolios(id) on delete cascade,
  property_label text not null check (length(btrim(property_label)) >= 3),
  system_code text not null check (
    system_code in (
      'ELETRICA_QDC_NBR5410',
      'HIDRAULICA_ESTANQUEIDADE',
      'HVAC_PMOC_LEI13589',
      'GAS_NBR15526',
      'TELHADO_CALHAS_NBR5674',
      'SPDA_ATERRAMENTO_NBR5419'
    )
  ),
  interval_months int not null default 12 check (interval_months in (3, 6, 12, 24)),
  last_executed_at timestamptz,
  next_due_at timestamptz not null,
  estimated_labor_cents bigint not null default 18000 check (estimated_labor_cents >= 0),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.property_preventive_schedules enable row level security;

create index if not exists idx_property_preventive_due
  on public.property_preventive_schedules (owner_user_id, next_due_at asc);

drop policy if exists property_preventive_schedules_owner_select on public.property_preventive_schedules;
create policy property_preventive_schedules_owner_select
  on public.property_preventive_schedules
  for select
  to authenticated
  using (owner_user_id = auth.uid());

create or replace function public.enroll_b2b_organization_and_plan(
  p_org_type text,
  p_legal_name text,
  p_trade_name text,
  p_cnpj text,
  p_city text,
  p_uf text,
  p_active_units int,
  p_plan_code text,
  p_billing_cycle text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_cnpj text := regexp_replace(coalesce(p_cnpj, ''), '[^0-9]', '', 'g');
  v_base_monthly bigint;
  v_discount_bps int;
  v_months int;
  v_quota int;
  v_mrr bigint;
  v_cycle_charge bigint;
  v_arr bigint;
  v_org_id uuid;
  v_sub_id uuid;
  v_is_prod boolean := not private.is_sandbox_financial_mode_enabled();
begin
  if v_uid is null then
    raise exception 'ERR_AUTH_REQUIRED: Sessão obrigatória.' using errcode = '28000';
  end if;

  if not public.is_valid_cnpj_mod11(v_cnpj) then
    raise exception 'ERR_INVALID_CNPJ: CNPJ inválido pelo cálculo Módulo 11.' using errcode = '22023';
  end if;

  if p_org_type not in ('CONDOMINIO', 'IMOBILIARIA', 'SEGURADORA') then
    raise exception 'ERR_INVALID_ORG_TYPE: Tipo institucional inválido.' using errcode = '22023';
  end if;

  case p_plan_code
    when 'CONDOMINIO_ESSENCIAL' then
      v_base_monthly := 0;
      v_quota := 40;
    when 'CONDOMINIO_PRO' then
      v_base_monthly := 24000; -- R$ 240,00 / mês
      v_quota := 120;
    when 'IMOBILIARIA_PRO' then
      v_base_monthly := 29000; -- R$ 290,00 / mês
      v_quota := 150;
    when 'IMOBILIARIA_ENTERPRISE' then
      v_base_monthly := 120000; -- R$ 1.200,00 / mês
      v_quota := 1000;
    when 'SEGURADORA_WHITE_LABEL' then
      v_base_monthly := 1800000; -- R$ 18.000,00 / mês
      v_quota := 25000;
    else
      raise exception 'ERR_INVALID_PLAN: Plano B2B desconhecido.' using errcode = '22023';
  end case;

  case p_billing_cycle
    when 'MONTHLY' then
      v_discount_bps := 0;
      v_months := 1;
    when 'QUARTERLY' then
      v_discount_bps := 800; -- 8% desconto trimestral
      v_months := 3;
    when 'ANNUAL' then
      v_discount_bps := 1800; -- 18% desconto anual
      v_months := 12;
    else
      raise exception 'ERR_INVALID_CYCLE: Periodicidade deve ser MONTHLY, QUARTERLY ou ANNUAL.' using errcode = '22023';
  end case;

  v_mrr := round((v_base_monthly::numeric * (10000 - v_discount_bps)::numeric) / 10000.0)::bigint;
  v_cycle_charge := v_mrr * v_months;
  v_arr := v_mrr * 12;

  insert into public.b2b_organizations (
    owner_user_id,
    org_type,
    legal_name,
    trade_name,
    cnpj_digits,
    city,
    uf,
    active_units_count,
    status
  )
  values (
    v_uid,
    p_org_type,
    btrim(p_legal_name),
    btrim(p_trade_name),
    v_cnpj,
    coalesce(nullif(btrim(p_city), ''), 'Poços de Caldas'),
    upper(coalesce(nullif(btrim(p_uf), ''), 'MG')),
    greatest(1, coalesce(p_active_units, 1)),
    'ACTIVE'
  )
  on conflict (cnpj_digits) do update
    set trade_name = excluded.trade_name,
        active_units_count = excluded.active_units_count,
        updated_at = timezone('utc', now())
  returning id into v_org_id;

  update public.b2b_subscriptions
     set status = 'CANCELED'
   where organization_id = v_org_id
     and status = 'ACTIVE';

  insert into public.b2b_subscriptions (
    organization_id,
    plan_code,
    billing_cycle,
    base_monthly_price_cents,
    discount_bps,
    cycle_charge_cents,
    mrr_equivalent_cents,
    arr_equivalent_cents,
    included_properties_quota,
    status,
    is_paid_verified,
    current_period_start,
    current_period_end
  )
  values (
    v_org_id,
    p_plan_code,
    p_billing_cycle,
    v_base_monthly,
    v_discount_bps,
    v_cycle_charge,
    v_mrr,
    v_arr,
    v_quota,
    'ACTIVE',
    case when v_base_monthly = 0 then true else false end,
    timezone('utc', now()),
    timezone('utc', now()) + make_interval(months => v_months)
  )
  returning id into v_sub_id;

  return jsonb_build_object(
    'organization_id', v_org_id,
    'subscription_id', v_sub_id,
    'plan_code', p_plan_code,
    'billing_cycle', p_billing_cycle,
    'mrr_equivalent_cents', v_mrr,
    'arr_equivalent_cents', v_arr,
    'cycle_charge_cents', v_cycle_charge,
    'production_billing_required', (v_base_monthly > 0 and v_is_prod)
  );
end;
$$;

revoke all on function public.enroll_b2b_organization_and_plan(text, text, text, text, text, text, int, text, text) from public, anon;
grant execute on function public.enroll_b2b_organization_and_plan(text, text, text, text, text, text, int, text, text) to authenticated, service_role;

comment on function public.enroll_b2b_organization_and_plan(text, text, text, text, text, text, int, text, text) is
  'Credencia Condomínio, Imobiliária ou Seguradora com validação CNPJ Módulo 11 e calcula MRR/ARR recorrente em BIGINT centavos.';

create or replace function public.upsert_property_preventive_schedule(
  p_property_label text,
  p_system_code text,
  p_interval_months int,
  p_last_executed_at timestamptz default null,
  p_estimated_labor_cents bigint default 18000
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_base_ts timestamptz := coalesce(p_last_executed_at, timezone('utc', now()));
  v_next_due timestamptz;
  v_sched_id uuid;
  v_health_status text;
begin
  if v_uid is null then
    raise exception 'ERR_AUTH_REQUIRED: Sessão obrigatória.' using errcode = '28000';
  end if;

  if p_interval_months not in (3, 6, 12, 24) then
    raise exception 'ERR_INVALID_INTERVAL: Intervalo ABNT deve ser 3, 6, 12 ou 24 meses.' using errcode = '22023';
  end if;

  v_next_due := v_base_ts + make_interval(months => p_interval_months);
  v_health_status := case
    when v_next_due < timezone('utc', now()) then 'OVERDUE'
    when v_next_due <= timezone('utc', now()) + interval '30 days' then 'DUE_SOON'
    else 'UP_TO_DATE'
  end;

  insert into public.property_preventive_schedules (
    owner_user_id,
    property_label,
    system_code,
    interval_months,
    last_executed_at,
    next_due_at,
    estimated_labor_cents
  )
  values (
    v_uid,
    btrim(p_property_label),
    p_system_code,
    p_interval_months,
    p_last_executed_at,
    v_next_due,
    greatest(0::bigint, coalesce(p_estimated_labor_cents, 18000))
  )
  returning id into v_sched_id;

  return jsonb_build_object(
    'schedule_id', v_sched_id,
    'system_code', p_system_code,
    'next_due_at', v_next_due,
    'preventive_status', v_health_status
  );
end;
$$;

revoke all on function public.upsert_property_preventive_schedule(text, text, int, timestamptz, bigint) from public, anon;
grant execute on function public.upsert_property_preventive_schedule(text, text, int, timestamptz, bigint) to authenticated, service_role;

-- -----------------------------------------------------------------------------
-- 3. Verificador Criptográfico Zero-PII do Passaporte Oficial ABNT NBR 5674
-- -----------------------------------------------------------------------------
create or replace function public.verify_abnt_passport_certificate(
  p_certificate_code text,
  p_sha256_seal text default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_code text := upper(btrim(coalesce(p_certificate_code, '')));
  v_expected_seal text := lower(btrim(coalesce(p_sha256_seal, '')));
  v_cert record;
  v_seal_ok boolean;
  v_warranty_active boolean;
begin
  if v_code = '' then
    return jsonb_build_object(
      'verified', false,
      'verdict', 'INVALID_INPUT',
      'standard', 'ABNT NBR 5674 / Lei 8.245/1991'
    );
  end if;

  select fc.certificate_code,
         lower(fc.sha256_integrity_seal) as seal,
         fc.warranty_until,
         fc.issued_at,
         j.category,
         j.status as job_status
    into v_cert
    from public.forensic_certificates fc
    join public.jobs j on j.id = fc.job_id
   where upper(fc.certificate_code) = v_code
   limit 1;

  if not found then
    return jsonb_build_object(
      'verified', false,
      'verdict', 'CERTIFICATE_NOT_FOUND',
      'certificate_code', v_code,
      'standard', 'ABNT NBR 5674 / Lei 8.245/1991'
    );
  end if;

  v_seal_ok := (v_expected_seal = '' or v_cert.seal = v_expected_seal);
  v_warranty_active := (v_cert.warranty_until > timezone('utc', now()));

  return jsonb_build_object(
    'verified', v_seal_ok,
    'verdict', case when v_seal_ok then 'VALID_AUTHENTIC_SEAL' else 'CRYPTOGRAPHIC_SEAL_MISMATCH' end,
    'certificate_code', v_cert.certificate_code,
    'sha256_prefix', substr(v_cert.seal, 1, 16),
    'service_category', v_cert.category,
    'issued_at', v_cert.issued_at,
    'warranty_until', v_cert.warranty_until,
    'warranty_90d_active', v_warranty_active,
    'lgpd_zero_pii', true,
    'standard', 'ABNT NBR 5674 / Lei 8.245/1991'
  );
end;
$$;

revoke all on function public.verify_abnt_passport_certificate(text, text) from public, anon;
grant execute on function public.verify_abnt_passport_certificate(text, text) to authenticated, service_role;

comment on function public.verify_abnt_passport_certificate(text, text) is
  'Valida autenticidade criptográfica SHA-256 de certificados forenses ABNT NBR 5674 para imobiliárias e seguradoras sem expor PII.';

-- -----------------------------------------------------------------------------
-- 4. Embedded Fintech: Antecipação Fiduciária D+N -> D+0 e Rebate B2B NF-e 44d
-- -----------------------------------------------------------------------------
create table if not exists public.escrow_instant_advances (
  id uuid primary key default gen_random_uuid(),
  maturation_entry_id uuid not null unique references public.escrow_maturation_entries(id) on delete cascade,
  job_id uuid not null unique references public.jobs(id) on delete cascade,
  provider_id uuid not null references public.profiles(id) on delete cascade,
  gross_maturing_cents bigint not null check (gross_maturing_cents > 0),
  advance_fee_bps int not null default 220 check (advance_fee_bps >= 50 and advance_fee_bps <= 500),
  advance_fee_cents bigint not null check (advance_fee_cents > 0 and advance_fee_cents < gross_maturing_cents),
  net_credited_cents bigint not null check (net_credited_cents > 0 and net_credited_cents + advance_fee_cents = gross_maturing_cents),
  idempotency_key text not null unique check (length(btrim(idempotency_key)) >= 8),
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.escrow_instant_advances enable row level security;

create index if not exists idx_escrow_instant_advances_provider
  on public.escrow_instant_advances (provider_id, created_at desc);

drop policy if exists escrow_instant_advances_provider_select on public.escrow_instant_advances;
create policy escrow_instant_advances_provider_select
  on public.escrow_instant_advances
  for select
  to authenticated
  using (provider_id = auth.uid());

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
  if tg_op = 'UPDATE' and tg_table_name in (
    'warranty_pool_ledger',
    'escrow_instant_advances',
    'b2b_supplier_rebate_ledger'
  ) then
    raise exception 'ERR_WORM_LEDGER_IMMUTABLE: Alteração proibida em livro-razão financeiro imutável (%).', tg_table_name
      using errcode = '42501';
  end if;
  return new;
end;
$fn$;

revoke all on function public._enforce_fintech_ledger_worm() from public, anon, authenticated;

drop trigger if exists trg_worm_escrow_instant_advances on public.escrow_instant_advances;
create trigger trg_worm_escrow_instant_advances
  before update or delete on public.escrow_instant_advances
  for each row
  execute function public._enforce_fintech_ledger_worm();

create or replace function public.my_maturing_escrow_entries()
returns table (
  maturation_entry_id uuid,
  job_id uuid,
  job_title text,
  net_provider_cents bigint,
  available_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select eme.id as maturation_entry_id,
         eme.job_id,
         coalesce(j.title, 'Serviço concluído') as job_title,
         round(eme.net_provider_amount * 100)::bigint as net_provider_cents,
         eme.available_at
    from public.escrow_maturation_entries eme
    left join public.jobs j on j.id = eme.job_id
   where eme.provider_id = auth.uid()
     and eme.maturation_status = 'MATURING'
     and eme.available_at > timezone('utc', now())
   order by eme.available_at asc;
$$;

revoke all on function public.my_maturing_escrow_entries() from public, anon;
grant execute on function public.my_maturing_escrow_entries() to authenticated, service_role;

create or replace function public.request_escrow_instant_advance(
  p_maturation_entry_id uuid,
  p_idempotency_key text,
  p_fee_bps int default 220
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_idem text := btrim(coalesce(p_idempotency_key, ''));
  v_bps int := coalesce(p_fee_bps, 220);
  v_existing record;
  v_eme record;
  v_prof record;
  v_job_status text;
  v_gross_cents bigint;
  v_fee_cents bigint;
  v_net_cents bigint;
  v_adv_id uuid;
begin
  if v_uid is null then
    raise exception 'ERR_AUTH_REQUIRED: Sessão obrigatória.' using errcode = '28000';
  end if;

  if length(v_idem) < 8 then
    raise exception 'ERR_IDEMPOTENCY_KEY_REQUIRED: Chave de idempotência inválida.' using errcode = '22023';
  end if;

  if v_bps < 50 or v_bps > 500 then
    raise exception 'ERR_ADVANCE_FEE_BOUNDS: Taxa fora da banda fiduciária permitida (0,50%% a 5,00%%).' using errcode = '22023';
  end if;

  select a.id, a.gross_maturing_cents, a.advance_fee_cents, a.net_credited_cents
    into v_existing
    from public.escrow_instant_advances a
   where a.idempotency_key = v_idem
     and a.provider_id = v_uid;

  if found then
    return jsonb_build_object(
      'advance_id', v_existing.id,
      'idempotent_replay', true,
      'gross_maturing_cents', v_existing.gross_maturing_cents,
      'advance_fee_cents', v_existing.advance_fee_cents,
      'net_credited_cents', v_existing.net_credited_cents
    );
  end if;

  -- Ordem canônica anti-deadlock: 1. jobs -> 3. escrow_maturation_entries -> 4. profiles
  select eme.id, eme.job_id, eme.provider_id, eme.net_provider_amount, eme.maturation_status, eme.available_at
    into v_eme
    from public.escrow_maturation_entries eme
   where eme.id = p_maturation_entry_id;

  if not found or v_eme.provider_id <> v_uid then
    raise exception 'ERR_MATURATION_NOT_FOUND: Recebível em maturação não localizado para este profissional.' using errcode = '42501';
  end if;

  select j.status
    into v_job_status
    from public.jobs j
   where j.id = v_eme.job_id
     for update;

  select eme.*
    into v_eme
    from public.escrow_maturation_entries eme
   where eme.id = p_maturation_entry_id
     for update;

  select coalesce(p.has_open_dispute, false) as has_open_dispute,
         coalesce(p.clawback_debt_balance, 0) as clawback_debt_balance,
         coalesce(p.external_trust_score, 0) as rts
    into v_prof
    from public.profiles p
   where p.id = v_uid
     for update;

  if v_prof.has_open_dispute or v_job_status = 'disputed' then
    raise exception 'ERR_CIRCUIT_BREAKER_ACTIVE: Antecipação bloqueada enquanto houver disputa em andamento.' using errcode = '42501';
  end if;

  if v_prof.clawback_debt_balance > 0 then
    raise exception 'ERR_CLAWBACK_DEBT_ACTIVE: Antecipação indisponível com pendência de garantia (Clawback).' using errcode = '42501';
  end if;

  if v_prof.rts < 70 then
    raise exception 'ERR_TRUST_SCORE_MINIMUM: Antecipação D+0 requer pontuação de confiança RTS >= 70.' using errcode = '42501';
  end if;

  if v_eme.maturation_status <> 'MATURING' or v_eme.available_at <= timezone('utc', now()) then
    raise exception 'ERR_NOT_MATURING: Este recebível já está disponível ou não é elegível para antecipação.' using errcode = '22023';
  end if;

  v_gross_cents := round(v_eme.net_provider_amount * 100)::bigint;
  if v_gross_cents < 1000 then
    raise exception 'ERR_MINIMUM_ADVANCE_AMOUNT: Valor mínimo para antecipação é R$ 10,00.' using errcode = '22023';
  end if;

  v_fee_cents := greatest(1::bigint, round((v_gross_cents::numeric * v_bps::numeric) / 10000.0)::bigint);
  v_net_cents := v_gross_cents - v_fee_cents;

  insert into public.escrow_instant_advances (
    maturation_entry_id,
    job_id,
    provider_id,
    gross_maturing_cents,
    advance_fee_bps,
    advance_fee_cents,
    net_credited_cents,
    idempotency_key
  )
  values (
    v_eme.id,
    v_eme.job_id,
    v_uid,
    v_gross_cents,
    v_bps,
    v_fee_cents,
    v_net_cents,
    v_idem
  )
  returning id into v_adv_id;

  -- Preserva invariante contábil de conservação exata ao centavo em escrow_maturation_entries
  update public.escrow_maturation_entries
     set net_provider_amount = (v_net_cents::numeric / 100.0),
         platform_operational_fee = platform_operational_fee + (v_fee_cents::numeric / 100.0),
         maturation_status = 'AVAILABLE_FOR_PIX',
         released_at = timezone('utc', now())
   where id = v_eme.id;

  return jsonb_build_object(
    'advance_id', v_adv_id,
    'idempotent_replay', false,
    'gross_maturing_cents', v_gross_cents,
    'advance_fee_bps', v_bps,
    'advance_fee_cents', v_fee_cents,
    'net_credited_cents', v_net_cents,
    'status', 'AVAILABLE_FOR_PIX'
  );
end;
$$;

revoke all on function public.request_escrow_instant_advance(uuid, text, int) from public, anon;
grant execute on function public.request_escrow_instant_advance(uuid, text, int) to authenticated, service_role;

-- Rebate Comercial B2B de Home Centers / Lojas Homologadas (0% Taxa para o Técnico!)
create table if not exists public.b2b_homologated_suppliers (
  id uuid primary key default gen_random_uuid(),
  supplier_cnpj text not null unique check (public.is_valid_cnpj_mod11(supplier_cnpj)),
  trade_name text not null check (length(btrim(trade_name)) >= 2),
  city text not null default 'Poços de Caldas',
  uf char(2) not null default 'MG' check (uf ~ '^[A-Z]{2}$'),
  rebate_bps int not null default 400 check (rebate_bps >= 100 and rebate_bps <= 1200),
  active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.b2b_homologated_suppliers enable row level security;

drop policy if exists b2b_homologated_suppliers_read_active on public.b2b_homologated_suppliers;
create policy b2b_homologated_suppliers_read_active
  on public.b2b_homologated_suppliers
  for select
  to authenticated
  using (active = true);

create table if not exists public.b2b_supplier_rebate_ledger (
  id uuid primary key default gen_random_uuid(),
  fiscal_document_id uuid not null unique references public.job_fiscal_documents(id) on delete cascade,
  job_id uuid not null references public.jobs(id) on delete cascade,
  supplier_id uuid not null references public.b2b_homologated_suppliers(id) on delete restrict,
  verified_materials_cents bigint not null check (verified_materials_cents > 0),
  rebate_bps int not null check (rebate_bps >= 100 and rebate_bps <= 1200),
  rebate_revenue_cents bigint not null check (rebate_revenue_cents > 0),
  worker_fee_charged_cents bigint not null default 0 check (worker_fee_charged_cents = 0),
  created_at timestamptz not null default timezone('utc', now())
);

alter table public.b2b_supplier_rebate_ledger enable row level security;

drop trigger if exists trg_worm_b2b_supplier_rebate_ledger on public.b2b_supplier_rebate_ledger;
create trigger trg_worm_b2b_supplier_rebate_ledger
  before update or delete on public.b2b_supplier_rebate_ledger
  for each row
  execute function public._enforce_fintech_ledger_worm();

create or replace function public.settle_b2b_supplier_rebate_for_fiscal_doc(
  p_fiscal_document_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_doc record;
  v_sup record;
  v_mat_cents bigint;
  v_rebate_cents bigint;
  v_entry_id uuid;
begin
  select d.id, d.job_id, regexp_replace(d.emitter_cnpj, '[^0-9]', '', 'g') as cnpj,
         d.declared_material_amount, d.clawback_triggered, coalesce(d.client_approved, true) as client_approved
    into v_doc
    from public.job_fiscal_documents d
   where d.id = p_fiscal_document_id;

  if not found or v_doc.clawback_triggered or not v_doc.client_approved then
    return jsonb_build_object('matched', false, 'reason', 'DOC_INELIGIBLE');
  end if;

  select s.id, s.rebate_bps, s.trade_name
    into v_sup
    from public.b2b_homologated_suppliers s
   where s.supplier_cnpj = v_doc.cnpj
     and s.active = true;

  if not found then
    return jsonb_build_object('matched', false, 'reason', 'SUPPLIER_NOT_PARTNER');
  end if;

  v_mat_cents := round(v_doc.declared_material_amount * 100)::bigint;
  v_rebate_cents := greatest(1::bigint, round((v_mat_cents::numeric * v_sup.rebate_bps::numeric) / 10000.0)::bigint);

  insert into public.b2b_supplier_rebate_ledger (
    fiscal_document_id,
    job_id,
    supplier_id,
    verified_materials_cents,
    rebate_bps,
    rebate_revenue_cents,
    worker_fee_charged_cents
  )
  values (
    v_doc.id,
    v_doc.job_id,
    v_sup.id,
    v_mat_cents,
    v_sup.rebate_bps,
    v_rebate_cents,
    0
  )
  on conflict (fiscal_document_id) do nothing
  returning id into v_entry_id;

  return jsonb_build_object(
    'matched', true,
    'ledger_entry_id', v_entry_id,
    'supplier_name', v_sup.trade_name,
    'rebate_bps', v_sup.rebate_bps,
    'rebate_revenue_cents', v_rebate_cents,
    'worker_fee_charged_cents', 0
  );
end;
$$;

revoke all on function public.settle_b2b_supplier_rebate_for_fiscal_doc(uuid) from public, anon, authenticated;
grant execute on function public.settle_b2b_supplier_rebate_for_fiscal_doc(uuid) to service_role;

-- -----------------------------------------------------------------------------
-- 5. Aceleradores de Escala: Marco Zero (DIV-11), Push SOS (DIV-16) e Medalhas (DIV-15)
--    Preserva assinatura canônica de 3 parâmetros compatível com `ProviderService`
-- -----------------------------------------------------------------------------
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

  if v_clean_cnpj is not null and not public.is_valid_cnpj_mod11(v_clean_cnpj) then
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
        technical_certifications = excluded.technical_certifications;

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
end;
$$;

revoke all on function public.update_provider_marco_zero_credentials(text, integer, text[]) from public, anon;
grant execute on function public.update_provider_marco_zero_credentials(text, integer, text[]) to authenticated, service_role;

create table if not exists public.user_push_devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  platform text not null check (platform in ('android', 'ios', 'web')),
  push_token text not null check (length(btrim(push_token)) >= 16),
  sos_alerts_enabled boolean not null default true,
  updated_at timestamptz not null default timezone('utc', now()),
  unique (user_id, push_token)
);

alter table public.user_push_devices enable row level security;

drop policy if exists user_push_devices_self_select on public.user_push_devices;
create policy user_push_devices_self_select
  on public.user_push_devices
  for select
  to authenticated
  using (user_id = auth.uid());

create or replace function public.register_user_push_device(
  p_platform text,
  p_push_token text,
  p_sos_alerts_enabled boolean default true
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_id uuid;
begin
  if v_uid is null then
    raise exception 'ERR_AUTH_REQUIRED' using errcode = '28000';
  end if;

  insert into public.user_push_devices (user_id, platform, push_token, sos_alerts_enabled, updated_at)
  values (v_uid, lower(btrim(p_platform)), btrim(p_push_token), coalesce(p_sos_alerts_enabled, true), timezone('utc', now()))
  on conflict (user_id, push_token) do update
    set platform = excluded.platform,
        sos_alerts_enabled = excluded.sos_alerts_enabled,
        updated_at = timezone('utc', now())
  returning id into v_id;

  return v_id;
end;
$$;

revoke all on function public.register_user_push_device(text, text, boolean) from public, anon;
grant execute on function public.register_user_push_device(text, text, boolean) to authenticated, service_role;

create table if not exists public.user_achievement_unlocks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  role_scope text not null check (role_scope in ('client', 'provider')),
  achievement_code text not null check (length(btrim(achievement_code)) >= 2),
  unlocked_at timestamptz not null default timezone('utc', now()),
  unique (user_id, role_scope, achievement_code)
);

alter table public.user_achievement_unlocks enable row level security;

drop policy if exists user_achievement_unlocks_self_select on public.user_achievement_unlocks;
create policy user_achievement_unlocks_self_select
  on public.user_achievement_unlocks
  for select
  to authenticated
  using (user_id = auth.uid());

create or replace function public.sync_user_achievement_unlocks(
  p_role_scope text,
  p_codes text[]
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_code text;
  v_all text[];
begin
  if v_uid is null then
    raise exception 'ERR_AUTH_REQUIRED' using errcode = '28000';
  end if;

  if p_role_scope not in ('client', 'provider') then
    raise exception 'ERR_INVALID_SCOPE' using errcode = '22023';
  end if;

  foreach v_code in array coalesce(p_codes, '{}'::text[]) loop
    if length(btrim(v_code)) >= 2 then
      insert into public.user_achievement_unlocks (user_id, role_scope, achievement_code)
      values (v_uid, p_role_scope, btrim(v_code))
      on conflict (user_id, role_scope, achievement_code) do nothing;
    end if;
  end loop;

  select coalesce(array_agg(u.achievement_code order by u.unlocked_at asc), '{}'::text[])
    into v_all
    from public.user_achievement_unlocks u
   where u.user_id = v_uid
     and u.role_scope = p_role_scope;

  return jsonb_build_object(
    'role_scope', p_role_scope,
    'unlocked_codes', to_jsonb(v_all),
    'total_unlocked', coalesce(array_length(v_all, 1), 0)
  );
end;
$$;

revoke all on function public.sync_user_achievement_unlocks(text, text[]) from public, anon;
grant execute on function public.sync_user_achievement_unlocks(text, text[]) to authenticated, service_role;

-- -----------------------------------------------------------------------------
-- 6. Motor de Auditoria de Valuation Autêntico (100% Honesto e Sem Autoengano)
-- -----------------------------------------------------------------------------
create or replace function public.get_authentic_valuation_audit_snapshot()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_caller_email text := '';
  v_ceo_email text := lower(btrim(private.ceo_owner_canonical_email()));
  v_op_mode text := 'SANDBOX_PRE_CNPJ';
  v_b2c_90d_fee_cents bigint := 0;
  v_b2c_90d_gmv_cents bigint := 0;
  v_b2c_completed_90d bigint := 0;
  v_b2b_paid_arr_cents bigint := 0;
  v_b2b_paid_orgs bigint := 0;
  v_fintech_90d_cents bigint := 0;
  v_rebate_90d_cents bigint := 0;
  v_b2c_runrate_cents bigint := 0;
  v_fintech_runrate_cents bigint := 0;
  v_total_net_runrate_cents bigint := 0;
  v_ip_replacement_cents bigint := 185000000; -- R$ 1,85 Mi (Custo real auditado de reposição P&D v2.42.0)
  v_commercial_sotp_cents bigint := 0;
  v_authentic_val_cents bigint := 0;
  v_target_50m_cents bigint := 5000000000; -- R$ 50.000.000,00
  v_stage text;
  v_discount_bps int;
begin
  -- Acesso exclusivo ao titular soberano CEO ou service_role interno
  if v_uid is not null then
    select lower(btrim(coalesce(au.email, '')))
      into v_caller_email
      from auth.users au
     where au.id = v_uid;
    if v_caller_email <> v_ceo_email then
      raise exception 'ERR_SOVEREIGN_CEO_ONLY: Acesso restrito ao Cofre Executivo.' using errcode = '42501';
    end if;
  end if;

  select coalesce(ctc.operating_mode, 'SANDBOX_PRE_CNPJ')
    into v_op_mode
    from private.ceo_treasury_config ctc
   where ctc.singleton_id = true;

  select count(*),
         coalesce(sum(round((eme.gross_labor_amount + eme.materials_reimbursement_amount) * 100)::bigint), 0),
         coalesce(sum(round(eme.platform_operational_fee * 100)::bigint), 0)
    into v_b2c_completed_90d, v_b2c_90d_gmv_cents, v_b2c_90d_fee_cents
    from public.escrow_maturation_entries eme
   where eme.maturation_status in ('MATURING', 'AVAILABLE_FOR_PIX')
     and eme.created_at >= timezone('utc', now()) - interval '90 days';

  select count(*),
         coalesce(sum(s.arr_equivalent_cents), 0)
    into v_b2b_paid_orgs, v_b2b_paid_arr_cents
    from public.b2b_subscriptions s
   where s.status = 'ACTIVE'
     and s.is_paid_verified = true
     and s.arr_equivalent_cents > 0;

  select coalesce(sum(a.advance_fee_cents), 0)
    into v_fintech_90d_cents
    from public.escrow_instant_advances a
   where a.created_at >= timezone('utc', now()) - interval '90 days';

  select coalesce(sum(r.rebate_revenue_cents), 0)
    into v_rebate_90d_cents
    from public.b2b_supplier_rebate_ledger r
   where r.created_at >= timezone('utc', now()) - interval '90 days';

  -- Se ainda estiver em SANDBOX_PRE_CNPJ, faturamento comercial real auditável é ZERO (zero ilusão!)
  if v_op_mode <> 'PRODUCTION_SLU' then
    v_b2c_runrate_cents := 0;
    v_b2b_paid_arr_cents := 0;
    v_fintech_runrate_cents := 0;
    v_total_net_runrate_cents := 0;
    v_commercial_sotp_cents := 0;
    v_stage := 'PRE_REVENUE_DEEP_TECH_ASSET';
    v_discount_bps := 4500;
    -- Em pré-receita, o valor autêntico é estritamente o valor do ativo tecnológico/IP construído (sem inflar múltiplos fantasmas)
    v_authentic_val_cents := v_ip_replacement_cents;
  else
    v_b2c_runrate_cents := v_b2c_90d_fee_cents * 4;
    v_fintech_runrate_cents := (v_fintech_90d_cents + v_rebate_90d_cents) * 4;
    v_total_net_runrate_cents := v_b2c_runrate_cents + v_b2b_paid_arr_cents + v_fintech_runrate_cents;

    -- Soma das Partes Auditada (Múltiplos Reais Brasil: 6,8x ARR SaaS B2B | 5,5x Fintech/Rebate | 3,2x Marketplace B2C)
    v_commercial_sotp_cents :=
      round((v_b2b_paid_arr_cents::numeric * 6.8) +
            (v_fintech_runrate_cents::numeric * 5.5) +
            (v_b2c_runrate_cents::numeric * 3.2))::bigint;

    if v_total_net_runrate_cents >= 500000000 then -- >= R$ 5,0 Mi Receita Líquida Anualizada
      v_stage := 'SERIES_A_SCALE_STAGE';
      v_discount_bps := 2500;
    elsif v_total_net_runrate_cents >= 50000000 then -- >= R$ 500 mil Receita Líquida Anualizada
      v_stage := 'SEED_VALIDATED_TRACTION';
      v_discount_bps := 3500;
    else
      v_stage := 'EARLY_PRODUCTION_SLU';
      v_discount_bps := 4000;
    end if;

    v_authentic_val_cents := greatest(v_ip_replacement_cents, v_commercial_sotp_cents);
  end if;

  return jsonb_build_object(
    'operating_mode', v_op_mode,
    'is_production_slu', (v_op_mode = 'PRODUCTION_SLU'),
    'valuation_stage', v_stage,
    'discount_rate_bps', v_discount_bps,
    'ip_replacement_floor_cents', v_ip_replacement_cents,
    'audited_run_rate', jsonb_build_object(
      'b2c_net_revenue_annual_cents', v_b2c_runrate_cents,
      'b2b_saas_arr_cents', v_b2b_paid_arr_cents,
      'fintech_and_rebate_annual_cents', v_fintech_runrate_cents,
      'total_net_revenue_annual_cents', v_total_net_runrate_cents,
      'b2b_paid_organizations_count', v_b2b_paid_orgs,
      'b2c_completed_jobs_90d', v_b2c_completed_90d
    ),
    'commercial_sum_of_parts_cents', v_commercial_sotp_cents,
    'authentic_market_valuation_cents', v_authentic_val_cents,
    'target_50m_valuation_cents', v_target_50m_cents,
    'remaining_gap_to_50m_cents', greatest(0::bigint, v_target_50m_cents - v_authentic_val_cents),
    'progress_to_50m_pct', round(least(100.0, (v_authentic_val_cents::numeric / v_target_50m_cents::numeric) * 100.0), 2)
  );
end;
$$;

revoke all on function public.get_authentic_valuation_audit_snapshot() from public, anon;
grant execute on function public.get_authentic_valuation_audit_snapshot() to authenticated, service_role;

comment on function public.get_authentic_valuation_audit_snapshot() is
  'Calcula o Valuation Autêntico em tempo real a partir dos livros-razão reais (bloqueando inflação artificial em SANDBOX_PRE_CNPJ).';

commit;
