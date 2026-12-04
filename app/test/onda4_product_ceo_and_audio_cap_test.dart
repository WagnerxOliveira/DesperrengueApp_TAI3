import 'dart:async';
import 'dart:io';

import 'package:desperrengue_app/core/analytics/founder_dashboard_models.dart';
import 'package:desperrengue_app/core/models/fintech_warranty_models.dart';
import 'package:desperrengue_app/core/models/marketplace_models.dart';
import 'package:desperrengue_app/core/models/user_profile.dart';
import 'package:desperrengue_app/core/security/perceptual_hash_guard.dart';
import 'package:desperrengue_app/core/security/zero_trust_bilateral_security_engine.dart';
import 'package:desperrengue_app/core/services/audio_capture_service.dart';
import 'package:desperrengue_app/core/services/document_ocr_and_liveness_service.dart';
import 'package:desperrengue_app/core/services/job_service.dart';
import 'package:desperrengue_app/core/services/provider_service.dart';
import 'package:desperrengue_app/core/services/warranty_escrow_service.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/core/ui/image_picking.dart';
import 'package:desperrengue_app/features/client/presentation/completion_screens.dart';
import 'package:desperrengue_app/features/client/presentation/order_tracking_screen.dart';
import 'package:desperrengue_app/features/client/presentation/request_wizard.dart';
import 'package:desperrengue_app/features/founder/presentation/founder_live_sheets_and_radar.dart';
import 'package:desperrengue_app/features/provider/presentation/provider_execution_screens.dart';
import 'package:desperrengue_app/features/provider/presentation/provider_profile_screens.dart';
import 'package:desperrengue_app/features/shared/presentation/fintech_warranty_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAudioRecorder extends Fake implements AudioRecorder {
  bool started = false;
  bool stopped = false;
  String? recordedPath;
  final StreamController<Amplitude> ampCtrl = StreamController<Amplitude>.broadcast();

  @override
  Future<bool> hasPermission({bool request = true}) async => true;

  @override
  Future<bool> isEncoderSupported(AudioEncoder encoder) async =>
      encoder == AudioEncoder.aacLc;

  @override
  Future<void> start(RecordConfig config, {required String path}) async {
    started = true;
    stopped = false;
    recordedPath = path;
    final f = File(path);
    await f.writeAsBytes(Uint8List.fromList(List<int>.filled(2048, 0x42)));
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) => ampCtrl.stream;

  @override
  Future<String?> stop() async {
    stopped = true;
    return recordedPath;
  }

  @override
  Future<void> cancel() async {
    stopped = true;
  }

  @override
  Future<void> dispose() async {
    await ampCtrl.close();
  }
}

class _StubJobService extends Fake implements JobService {
  final List<Map<String, dynamic>> storedEvidence = <Map<String, dynamic>>[];

  @override
  Future<List<Map<String, dynamic>>> evidence(String jobId) async =>
      List<Map<String, dynamic>>.from(storedEvidence);

  @override
  Future<String?> jobReport(String jobId) async => '';

  @override
  Future<void> addEvidence({
    required String jobId,
    required String slot,
    required Uint8List bytes,
    required String ext,
  }) async {
    storedEvidence.removeWhere((e) => e['slot'] == slot);
    storedEvidence.add(<String, dynamic>{
      'id': 'ev-$slot',
      'slot': slot,
      'path': 'evidence/$jobId/$slot.$ext',
    });
  }

