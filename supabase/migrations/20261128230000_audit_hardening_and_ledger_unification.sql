-- =============================================================================
-- Migration: 20261128230000_audit_hardening_and_ledger_unification.sql
-- Descrição:
--   1. Unificação do Ledger de Carteira (`_wallet_of` + `request_withdrawal`):
--      - Respeita a janela de maturação (`escrow_maturation_entries`: D+2/D+5/D+7)
--        usando as colunas reais (`net_provider_amount`, `maturation_status`),
--        eliminando dupla contagem em `escrow_held`;
--      - Desconta eventual `clawback_debt_balance` do saldo disponível e retido;
--      - Aplica Circuit Breaker Preventivo (`has_open_dispute`) e Trava
--        Same-Holder PIX (`cpf_hash`) diretamente na RPC `request_withdrawal`.
--   2. Blindagem de RLS de Avaliações Cegas (`public.reviews`):
--      - Remove a policy legada permissiva `"reviews_select"` (`USING (true)`)
--        para que prevaleça exclusivamente `"reviews_select_blind"` (14 dias ou
--        avaliação mútua concluída).
--   3. Revogação de RPCs legadas de bypass de PIN e auto-aprovação mock de KYC:
--      - Revoga `EXECUTE` de `authenticated` em `provider_finish_job(uuid)`,
--        `client_approve_job(uuid)` e `process_mock_kyc_approvals()`;
--      - Remove o agendamento `kyc-mock-approval` do `pg_cron` (se presente) e
--        agenda `process_autonomous_escrow_and_mediation_queues()` a cada 10 min.
--   4. Imutabilidade WORM nos livros-razão reais `public.warranty_pool_ledger` e
--      `public.escrow_maturation_entries`, permitindo purga exclusivamente sob a
--      GUC transacional controlada `desperrengue.allow_zero_slate_purge`.
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- 1. Avaliações Cegas (Double-Blind Reviews): remove policy legada permissiva
-- -----------------------------------------------------------------------------
drop policy if exists "reviews_select" on public.reviews;

-- -----------------------------------------------------------------------------
-- 2. Revogação de RPCs legadas que contornavam PIN de 4 dígitos ou KYC real
-- -----------------------------------------------------------------------------
revoke all on function public.provider_finish_job(uuid) from public, anon, authenticated;
revoke all on function public.client_approve_job(uuid) from public, anon, authenticated;
revoke all on function public.process_mock_kyc_approvals() from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- 3. Agendamento pg_cron: desativa mock de 40s e ativa fila autônoma de Escrow
-- -----------------------------------------------------------------------------
do $cron$
begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    begin
      perform cron.unschedule('kyc-mock-approval');
    exception when others then
      null;
    end;

    begin
      perform cron.schedule(
        'autonomous-escrow-mediation-queues',
        '*/10 * * * *',
        'select public.process_autonomous_escrow_and_mediation_queues();'
      );
    exception when others then
      null;
    end;
  end if;
exception when others then
  null;
end;
$cron$;

-- -----------------------------------------------------------------------------
-- 4. Unificação do Ledger (`_wallet_of` + `request_withdrawal`)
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
  v_key_hash   text;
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

  if p_key_type = 'cpf' and v_cpf_hash is not null and btrim(v_cpf_hash) <> '' then
    v_key_digits := regexp_replace(v_key, '\D', '', 'g');
    v_key_hash := encode(
      extensions.digest('DSP-CPF-PEPPER-2026:' || v_key_digits, 'sha256'),
      'hex'
    );
    if lower(v_key_hash) <> lower(btrim(v_cpf_hash)) then
      raise exception 'ERR_PIX_SAME_HOLDER_MISMATCH: A chave PIX CPF deve pertencer ao mesmo titular validado no KYC.'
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

  insert into public.withdrawals (provider_id, amount, pix_key_type, pix_key_hint)
  values (v_uid, round(p_amount, 2), p_key_type, v_hint)
  returning id into v_id;

  return v_id;
end;
$fn$;

revoke all on function public.request_withdrawal(numeric, text, text, boolean) from public, anon;
grant execute on function public.request_withdrawal(numeric, text, text, boolean) to authenticated;

-- -----------------------------------------------------------------------------
-- 5. Imutabilidade WORM para `public.warranty_pool_ledger` e `public.escrow_maturation_entries`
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

-- -----------------------------------------------------------------------------
-- 6. Helper imutável `public.category_matches` para despacho emergencial aberto
-- -----------------------------------------------------------------------------
create or replace function public.category_matches(
  p_category text,
  p_specialties text[]
)
returns boolean
language sql
immutable
parallel safe
set search_path = public
as $fn$
  select public.norm_tag(p_category) <> ''
     and public.norm_tags(coalesce(p_specialties, '{}'::text[])) @> array[public.norm_tag(p_category)];
$fn$;

revoke all on function public.category_matches(text, text[]) from public, anon;
grant execute on function public.category_matches(text, text[]) to authenticated, service_role;

commit;
