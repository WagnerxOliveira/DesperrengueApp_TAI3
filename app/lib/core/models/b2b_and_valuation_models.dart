import 'package:flutter/foundation.dart';

/// Tipo de organização contratante no motor SaaS B2B recorrente (`v2.42.0`).
enum B2bOrganizationType {
  condominio('CONDOMINIO', 'Condomínio Residencial / Comercial'),
  imobiliaria('IMOBILIARIA', 'Imobiliária / Administradora'),
  seguradora('SEGURADORA', 'Seguradora Patrimonial');

  const B2bOrganizationType(this.wire, this.labelPtBr);
  final String wire;
  final String labelPtBr;

  static B2bOrganizationType parse(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in B2bOrganizationType.values) {
      if (v.wire == upper) return v;
    }
    return B2bOrganizationType.condominio;
  }
}

/// Planos SaaS B2B ancorados na norma ABNT NBR 5674 e Lei do Inquilinato 8.245/1991.
enum B2bPlanTier {
  condominioEssencial(
    wire: 'CONDOMINIO_ESSENCIAL',
    title: 'Condomínio Essencial ABNT',
    baseMonthlyCents: 49000,
    includedProperties: 1,
    orgType: B2bOrganizationType.condominio,
  ),
  condominioPro(
    wire: 'CONDOMINIO_PRO',
    title: 'Condomínio Pro & SLA Prioritário',
    baseMonthlyCents: 129000,
    includedProperties: 3,
    orgType: B2bOrganizationType.condominio,
  ),
  imobiliariaPro(
    wire: 'IMOBILIARIA_PRO',
    title: 'Imobiliária Pro (Até 80 Imóveis)',
    baseMonthlyCents: 249000,
    includedProperties: 80,
    orgType: B2bOrganizationType.imobiliaria,
  ),
  imobiliariaEnterprise(
    wire: 'IMOBILIARIA_ENTERPRISE',
    title: 'Imobiliária Enterprise (Até 250 Imóveis)',
    baseMonthlyCents: 599000,
    includedProperties: 250,
    orgType: B2bOrganizationType.imobiliaria,
  ),
  seguradoraWhiteLabel(
    wire: 'SEGURADORA_WHITE_LABEL',
    title: 'Seguradora White-Label & API SHA-256',
    baseMonthlyCents: 1490000,
    includedProperties: 1000,
    orgType: B2bOrganizationType.seguradora,
  );

  const B2bPlanTier({
    required this.wire,
    required this.title,
    required this.baseMonthlyCents,
    required this.includedProperties,
    required this.orgType,
  });

  final String wire;
  final String title;
  final int baseMonthlyCents;
  final int includedProperties;
  final B2bOrganizationType orgType;

  static B2bPlanTier parse(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in B2bPlanTier.values) {
      if (v.wire == upper) return v;
    }
    return B2bPlanTier.condominioEssencial;
  }
}

/// Ciclo de faturamento SaaS B2B com desconto contratual determinístico.
enum B2bBillingCycle {
  monthly('MONTHLY', 'Mensal (sem fidelidade)', 0),
  quarterly('QUARTERLY', 'Trimestral (-8%)', 800),
  annual('ANNUAL', 'Anual (-18%)', 1800);

  const B2bBillingCycle(this.wire, this.labelPtBr, this.discountBps);
  final String wire;
  final String labelPtBr;
  final int discountBps;

  static B2bBillingCycle parse(String? raw) {
    final upper = (raw ?? '').trim().toUpperCase();
    for (final v in B2bBillingCycle.values) {
      if (v.wire == upper) return v;
    }
    return B2bBillingCycle.monthly;
  }
}

/// Cotação exata ao centavo (`int`) de assinatura SaaS B2B (MRR & ARR).
@immutable
class B2bSubscriptionQuote {
  const B2bSubscriptionQuote({
    required this.plan,
    required this.cycle,
    required this.mrrCents,
    required this.arrEquivalentCents,
    required this.annualSavingsCents,
  });

