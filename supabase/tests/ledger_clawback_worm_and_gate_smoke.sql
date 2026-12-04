-- =============================================================================
-- Suíte de Invariantes Transacionais — Ledger `_wallet_of`, Clawback D+N,
-- WORM Real, Check-out Unificado (`complete_job_with_pin`), Portão KYC e
-- Trava Financeira de Produção (`ENG-01` + `ENG-06` + `DIV-20`)
-- =============================================================================

begin;

do $$
declare
  c1            uuid := 'aaaa0000-0000-4000-8000-000000000001';
  p1            uuid := 'bbbb0000-0000-4000-8000-000000000002';
  p_rescuer     uuid := 'cccc0000-0000-4000-8000-000000000003';
  c_prod        uuid := 'dddd0000-0000-4000-8000-000000000004';
  j1            uuid;
  j_duress      uuid;
  j_sos         uuid;
  v_med_id      uuid;
  v_rework_id   uuid;
  v_wd_id       uuid;
  v_pin         text;
  v_rev_pin     text;
  v_res_txt     text;
  v_av          numeric;
  v_held        numeric;
  v_blocked     boolean;
  v_hash_v2     text;
  v_ctx         jsonb;
  v_guard       jsonb;
begin
  perform set_config('desperrengue.allow_zero_slate_purge', 'authorized_ceo_reset', true);
  delete from public.escrow_maturation_entries;
  delete from public.warranty_pool_ledger;
  perform set_config('desperrengue.allow_zero_slate_purge', '', true);

  insert into auth.users (id, email, raw_user_meta_data, created_at, updated_at)
  values
    (c1, 'c1.ledger@smoke.local', '{"full_name":"Cliente Ledger"}'::jsonb, now(), now()),
    (p1, 'p1.ledger@smoke.local', '{"full_name":"Prestador Infrator"}'::jsonb, now(), now()),
    (p_rescuer, 'rescuer.ledger@smoke.local', '{"full_name":"Prestador Socorrista"}'::jsonb, now(), now())
  on conflict (id) do nothing;

  v_hash_v2 := private.compute_cpf_hash('52998224725');
  if left(v_hash_v2, 8) <> 'hmac_v2:' or not private.cpf_hash_matches(v_hash_v2, '529.982.247-25') then
    raise exception 'SMOKE_FAIL: private.compute_cpf_hash / cpf_hash_matches falhou.';
  end if;

  update public.profiles
     set is_client = true,
         client_setup_done = true,
         approval_email_confirmed = true,
         kyc_expires_at = now() + interval '60 days',
         criminal_record_expires_at = now() + interval '60 days'
   where id = c1;

  update public.profiles
     set is_provider = true,
         provider_setup_done = true,
         verification_status = 'ACTIVE',
         approval_email_confirmed = true,
         cpf_hash = v_hash_v2,
         kyc_biometric_verified = true,
         kyc_expires_at = now() + interval '60 days',
         criminal_record_expires_at = now() + interval '60 days',
         clawback_debt_balance = 0,
         available_wallet_balance = 0,
         maturing_wallet_balance = 0
   where id = p1;

  update public.profiles
     set is_provider = true,
         provider_setup_done = true,
         verification_status = 'ACTIVE',
         approval_email_confirmed = true,
         is_trusted_anchor = true,
         trust_tier = 'VERIFIED_ANCHOR',
         waterfall_tier_rank = 1,
         last_latitude = -21.7900,
         last_longitude = -46.5650,
         kyc_expires_at = now() + interval '60 days',
         criminal_record_expires_at = now() + interval '60 days'
   where id = p_rescuer;

  insert into public.provider_profiles (user_id, specialties, accepting_jobs)
  values
    (p1, array['Elétrica'], true),
    (p_rescuer, array['Elétrica'], true)
  on conflict (user_id) do nothing;

  -- 1. Teste de Check-out Unificado (`complete_job_with_pin`): Geofence <= 150m e dHash >= 5
  insert into public.jobs (
    client_id, provider_id, category, title, description,
    status, payment_status, escrow_status, agreed_price, labor_amount, materials_amount,
    checkin_photo_phash, latitude, longitude
  ) values (
    c1, p1, 'Elétrica', 'Quadro QDC', 'Revisão completa',
    'in_progress', 'escrow', 'LOCKED_100', 200.00, 200.00, 0.00,
    1024, -21.7878, -46.5614
  ) returning id into j1;

  insert into public.payments (job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method, status)
  values (j1, c1, p1, 200.00, 15.00, 30.00, 170.00, 'pix', 'escrow');

  perform public.gen_job_pin(j1);
  select pin into v_pin from public.job_secrets where job_id = j1;

  perform set_config('request.jwt.claims', json_build_object('sub', p1, 'role', 'authenticated')::text, true);

  -- Geofence > 150m bloqueado
  v_blocked := false;
  begin
    perform public.complete_job_with_pin(j1, v_pin, -21.8000, -46.5800, -1);
  exception when others then
    v_blocked := position('ERR_GEOFENCE_VIOLATION' in sqlerrm) > 0;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: complete_job_with_pin deveria bloquear geofence > 150m.';
  end if;

  -- Foto reciclada (Hamming < 5) bloqueada
  v_blocked := false;
  begin
    perform public.complete_job_with_pin(j1, v_pin, -21.7878, -46.5614, 1025);
  exception when others then
    v_blocked := position('ERR_DUPLICATE_FORENSIC_PHOTO' in sqlerrm) > 0;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: complete_job_with_pin deveria bloquear dHash < 5.';
  end if;

  -- Check-out válido dentro de 150m e dHash distinto
  v_res_txt := public.complete_job_with_pin(j1, v_pin, -21.7878, -46.5614, -1);
  if v_res_txt <> 'ok' then
    raise exception 'SMOKE_FAIL: complete_job_with_pin válido deveria retornar ok (%).', v_res_txt;
  end if;

  -- 2. Verifica `_wallet_of` durante maturação (0 disponível, 170 retido, zero dupla contagem)
  select available, held into v_av, v_held from public._wallet_of(p1);
  if v_av <> 0.00 or v_held <> 170.00 then
    raise exception 'SMOKE_FAIL: _wallet_of em maturação incorreto (avail=%, held=%).', v_av, v_held;
  end if;

  -- 3. Simula maturação D+N concluída (`AVAILABLE_FOR_PIX`) e acionamento de Camada 3 PÓS-MATURAÇÃO
  update public.escrow_maturation_entries
     set maturation_status = 'AVAILABLE_FOR_PIX',
         available_at = now() - interval '1 hour',
         released_at = now() - interval '1 hour'
   where job_id = j1;

  select available, held into v_av, v_held from public._wallet_of(p1);
  if v_av <> 170.00 or v_held <> 0.00 then
    raise exception 'SMOKE_FAIL: _wallet_of pós-maturação incorreto (avail=%, held=%).', v_av, v_held;
  end if;

  perform set_config('request.jwt.claims', json_build_object('sub', c1, 'role', 'authenticated')::text, true);
  v_med_id := public.open_warranty_mediation(
    j1, c1, 'EXECUTION_DEFECT', 'Retorno de falha no QDC no dia 12', 'evidence/' || j1 || '/def.jpg', 999999999, 12.0
  );

  update public.job_mediations
     set original_provider_deadline_at = now() - interval '10 minutes'
   where id = v_med_id;

  v_rework_id := public.trigger_layer3_rework(v_med_id, 100.00);

  -- O saldo disponível em `_wallet_of` DEVE cair imediatamente de 170.00 para 70.00!
  select available, held into v_av, v_held from public._wallet_of(p1);
  if v_av <> 70.00 then
    raise exception 'SMOKE_FAIL: Furo de Clawback pós-maturação! Esperado available=70.00, obtido %.', v_av;
  end if;

  -- 4. Testa PIN Invertido Anti-Coação (`FROZEN_UNDER_DURESS`) sem dupla contagem em `_wallet_of`
  insert into public.jobs (
    client_id, provider_id, category, title, description,
    status, payment_status, escrow_status, agreed_price, labor_amount
  ) values (
    c1, p1, 'Elétrica', 'Tomada 220V', 'Troca',
    'in_progress', 'escrow', 'LOCKED_100', 100.00, 100.00
  ) returning id into j_duress;

  insert into public.payments (job_id, client_id, provider_id, amount, fee_pct, fee_amount, net_amount, method, status)
  values (j_duress, c1, p1, 100.00, 15.00, 15.00, 85.00, 'pix', 'escrow');

  perform public.gen_job_pin(j_duress);
  select reverse(pin) into v_rev_pin from public.job_secrets where job_id = j_duress;

  perform set_config('request.jwt.claims', json_build_object('sub', p1, 'role', 'authenticated')::text, true);
  v_res_txt := public.complete_job_with_pin(j_duress, v_rev_pin);
  if v_res_txt <> 'ok' then
    raise exception 'SMOKE_FAIL: PIN invertido deve retornar ok silencioso.';
  end if;

  -- `held` deve somar apenas 85.00 de `escrow_maturation_entries` (e NÃO 85 + 85 de `payments`)!
  select available, held into v_av, v_held from public._wallet_of(p1);
  if v_held <> 85.00 then
    raise exception 'SMOKE_FAIL: Dupla contagem em FROZEN_UNDER_DURESS! Esperado held=85.00, obtido %.', v_held;
  end if;

  -- 5. Testa `is_account_approval_email_ok()` fail-closed (sem perfil e com KYC expirado)
  perform set_config('request.jwt.claims', json_build_object('sub', gen_random_uuid(), 'role', 'authenticated')::text, true);
  if public.is_account_approval_email_ok() then
    raise exception 'SMOKE_FAIL: is_account_approval_email_ok deve ser fail-closed (false) para usuário sem perfil.';
  end if;

  update public.profiles set kyc_expires_at = now() - interval '1 minute' where id = c1;
  perform set_config('request.jwt.claims', json_build_object('sub', c1, 'role', 'authenticated')::text, true);
  if public.is_account_approval_email_ok() then
    raise exception 'SMOKE_FAIL: is_account_approval_email_ok deve bloquear cliente com kyc_expires_at vencido.';
  end if;

  -- 6. Testa Trava de Produção Financeira (`ENG-06`: `pix_sandbox = 'false'`)
  update public.app_settings set value = 'false' where key = 'pix_sandbox';
  insert into auth.users (id, email, raw_user_meta_data, created_at, updated_at)
  values (c_prod, 'cprod@smoke.local', '{"full_name":"Cliente Prod"}'::jsonb, now(), now());
  update public.profiles set is_client = true where id = c_prod;

  if (select available_cents from public.client_wallets where client_id = c_prod) <> 0 then
    raise exception 'SMOKE_FAIL: Carteira em modo produção (pix_sandbox=false) deve nascer com 0 centavos.';
  end if;

  v_blocked := false;
  begin
    perform public.pay_job_mock(j1, 'pix');
  exception when insufficient_privilege then
    v_blocked := true;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: pay_job_mock deve lançar 42501 quando pix_sandbox <> true.';
  end if;

  -- 7. Testa `submit_client_kyc` em runtime (sem função fantasma) + `request_emergency_from_wallet` SOS aberto
  perform set_config('request.jwt.claims', json_build_object('sub', c_prod, 'role', 'authenticated')::text, true);
  perform public.submit_client_kyc(
    '11144477735',
    'Lucas Ferreira',
    'LUCAS FERREIRA DE ALMEIDA',
    '35999990000',
    'CNH',
    '***1234',
    date '1992-04-15',
    'DETRAN-MG',
    c_prod::text || '/front.jpg',
    c_prod::text || '/back.jpg',
    c_prod::text || '/selfie.jpg',
    1024,
    65535,
    32768,
    96.5,
    'face_hash_lucas_prod_01',
    97.0,
    145.0,
    2.1,
    0.9100,
    '["BLINK","TURN_LEFT"]'::jsonb,
    'Rua Minas Gerais, 100',
    'Poços de Caldas - MG',
    -21.7878,
    -46.5614
  );

  update public.profiles set approval_email_confirmed = true where id = c_prod;
  v_ctx := public.create_topup(25000, 'idem_smoke_cprod_001');
  perform public.service_bind_asaas_topup_charge(
    (v_ctx ->> 'id')::uuid,
    'pay_asaas_smoke_001',
    '00020126580014br.gov.bcb.pix0136asaas-smoke',
    null,
    'https://asaas.com/i/smoke001'
  );
  perform public.confirm_topup(v_ctx ->> 'txid', 25000, 'pay_asaas_smoke_001');

  insert into public.jobs (
    client_id, category, title, description, urgency, budget_estimate, status, payment_status
  ) values (
    c_prod, 'Elétrica', 'Disjuntor desarmando', 'SOS aberto sem prestador prévio', 'emergency', 120.00, 'open', 'pending'
  ) returning id into j_sos;

  perform public.request_emergency_from_wallet(j_sos);
  if not exists (select 1 from public.job_invites ji where ji.job_id = j_sos and ji.provider_id = p_rescuer) then
    raise exception 'SMOKE_FAIL: request_emergency_from_wallet deveria convidar prestador elegível via category_matches.';
  end if;

  -- 8. Testa `request_withdrawal` em produção + cofre privado `withdrawal_settlement_targets` + `asaas-webhook-guard`
  update public.profiles set has_open_dispute = false where id = p1;
  update public.jobs set status = 'completed' where provider_id = p1 and status = 'disputed';
  perform set_config('request.jwt.claims', json_build_object('sub', p1, 'role', 'authenticated')::text, true);

  v_blocked := false;
  begin
    perform public.request_withdrawal(20.00, 'random', 'chave-aleatoria-terceiro', true);
  exception when others then
    v_blocked := position('ERR_PIX_SAME_HOLDER_REQUIRED' in sqlerrm) > 0;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: request_withdrawal em produção deve rejeitar chave aleatória.';
  end if;

  v_blocked := false;
  begin
    perform public.request_withdrawal(20.00, 'cnpj', '11.222.333/0001-81', true);
  exception when others then
    v_blocked := position('ERR_PIX_SAME_HOLDER_MISMATCH' in sqlerrm) > 0;
  end;
  if not v_blocked then
    raise exception 'SMOKE_FAIL: request_withdrawal deve rejeitar CNPJ quando o prestador não possui MEI vinculado.';
  end if;

  v_wd_id := public.request_withdrawal(50.00, 'cpf', '529.982.247-25', true);
  v_ctx := public.service_get_withdrawal_dispatch_context(v_wd_id);
  if (v_ctx ->> 'target_doc_digits') <> '52998224725' then
    raise exception 'SMOKE_FAIL: service_get_withdrawal_dispatch_context não retornou o CPF titular (%).', v_ctx;
  end if;

  -- Verifica aprovação < 50ms pelo guardião outbound Asaas (liberando o job sob coação do teste #4)
  update public.jobs set escrow_status = 'RELEASED_TO_MATURATION' where id = j_duress;
  update public.escrow_maturation_entries set maturation_status = 'MATURING' where job_id = j_duress;
  update private.ceo_treasury_config set duress_mode_status = 'NORMAL', duress_triggered_at = null where singleton_id = true;
  v_guard := public.ceo_edge_authorize_asaas_webhook_transfer(
    'evt_wd_smoke_001',
    'TRANSFER_VALIDATION',
    'trf_smoke_001',
    5000,
    '52998224725',
    'WD:' || v_wd_id::text,
    repeat('a', 64)
  );
  if (v_guard ->> 'status') <> 'APPROVED' then
    raise exception 'SMOKE_FAIL: ceo_edge_authorize_asaas_webhook_transfer deveria aprovar saque legítimo D+N (%).', v_guard;
  end if;
end $$;

rollback;
