import 'package:desperrengue_app/core/analytics/founder_dashboard_models.dart';
import 'package:desperrengue_app/core/models/b2b_and_valuation_models.dart';
import 'package:desperrengue_app/core/services/authentic_valuation_and_b2b_service.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_animations_and_shaders.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_authentic_valuation_card.dart';
import 'package:desperrengue_app/features/shared/presentation/b2b_abnt_portal_sheets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CNPJ Módulo 11 & SaaS B2B ABNT NBR 5674', () {
    test('valida CNPJ Módulo 11 autêntico e rejeita dígitos repetidos ou adulterados', () {
      expect(AuthenticValuationAndB2bService.isValidCnpjMod11('11.222.333/0001-81'), isTrue);
      expect(AuthenticValuationAndB2bService.isValidCnpjMod11('11222333000181'), isTrue);
      expect(AuthenticValuationAndB2bService.isValidCnpjMod11('11222333000182'), isFalse);
      expect(AuthenticValuationAndB2bService.isValidCnpjMod11('00000000000000'), isFalse);
      expect(AuthenticValuationAndB2bService.isValidCnpjMod11('12345'), isFalse);
    });

    test('calcula MRR, ARR e descontos trimestral (-8%) e anual (-18%) exatos em centavos', () {
      final monthly = AuthenticValuationAndB2bService.quoteB2bSubscription(
        plan: B2bPlanTier.condominioEssencial,
        cycle: B2bBillingCycle.monthly,
      );
      expect(monthly.mrrCents, 49000);
      expect(monthly.arrEquivalentCents, 588000);
      expect(monthly.annualSavingsCents, 0);

      final quarterly = AuthenticValuationAndB2bService.quoteB2bSubscription(
        plan: B2bPlanTier.imobiliariaPro,
        cycle: B2bBillingCycle.quarterly,
      );
      expect(quarterly.mrrCents, 229080); // 249000 * 0.92
      expect(quarterly.arrEquivalentCents, 2748960);

      final annual = AuthenticValuationAndB2bService.quoteB2bSubscription(
        plan: B2bPlanTier.seguradoraWhiteLabel,
        cycle: B2bBillingCycle.annual,
      );
      expect(annual.mrrCents, 1221800); // 1490000 * 0.82
      expect(annual.arrEquivalentCents, 14661600);
      expect(annual.annualSavingsCents, 3218400);
    });
  });

  group('Embedded Fintech: Antecipação D+0 (2,2%) & Rebate B2B NF-e (0% p/ prestador)', () {
    test('conserva exatamente 100% dos centavos na antecipação D+N -> D+0 (220 bps)', () {
      final quote = AuthenticValuationAndB2bService.quoteInstantAdvance(
        grossMaturingCents: 15300, // R$ 153,00 líquidos em maturação
        feeBps: 220,
        providerRts: 84.5,
      );
      expect(quote.eligible, isTrue);
      expect(quote.advanceFeeCents, 337); // R$ 3,37
      expect(quote.netCreditedCents, 14963); // R$ 149,63
      expect(quote.conservesExactCents, isTrue);
      expect(quote.netCreditedCents + quote.advanceFeeCents, 15300);
    });

    test('bloqueia antecipação D+0 em disputa aberta, dívida Clawback, RTS < 70 ou valor < R\$ 10', () {
      expect(
        AuthenticValuationAndB2bService.quoteInstantAdvance(
          grossMaturingCents: 20000,
          hasOpenDispute: true,
        ).rejectionCode,
        'ERR_CIRCUIT_BREAKER_ACTIVE',
      );
      expect(
        AuthenticValuationAndB2bService.quoteInstantAdvance(
          grossMaturingCents: 20000,
          clawbackDebtCents: 500,
        ).rejectionCode,
        'ERR_CLAWBACK_DEBT_ACTIVE',
      );
      expect(
        AuthenticValuationAndB2bService.quoteInstantAdvance(
          grossMaturingCents: 20000,
          providerRts: 69.9,
        ).rejectionCode,
        'ERR_TRUST_SCORE_MINIMUM',
      );
      expect(
        AuthenticValuationAndB2bService.quoteInstantAdvance(
          grossMaturingCents: 999,
        ).rejectionCode,
        'ERR_MINIMUM_ADVANCE_AMOUNT',
      );
    });

    test('calcula Rebate B2B sobre NF-e mantendo estritamente 0 centavos cobrados do trabalhador', () {
      final rebate = AuthenticValuationAndB2bService.quoteSupplierRebate(
        verifiedMaterialsCents: 100000, // R$ 1.000,00 em peças com NF-e 44 dígitos
        rebateBps: 400, // 4,0% pagos pelo distribuidor homologado
      );
      expect(rebate.rebateRevenueCents, 4000); // R$ 40,00 para a plataforma
      expect(rebate.workerFeeChargedCents, 0); // 0% cobrado do prestador
    });
  });

  group('Auditoria de Valuation com Autenticidade Verdadeira (Zero Autoengano)', () {
    test('SANDBOX_PRE_CNPJ bloqueia qualquer inflação de receita e retorna estritamente o piso IP R\$ 1,85 Mi', () {
      final snap = AuthenticValuationAndB2bService.computeAuthenticValuationSnapshot(
        operatingMode: 'SANDBOX_PRE_CNPJ',
        b2c90dPlatformFeeCents: 99999999, // Mesmo com dados de teste no banco, jamais infla!
        b2bPaidVerifiedArrCents: 88888888,
      );
      expect(snap.isProductionSlu, isFalse);
      expect(snap.totalNetRevenueAnnualCents, 0);
      expect(snap.commercialSumOfPartsCents, 0);
      expect(snap.dcf5YearPresentValueCents, 0);
      expect(snap.authenticMarketValuationCents, 185000000); // R$ 1.850.000,00
      expect(snap.remainingGapTo50mCents, 4815000000); // R$ 48.150.000,00
      expect(snap.progressTo50mPct, 3.70);
    });

    test('PRODUCTION_SLU atinge R\$ 50,31 Mi (SOTP) e > R\$ 53 Mi (DCF 5a) nos marcos auditados de Série A', () {
      final snap = AuthenticValuationAndB2bService.computeAuthenticValuationSnapshot(
        operatingMode: 'PRODUCTION_SLU',
        b2bPaidVerifiedArrCents: 486000000, // R$ 4,86 Mi ARR SaaS B2B
        b2c90dPlatformFeeCents: 96375000, // R$ 3,855 Mi/ano Net Rev B2C
        fintech90dFeeCents: 12375000, // R$ 495 mil/ano Antecipação D+0
        supplierRebate90dCents: 10000000, // R$ 400 mil/ano Rebate B2B NF-e
        b2bPaidOrganizationsCount: 348,
        b2cCompletedJobs90d: 31725,
      );
      expect(snap.isProductionSlu, isTrue);
      expect(snap.valuationStage, 'SERIES_A_SCALE_STAGE');
      expect(snap.totalNetRevenueAnnualCents, 961000000); // R$ 9,61 Mi Receita Líquida Anualizada
      expect(snap.commercialSumOfPartsCents, 5030650000); // R$ 50.306.500,00
      expect(snap.dcf5YearPresentValueCents, greaterThan(5300000000)); // > R$ 53,00 Mi no DCF 5 anos
      expect(snap.authenticMarketValuationCents, 5030650000);
      expect(snap.remainingGapTo50mCents, 0);
      expect(snap.progressTo50mPct, 100.0);
    });
  });

  group('Widgets Executivos & Portal ABNT B2B', () {
    testWidgets('FounderAuthenticValuationCard renderiza piso IP honesto, respeita blur e expande rota 50M', (tester) async {
      final sandboxTreasury = FounderDashboardSnapshot.emptyZero().bivalentTreasury;
      final sandboxSnap = AuthenticValuationAndB2bService.computeAuthenticValuationSnapshot(
        operatingMode: 'SANDBOX_PRE_CNPJ',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: FounderSovereignTokens.buildTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: FounderAuthenticValuationCard(
                treasuryState: sandboxTreasury,
                dreWindowNetRevenueCents: 0,
                valuationOverride: sandboxSnap,
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey<String>('ceo-authentic-valuation-card')), findsOneWidget);
      expect(find.textContaining('1.850.000,00'), findsOneWidget);
      expect(find.textContaining('Zero Autoengano'), findsOneWidget);

      final toggleFinder = find.byKey(const ValueKey<String>('ceo-toggle-50m-roadmap-btn'));
      await tester.ensureVisible(toggleFinder);
      await tester.pumpAndSettle();
      await tester.tap(toggleFinder);
      await tester.pumpAndSettle();
      expect(find.textContaining('Escala SaaS B2B ABNT NBR 5674'), findsOneWidget);

      // Verifica máscara de privacidade executiva
      await tester.pumpWidget(
        MaterialApp(
          theme: FounderSovereignTokens.buildTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: FounderAuthenticValuationCard(
                treasuryState: sandboxTreasury,
                dreWindowNetRevenueCents: 0,
                valuationOverride: sandboxSnap,
                privacyBlurActive: true,
              ),
            ),
          ),
        ),
      );
      expect(find.text('R\$ •••••'), findsWidgets);
    });

    testWidgets('B2bAbntPassportPortalCard abre modais de Cronograma Preventivo e Verificador SHA-256', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: B2bAbntPassportPortalCard(
                defaultPropertyLabel: 'Condomínio Residencial Mantiqueira',
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey<String>('b2b-abnt-passport-portal-card')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('open-b2b-verifier-portal-btn')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Verificador Criptográfico Zero-PII'), findsOneWidget);
    });
  });
}
