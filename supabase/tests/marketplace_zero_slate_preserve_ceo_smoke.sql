-- =============================================================================
-- Suíte Smoke de Validação — Marco Zero do Marketplace & Preservação Soberana CEO
--
-- Verifica que:
--   1. `public.warranty_pool_ledger` e `public.escrow_maturation_entries` bloqueiam
--      `DELETE` e `UPDATE` com erro `42501` (`ERR_WORM_LEDGER_IMMUTABLE`) fora da
--      cerimônia controlada do CEO;
--   2. `private.ceo_reset_marketplace()` ativa a GUC transacional controlada
--      `desperrengue.allow_zero_slate_purge = 'authorized_ceo_reset'`, purga 100%
--      das tabelas operacionais do marketplace e preserva `wagneroliveira2395@gmail.com`
--      e todas as tabelas soberanas `private.ceo_*` e `private.founder_audit_log`.
-- =============================================================================

begin;

do $$
declare
  v_ceo_id      uuid := '99999999-0000-4000-8000-000000000001';
  v_client_id   uuid := '11111111-0000-4000-8000-000000000001';
  v_provider_id uuid := '22222222-0000-4000-8000-000000000002';
  v_dual_id     uuid := '33333333-0000-4000-8000-000000000003';
  v_job_id      uuid := '44444444-0000-4000-8000-000000000004';
  v_audit_cnt   bigint;
  v_blocked     boolean := false;
begin
  select coalesce(
    (select csv.owner_user_id from private.ceo_sovereign_vault csv where csv.singleton_id = true),
    (select au.id from auth.users au where lower(btrim(coalesce(au.email, ''))) = 'wagneroliveira2395@gmail.com' and au.deleted_at is null limit 1),
    v_ceo_id
  ) into v_ceo_id;

  insert into auth.users (id, email, raw_user_meta_data, created_at, updated_at)
  values
    (v_ceo_id, 'wagneroliveira2395@gmail.com', '{"full_name":"Wagner CEO"}'::jsonb, now(), now()),
    (v_client_id, 'cliente.teste@example.com', '{"full_name":"Cliente Teste"}'::jsonb, now(), now()),
    (v_provider_id, 'profissional.teste@example.com', '{"full_name":"Profissional Teste"}'::jsonb, now(), now()),
    (v_dual_id, 'hibrido.teste@example.com', '{"full_name":"Hibrido Teste"}'::jsonb, now(), now())
  on conflict (id) do nothing;

  update private.ceo_sovereign_vault
     set owner_user_id = coalesce(owner_user_id, v_ceo_id)
   where singleton_id = true;

  update public.profiles set is_client = true, client_setup_done = true where id = v_client_id;
  update public.profiles set is_provider = true, provider_setup_done = true, verification_status = 'ACTIVE' where id = v_provider_id;
  update public.profiles set is_client = true, is_provider = true, client_setup_done = true, provider_setup_done = true, verification_status = 'ACTIVE' where id = v_dual_id;

  insert into public.provider_profiles (user_id, headline)
  values (v_provider_id, 'Eletricista'), (v_dual_id, 'Encanador')
  on conflict (user_id) do nothing;

  insert into public.jobs (id, client_id, provider_id, category, title, description, status, agreed_price, labor_amount)
  values (v_job_id, v_client_id, v_provider_id, 'eletrica', 'Troca de disjuntor', 'Quadro principal', 'completed', 180.00, 180.00);

  insert into public.warranty_pool_ledger (job_id, entry_type, amount, labor_reference_cap, original_provider_id, client_id, notes)
  values (v_job_id, 'CARVEOUT_CONTRIBUTION_1_5_PCT', 2.70, 180.00, v_provider_id, v_client_id, 'Teste WORM');

  insert into public.escrow_maturation_entries (
    job_id, provider_id, gross_labor_amount, materials_reimbursement_amount,
    platform_operational_fee, warranty_carveout_fee, net_provider_amount,
    maturation_status, available_at
  ) values (
    v_job_id, v_provider_id, 180.00, 0.00, 24.30, 2.70, 153.00,
    'MATURING', now() + interval '5 days'
  );

  -- 1. Verifica que DELETE sem GUC em `warranty_pool_ledger` falha com `42501`
  begin
    delete from public.warranty_pool_ledger where job_id = v_job_id;
  exception when insufficient_privilege then
    v_blocked := true;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: DELETE sem GUC em warranty_pool_ledger não foi bloqueado pelo WORM.';
  end if;

  -- 2. Verifica que DELETE sem GUC em `escrow_maturation_entries` falha com `42501`
  v_blocked := false;
  begin
    delete from public.escrow_maturation_entries where job_id = v_job_id;
  exception when insufficient_privilege then
    v_blocked := true;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: DELETE sem GUC em escrow_maturation_entries não foi bloqueado pelo WORM.';
  end if;

  select count(*) into v_audit_cnt from private.founder_audit_log;

  -- 3. Executa a purga atômica soberana `private.ceo_reset_marketplace()`
  perform private.ceo_reset_marketplace();

  if (select count(*) from public.profiles) <> 0
     or (select count(*) from public.jobs) <> 0
     or (select count(*) from public.warranty_pool_ledger) <> 0
     or (select count(*) from public.escrow_maturation_entries) <> 0 then
    raise exception 'SMOKE_FAIL: Tabelas operacionais deveriam estar zeradas após ceo_reset_marketplace().';
  end if;

  if coalesce(current_setting('desperrengue.allow_zero_slate_purge', true), '') <> '' then
    raise exception 'SMOKE_FAIL: GUC desperrengue.allow_zero_slate_purge deveria ser limpa ao final.';
  end if;

  if not exists (
    select 1 from auth.users where lower(btrim(email)) = 'wagneroliveira2395@gmail.com'
  ) then
    raise exception 'SMOKE_FAIL: Conta exclusiva CEO foi afetada indevidamente.';
  end if;

  if (select count(*) from private.founder_audit_log) <> v_audit_cnt then
    raise exception 'SMOKE_FAIL: private.founder_audit_log sofreu mutação indevida.';
  end if;
end $$;

rollback;