  final B2bPlanTier plan;
  final B2bBillingCycle cycle;
  final int mrrCents;
  final int arrEquivalentCents;
  final int annualSavingsCents;
}

/// Sistemas prediais normatizados pela ABNT NBR 5674 para manutenção preventiva.
enum PreventiveBuildingSystem {
  eletricaQuadroDr(
    wire: 'ELETRICA_QDC_NBR5410',
    labelPtBr: 'Quadro Elétrico, DR e DPS',
    recommendedMonths: 12,
    defaultEstimatedLaborCents: 22000,
  ),
  hidraulicaEstanqueidade(
    wire: 'HIDRAULICA_ESTANQUEIDADE',
    labelPtBr: 'Hidráulica, Registros e Estanqueidade',
    recommendedMonths: 12,
    defaultEstimatedLaborCents: 19000,
  ),
  arCondicionadoPmoc(
    wire: 'HVAC_PMOC_LEI13589',
    labelPtBr: 'Climatização e Higienização PMOC',
    recommendedMonths: 6,
    defaultEstimatedLaborCents: 18000,
  ),
  telhadoCalhas(
    wire: 'TELHADO_CALHAS_NBR5674',
    labelPtBr: 'Telhado, Calhas e Impermeabilização',
    recommendedMonths: 6,
    defaultEstimatedLaborCents: 26000,
  ),
  gasGlpGn(
    wire: 'GAS_NBR15526',
    labelPtBr: 'Tubulação e Estanqueidade de Gás (GLP/GN)',
    recommendedMonths: 12,
    defaultEstimatedLaborCents: 24000,
  ),
  spdaParaRaios(
    wire: 'SPDA_ATERRAMENTO_NBR5419',
    labelPtBr: 'Aterramento e Para-raios (SPDA)',
    recommendedMonths: 12,
    defaultEstimatedLaborCents: 35000,
  );

  const PreventiveBuildingSystem({
    required this.wire,
    required this.labelPtBr,
    required this.recommendedMonths,
    required this.defaultEstimatedLaborCents,
  });

  final String wire;
  final String labelPtBr;
  final int recommendedMonths;
  final int defaultEstimatedLaborCents;
}

/// Resposta pública Zero-PII do verificador criptográfico de Passaporte ABNT NBR 5674.
@immutable
class AbntCertificateVerificationResult {
  const AbntCertificateVerificationResult({
    required this.verified,
    required this.verdict,
    required this.certificateCode,
    required this.standard,
    this.sha256Prefix,
    this.serviceCategory,
    this.issuedAtUtc,
    this.warrantyUntilUtc,
    this.warranty90dActive = false,
    this.lgpdZeroPii = true,
  });

  final bool verified;
  final String verdict;
  final String certificateCode;
  final String standard;
  final String? sha256Prefix;
  final String? serviceCategory;
  final DateTime? issuedAtUtc;
  final DateTime? warrantyUntilUtc;
  final bool warranty90dActive;
  final bool lgpdZeroPii;

  factory AbntCertificateVerificationResult.fromMap(Map<String, dynamic> map) {
    return AbntCertificateVerificationResult(
      verified: map['verified'] == true,
      verdict: (map['verdict'] ?? 'UNKNOWN').toString(),
      certificateCode: (map['certificate_code'] ?? '').toString(),
      standard: (map['standard'] ?? 'ABNT NBR 5674 / Lei 8.245/1991').toString(),
      sha256Prefix: map['sha256_prefix']?.toString(),
      serviceCategory: map['service_category']?.toString(),
      issuedAtUtc: DateTime.tryParse((map['issued_at'] ?? '').toString())?.toUtc(),
      warrantyUntilUtc: DateTime.tryParse((map['warranty_until'] ?? '').toString())?.toUtc(),
      warranty90dActive: map['warranty_90d_active'] == true,
      lgpdZeroPii: map['lgpd_zero_pii'] != false,
    );
  }
}

