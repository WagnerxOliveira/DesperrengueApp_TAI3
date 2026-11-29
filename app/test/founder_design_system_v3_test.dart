import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:desperrengue_app/core/analytics/founder_dashboard_models.dart';
import 'package:desperrengue_app/core/ui/app_tokens.dart';
import 'package:desperrengue_app/core/ui/design_system/tokens/app_type.dart';
import 'package:desperrengue_app/features/founder/data/founder_cockpit_repository.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_animations_and_shaders.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_cockpit_screen.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_deep_link_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DesignQaGateway implements CeoBackendGateway {
  _DesignQaGateway({
    this.loggedIn = true,
    FounderDashboardSnapshot? initialSnapshot,
  })  : _currentEmail = loggedIn ? kMonocraticCeoEmail : null,
        snapshot = initialSnapshot ?? _buildRichSampleSnapshot();

  final bool loggedIn;
  String? _currentEmail;
  String? _storedVerifierHex;
  String? _enrollmentTicket;
  String? _stepUpTokenHex;
  FounderDashboardSnapshot snapshot;
  final StreamController<String?> _authStream =
      StreamController<String?>.broadcast();

  String _verifier(String clientKeyHex) {
    return sha256
        .convert(
          utf8.encode(
            'EDGE_PEPPER_V2:DB_PEPPER_512_AES256:${clientKeyHex.toLowerCase()}',
          ),
        )
        .toString()
        .toLowerCase();
  }

  Future<FounderStepUpSession> unlockSession(FounderCockpitRepository repo) async {
    final otp = await repo.requestInitialBootstrapOtp(email: kMonocraticCeoEmail);
    final ticket = await repo.verifyInitialBootstrapOtp(
      challengeId: otp.challengeId,
      sixDigitCode: '482917',
    );
    return repo.createInitialMasterPassword(
      enrollmentTicketHex: ticket,
      masterPassword: 'K9#vM2\$pQ7!xR4&zL8',
    );
  }

  @override
  String? get currentUserEmail => _currentEmail;

  @override
  String? get currentUserId =>
      _currentEmail == null ? null : '00000000-0000-4000-8000-00000000ce01';

  @override
  Stream<String?> get authEmailChanges => _authStream.stream;

  @override
  Future<void> hydrateSovereignSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    _currentEmail = kMonocraticCeoEmail;
    _authStream.add(_currentEmail);
  }

  @override
  Future<void> signOut() async {
    _currentEmail = null;
    _stepUpTokenHex = null;
    _authStream.add(null);
  }

  @override
  Future<void> reportIntrusionCanary({
    required String canaryCode,
    required Map<String, dynamic> meta,
  }) async {}

  @override
  Future<Map<String, dynamic>> invokeVaultAuthority(
    Map<String, dynamic> body,
  ) async {
    final action = body['action']?.toString() ?? '';
    if (action == 'inspect_gate') {
      return <String, dynamic>{
        'ok': true,
        'owner_email': kMonocraticCeoEmail,
        'password_configured': _storedVerifierHex != null,
        'password_version': _storedVerifierHex == null ? 0 : 1,
      };
    }
    if (action == 'request_initial_bootstrap_otp') {
      return <String, dynamic>{
        'ok': true,
        'challenge_id': 'aaaaaaaa-bbbb-4ccc-8ddd-111111111111',
        'masked_destination': kMaskedMonocraticCeoEmail,
        'expires_at':
            DateTime.now().toUtc().add(const Duration(minutes: 5)).toIso8601String(),
        'next_cooldown_seconds': 30,
      };
    }
    if (action == 'verify_initial_bootstrap_otp') {
      _enrollmentTicket = List<String>.filled(64, 'e').join();
      return <String, dynamic>{
        'ok': true,
        'enrollment_ticket': _enrollmentTicket,
      };
    }
    if (action == 'set_initial_password') {
      final rawPw = (body['password'] ?? '').toString();
      final clientKey = (body['client_key_hex'] ?? '').toString().isNotEmpty
          ? body['client_key_hex'].toString()
          : CeoMasterPasswordCryptoEngine.deriveClientKeySync(
              rawPw,
              iterations: 1200,
            );
      _storedVerifierHex = _verifier(clientKey);
      _stepUpTokenHex = List<String>.filled(64, 'a').join();
      _currentEmail = kMonocraticCeoEmail;
      return <String, dynamic>{
        'ok': true,
        'stepup_token': _stepUpTokenHex,
        'expires_at':
            DateTime.now().toUtc().add(const Duration(minutes: 15)).toIso8601String(),
        'password_version': 1,
        'access_token': 'jwt-access-v3',
        'refresh_token': 'jwt-refresh-v3',
      };
    }
    return <String, dynamic>{'ok': true};
  }

  @override
  Future<Map<String, dynamic>> invokeTreasuryAuthority(
    Map<String, dynamic> body,
  ) async =>
      <String, dynamic>{'ok': true};

  @override
  Future<Map<String, dynamic>> callRpc(
    String functionName,
    Map<String, dynamic> params,
  ) async {
    if (functionName == 'ceo_vault_status') {
      return <String, dynamic>{
        'ok': true,
        'owner_email': kMonocraticCeoEmail,
        'pin_configured': _storedVerifierHex != null,
        'password_configured': _storedVerifierHex != null,
        'password_version': 1,
        'device_trusted': true,
        'failed_pin_attempts': 0,
      };
    }
    if (functionName == 'ceo_get_live_cockpit_snapshot') {
      return snapshot.toJson();
    }
    if (functionName == 'ceo_fetch_live_events_since') {
      return <String, dynamic>{'events': const <dynamic>[]};
    }
    return <String, dynamic>{'ok': true};
  }

  @override
  Future<void Function()> subscribeWarRoomLive({
    required void Function(CeoLiveEventItem event) onLiveEvent,
    required void Function(CeoRealtimeConnectionStatus status) onStatusChanged,
  }) async {
    onStatusChanged(CeoRealtimeConnectionStatus.liveConnected);
    return () {};
  }
}

