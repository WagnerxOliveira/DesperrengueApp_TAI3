-- =============================================================================
-- Suíte Smoke PostgreSQL 17 — SaaS B2B ABNT NBR 5674, Verificador Zero-PII,
-- Antecipação Fiduciária D+0 (Conservação de Centavos & WORM), Rebate B2B NF-e
-- e Auditoria de Valuation com Autenticidade Verdadeira (`v2.42.0`)
-- =============================================================================

begin;

do $$
declare
  v_ceo_id      uuid := '99999999-0000-4000-8000-000000000001';
  v_client_id   uuid := '77770000-0000-4000-8000-000000000001';
  v_provider_id uuid := '77770000-0000-4000-8000-000000000002';
  v_b2b_id      uuid := '77770000-0000-4000-8000-000000000003';
  v_job_id      uuid := '77770000-0000-4000-8000-000000000010';
  v_eme_id      uuid;
  v_doc_id      uuid;
  v_sup_id      uuid;
  v_res         jsonb;
  v_blocked     boolean := false;
begin
  -- 1. Validação CNPJ Módulo 11
  if not public.is_valid_cnpj_mod11('11.222.333/0001-81') then
    raise exception 'SMOKE_FAIL: CNPJ Módulo 11 válido rejeitado.';
  end if;
  if public.is_valid_cnpj_mod11('11.222.333/0001-82') or public.is_valid_cnpj_mod11('00000000000000') then
    raise exception 'SMOKE_FAIL: CNPJ inválido aceito indevidamente.';
  end if;

  select coalesce(
    (select csv.owner_user_id from private.ceo_sovereign_vault csv where csv.singleton_id = true),
    (select au.id from auth.users au where lower(btrim(coalesce(au.email, ''))) = 'wagneroliveira2395@gmail.com' and au.deleted_at is null limit 1),
    v_ceo_id
  ) into v_ceo_id;

  insert into auth.users (id, email, raw_user_meta_data, created_at, updated_at)
  values
    (v_ceo_id, 'wagneroliveira2395@gmail.com', '{"full_name":"Wagner CEO"}'::jsonb, now(), now()),
    (v_client_id, 'cliente.b2b.smoke@example.com', '{"full_name":"Cliente Smoke"}'::jsonb, now(), now()),
    (v_provider_id, 'prestador.d0.smoke@example.com', '{"full_name":"Prestador D0"}'::jsonb, now(), now()),
    (v_b2b_id, 'sindico.b2b.smoke@example.com', '{"full_name":"Sindico Condominio"}'::jsonb, now(), now())
  on conflict (id) do nothing;

  update public.profiles
     set is_client = true,
         client_setup_done = true
   where id = v_client_id;

  update public.profiles
     set is_provider = true,
         provider_setup_done = true,
         verification_status = 'ACTIVE',
         external_trust_score = 86.0,
         has_open_dispute = false,
         clawback_debt_balance = 0
   where id = v_provider_id;

  insert into public.provider_profiles (user_id, headline)
  values (v_provider_id, 'Eletricista NR-10')
  on conflict (user_id) do nothing;

  -- 2. SaaS B2B Recorrente (Adesão Anual -18% em centavos exatos)
  perform set_config('request.jwt.claim.sub', v_b2b_id::text, true);
  v_res := public.enroll_b2b_organization_and_plan(
    '11.222.333/0001-81',
    'Condominio Residencial Serra da Mantiqueira',
    'Condominio Mantiqueira',
    'CONDOMINIO',
    'financeiro@condominiomantiqueira.com.br',
    'CONDOMINIO_ESSENCIAL',
    'ANNUAL',
    'Poços de Caldas',
    'MG'
  );
  if (v_res ->> 'mrr_cents')::bigint <> 40180 or (v_res ->> 'arr_equivalent_cents')::bigint <> 482160 then
    raise exception 'SMOKE_FAIL: Cálculo MRR/ARR B2B incorreto: %', v_res;
  end if;

  -- 3. Cronograma Preventivo ABNT NBR 5674
  perform set_config('request.jwt.claim.sub', v_client_id::text, true);
  v_res := public.upsert_property_preventive_schedule(
    'Apto 402 — Poços de Caldas',
    'ELETRICA_QUADRO_DR',
    12,
    now(),
    22000
  );
  if (v_res ->> 'preventive_status') <> 'ON_SCHEDULE' then
    raise exception 'SMOKE_FAIL: Cronograma preventivo ABNT deveria estar ON_SCHEDULE: %', v_res;
  end if;

  -- 4. Verificador Criptográfico Zero-PII do Certificado Forense ABNT NBR 5674
  insert into public.jobs (id, client_id, provider_id, category, title, description, status, agreed_price, labor_amount)
  values (v_job_id, v_client_id, v_provider_id, 'eletrica', 'Revisao Quadro DR', 'Inspecao ABNT', 'completed', 200.00, 200.00);

  insert into public.forensic_certificates (
    certificate_code, job_id, client_id, provider_id, sha256_integrity_seal,
    checkin_phash, checkout_phash, warranty_until
  ) values (
    'CERT-SMOKE-ABNT-001',
    v_job_id,
    v_client_id,
    v_provider_id,
    'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90',
    1001,
    9009,
    now() + interval '90 days'
  );

  v_res := public.verify_abnt_passport_certificate(
    'CERT-SMOKE-ABNT-001',
    'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90'
  );
  if (v_res ->> 'verified')::boolean is not true or (v_res ->> 'lgpd_zero_pii')::boolean is not true then
    raise exception 'SMOKE_FAIL: Verificador Zero-PII ABNT falhou: %', v_res;
  end if;

  -- 5. Antecipação Fiduciária D+N -> D+0 (220 bps = 2,20%) & Imutabilidade WORM
  insert into public.escrow_maturation_entries (
    job_id, provider_id, gross_labor_amount, materials_reimbursement_amount,
    platform_operational_fee, warranty_carveout_fee, net_provider_amount,
    maturation_status, available_at
  ) values (
    v_job_id, v_provider_id, 200.00, 0.00, 27.00, 3.00, 170.00,
    'MATURING', now() + interval '5 days'
  ) returning id into v_eme_id;

  perform set_config('request.jwt.claim.sub', v_provider_id::text, true);
  v_res := public.request_escrow_instant_advance(v_eme_id, 'idem-adv-smoke-0001', 220);
  if (v_res ->> 'gross_maturing_cents')::bigint <> 17000
     or (v_res ->> 'advance_fee_cents')::bigint <> 374
     or (v_res ->> 'net_credited_cents')::bigint <> 16626 then
    raise exception 'SMOKE_FAIL: Conservação de centavos na antecipação D+0 falhou: %', v_res;
  end if;

  -- Prova WORM: UPDATE e DELETE proibidos em `escrow_instant_advances`
  begin
    update public.escrow_instant_advances set advance_fee_cents = 0 where maturation_entry_id = v_eme_id;
  exception when insufficient_privilege then
    v_blocked := true;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: UPDATE em escrow_instant_advances deveria ser bloqueado pelo WORM.';
  end if;

  -- 6. Rebate B2B NF-e 44 dígitos (0% cobrado do trabalhador)
  insert into public.b2b_homologated_suppliers (cnpj_digits, legal_name, trade_name, rebate_bps)
  values ('11222333000181', 'Distribuidora Eletrica Sul MG Ltda', 'Sul MG Eletrica', 400)
  returning id into v_sup_id;

  insert into public.job_fiscal_documents (
    job_id, provider_id, fiscal_document_mode, capture_channel, access_key_44,
    emitter_cnpj, receipt_number, declared_material_amount, receipt_photo_phash, client_approved
  ) values (
    v_job_id, v_provider_id, 'NFCE_65', 'QR_CODE', '31261211222333000181650010000123451000123450',
    '11222333000181', '000012345', 500.00, 77777, true
  ) returning id into v_doc_id;

  v_res := public.settle_b2b_supplier_rebate_for_fiscal_doc(v_doc_id);
  if (v_res ->> 'matched')::boolean is not true
     or (v_res ->> 'rebate_revenue_cents')::bigint <> 2000
     or (v_res ->> 'worker_fee_charged_cents')::bigint <> 0 then
    raise exception 'SMOKE_FAIL: Liquidação Rebate B2B NF-e falhou: %', v_res;
  end if;

  -- 7. Auditoria de Valuation Autêntico (SANDBOX_PRE_CNPJ -> Zero Autoengano = R$ 1,85 Mi)
  perform set_config('request.jwt.claim.sub', v_ceo_id::text, true);
  update private.ceo_treasury_config set operating_mode = 'SANDBOX_PRE_CNPJ' where singleton_id = true;

  v_res := public.get_authentic_valuation_audit_snapshot();
  if (v_res ->> 'is_production_slu')::boolean is not false
     or (v_res -> 'audited_run_rate' ->> 'total_net_revenue_annual_cents')::bigint <> 0
     or (v_res ->> 'authentic_market_valuation_cents')::bigint <> 185000000 then
    raise exception 'SMOKE_FAIL: SANDBOX_PRE_CNPJ deveria bloquear inflação e retornar estritamente 185000000: %', v_res;
  end if;
end $$;

rollback;