/// Recebível do profissional em janela de maturação (`D+5` / `D+2`) elegível à antecipação `D+0`.
@immutable
class MaturingEscrowItem {
  const MaturingEscrowItem({
    required this.maturationEntryId,
    required this.jobId,
    required this.jobTitle,
    required this.netProviderCents,
    required this.availableAtUtc,
  });

  final String maturationEntryId;
  final String jobId;
  final String jobTitle;
  final int netProviderCents;
  final DateTime availableAtUtc;

  factory MaturingEscrowItem.fromMap(Map<String, dynamic> map) {
    return MaturingEscrowItem(
      maturationEntryId: (map['maturation_entry_id'] ?? '').toString(),
      jobId: (map['job_id'] ?? '').toString(),
      jobTitle: (map['job_title'] ?? 'Serviço concluído').toString(),
      netProviderCents: (map['net_provider_cents'] as num?)?.round() ?? 0,
      availableAtUtc: DateTime.tryParse((map['available_at'] ?? '').toString())?.toUtc() ??
          DateTime.now().toUtc().add(const Duration(days: 5)),
    );
  }
}

/// Cotação determinística de Antecipação Fiduciária `D+N -> D+0` (`2,20%` padrão = `220 bps`).
@immutable
class InstantEscrowAdvanceQuote {
  const InstantEscrowAdvanceQuote({
    required this.eligible,
    required this.rejectionCode,
    required this.grossMaturingCents,
    required this.advanceFeeBps,
    required this.advanceFeeCents,
    required this.netCreditedCents,
  });

  final bool eligible;
  final String? rejectionCode;
  final int grossMaturingCents;
  final int advanceFeeBps;
  final int advanceFeeCents;
  final int netCreditedCents;

  /// Invariante contábil: soma do líquido antecipado + spread == recebível bruto em maturação.
  bool get conservesExactCents =>
      !eligible || (netCreditedCents + advanceFeeCents == grossMaturingCents);
}

/// Cotação de Rebate B2B sobre NF-e/NFC-e 44 dígitos em lojista homologado (`0%` cobrado do trabalhador).
@immutable
class SupplierRebateQuote {
  const SupplierRebateQuote({
    required this.verifiedMaterialsCents,
    required this.rebateBps,
    required this.rebateRevenueCents,
    this.workerFeeChargedCents = 0,
  }) : assert(workerFeeChargedCents == 0, 'Taxa cobrada do profissional sobre peças deve ser estritamente 0.');

  final int verifiedMaterialsCents;
  final int rebateBps;
  final int rebateRevenueCents;
  final int workerFeeChargedCents;
}

/// Retrato auditado de Valuation com Autenticidade Verdadeira (`Zero Autoengano`).
///
/// Separa rigorosamente:
/// 1. **Piso Auditado de Reposição Tecnológica / IP (`SANDBOX_PRE_CNPJ`)**: `R$ 1.850.000,00`
///    (custo real de engenharia para reconstruir do zero o ecossistema `v2.42.0`, sem inflar
///    nenhuma receita fantasma enquanto `operatingMode != 'PRODUCTION_SLU'`).
/// 2. **Faixa de Referência Pre-Seed Scorecard Venture**: `R$ 2,80 Mi – R$ 4,20 Mi`
///    (exibida apenas como referência metodológica de captação Anjo/Pre-Seed, jamais somada à receita).
/// 3. **Valuation Comercial Auditado (`PRODUCTION_SLU` — Soma das Partes + DCF 5 Anos)**:
///    - `6,8x` ARR SaaS B2B pago (`is_paid_verified = true`)
///    - `5,5x` Receita Líquida Anualizada de Embedded Fintech (`D+0` + Rebate B2B NF-e)
///    - `3,2x` Receita Líquida Anualizada de Marketplace B2C (`13,5%` líquido s/ mão de obra)
@immutable
class AuthenticValuationAuditSnapshot {
  const AuthenticValuationAuditSnapshot({
    required this.operatingMode,
    required this.isProductionSlu,
    required this.valuationStage,
    required this.discountRateBps,
    required this.ipReplacementFloorCents,
    required this.preSeedScorecardLowCents,
    required this.preSeedScorecardHighCents,
    required this.b2cNetRevenueAnnualCents,
    required this.b2bSaasArrCents,
    required this.fintechAndRebateAnnualCents,
    required this.totalNetRevenueAnnualCents,
    required this.b2bPaidOrganizationsCount,
    required this.b2cCompletedJobs90d,
    required this.commercialSumOfPartsCents,
    required this.dcf5YearPresentValueCents,
    required this.authenticMarketValuationCents,
    required this.target50mValuationCents,
    required this.remainingGapTo50mCents,
    required this.progressTo50mPct,
  });