FounderDashboardSnapshot _buildRichSampleSnapshot() {
  final dre = FounderDreCents.computeFromComponents(
    laborGrossCents: 1840000,
    materialsExemptCents: 310000,
    sosFeeRevenueCents: 24000,
    completedOrdersCount: 42,
    fixedOpexCents: 42000,
  );
  final recon = FounderThreeWayReconciliation.compute(
    pixTopupsConfirmedCents: 682500,
    ledgerNetSumCents: 682500,
    walletsAndEscrowTotalCents: 682500,
  );
  const demo = FounderDemographicsSummary(
    onlyClientsCount: 68,
    onlyProvidersCount: 24,
    dualModeBothCount: 9,
    onboardingIncompleteCount: 4,
    totalUsersCount: 105,
    newUsersInWindowCount: 27,
    kycVerifiedCount: 89,
    kycPendingCount: 6,
    kycRejectedCount: 1,
    kycNotSubmittedCount: 5,
    biometricVerifiedCount: 89,
    ocrVerifiedCount: 89,
    lgpdDeletedClientCount: 0,
    lgpdDeletedProviderCount: 0,
    lgpdDeletedAllCount: 0,
  );

  final series = <FounderDailyMetricPoint>[
    for (var i = 0; i < 10; i++)
      FounderDailyMetricPoint(
        dayIso: '2026-11-${(i + 5).toString().padLeft(2, '0')}',
        ordersCount: 3 + (i % 4),
        gmvCents: 160000 + i * 24000,
        laborCents: 130000 + i * 20000,
        materialsExemptCents: 30000 + i * 4000,
        platformRevenueCents: 17550 + i * 2700,
        poolCarveoutCents: 1950 + i * 300,
        taxDasCents: 1053 + i * 162,
        variableCostCents: 800,
        netProfitCents: 13747 + i * 2238,
        warrantyClaimsCents: 0,
      ),
  ];

  return FounderDashboardSnapshot.emptyZero(
    generatedAt: DateTime.utc(2026, 11, 26, 14, 30),
  ).copyWith(
    latestEventSeq: 120,
    demographics: demo,
    dreCents: dre,
    reconciliation: recon,
    livePulse: const CeoLiveOperationsPulse(
      openJobsCount: 4,
      awaitingPaymentCount: 2,
      scheduledJobsCount: 3,
      inProgressJobsCount: 3,
      awaitingApprovalCount: 1,
      completedAllTimeCount: 148,
      canceledInWindowCount: 2,
      disputedJobsCount: 1,
      quotesInWindowCount: 58,
      quotesPendingCount: 7,
      quotesAcceptedInWindowCount: 41,
      invitesPendingCount: 3,
      pixPendingCount: 1,
      reviewsTotalCount: 39,
      reviewsAvgBps: 4920,
    ),
    treasury: const FounderTreasurySummary(
      availableWalletsCents: 410000,
      activeExecutionEscrowCents: 272500,
      maturationD0D2Cents: 190000,
      maturationD5Cents: 145000,
      maturationD7Cents: 92000,
      availableForPixPayoutCents: 158000,
      frozenMediationCents: 35000,
      frozenUnderDuressCents: 0,
      estimatedMonthlyCdiFloatCents: 6840,
    ),
    actuarialPool: const FounderActuarialPoolSummary(
      runningBalanceCents: 98400,
      activeExposureCents: 49200,
      icaRatioBps: 20000,
      fcrLayer1Bps: 9760,
      clawbackRecoveredCents: 12000,
      claimsPaidCents: 4500,
    ),
    bivalentTreasury: CeoBivalentTreasuryState.fromJson(const <String, dynamic>{
      'operating_mode': 'SANDBOX_PRE_CNPJ',
      'beneficiary_full_name': 'Wagner Oliveira',
      'bank_display_label': 'Nubank · Chave travada CPF •••.912.346-••',
      'cumulative_platform_revenue_135_cents': 272400,
      'das_6pct_unpaid_provision_cents': 16344,
      'das_6pct_paid_cents': 0,
      'corporate_expenses_paid_cents': 42000,
      'corporate_expenses_scheduled_cents': 15000,
      'prior_distributions_cents': 0,
      'safety_buffer_cents': 30000,
      'withdrawable_profit_cents': 169056,
      'duress_mode_status': 'NORMAL',
    }),
    sluGoLiveSemaphore: CeoSluGoLiveSemaphore.fromJson(const <String, dynamic>{
      'operating_mode': 'SANDBOX_PRE_CNPJ',
      'all_four_criteria_green': false,
      'criteria_green_count': 3,
      'zero_drift_days_elapsed': 7,
      'zero_drift_target_days': 7,
      'sandbox_payouts_tested_count': 3,
      'criterion_1_stability_7d_ok': true,
      'criterion_2_p0_p1_zeroed_ok': true,
      'pocos_providers_total_count': 14,
      'pocos_providers_active_count': 9,
      'pocos_providers_ideal_target': 20,
      'criterion_3_pocos_liquidity_ok': false,
      'takeoff_reserve_saved_cents': 130000,
      'takeoff_reserve_min_cents': 100000,
      'takeoff_reserve_target_cents': 130000,
      'criterion_4_takeoff_reserve_ok': true,
      'legal_mandate_accepted_users_count': 64,
      'legal_mandate_providers_count': 19,
    }),
    dailySeries: series,
    liveMapPoints: <CeoLiveMapPoint>[
      CeoLiveMapPoint(
        jobId: 'job-1',
        orderCode: '#DESP-401',
        title: 'Quadro Disjuntor Trifásico',
        categoryName: 'Eletricista',
        status: 'in_progress',
        escrowStatus: 'HELD',
        urgency: 'immediate',
        lat: -21.7879,
        lng: -46.5613,
        isExactPin: true,
        amountCents: 48000,
        neighborhood: 'Centro',
        city: 'Poços de Caldas',
        uf: 'MG',
        clientName: 'Rafael Mendes',
        providerName: 'Marcos Técnica',
        createdAt: DateTime.utc(2026, 11, 26, 13, 15),
      ),
      CeoLiveMapPoint(
        jobId: 'job-2',
        orderCode: '#DESP-402',
        title: 'Caça-Vazamento Hidráulico',
        categoryName: 'Encanador',
        status: 'scheduled',
        escrowStatus: 'HELD',
        urgency: 'scheduled',
        lat: -21.7940,
        lng: -46.5720,
        isExactPin: true,
        amountCents: 32000,
        neighborhood: 'Jardim Country Club',
        city: 'Poços de Caldas',
        uf: 'MG',
        clientName: 'Beatriz Costa',
        providerName: 'Paulo Andrade',
        createdAt: DateTime.utc(2026, 11, 26, 13, 45),
      ),
    ],
    recentOrdersMicroPnl: <OrderMicroPnlRecord>[
      OrderMicroPnlRecord(
        orderCode: '#DESP-401',
        jobId: 'job-1',
        title: 'Quadro Disjuntor Trifásico',
        categoryName: 'Eletricista',
        neighborhood: 'Centro',
        createdAt: DateTime.utc(2026, 11, 26, 13, 15),
        status: 'in_progress',
        clientName: 'Rafael Mendes',
        providerName: 'Marcos Técnica',
        gmvCents: 48000,
        laborCents: 40000,
        materialsExemptCents: 8000,
        nfeVerified: true,
        providerNetCents: 34000,
        platformFeeCents: 5400,
        poolCarveoutCents: 600,
        taxDasCents: 324,
        pixCloudCostCents: 150,
        netMarginCents: 4926,
        escrowStatus: 'HELD',
      ),
    ],
    liveEvents: <CeoLiveEventItem>[
      CeoLiveEventItem(
        eventSeq: 120,
        eventType: 'PIX_ESCROW_CONFIRMED',
        severity: 'FINANCE',
        title: 'PIX protegido confirmado #DESP-401',
        subtitle: 'Eletricista · Centro, Poços de Caldas',
        entityTable: 'jobs',
        entityId: 'job-1',
        amountCents: 48000,
        metadata: const <String, dynamic>{'job_id': 'job-1'},
        occurredAt: DateTime.utc(2026, 11, 26, 13, 18),
      ),
    ],
    trustedDevices: <CeoTrustedDeviceItem>[
      CeoTrustedDeviceItem(
        deviceId: 'dev-ceo-1',
        deviceLabel: 'Desperrengue CEO · Dispositivo Titular',
        fingerprintPrefix: 'f1e2d3c4b5a6',
        isCurrentDevice: true,
        boundAt: DateTime.utc(2026, 11, 10, 9, 0),
        lastSeenAt: DateTime.utc(2026, 11, 26, 14, 25),
      ),
    ],
  );
}

