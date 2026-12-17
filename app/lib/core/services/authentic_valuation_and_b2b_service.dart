import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/b2b_and_valuation_models.dart';

/// Motor determinístico e cliente RPC/Edge de:
/// 1. SaaS B2B Recorrente (Condomínios, Imobiliárias e Seguradoras — ABNT NBR 5674);
/// 2. Verificador Criptográfico Zero-PII do Passaporte Oficial do Imóvel;
/// 3. Antecipação Fiduciária `D+N -> D+0` (`2,20%`) e Rebate B2B NF-e (`0%` p/ trabalhador);
/// 4. Auditoria de Valuation com Autenticidade Verdadeira (`Zero Autoengano`).
class AuthenticValuationAndB2bService {
  AuthenticValuationAndB2bService([SupabaseClient? client]) : _explicitClient = client;

  final SupabaseClient? _explicitClient;

  SupabaseClient? get _clientOrNull {
    if (_explicitClient != null) return _explicitClient;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  // ===========================================================================
  // 1. VALIDADOR MATEMÁTICO CNPJ MÓDULO 11 (14 DÍGITOS)
  // ===========================================================================

  static bool isValidCnpjMod11(String rawCnpj) {
    final digits = rawCnpj.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 14) return false;
    if (RegExp(r'^(\d)\1{13}$').hasMatch(digits)) return false;

    const w1 = <int>[5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const w2 = <int>[6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];

    var sum1 = 0;
    for (var i = 0; i < 12; i++) {
      sum1 += int.parse(digits[i]) * w1[i];
    }
    final rem1 = sum1 % 11;
    final dv1 = rem1 < 2 ? 0 : 11 - rem1;
    if (int.parse(digits[12]) != dv1) return false;

    var sum2 = 0;
    for (var i = 0; i < 13; i++) {
      sum2 += int.parse(digits[i]) * w2[i];
    }
    final rem2 = sum2 % 11;
    final dv2 = rem2 < 2 ? 0 : 11 - rem2;
    return int.parse(digits[13]) == dv2;
  }

  // ===========================================================================
  // 2. MOTOR SAAS B2B RECORRENTE & PASSAPORTE PREVENTIVO ABNT NBR 5674
  // ===========================================================================

  /// Calcula MRR, ARR equivalente e economia anual exata ao centavo (espelho 1:1 do SQL).
  static B2bSubscriptionQuote quoteB2bSubscription({
    required B2bPlanTier plan,
    required B2bBillingCycle cycle,
  }) {
    final baseMrr = plan.baseMonthlyCents;
    final mrrCents = switch (cycle) {
      B2bBillingCycle.monthly => baseMrr,
      B2bBillingCycle.quarterly => ((baseMrr * 92) / 100).round(),
      B2bBillingCycle.annual => ((baseMrr * 82) / 100).round(),
    };
    final arrCents = mrrCents * 12;
    final fullAnnual = baseMrr * 12;
    return B2bSubscriptionQuote(
      plan: plan,
      cycle: cycle,
      mrrCents: mrrCents,
      arrEquivalentCents: arrCents,
      annualSavingsCents: math.max(0, fullAnnual - arrCents),
    );
  }

  Future<Map<String, dynamic>> enrollB2bOrganization({
    required String cnpjRaw,
    required String legalName,
    String? tradeName,
    required B2bOrganizationType orgType,
    required String billingEmail,
    required B2bPlanTier plan,
    B2bBillingCycle billingCycle = B2bBillingCycle.monthly,
    String city = 'Poços de Caldas',
    String stateUf = 'MG',
  }) async {
    final cleanCnpj = cnpjRaw.replaceAll(RegExp(r'\D'), '');
    if (!isValidCnpjMod11(cleanCnpj)) {
      throw ArgumentError('CNPJ inválido pelo cálculo Módulo 11.');
    }
    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) {
      final quote = quoteB2bSubscription(plan: plan, cycle: billingCycle);
      return <String, dynamic>{
        'offline_preview': true,
        'plan_tier': plan.wire,
        'billing_cycle': billingCycle.wire,
        'mrr_cents': quote.mrrCents,
        'arr_equivalent_cents': quote.arrEquivalentCents,
        'is_paid_verified': false,
      };
    }
    final res = await client.rpc(
      'enroll_b2b_organization_and_plan',
      params: <String, dynamic>{
        'p_cnpj': cleanCnpj,
        'p_legal_name': legalName.trim(),
        'p_trade_name': (tradeName ?? legalName).trim(),
        'p_org_type': orgType.wire,
        'p_billing_email': billingEmail.trim(),
        'p_plan_tier': plan.wire,
        'p_billing_cycle': billingCycle.wire,
        'p_city': city.trim(),
        'p_state_uf': stateUf.trim().toUpperCase(),
      },
    );
    return res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{'ok': true};
  }