  static const int kIpReplacementFloorV242Cents = 185000000; // R$ 1.850.000,00
  static const int kPreSeedScorecardLowCents = 280000000; // R$ 2.800.000,00
  static const int kPreSeedScorecardHighCents = 420000000; // R$ 4.200.000,00
  static const int kTarget50MillionCents = 5000000000; // R$ 50.000.000,00

  // Metas de Receita Líquida Anualizada que cravam R$ 50,31 Mi (SOTP) e R$ 53,34 Mi (DCF r=25%, g=3,5%):
  static const int kBenchmark50mB2bArrCents = 486000000; // R$ 4,86 Mi ARR SaaS B2B
  static const int kBenchmark50mB2cNetCents = 385500000; // R$ 3,855 Mi Net Rev B2C
  static const int kBenchmark50mFintechNetCents = 89500000; // R$ 895 mil Net Rev Fintech/Rebate

  final String operatingMode;
  final bool isProductionSlu;
  final String valuationStage;
  final int discountRateBps;
  final int ipReplacementFloorCents;
  final int preSeedScorecardLowCents;
  final int preSeedScorecardHighCents;
  final int b2cNetRevenueAnnualCents;
  final int b2bSaasArrCents;
  final int fintechAndRebateAnnualCents;
  final int totalNetRevenueAnnualCents;
  final int b2bPaidOrganizationsCount;
  final int b2cCompletedJobs90d;
  final int commercialSumOfPartsCents;
  final int dcf5YearPresentValueCents;
  final int authenticMarketValuationCents;
  final int target50mValuationCents;
  final int remainingGapTo50mCents;
  final double progressTo50mPct;

  /// Falta de ARR SaaS B2B para atingir o pilar recorrente da meta de R$ 50M.
  int get remainingB2bArrToBenchmarkCents =>
      (kBenchmark50mB2bArrCents - b2bSaasArrCents).clamp(0, kBenchmark50mB2bArrCents);

  /// Equivalente em contratos médios B2B (ticket médio ponderado ~R$ 1.190/mês = R$ 14.280/ano).
  int get remainingEquivalentB2bContracts =>
      (remainingB2bArrToBenchmarkCents / 1428000).ceil();

  /// Equivalente em chamados B2C concluídos/mês (receita líquida média ~R$ 30,37 por chamado).
  int get remainingEquivalentMonthlyB2cOrders {
    final gapAnnual =
        (kBenchmark50mB2cNetCents - b2cNetRevenueAnnualCents).clamp(0, kBenchmark50mB2cNetCents);
    final gapMonthly = gapAnnual / 12.0;
    return (gapMonthly / 3037.5).ceil();
  }

  String get stageLabelPtBr => switch (valuationStage) {
        'SERIES_A_SCALE_STAGE' => 'Escala Série A Auditada (Taxa Desconto 25% a.a.)',
        'SEED_VALIDATED_TRACTION' => 'Tração Seed Auditada (Taxa Desconto 35% a.a.)',
        'EARLY_PRODUCTION_SLU' => 'Operação Comercial SLU Inicial (Taxa Desconto 40% a.a.)',
        _ => 'Ativo Deep-Tech Pré-Receita (Piso Auditado de Reposição IP)',
      };
}