Widget _wrapV3TestApp({
  required Widget child,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  final theme = FounderSovereignTokens.buildTheme();
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const <Locale>[Locale('pt', 'BR')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.dark,
      builder: (context, inner) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: textScaler),
          child: inner ?? const SizedBox.shrink(),
        );
      },
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Obsidian Horology & Private Wealth v3.0 — Design System Audit', () {
    test('Hermetic Theme: zero public-app blue leak in ColorScheme, AppTokens or component themes', () {
      final theme = FounderSovereignTokens.buildTheme();
      final tokens = theme.extension<AppTokens>();
      expect(tokens, isNotNull);

      const forbiddenBlueInts = <int>{
        0xFF5B8DE0,
        0xFF60A5FA,
        0xFF1D4ED8,
        0xFF003366,
        0xFF2563EB,
      };

      void assertNotPublicBlue(Color? color, String label) {
        if (color == null) return;
        expect(
          forbiddenBlueInts.contains(color.toARGB32()),
          isFalse,
          reason: 'Token "$label" leaked public-app blue ($color).',
        );
      }

      expect(
        theme.scaffoldBackgroundColor,
        equals(FounderSovereignTokens.obsidianBackground),
      );
      expect(
        theme.colorScheme.primary,
        equals(FounderSovereignTokens.imperialGold),
      );

      assertNotPublicBlue(theme.colorScheme.primary, 'colorScheme.primary');
      assertNotPublicBlue(theme.colorScheme.secondary, 'colorScheme.secondary');
      assertNotPublicBlue(theme.colorScheme.surface, 'colorScheme.surface');
      assertNotPublicBlue(theme.colorScheme.outline, 'colorScheme.outline');
      assertNotPublicBlue(
        theme.colorScheme.surfaceContainerHighest,
        'colorScheme.surfaceContainerHighest',
      );

      assertNotPublicBlue(tokens!.background, 'AppTokens.background');
      assertNotPublicBlue(tokens.surface, 'AppTokens.surface');
      assertNotPublicBlue(tokens.card, 'AppTokens.card');
      assertNotPublicBlue(tokens.raised, 'AppTokens.raised');
      assertNotPublicBlue(tokens.brand, 'AppTokens.brand');
      assertNotPublicBlue(tokens.accent, 'AppTokens.accent');
      assertNotPublicBlue(tokens.accentInk, 'AppTokens.accentInk');
      assertNotPublicBlue(tokens.clientAccent, 'AppTokens.clientAccent');
      assertNotPublicBlue(tokens.providerAccent, 'AppTokens.providerAccent');

      const states = <WidgetState>{};
      assertNotPublicBlue(
        theme.outlinedButtonTheme.style?.foregroundColor?.resolve(states),
        'outlinedButton.foregroundColor',
      );
      assertNotPublicBlue(
        theme.outlinedButtonTheme.style?.side?.resolve(states)?.color,
        'outlinedButton.side',
      );
      assertNotPublicBlue(
        theme.textButtonTheme.style?.foregroundColor?.resolve(states),
        'textButton.foregroundColor',
      );
      assertNotPublicBlue(
        theme.filledButtonTheme.style?.backgroundColor?.resolve(states),
        'filledButton.backgroundColor',
      );
      assertNotPublicBlue(
        theme.chipTheme.selectedColor,
        'chipTheme.selectedColor',
      );
      assertNotPublicBlue(
        theme.sliderTheme.activeTrackColor,
        'sliderTheme.activeTrackColor',
      );
      assertNotPublicBlue(
        theme.sliderTheme.thumbColor,
        'sliderTheme.thumbColor',
      );
      assertNotPublicBlue(
        theme.textSelectionTheme.cursorColor,
        'textSelection.cursorColor',
      );
      assertNotPublicBlue(
        theme.progressIndicatorTheme.color,
        'progressIndicator.color',
      );
      assertNotPublicBlue(
        theme.dialogTheme.backgroundColor,
        'dialogTheme.backgroundColor',
      );
      assertNotPublicBlue(
        theme.bottomSheetTheme.backgroundColor,
        'bottomSheetTheme.backgroundColor',
      );
    });

    test('WCAG 2.1 Contrast Ratios meet executive AAA/AA readability standards', () {
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.primaryInk,
          FounderSovereignTokens.obsidianBackground,
        ),
        greaterThanOrEqualTo(12.0),
      );
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.secondaryInk,
          FounderSovereignTokens.obsidianCard,
        ),
        greaterThanOrEqualTo(7.0),
      );
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.mutedInk,
          FounderSovereignTokens.obsidianCard,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.obsidianBackground,
          FounderSovereignTokens.imperialGold,
        ),
        greaterThanOrEqualTo(8.0),
      );
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.obsidianBackground,
          FounderSovereignTokens.imperialGoldBright,
        ),
        greaterThanOrEqualTo(9.0),
      );
      expect(
        AppTokens.contrast(
          FounderSovereignTokens.solvencyEmerald,
          FounderSovereignTokens.obsidianCard,
        ),
        greaterThanOrEqualTo(6.0),
      );
    });

    test('Typography hierarchy maps PlusJakartaSans to display/title and Inter + tnum to body/metrics', () {
      final theme = FounderSovereignTokens.buildTheme();
      expect(theme.textTheme.displayLarge?.fontFamily, equals(AppFonts.jakarta));
      expect(theme.textTheme.titleLarge?.fontFamily, equals(AppFonts.jakarta));
      expect(theme.textTheme.bodyMedium?.fontFamily, equals(AppFonts.inter));

      final heroStyle = FounderSovereignTokens.displayHeroStyle();
      expect(heroStyle.fontFamily, equals(AppFonts.jakarta));
      expect(
        heroStyle.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );

      final monoStyle = FounderSovereignTokens.monoMetric();
      expect(
        monoStyle.fontFeatures,
        contains(const FontFeature.tabularFigures()),
      );
    });

    testWidgets(
      'Multi-viewport zero-overflow sweep across Auth Gate and all 5 Unlocked Tabs (320x640 @ 1.2x, 390x844, 1440x900)',
      (tester) async {
        // 1. Auth Vault Gate at 390x844
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final authGw = _DesignQaGateway(loggedIn: false);
        final authRepo = FounderCockpitRepository(
          gateway: authGw,
          pbkdf2Iterations: 1200,
        );
        addTearDown(authRepo.dispose);

        final links = FounderDeepLinkCoordinator(
          getInitialLinkOverride: () async => null,
          uriStreamOverride: const Stream<Uri>.empty(),
        );
        addTearDown(links.dispose);

        await tester.pumpWidget(
          _wrapV3TestApp(
            child: FounderCockpitScreen(
              repository: authRepo,
              deepLinkCoordinator: links,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey<String>('founder-sovereign-auth-gate-scaffold')),
          findsOneWidget,
        );

        // 2. Unlocked 5-Tab War Room across 320x640 @ 1.2x, 390x844, and 1440x900
        final gw = _DesignQaGateway(loggedIn: true);
        final repo = FounderCockpitRepository(
          gateway: gw,
          pbkdf2Iterations: 1200,
        );
        addTearDown(repo.dispose);
        await tester.runAsync(() => gw.unlockSession(repo));

        const viewports = <({Size size, TextScaler scaler, String label})>[
          (
            size: Size(320, 640),
            scaler: TextScaler.linear(1.2),
            label: '320x640 @ 1.2x',
          ),
          (
            size: Size(390, 844),
            scaler: TextScaler.noScaling,
            label: '390x844',
          ),
          (
            size: Size(1440, 900),
            scaler: TextScaler.noScaling,
            label: '1440x900',
          ),
        ];

        for (final vp in viewports) {
          await tester.binding.setSurfaceSize(vp.size);
          await tester.pumpWidget(
            _wrapV3TestApp(
              textScaler: vp.scaler,
              child: FounderCockpitScreen(
                key: ValueKey<String>('screen-${vp.label}'),
                repository: repo,
                deepLinkCoordinator: links,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(
            tester.takeException(),
            isNull,
            reason: 'Exception on initial render at ${vp.label}',
          );

          for (var tab = 0; tab < 5; tab++) {
            await tester.tap(find.byKey(ValueKey<String>('ceo-nav-tab-$tab')));
            await tester.pump(const Duration(milliseconds: 300));
            expect(
              tester.takeException(),
              isNull,
              reason: 'Overflow or layout exception on tab $tab at ${vp.label}',
            );
          }

          // Switch back to Tab 1 and exercise J-Curve + Actuarial Gauge stages
          await tester.tap(find.byKey(const ValueKey<String>('ceo-nav-tab-1')));
          await tester.pump(const Duration(milliseconds: 250));
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey<String>('ceo-interactive-chart-stage-card')),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          final pill1 =
              find.byKey(const ValueKey<String>('ceo-finance-chart-pill-1'));
          await tester.ensureVisible(pill1);
          await tester.pump(const Duration(milliseconds: 120));
          await tester.tap(pill1);
          await tester.pump(const Duration(milliseconds: 260));
          expect(
            find.byKey(const ValueKey<String>('founder-chart-2-jcurve')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);

          final pill3 =
              find.byKey(const ValueKey<String>('ceo-finance-chart-pill-3'));
          await tester.ensureVisible(pill3);
          await tester.pump(const Duration(milliseconds: 120));
          await tester.tap(pill3);
          await tester.pump(const Duration(milliseconds: 260));
          expect(
            find.byKey(
              const ValueKey<String>('founder-chart-7-actuarial-speedometer'),
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