  Future<Map<String, dynamic>> upsertPreventiveSchedule({
    required String propertyLabel,
    required PreventiveBuildingSystem system,
    int? intervalMonthsOverride,
    DateTime? lastExecutedAtUtc,
    int? estimatedLaborCentsOverride,
  }) async {
    final months = (intervalMonthsOverride ?? system.recommendedMonths).clamp(1, 60);
    final laborCents = math.max(0, estimatedLaborCentsOverride ?? system.defaultEstimatedLaborCents);
    final baseDate = (lastExecutedAtUtc ?? DateTime.now()).toUtc();
    final nextDue = DateTime.utc(
      baseDate.year,
      baseDate.month + months,
      baseDate.day,
    );

    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) {
      return <String, dynamic>{
        'offline_preview': true,
        'system_code': system.wire,
        'next_due_at': nextDue.toIso8601String(),
        'preventive_status': 'ON_SCHEDULE',
        'estimated_labor_cents': laborCents,
      };
    }
    final res = await client.rpc(
      'upsert_property_preventive_schedule',
      params: <String, dynamic>{
        'p_property_label': propertyLabel.trim(),
        'p_system_code': system.wire,
        'p_interval_months': months,
        'p_last_executed_at': lastExecutedAtUtc?.toUtc().toIso8601String(),
        'p_estimated_labor_cents': laborCents,
      },
    );
    return res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{'ok': true};
  }

  /// Verifica autenticidade SHA-256 de um certificado do Passaporte ABNT NBR 5674 (Zero-PII).
  Future<AbntCertificateVerificationResult> verifyAbntCertificate({
    required String certificateCode,
    String? sha256Seal,
  }) async {
    final cleanCode = certificateCode.trim().toUpperCase();
    if (cleanCode.length < 4) {
      return AbntCertificateVerificationResult(
        verified: false,
        verdict: 'INVALID_INPUT',
        certificateCode: cleanCode,
        standard: 'ABNT NBR 5674 / Lei 8.245/1991',
      );
    }

    final client = _clientOrNull;
    if (client != null) {
      try {
        if (client.auth.currentUser != null) {
          final rpcRes = await client.rpc(
            'verify_abnt_passport_certificate',
            params: <String, dynamic>{
              'p_certificate_code': cleanCode,
              'p_sha256_seal': (sha256Seal ?? '').trim().isEmpty ? null : sha256Seal!.trim().toLowerCase(),
            },
          );
          if (rpcRes is Map) {
            return AbntCertificateVerificationResult.fromMap(Map<String, dynamic>.from(rpcRes));
          }
        } else {
          final fnRes = await client.functions.invoke(
            'b2b-passport-verifier',
            body: <String, dynamic>{
              'certificate_code': cleanCode,
              if (sha256Seal != null && sha256Seal.trim().isNotEmpty)
                'sha256_seal': sha256Seal.trim().toLowerCase(),
            },
          );
          if (fnRes.data is Map) {
            return AbntCertificateVerificationResult.fromMap(Map<String, dynamic>.from(fnRes.data as Map));
          }
        }
      } catch (_) {
        // Fallback determinístico quando sem conectividade.
      }
    }

    return AbntCertificateVerificationResult(
      verified: false,
      verdict: 'OFFLINE_OR_NOT_FOUND',
      certificateCode: cleanCode,
      standard: 'ABNT NBR 5674 / Lei 8.245/1991',
    );
  }

  // ===========================================================================
  // 3. EMBEDDED FINTECH: ANTECIPAÇÃO D+N -> D+0 (2,2%) & REBATE B2B NF-E (0% P/ TRABALHADOR)
  // ===========================================================================

  /// Cotação matemática pura de Antecipação Fiduciária `D+N -> D+0` com todas as travas de risco.
  static InstantEscrowAdvanceQuote quoteInstantAdvance({
    required int grossMaturingCents,
    int feeBps = 220,
    double providerRts = 85.0,
    bool hasOpenDispute = false,
    int clawbackDebtCents = 0,
  }) {
    if (feeBps < 50 || feeBps > 990) {
      return InstantEscrowAdvanceQuote(
        eligible: false,
        rejectionCode: 'ERR_INVALID_FEE_BPS',
        grossMaturingCents: grossMaturingCents,
        advanceFeeBps: feeBps,
        advanceFeeCents: 0,
        netCreditedCents: 0,
      );
    }
    if (hasOpenDispute) {
      return InstantEscrowAdvanceQuote(
        eligible: false,
        rejectionCode: 'ERR_CIRCUIT_BREAKER_ACTIVE',
        grossMaturingCents: grossMaturingCents,
        advanceFeeBps: feeBps,
        advanceFeeCents: 0,
        netCreditedCents: 0,
      );
    }
    if (clawbackDebtCents > 0) {
      return InstantEscrowAdvanceQuote(
        eligible: false,
        rejectionCode: 'ERR_CLAWBACK_DEBT_ACTIVE',
        grossMaturingCents: grossMaturingCents,
        advanceFeeBps: feeBps,
        advanceFeeCents: 0,
        netCreditedCents: 0,
      );
    }
    if (providerRts < 70.0) {
      return InstantEscrowAdvanceQuote(
        eligible: false,
        rejectionCode: 'ERR_TRUST_SCORE_MINIMUM',
        grossMaturingCents: grossMaturingCents,
        advanceFeeBps: feeBps,
        advanceFeeCents: 0,
        netCreditedCents: 0,
      );
    }
    if (grossMaturingCents < 1000) {
      return InstantEscrowAdvanceQuote(
        eligible: false,
        rejectionCode: 'ERR_MINIMUM_ADVANCE_AMOUNT',
        grossMaturingCents: grossMaturingCents,
        advanceFeeBps: feeBps,
        advanceFeeCents: 0,
        netCreditedCents: 0,
      );
    }

    final feeCents = math.max(1, ((grossMaturingCents * feeBps) / 10000.0).round());
    final netCents = grossMaturingCents - feeCents;
    return InstantEscrowAdvanceQuote(
      eligible: true,
      rejectionCode: null,
      grossMaturingCents: grossMaturingCents,
      advanceFeeBps: feeBps,
      advanceFeeCents: feeCents,
      netCreditedCents: netCents,
    );
  }

  /// Cotação de Rebate B2B pago pelo distribuidor de materiais homologado (`0%` cobrado do prestador).
  static SupplierRebateQuote quoteSupplierRebate({
    required int verifiedMaterialsCents,
    int rebateBps = 350,
  }) {
    if (verifiedMaterialsCents <= 0) {
      throw ArgumentError('O valor comprovado de materiais deve ser maior que zero.');
    }
    final clampedBps = rebateBps.clamp(100, 1200);
    final rebateCents = math.max(1, ((verifiedMaterialsCents * clampedBps) / 10000.0).round());
    return SupplierRebateQuote(
      verifiedMaterialsCents: verifiedMaterialsCents,
      rebateBps: clampedBps,
      rebateRevenueCents: rebateCents,
    );
  }

  Future<List<MaturingEscrowItem>> fetchMyMaturingEscrowEntries() async {
    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) {
      return const <MaturingEscrowItem>[];
    }
    try {
      final rows = await client.rpc('my_maturing_escrow_entries');
      if (rows is List) {
        return [
          for (final r in rows)
            if (r is Map) MaturingEscrowItem.fromMap(Map<String, dynamic>.from(r)),
        ];
      }
    } catch (_) {}
    return const <MaturingEscrowItem>[];
  }

  Future<Map<String, dynamic>> requestInstantEscrowAdvance({
    required String maturationEntryId,
    required String idempotencyKey,
    int feeBps = 220,
  }) async {
    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) {
      throw StateError('Sessão autenticada obrigatória para antecipar recebível.');
    }
    final res = await client.rpc(
      'request_escrow_instant_advance',
      params: <String, dynamic>{
        'p_maturation_entry_id': maturationEntryId,
        'p_idempotency_key': idempotencyKey,
        'p_fee_bps': feeBps,
      },
    );
    return res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{'ok': true};
  }

  // ===========================================================================
  // 4. ESCALA & RETENÇÃO: PUSH SOS (DIV-16) E SYNC NUVEM DE MEDALHAS (DIV-15)
  // ===========================================================================

  Future<void> registerUserPushDevice({
    required String platform,
    required String pushToken,
    bool sosAlertsEnabled = true,
  }) async {
    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) return;
    if (pushToken.trim().length < 16) return;
    try {
      await client.rpc(
        'register_user_push_device',
        params: <String, dynamic>{
          'p_platform': platform.trim().toLowerCase(),
          'p_push_token': pushToken.trim(),
          'p_sos_alerts': sosAlertsEnabled,
        },
      );
    } catch (_) {}
  }

  Future<List<String>> syncUserAchievements({
    required String roleScope,
    required List<String> codes,
  }) async {
    final client = _clientOrNull;
    if (client == null || client.auth.currentUser == null) return codes;
    try {
      final res = await client.rpc(
        'sync_user_achievement_unlocks',
        params: <String, dynamic>{
          'p_role_scope': roleScope.trim().toUpperCase(),
          'p_codes': codes,
        },
      );
      if (res is Map && res['unlocked_codes'] is List) {
        return (res['unlocked_codes'] as List).map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return codes;
  }

  // ===========================================================================
  // 5. MOTOR DE AUDITORIA DE VALUATION AUTÊNTICO (ZERO AUTOENGANO)
  // ===========================================================================

  /// Calcula o Valuation Autêntico em centavos inteiros com honestidade rigorosa:
  /// - Enquanto `operatingMode != 'PRODUCTION_SLU'`, zera estritamente qualquer run-rate
  ///   comercial e retorna o Piso Auditado de Reposição Tecnológica/IP (`R$ 1.850.000,00`).
  /// - Quando `operatingMode == 'PRODUCTION_SLU'`, aplica Soma das Partes (`6,8x` ARR SaaS B2B +
  ///   `5,5x` Fintech/Rebate + `3,2x` Marketplace B2C) e prova de convergência DCF 5 Anos.
  static AuthenticValuationAuditSnapshot computeAuthenticValuationSnapshot({
    required String operatingMode,
    int b2c90dPlatformFeeCents = 0,
    int b2bPaidVerifiedArrCents = 0,
    int fintech90dFeeCents = 0,
    int supplierRebate90dCents = 0,
    int b2bPaidOrganizationsCount = 0,
    int b2cCompletedJobs90d = 0,
  }) {
    final cleanMode = operatingMode.trim().toUpperCase();
    final isProdSlu = cleanMode == 'PRODUCTION_SLU';
    const ipFloorCents = AuthenticValuationAuditSnapshot.kIpReplacementFloorV242Cents;
    const target50mCents = AuthenticValuationAuditSnapshot.kTarget50MillionCents;

    if (!isProdSlu) {
      final gap = target50mCents - ipFloorCents;
      final pct = double.parse(((ipFloorCents / target50mCents) * 100.0).toStringAsFixed(2));
      return AuthenticValuationAuditSnapshot(
        operatingMode: cleanMode.isEmpty ? 'SANDBOX_PRE_CNPJ' : cleanMode,
        isProductionSlu: false,
        valuationStage: 'PRE_REVENUE_DEEP_TECH_ASSET',
        discountRateBps: 4500,
        ipReplacementFloorCents: ipFloorCents,
        preSeedScorecardLowCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardLowCents,
        preSeedScorecardHighCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardHighCents,
        b2cNetRevenueAnnualCents: 0,
        b2bSaasArrCents: 0,
        fintechAndRebateAnnualCents: 0,
        totalNetRevenueAnnualCents: 0,
        b2bPaidOrganizationsCount: 0,
        b2cCompletedJobs90d: 0,
        commercialSumOfPartsCents: 0,
        dcf5YearPresentValueCents: 0,
        authenticMarketValuationCents: ipFloorCents,
        target50mValuationCents: target50mCents,
        remainingGapTo50mCents: gap,
        progressTo50mPct: pct,
      );
    }

    final int b2cRunRate = math.max<int>(0, b2c90dPlatformFeeCents) * 4;
    final int b2bArr = math.max<int>(0, b2bPaidVerifiedArrCents);
    final int fintechRunRate =
        (math.max<int>(0, fintech90dFeeCents) + math.max<int>(0, supplierRebate90dCents)) * 4;
    final int totalNetRunRate = b2cRunRate + b2bArr + fintechRunRate;

    final commercialSotp =
        ((b2bArr * 6.8) + (fintechRunRate * 5.5) + (b2cRunRate * 3.2)).round();

    final String stage;
    final int discountBps;
    if (totalNetRunRate >= 500000000) {
      stage = 'SERIES_A_SCALE_STAGE';
      discountBps = 2500;
    } else if (totalNetRunRate >= 50000000) {
      stage = 'SEED_VALIDATED_TRACTION';
      discountBps = 3500;
    } else {
      stage = 'EARLY_PRODUCTION_SLU';
      discountBps = 4000;
    }

    final dcfPvCents = _compute5YearDcfPresentValueCents(
      currentAnnualNetRevenueCents: totalNetRunRate,
      discountRateBps: discountBps,
    );

    final authenticVal = math.max(ipFloorCents, commercialSotp);
    final gap = math.max(0, target50mCents - authenticVal);
    final pct = double.parse(
      math.min(100.0, (authenticVal / target50mCents) * 100.0).toStringAsFixed(2),
    );

    return AuthenticValuationAuditSnapshot(
      operatingMode: 'PRODUCTION_SLU',
      isProductionSlu: true,
      valuationStage: stage,
      discountRateBps: discountBps,
      ipReplacementFloorCents: ipFloorCents,
      preSeedScorecardLowCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardLowCents,
      preSeedScorecardHighCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardHighCents,
      b2cNetRevenueAnnualCents: b2cRunRate,
      b2bSaasArrCents: b2bArr,
      fintechAndRebateAnnualCents: fintechRunRate,
      totalNetRevenueAnnualCents: totalNetRunRate,
      b2bPaidOrganizationsCount: math.max(0, b2bPaidOrganizationsCount),
      b2cCompletedJobs90d: math.max(0, b2cCompletedJobs90d),
      commercialSumOfPartsCents: commercialSotp,
      dcf5YearPresentValueCents: dcfPvCents,
      authenticMarketValuationCents: authenticVal,
      target50mValuationCents: target50mCents,
      remainingGapTo50mCents: gap,
      progressTo50mPct: pct,
    );
  }

  /// Prova cruzada DCF 5 Anos (`g = 3,5%` perpetuidade; crescimento orgânico decrescente
  /// `42% -> 34% -> 26% -> 18% -> 12%` e margem FCF `36% -> 44% -> 50% -> 54% -> 56%`).
  static int _compute5YearDcfPresentValueCents({
    required int currentAnnualNetRevenueCents,
    required int discountRateBps,
  }) {
    if (currentAnnualNetRevenueCents <= 0) return 0;
    final r = discountRateBps / 10000.0;
    const gPerp = 0.035;
    if (r <= gPerp) return 0;

    const growthRates = <double>[0.42, 0.34, 0.26, 0.18, 0.12];
    const fcfMargins = <double>[0.36, 0.44, 0.50, 0.54, 0.56];

    var rev = currentAnnualNetRevenueCents.toDouble();
    var pvSum = 0.0;
    var lastFcf = 0.0;

    for (var i = 0; i < 5; i++) {
      rev = rev * (1.0 + growthRates[i]);
      final fcf = rev * fcfMargins[i];
      lastFcf = fcf;
      pvSum += fcf / math.pow(1.0 + r, i + 1);
    }

    final terminalValue = (lastFcf * (1.0 + gPerp)) / (r - gPerp);
    final pvTerminal = terminalValue / math.pow(1.0 + r, 5);
    return (pvSum + pvTerminal).round();
  }

  /// Hidrata o snapshot ao vivo via RPC `get_authentic_valuation_audit_snapshot` quando disponível,
  /// ou deriva deterministicamente a partir do modo de operação real da Tesouraria Bivalente.
  Future<AuthenticValuationAuditSnapshot> fetchLiveAuthenticValuationSnapshot({
    required String fallbackOperatingMode,
    int fallbackB2c90dPlatformFeeCents = 0,
  }) async {
    final client = _clientOrNull;
    if (client != null && client.auth.currentUser != null) {
      try {
        final raw = await client.rpc('get_authentic_valuation_audit_snapshot');
        if (raw is Map) {
          final m = Map<String, dynamic>.from(raw);
          final runRate = m['audited_run_rate'] is Map
              ? Map<String, dynamic>.from(m['audited_run_rate'] as Map)
              : const <String, dynamic>{};
          final isProd = m['is_production_slu'] == true;
          final b2cAnnual = (runRate['b2c_net_revenue_annual_cents'] as num?)?.round() ?? 0;
          final b2bArr = (runRate['b2b_saas_arr_cents'] as num?)?.round() ?? 0;
          final finAnnual = (runRate['fintech_and_rebate_annual_cents'] as num?)?.round() ?? 0;
          final totalAnnual = (runRate['total_net_revenue_annual_cents'] as num?)?.round() ?? 0;
          final discBps = (m['discount_rate_bps'] as num?)?.round() ?? (isProd ? 4000 : 4500);
          final sotp = (m['commercial_sum_of_parts_cents'] as num?)?.round() ?? 0;
          final ipFloor = (m['ip_replacement_floor_cents'] as num?)?.round() ??
              AuthenticValuationAuditSnapshot.kIpReplacementFloorV242Cents;
          final authVal = (m['authentic_market_valuation_cents'] as num?)?.round() ?? ipFloor;
          final target50m = (m['target_50m_valuation_cents'] as num?)?.round() ??
              AuthenticValuationAuditSnapshot.kTarget50MillionCents;
          return AuthenticValuationAuditSnapshot(
            operatingMode: (m['operating_mode'] ?? fallbackOperatingMode).toString(),
            isProductionSlu: isProd,
            valuationStage: (m['valuation_stage'] ?? 'PRE_REVENUE_DEEP_TECH_ASSET').toString(),
            discountRateBps: discBps,
            ipReplacementFloorCents: ipFloor,
            preSeedScorecardLowCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardLowCents,
            preSeedScorecardHighCents: AuthenticValuationAuditSnapshot.kPreSeedScorecardHighCents,
            b2cNetRevenueAnnualCents: b2cAnnual,
            b2bSaasArrCents: b2bArr,
            fintechAndRebateAnnualCents: finAnnual,
            totalNetRevenueAnnualCents: totalAnnual,
            b2bPaidOrganizationsCount:
                (runRate['b2b_paid_organizations_count'] as num?)?.round() ?? 0,
            b2cCompletedJobs90d: (runRate['b2c_completed_jobs_90d'] as num?)?.round() ?? 0,
            commercialSumOfPartsCents: sotp,
            dcf5YearPresentValueCents: isProd
                ? _compute5YearDcfPresentValueCents(
                    currentAnnualNetRevenueCents: totalAnnual,
                    discountRateBps: discBps,
                  )
                : 0,
            authenticMarketValuationCents: authVal,
            target50mValuationCents: target50m,
            remainingGapTo50mCents: (m['remaining_gap_to_50m_cents'] as num?)?.round() ??
                math.max(0, target50m - authVal),
            progressTo50mPct: (m['progress_to_50m_pct'] as num?)?.toDouble() ?? 3.70,
          );
        }
      } catch (_) {
        // Fallback determinístico local com os dados reais do snapshot do CEO.
      }
    }

    return computeAuthenticValuationSnapshot(
      operatingMode: fallbackOperatingMode,
      b2c90dPlatformFeeCents: fallbackB2c90dPlatformFeeCents,
    );
  }
}