  @override
  Future<void> removeEvidence(String evidenceId) async {
    storedEvidence.removeWhere((e) => e['id'] == evidenceId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );
  });

  group('Onda 1.2 — PlatformAudioCaptureEngine auto-stop defensivo em maxDuration', () {
    test('encerra automaticamente a gravação ao atingir maxDuration e devolve o áudio no stop()', () async {
      final fakeRecorder = _FakeAudioRecorder();
      var maxReachedCallbackFired = false;
      final engine = PlatformAudioCaptureEngine(
        recorder: fakeRecorder,
        minDuration: const Duration(milliseconds: 20),
        minBytes: 512,
        maxDuration: const Duration(milliseconds: 90),
        onMaxDurationReached: () {
          maxReachedCallbackFired = true;
        },
      );

      expect(PlatformAudioCaptureEngine.maxRecordingDuration, const Duration(minutes: 3));
      await engine.start();
      expect(engine.isRecording, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 160));
      expect(fakeRecorder.stopped, isTrue);
      expect(engine.isRecording, isFalse);
      expect(maxReachedCallbackFired, isTrue);

      final clip = await engine.stop();
      expect(clip, isNotNull);
      expect(clip!.bytes.lengthInBytes, equals(2048));
      await engine.dispose();
    });
  });

  group('Onda 4.1 (ENG-07) — Persistência Fiscal/Garantia e Captura Forense Câmera-Only', () {
    testWidgets('OrderTrackingScreen persiste aprovação/contestação fiscal e mediação de garantia 90d', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final reviewedCalls = <({String id, bool approved})>[];
      final mediationCalls = <({WarrantyResolutionLayer layer, String reason})>[];

      final job = Job.fromMap(<String, dynamic>{
        'id': '11111111-2222-4333-8444-555555555555',
        'client_id': 'client-1',
        'provider_id': 'prov-1',
        'title': 'Reparo hidráulico completo',
        'description': 'Troca de registro no banheiro',
        'category': 'Encanador',
        'urgency': 'scheduled',
        'status': 'in_progress',
        'payment_status': 'escrow',
        'agreed_price': 250.0,
        'address_summary': 'Centro, Poços de Caldas - MG',
        'created_at': DateTime.utc(2026, 11, 29, 12).toIso8601String(),
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: OrderTrackingScreen(
            job: job,
            fiscalDocsLoader: (_) async => <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'doc-uuid-001',
                'fiscal_document_mode': 'NFE_55',
                'emitter_cnpj': '11222333000181',
                'receipt_number': '1234-1',
                'declared_material_amount': 85.00,
                'clawback_triggered': false,
                'client_approved': false,
              },
            ],
            fiscalReviewInvoker: (docId, approved) async {
              reviewedCalls.add((id: docId, approved: approved));
            },
            warrantyMediationInvoker: (layer, reason) async {
              mediationCalls.add((layer: layer, reason: reason));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Aprova comprovante fiscal -> dispara fiscalReviewInvoker(approved: true)
      final approveBtn = find.text('Aprovar cupom');
      await tester.scrollUntilVisible(
        approveBtn,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(approveBtn);
      await tester.pumpAndSettle();
      expect(reviewedCalls.length, equals(1));
      expect(reviewedCalls.single.id, equals('doc-uuid-001'));
      expect(reviewedCalls.single.approved, isTrue);

      // Contestação subsequente -> dispara fiscalReviewInvoker(approved: false)
      final approvedChip = find.text('Aprovado');
      await tester.tap(approvedChip);
      await tester.pumpAndSettle();
      expect(reviewedCalls.length, equals(2));
      expect(reviewedCalls.last.approved, isFalse);

      // 2. Abre Central de Garantia em 3 Camadas e aciona mediação -> dispara warrantyMediationInvoker
      final openWarrantyBtn = find.textContaining('Central de Garantia em 3 Camadas');
      await tester.scrollUntilVisible(
        openWarrantyBtn,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(openWarrantyBtn);
      await tester.pumpAndSettle();

      final triggerLayer2Btn = find.text('Acionar Camada 2');
      await tester.ensureVisible(triggerLayer2Btn);
      await tester.tap(triggerLayer2Btn);
      await tester.pumpAndSettle();
      expect(mediationCalls.length, equals(1));
      expect(
        mediationCalls.single.layer,
        equals(WarrantyResolutionLayer.layer2EscrowHoldRetention),
      );
    });

    testWidgets('CompletionScreen (JobStatus.completed) persiste acionamento da Garantia de 90 Dias no servidor', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mediationCalls = <({WarrantyResolutionLayer layer, String reason})>[];
      final completedJob = Job.fromMap(<String, dynamic>{
        'id': 'job-completed-warranty-001',
        'client_id': 'client-1',
        'provider_id': null,
        'title': 'Reparo hidráulico concluído',
        'description': 'Troca de registro geral',
        'category': 'Encanador',
        'urgency': 'scheduled',
        'status': 'completed',
        'payment_status': 'released',
        'agreed_price': 240.0,
        'created_at': DateTime.utc(2026, 11, 29, 10).toIso8601String(),
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: CompletionScreen(
            job: completedJob,
            warrantyMediationInvoker: (layer, reason) async {
              mediationCalls.add((layer: layer, reason: reason));
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      final openWarrantyBtn = find.textContaining('Central de Garantia em 3 Camadas');
      await tester.scrollUntilVisible(
        openWarrantyBtn,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(openWarrantyBtn);
      await tester.pumpAndSettle();

      final triggerLayer1Btn = find.text('Acionar Camada 1');
      await tester.ensureVisible(triggerLayer1Btn);
      await tester.tap(triggerLayer1Btn);
      await tester.pumpAndSettle();

      expect(mediationCalls.length, equals(1));
      expect(
        mediationCalls.single.layer,
        equals(WarrantyResolutionLayer.layer1ProviderFreeReturn),
      );
    });

    testWidgets('ForensicSplitViewComparator exibe pHash hexadecimal completo de 16 dígitos sem truncar a 32 bits', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: const Scaffold(
            body: ForensicSplitViewComparator(
              beforePhash64: 0x000155AA55AA55AA,
              afterPhash64: 0x000123456789ABCD,
              hammingBeforeAfter: 18,
              gpsDistanceMeters: 8.5,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0x000155AA55AA55AA'), findsOneWidget);
      expect(find.text('0x000123456789ABCD'), findsOneWidget);
    });

    testWidgets('EvidenceChecklistScreen captura via câmera com dHash 64-bit e bloqueia foto duplicada', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final stubJobs = _StubJobService();
      final img1 = DocumentOcrAndLivenessService.createHighContrastForensicSampleBytes(variantSeed: 5);
      final hash1 = PerceptualHashGuard.compute64BitPerceptualHash(img1);

      var captureCount = 0;
      final job = Job.fromMap(<String, dynamic>{
        'id': 'job-ev-001',
        'client_id': 'client-1',
        'provider_id': 'prov-1',
        'title': 'Instalação de tomada',
        'description': 'Tomada 20A',
        'category': 'Eletricista',
        'urgency': 'scheduled',
        'status': 'in_progress',
        'payment_status': 'escrow',
        'agreed_price': 180.0,
        'created_at': DateTime.utc(2026, 11, 29, 10).toIso8601String(),
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: EvidenceChecklistScreen(
            job: job,
            jobServiceOverride: stubJobs,
            cameraOverride: () async {
              captureCount++;
              // Nas duas primeiras capturas entrega exatamente o mesmo pHash para testar bloqueio de duplicata!
              return CapturedForensicPhoto(
                bytes: img1,
                perceptualHash64: hash1,
                latitude: -21.7878,
                longitude: -46.5610,
                gpsAccuracyMeters: 6.0,
                isMockLocationDetected: false,
                capturedAtUtc: DateTime.now().toUtc(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Visão Geral'));
      await tester.pumpAndSettle();
      expect(captureCount, equals(1));
      expect(stubJobs.storedEvidence.length, equals(1));

      // Tenta anexar a mesma foto no 2º slot -> bloqueado pelo dHash perceptual!
      await tester.tap(find.text('Detalhes da Peça'));
      await tester.pumpAndSettle();
      expect(captureCount, equals(2));
      expect(stubJobs.storedEvidence.length, equals(1));
      expect(find.textContaining('muito parecida com outra foto'), findsOneWidget);
    });
  });

  group('Onda 4.2 (ENG-09) — Emergência Aberta (DIV-02), Marco Zero MEI/Certs (DIV-11) e Governança CEO (DIV-12)', () {
    testWidgets('RequestWizardScreen permite selecionar "Para Agora" em despacho aberto quando provider == null', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sampleBytes = DocumentOcrAndLivenessService.createHighContrastForensicSampleBytes(variantSeed: 9);
      final profile = UserProfile.fromMap(const <String, dynamic>{
        'id': 'client-open-emg',
        'full_name': 'Marina Souza',
        'address_line': 'Rua São Paulo, 100 - Centro - Poços de Caldas - MG',
        'address_city': 'Poços de Caldas - MG',
        'is_client': true,
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: RequestWizardScreen(
            profile: profile,
            category: 'Encanador',
            debugStep: 1,
            debugDescription: 'Vazamento forte no registro geral do banheiro.',
            debugImages: <PickedImage>[
              PickedImage(sampleBytes, 'jpg', 'sample.jpg'),
            ],
            openRequestsCounter: () async => 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Para Agora'));
      await tester.pumpAndSettle();

      expect(find.text('Serviço de Emergência'), findsOneWidget);
      expect(find.textContaining('especialistas verificados e disponíveis na sua região'), findsOneWidget);
    });

    testWidgets('ProviderService valida CNPJ MEI Mod-11 e EditProviderProfileScreen exibe campos Marco Zero', (tester) async {
      expect(ProviderService.isValidCnpjMod11('11.222.333/0001-81'), isTrue);
      expect(ProviderService.isValidCnpjMod11('11.222.333/0001-82'), isFalse);
      expect(ProviderService.isValidCnpjMod11('00000000000000'), isFalse);

      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: EditProviderProfileScreen(
            initialProfileOverride: UserProfile.fromMap(const <String, dynamic>{
              'id': 'prov-mz-1',
              'full_name': 'Carlos Mendes',
              'bio': 'Eletricista residencial com 10 anos de experiência.',
              'address_city': 'Poços de Caldas - MG',
              'is_provider': true,
            }),
            initialProviderRowOverride: const <String, dynamic>{
              'headline': 'Eletricista',
              'specialties': <String>['Eletricista'],
              'visit_fee': 40,
              'service_radius_km': 20,
              'mei_cnpj': '11222333000181',
              'technical_certifications': <String>['NR-10', 'SENAI'],
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final meiInput = find.byKey(const ValueKey('provider-mei-cnpj-input'));
      await tester.scrollUntilVisible(
        meiInput,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(meiInput, findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('provider-cert-chip-NR-10')),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      for (final cert in const <String>['NR-10', 'NR-35', 'SENAI', 'CREA/CFT']) {
        expect(find.byKey(ValueKey('provider-cert-chip-$cert')), findsOneWidget);
      }
    });

    testWidgets('FounderUserDetailSheet renderiza ficha executiva sem erros com zero ícones Material na árvore Founder', (tester) async {
      await tester.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final row = CeoRealUserDirectoryRow(
        userId: '22222222-3333-4444-8555-666666666666',
        fullName: 'Roberto Alves',
        city: 'Poços de Caldas - MG',
        isClient: false,
        isProvider: true,
        verificationStatus: 'ACTIVE',
        clientKycStatus: 'APPROVED',
        biometricVerified: true,
        specialties: const <String>['Eletricista'],
        ratingAvg: 4.9,
        ratingCount: 12,
        jobsDone: 15,
        clientJobsCount: 0,
        acceptingJobs: true,
        clientWalletAvailableCents: 0,
        clientWalletEscrowCents: 0,
        providerWalletCents: 25000,
        createdAt: DateTime.utc(2026, 10, 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: FounderUserDetailSheet(user: row),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Roberto Alves'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('Guardas estáticas AppSec Zero-PII, categoria SQL de mediação, ponte Asaas e Tink ProGuard', () {
      final ocrShared = File('lib/core/services/document_real_ocr_engine.dart').readAsStringSync();
      final ocrMobile = File('lib/core/services/document_real_ocr_engine_mobile.dart').readAsStringSync();
      final ocrLiveness = File('lib/core/services/document_ocr_and_liveness_service.dart').readAsStringSync();
      final combinedOcr = '$ocrShared\n$ocrMobile\n$ocrLiveness';

      expect(RegExp(r'119[\s.,;:]*787[\s.,;:]*236').hasMatch(combinedOcr), isFalse);
      expect(RegExp(r'075[\s.,;:]*640[\s.,;:]*277').hasMatch(combinedOcr), isFalse);
      expect(RegExp(r'03[/.\-1Il|]01[/.\-1Il|]1995').hasMatch(combinedOcr), isFalse);
      expect(combinedOcr.contains('CLAUDIANO<<'), isFalse);

      final trackingSrc = File('lib/features/client/presentation/order_tracking_screen.dart').readAsStringSync();
      expect(trackingSrc.contains('layer.name.toUpperCase()'), isFalse);
      expect(trackingSrc.contains("'layer2MediatedDispute'"), isFalse);
      expect(trackingSrc.contains('WarrantyResolutionLayer.layer2EscrowHoldRetention'), isTrue);
      expect(trackingSrc.contains("'EXECUTION_DEFECT'"), isTrue);
      expect(trackingSrc.contains('0x55AA55AA55AA55AA'), isFalse);

      final walletSrc = File('lib/core/services/wallet_service.dart').readAsStringSync();
      expect(walletSrc.contains("'asaas-pix-bridge'"), isTrue);
      expect(walletSrc.contains("'create_pix_charge'"), isTrue);

      final providerSrc = File('lib/core/services/provider_service.dart').readAsStringSync();
      expect(providerSrc.contains("'asaas-pix-bridge'"), isTrue);
      expect(providerSrc.contains("'dispatch_provider_withdrawal'"), isTrue);

      final proguardSrc = File('android/app/proguard-rules.pro').readAsStringSync();
      expect(proguardSrc.contains('com.google.crypto.tink.**'), isTrue);
      expect(proguardSrc.contains('com.google.android.play.core.**'), isTrue);
      expect(proguardSrc.contains('com.mr.flutter.plugin.filepicker.**'), isTrue);
      expect(proguardSrc.contains('com.llfbandit.app_links.**'), isTrue);

      final completionSrc = File('lib/features/client/presentation/completion_screens.dart').readAsStringSync();
      expect(completionSrc.contains('persistThreeLayerMediationForJob'), isTrue);

      final appGradleSrc = File('android/app/build.gradle.kts').readAsStringSync();
      expect(appGradleSrc.contains('compileSdk = 37'), isTrue);
      expect(appGradleSrc.contains('targetSdk = 36'), isTrue);
      expect(appGradleSrc.contains('isMinifyEnabled = true'), isTrue);
    });

    test('PerceptualHashGuard Web-safe 53-bit fold, paridade Cross-Platform e derivação determinística de Garantia', () {
      final BigInt maxSafeJsInt = (BigInt.one << 53) - BigInt.one;

      // Imagens reais produzem sempre inteiro não-negativo <= Number.MAX_SAFE_INTEGER em todas as plataformas
      for (final seed in <int>[3, 17, 42, 91, 137]) {
        final bytes = DocumentOcrAndLivenessService.createHighContrastForensicSampleBytes(
          variantSeed: seed,
        );
        final int pHash = PerceptualHashGuard.compute64BitPerceptualHash(bytes);
        final int dHash = PerceptualHashGuard.computeCoreRoiDHash64(bytes);
        expect(pHash, greaterThanOrEqualTo(0));
        expect(BigInt.from(pHash) <= maxSafeJsInt, isTrue);
        expect(dHash, greaterThanOrEqualTo(0));
        expect(BigInt.from(dHash) <= maxSafeJsInt, isTrue);
      }

      // Derivação determinística de pHash para Garantia de 90 dias respeita [0, 2^53-1] e evita colisão < 5 bits
      final int unperturbed = WarrantyEscrowService.deriveDeterministicSafeClaimPhash53(
        jobId: 'job-claim-det-1',
        layer: WarrantyResolutionLayer.layer2EscrowHoldRetention,
        reason: 'Infiltração persistente',
      );
      expect(unperturbed, greaterThanOrEqualTo(0));
      expect(BigInt.from(unperturbed) <= maxSafeJsInt, isTrue);

      // Mesmo se checkInPhash ou checkOutPhash coincidir exatamente com o hash base, a perturbação garante Hamming >= 5
      final int antiCollision = WarrantyEscrowService.deriveDeterministicSafeClaimPhash53(
        jobId: 'job-claim-det-1',
        layer: WarrantyResolutionLayer.layer2EscrowHoldRetention,
        reason: 'Infiltração persistente',
        checkInPhash: unperturbed,
        checkOutPhash: unperturbed,
      );
      expect(antiCollision, greaterThanOrEqualTo(0));
      expect(BigInt.from(antiCollision) <= maxSafeJsInt, isTrue);
      expect(PerceptualHashGuard.hammingDistance64(unperturbed, antiCollision), greaterThanOrEqualTo(5));

      // 0 e todos os 64 bits em 1 permanecem dentro de [0, Number.MAX_SAFE_INTEGER]
      expect(PerceptualHashGuard.foldBigInt64ToSafeJsInt53(BigInt.zero), equals(0));
      final BigInt allOnes64 = (BigInt.one << 64) - BigInt.one;
      final int foldedAllOnes = PerceptualHashGuard.foldBigInt64ToSafeJsInt53(allOnes64);
      expect(foldedAllOnes, greaterThanOrEqualTo(0));
      expect(BigInt.from(foldedAllOnes) <= maxSafeJsInt, isTrue);

      // Diferenças exclusivas nos bits superiores (53..63, metade inferior da imagem) NÃO são zeradas
      final BigInt upperFiveBits = BigInt.from(0x1F) << 59; // 5 bits altos ligados
      final int foldedUpper = PerceptualHashGuard.foldBigInt64ToSafeJsInt53(upperFiveBits);
      expect(
        PerceptualHashGuard.hammingDistanceBigInt64(
          BigInt.from(foldedUpper),
          BigInt.zero,
        ),
        equals(5),
      );

      // Desigualdade triangular d(fold(A), fold(B)) <= d_64(A, B) evita falsos negativos por ruído JPEG
      final BigInt sampleA = BigInt.parse('FEDCBA9876543210', radix: 16);
      final BigInt sampleB = sampleA ^ (BigInt.one << 15) ^ (BigInt.one << 40) ^ (BigInt.one << 60);
      final int rawDist = PerceptualHashGuard.hammingDistanceBigInt64(sampleA, sampleB);
      expect(rawDist, equals(3));
      final int foldedDist = PerceptualHashGuard.hammingDistanceBigInt64(
        BigInt.from(PerceptualHashGuard.foldBigInt64ToSafeJsInt53(sampleA)),
        BigInt.from(PerceptualHashGuard.foldBigInt64ToSafeJsInt53(sampleB)),
      );
      expect(foldedDist, lessThanOrEqualTo(rawDist));

      // ComponentCustodyProofOfLeaveEngine diferencia bits > 32 sem truncar para 32 bits
      final receiptDistinctUpperBits = ComponentCustodyProofOfLeaveEngine.validateAndBuildAtomicPinReceipt(
        scope: MaterialSplitScopeKind.componentReplacement,
        applianceNameplateOcr: 'CONSUL-CRM50-220V',
        inSituConnectedOldPartPhash64: 0x0001111122223333,
        oldVsNewPartMacroPhash64: 0x0002222233334444,
        oldPartLeavePhotoPhash64: 0x001F000000000001,
        checkInPhash64: 0x0000000000000001, // difere em 5 bits apenas nos bits 48..52 (> 32)
      );
      expect(receiptDistinctUpperBits.isReadyForPinRelease, isTrue);
      expect(receiptDistinctUpperBits.auditError, isNull);

      final receiptRecycledUpperBits = ComponentCustodyProofOfLeaveEngine.validateAndBuildAtomicPinReceipt(
        scope: MaterialSplitScopeKind.componentReplacement,
        applianceNameplateOcr: 'CONSUL-CRM50-220V',
        inSituConnectedOldPartPhash64: 0x0001111122223333,
        oldVsNewPartMacroPhash64: 0x0002222233334444,
        oldPartLeavePhotoPhash64: 0x000F000000000001,
        checkInPhash64: 0x0000000000000001, // difere em 4 bits (< 5) -> bloqueado como reciclada
      );
      expect(receiptRecycledUpperBits.isReadyForPinRelease, isFalse);
      expect(receiptRecycledUpperBits.auditError, isNotNull);
    });
  });
}
