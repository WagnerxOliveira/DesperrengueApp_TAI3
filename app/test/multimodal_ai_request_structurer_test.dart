import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:desperrengue_app/core/models/smart_triage_models.dart';
import 'package:desperrengue_app/core/models/user_profile.dart';
import 'package:desperrengue_app/core/services/audio_capture_service.dart';
import 'package:desperrengue_app/core/services/multimodal_request_ai_service.dart';
import 'package:desperrengue_app/core/services/smart_triage_service.dart';
import 'package:desperrengue_app/core/services/text_refine_service.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/core/ui/duotone_service_icons.dart';
import 'package:desperrengue_app/core/ui/image_picking.dart';
import 'package:desperrengue_app/core/utils/image_metadata_stripper.dart';
import 'package:desperrengue_app/core/utils/structured_voice_brief.dart';
import 'package:desperrengue_app/features/client/presentation/request_wizard.dart';
import 'package:desperrengue_app/features/client/presentation/voice_dictation.dart';
import 'package:desperrengue_app/features/shared/presentation/smart_triage_widgets.dart';

class _FakeAudioCapture implements AudioCaptureEngine {
  _FakeAudioCapture({this.permitted = true, this.throwTooShort = false});

  final bool permitted;
  final bool throwTooShort;
  bool recording = false;
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  void Function(double level)? _onLevel;

  @override
  bool get isRecording => recording;

  @override
  Future<bool> hasPermission({bool request = true}) async => permitted;

  @override
  Future<void> start({void Function(double level)? onLevel}) async {
    startCalls++;
    recording = true;
    _onLevel = onLevel;
  }

  void emitLevel(double level) => _onLevel?.call(level);

  @override
  Future<AiAudioAttachment?> stop() async {
    stopCalls++;
    recording = false;
    if (throwTooShort) throw const AudioClipTooShortException();
    return AiAudioAttachment.fromBytes(
      bytes: Uint8List.fromList(List<int>.filled(64, 11)),
      fileName: 'gravacao_cliente.m4a',
    );
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    recording = false;
  }

  @override
  Future<void> dispose() async {
    recording = false;
  }
}

class _FakeSpeech implements SpeechEngine {
  bool listening = false;
  late void Function(String words, bool isFinal) _onResult;

  @override
  bool get isListening => listening;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async =>
      true;

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    void Function(double level)? onLevel,
    String localeId = 'pt_BR',
  }) async {
    _onResult = onResult;
    listening = true;
  }

  void say(String words, {bool isFinal = false}) {
    _onResult(words, isFinal);
  }

  @override
  Future<void> stop() async {
    listening = false;
  }
}

final Uint8List _tinyPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

const _testProfile = UserProfile(
  id: 'cli-multimodal-1',
  fullName: 'Wagner Oliveira',
  isClient: true,
  isProvider: false,
  verificationStatus: VerificationStatus.active,
  addressLine: 'Rua Padre José, 100 - Centro - Santa Rita do Sapucaí - MG',
  addressCity: 'Santa Rita do Sapucaí - MG',
);

Widget _host(Widget child, {UserMode? mode = UserMode.client, Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: AppTheme.resolve(mode, brightness),
      home: child,
    );

void _bigScreen(WidgetTester t, {double w = 1080, double h = 4000}) {
  t.view.physicalSize = Size(w, h);
  t.view.devicePixelRatio = 2.0;
  addTearDown(t.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('1. StructuredVoiceBrief Multimodal & Parser Reverso', () {
    test('fromAiJson, toStructuredText e tryParseStructuredText preservam escopo e análise visual', () {
      final brief = StructuredVoiceBrief.fromAiJson(
        const <String, dynamic>{
          'headline': 'Troca de disjuntor aquecendo no quadro elétrico',
          'problem_summary':
              'Disjuntor do chuveiro apresenta sinais de aquecimento e precisa de avaliação e troca.',
          'service_scope': 'Avaliar fiação, testar corrente elétrica e substituir disjuntor se necessário.',
          'location_and_equipment': 'Quadro elétrico · Disjuntor bipolar — Banheiro',
          'observed_symptoms': ['Desarma ao ligar no modo quente'],
          'visual_findings': [
            'Terminal superior com sinal de escurecimento térmico',
            'Disjuntor de 32A aparentemente frouxo no trilho',
          ],
          'photo_summaries': [
            {
              'photo_index': 1,
              'caption': 'Quadro aberto com disjuntor de 32A escurecido',
              'suggested_action': 'Substituir disjuntor e revisar reaperto dos cabos',
            },
          ],
          'timeline_and_context': 'Começou ontem à noite',
          'client_actions_or_notes': 'Chave geral desligada por precaução',
          'urgency_and_availability': 'Hoje após 14h',
          'suggested_category': 'Eletricista',
          'safety_risk': 'attention',
          'audio_transcript': 'O disjuntor do banheiro esquentou ontem e desliguei tudo.',
          'client_guidance': 'Se quiser, grave um áudio informando a voltagem do chuveiro.',
          'analysis_mode': 'multimodal_fusion',
        },
        rawTranscript: 'O disjuntor do banheiro esquentou ontem e desliguei tudo.',
        source: 'ai_gemini',
      );

      expect(brief.suggestedCategory, 'Elétrica');
      expect(brief.hasVisualAnalysis, isTrue);
      expect(brief.photoSummaries, hasLength(1));
      expect(brief.photoSummaries.first.suggestedAction, contains('reaperto'));
      expect(brief.clientGuidance, contains('voltagem'));

      final text = brief.toStructuredText(maxLength: 1200);
      expect(text, isNot(contains('RESUMO:')));
      expect(text, contains('• O que precisa ser feito:'));
      expect(text, contains('• Onde fica / Qual item:'));
      expect(text, contains('• Detalhes na foto:'));
      expect(text, contains('• O que está acontecendo:'));
      expect(text, contains('• Desde quando:'));
      expect(text, contains('• Observações:'));
      expect(text, contains('• Urgência ou melhor horário:'));

      final reparsed = StructuredVoiceBrief.tryParseStructuredText(text);
      expect(reparsed, isNotNull);
      expect(reparsed!.serviceScope, contains('Avaliar fiação'));
      expect(reparsed.visualFindings, hasLength(2));
      expect(reparsed.observedSymptoms, hasLength(1));

      final headline = SmartOrderHeadlineFormatter.formatHeadline(
        text,
        category: 'Elétrica',
        maxChars: 48,
      );
      expect(headline.startsWith('RESUMO:'), isFalse);
      expect(headline.startsWith('•'), isFalse);
      expect(headline, contains('Disjuntor'));

      // Prioridade de formatted_description vinda da IA (texto natural bem pontuado)
      final withFormatted = StructuredVoiceBrief.fromAiJson(
        const <String, dynamic>{
          'headline': 'Vazamento na torneira da cozinha',
          'formatted_description':
              'Preciso de conserto para um vazamento na cozinha.\n\n'
              '• Onde fica / Qual item: Torneira da pia da cozinha.\n'
              '• Desde quando: Começou na terça-feira.\n'
              '• Urgência ou melhor horário: Amanhã pela manhã.',
          'problem_summary': 'Preciso de conserto para um vazamento na cozinha.',
          'suggested_category': 'Encanador',
          'safety_risk': 'none',
        },
        rawTranscript: 'a torneira ta pingando',
        source: 'ai_gemini',
      );
      expect(
        withFormatted.toStructuredText(),
        startsWith('Preciso de conserto para um vazamento na cozinha.'),
      );
      expect(
        SmartOrderHeadlineFormatter.formatHeadline(withFormatted.toStructuredText()),
        'Preciso de conserto para um vazamento na cozinha.',
      );
    });

    test('normalizeCategoryName resolve aliases para as 33 categorias oficiais', () {
      expect(StructuredVoiceBrief.normalizeCategoryName('Eletricista'), 'Elétrica');
      expect(StructuredVoiceBrief.normalizeCategoryName('Ar-Condicionado'), 'Ar-condicionado');
      expect(StructuredVoiceBrief.normalizeCategoryName('Telhado / Calha'), 'Telhados e Calhas');
      expect(StructuredVoiceBrief.normalizeCategoryName('Marido de Aluguel'), 'Pequenos Reparos');
      expect(StructuredVoiceBrief.normalizeCategoryName('Hidráulica'), 'Encanador');
      expect(StructuredVoiceBrief.normalizeCategoryName('Pintor'), 'Pintura');
    });

    test('structureFromPhotosLocally não inventa fatos em foto crua e gera pré-áudio honesto quando há nota', () {
      final rawOnly = StructuredVoiceBriefEngine.structureFromPhotosLocally(
        photos: const [(caption: null, actionSuggestion: null, hasFocalPoint: false)],
        currentCategory: 'Encanador',
      );
      expect(rawOnly, isNull);

      final annotated = StructuredVoiceBriefEngine.structureFromPhotosLocally(
        photos: const [
          (
            caption: 'Sifão da pia da cozinha pingando na rosca inferior',
            actionSuggestion: 'Trocar anel de vedação ou sifão completo',
            hasFocalPoint: true,
          ),
        ],
        currentCategory: 'Encanador',
      );
      expect(annotated, isNotNull);
      expect(annotated!.isPhotoPreAudio, isTrue);
      expect(annotated.problemSummary, contains('Encanador'));
      expect(annotated.serviceScope, contains('Trocar anel de vedação'));
      expect(annotated.visualFindings, hasLength(2));
      expect(annotated.clientGuidance, isNotNull);
    });
  });

  group('2. ServiceImageAiPreparer & AiAudioAttachment', () {
    test('redimensiona imagem grande para <= 1024px e remove metadados EXIF/GPS', () async {
      final big = img.Image(width: 1600, height: 1200);
      img.fill(big, color: img.ColorRgb8(24, 96, 160));
      final encoder = img.JpegEncoder(quality: 85);
      final encodedBig = Uint8List.fromList(encoder.encode(big));

      final attachment = await ServiceImageAiPreparer.prepare(
        PickedImage(
          encodedBig,
          'jpg',
          'quadro.jpg',
          caption: 'Disjuntor queimado',
          focalPoint: const Offset(0.4, 0.6),
        ),
        index: 1,
      );

      expect(attachment, isNotNull);
      expect(attachment!.mimeType, 'image/jpeg');
      expect(attachment.caption, 'Disjuntor queimado');
      expect(attachment.focalX, closeTo(0.4, 0.01));
      expect(attachment.focalY, closeTo(0.6, 0.01));

      final outBytes = base64Decode(attachment.base64Data);
      expect(ImageMetadataStripper.hasSensitiveMetadata(outBytes), isFalse);
      final decodedOut = img.decodeImage(outBytes);
      expect(decodedOut, isNotNull);
      expect(decodedOut!.width, lessThanOrEqualTo(ServiceImageAiPreparer.maxAiSidePx));
      expect(decodedOut.height, lessThanOrEqualTo(ServiceImageAiPreparer.maxAiSidePx));
    });

    test('valida extensão e limite de 4 MB em AiAudioAttachment', () {
      final ok = AiAudioAttachment.fromBytes(
        bytes: Uint8List.fromList(List<int>.filled(64, 7)),
        fileName: 'relato_cliente.m4a',
      );
      expect(ok, isNotNull);
      expect(ok!.mimeType, 'audio/mp4');

      final badExt = AiAudioAttachment.fromBytes(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        fileName: 'malware.exe',
      );
      expect(badExt, isNull);

      final tooBig = AiAudioAttachment.fromBytes(
        bytes: Uint8List(AiAudioAttachment.maxBytes + 1),
        fileName: 'grande.mp3',
      );
      expect(tooBig, isNull);
    });
  });

  group('3. MultimodalRequestAiService (Pré-Áudio, Fusão e Fallbacks)', () {
    test('analyzePhotosPreAudio envia modo photo_pre_audio, imagem preparada e categoria', () async {
      MultimodalStructureRequest? captured;
      final svc = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          captured = req;
          return StructuredVoiceBrief.fromAiJson(
            const <String, dynamic>{
              'headline': 'Vazamento na conexão do sifão',
              'problem_summary': 'Conexão do sifão apresenta umidade e gotejamento.',
              'service_scope': 'Verificar vedação e substituir sifão se necessário.',
              'visual_findings': ['Gota visível na rosca inferior do sifão branco'],
              'photo_summaries': [
                {
                  'photo_index': 1,
                  'caption': 'Sifão sob a pia com acúmulo de água na rosca',
                  'suggested_action': 'Substituir borracha de vedação',
                },
              ],
              'suggested_category': 'Encanador',
              'safety_risk': 'attention',
              'client_guidance': 'Se quiser, grave um áudio contando desde quando pinga.',
              'analysis_mode': 'photo_pre_audio',
            },
            rawTranscript: '',
            source: 'ai_gemini',
          );
        },
      );

      final result = await svc.analyzePhotosPreAudio(
        images: [PickedImage(_tinyPngBytes, 'png', 'pia.png')],
        category: 'Encanador',
      );

      expect(captured, isNotNull);
      expect(captured!.mode, RequestAiAnalysisMode.photoPreAudio);
      expect(captured!.categoryHint, 'Encanador');
      expect(captured!.images, hasLength(1));
      expect(result, isNotNull);
      expect(result!.isPhotoPreAudio, isTrue);
      expect(result.visualFindings.first, contains('sifão'));
    });

    test('structureAudioAndContext envia áudio bruto + fotos e retorna null honesto se falhar sem transcrição', () async {
      MultimodalStructureRequest? captured;
      final svcSuccess = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          captured = req;
          return StructuredVoiceBrief.fromAiJson(
            const <String, dynamic>{
              'headline': 'Split pingando pela evaporadora',
              'problem_summary': 'Ar-condicionado split do quarto está pingando água na parede.',
              'visual_findings': ['Filete de água escorrendo abaixo da unidade interna'],
              'observed_symptoms': ['Pinga após 20 minutos ligado'],
              'suggested_category': 'Ar-Condicionado',
              'safety_risk': 'none',
              'audio_transcript': 'O ar do quarto começou a pingar depois de vinte minutos ligado.',
            },
            rawTranscript: '',
            source: 'ai_gemini',
          );
        },
      );

      final audio = AiAudioAttachment.fromBytes(
        bytes: Uint8List.fromList(List<int>.filled(48, 9)),
        fileName: 'meu_audio.m4a',
      )!;
      final res = await svcSuccess.structureAudioAndContext(
        audioFile: audio,
        images: [PickedImage(_tinyPngBytes, 'png', 'split.png')],
        category: 'Ar-condicionado',
      );

      expect(captured!.mode, RequestAiAnalysisMode.multimodalFusion);
      expect(captured!.audio, isNotNull);
      expect(captured!.images, hasLength(1));
      expect(res, isNotNull);
      expect(res!.suggestedCategory, 'Ar-condicionado');

      final svcFail = MultimodalRequestAiService(
        remoteStructurer: (_) async => null,
      );
      final failedAudioOnly = await svcFail.structureAudioAndContext(
        audioFile: audio,
        category: 'Ar-condicionado',
      );
      expect(failedAudioOnly, isNull);
    });
  });

  group('4. PhotoContextStudioSheet com IA automática', () {
    testWidgets('preenche descrição e sugestão a partir da foto e não sobrescreve chip escolhido pelo cliente', (t) async {
      _bigScreen(t);
      final completer = Completer<StructuredVoiceBrief?>();
      PickedImage? result;

      await t.pumpWidget(_host(Builder(
        builder: (ctx) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              result = await showPhotoContextStudioSheet(
                ctx,
                image: PickedImage(_tinyPngBytes, 'png', 'quadro.png'),
                photoIndex: 0,
                categoryName: 'Elétrica',
                photoAnalyzer: (_, _, _) => completer.future,
              );
            },
            child: const Text('abrir'),
          ),
        ),
      )));

      await t.tap(find.text('abrir'));
      await t.pump();
      await t.pump();

      expect(find.byKey(const ValueKey('photo-studio-ai-loading')), findsOneWidget);

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Disjuntor queimado',
          problemSummary: 'Disjuntor com marcas de aquecimento',
          serviceScope: 'Substituir disjuntor e apertar conexões',
          photoSummaries: [
            AiPhotoSummary(
              photoIndex: 1,
              caption: 'Disjuntor 32A com terminal escurecido',
              suggestedAction: 'Trocar disjuntor 32A e revisar fiação',
            ),
          ],
          analysisMode: 'photo_pre_audio',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('photo-studio-ai-filled')), findsOneWidget);
      expect(find.text('Disjuntor 32A com terminal escurecido'), findsOneWidget);
      expect(find.text('Trocar disjuntor 32A e revisar fiação'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('photo-studio-save-btn')));
      await t.pumpAndSettle();
      expect(result?.caption, 'Disjuntor 32A com terminal escurecido');
    });

    testWidgets('respeita escolha manual do cliente quando o chip é tocado antes da resposta da IA', (t) async {
      _bigScreen(t);
      final completer = Completer<StructuredVoiceBrief?>();
      PickedImage? result;

      await t.pumpWidget(_host(Builder(
        builder: (ctx) => Scaffold(
          body: ElevatedButton(
            onPressed: () async {
              result = await showPhotoContextStudioSheet(
                ctx,
                image: PickedImage(_tinyPngBytes, 'png', 'quadro.png'),
                photoIndex: 0,
                categoryName: 'Elétrica',
                photoAnalyzer: (_, _, _) => completer.future,
              );
            },
            child: const Text('abrir-2'),
          ),
        ),
      )));

      await t.tap(find.text('abrir-2'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));

      final chip = find.byKey(const ValueKey('photo-preset-chip-0'));
      await t.ensureVisible(chip);
      await t.tap(chip);
      await t.pump();

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Outro texto da IA',
          problemSummary: 'Texto alternativo da IA',
          photoSummaries: [
            AiPhotoSummary(photoIndex: 1, caption: 'Texto alternativo da IA'),
          ],
          analysisMode: 'photo_pre_audio',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('photo-studio-save-btn')));
      await t.pumpAndSettle();
      expect(result?.caption, 'Disjuntor desarmando / aquecendo no quadro');
    });
  });

  group('5. Fluxo Áudio-Primeiro no RequestWizardScreen (Sem Triagem Inteligente Multimodal)', () {
    testWidgets('Painel de áudio fica ACIMA de "O que precisa ser feito?", exibe aviso discreto e remove Triagem Inteligente Multimodal nas Etapas 1 e 3', (t) async {
      _bigScreen(t);
      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Encanador',
        speechEngine: _FakeSpeech(),
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      final micPos = t.getTopLeft(find.byKey(const ValueKey('voice-mic')));
      final fieldPos = t.getTopLeft(find.byKey(const ValueKey('description-field')));
      expect(
        micPos.dy,
        lessThan(fieldPos.dy),
        reason: '"O que precisa ser feito?" deve estar abaixo do campo de mandar o áudio',
      );
      expect(find.byKey(const ValueKey('voice-or-type-hint')), findsOneWidget);
      expect(find.textContaining('enviar um áudio'), findsWidgets);
      expect(find.textContaining('escrever'), findsWidgets);

      // Ausência absoluta da Triagem Inteligente Multimodal na Etapa 1
      expect(find.byType(SmartTriageTriggerBar), findsNothing);
      expect(find.byType(SmartTriageCard), findsNothing);
      expect(find.byType(EmergencyContainmentBanner), findsNothing);
      expect(find.text('Triagem Inteligente Multimodal'), findsNothing);

      // Ausência absoluta da Triagem Inteligente Multimodal também na Etapa 3 (Revisão)
      await t.pumpWidget(_host(RequestWizardScreen(
        key: const ValueKey('wizard-review-step2'),
        profile: _testProfile,
        category: 'Encanador',
        speechEngine: _FakeSpeech(),
        openRequestsCounter: () async => 0,
        debugStep: 2,
        debugImages: [PickedImage(_tinyPngBytes, 'png', 'pia.png')],
        debugDescription: 'RESUMO: Sifão da pia da cozinha vazando água.\nLOCAL E EQUIPAMENTO: Pia · Sifão — Cozinha',
      )));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('structured-client-brief-view')), findsOneWidget);
      expect(find.byType(SmartTriageTriggerBar), findsNothing);
      expect(find.byType(SmartTriageCard), findsNothing);
      expect(find.byType(EmergencyContainmentBanner), findsNothing);
    });

    testWidgets('Gravação real de áudio envia binário à IA, escreve automaticamente em "O que precisa ser feito?", permite editar/apagar e não sobrescreve ao anexar foto', (t) async {
      _bigScreen(t);
      final audioCapture = _FakeAudioCapture();
      final requests = <MultimodalStructureRequest>[];
      final completer = Completer<StructuredVoiceBrief?>();

      final aiService = MultimodalRequestAiService(
        remoteStructurer: (req) {
          requests.add(req);
          return completer.future;
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Encanador',
        audioCaptureEngine: audioCapture,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        imagePickerOverride: (_, {categoryName, photoIndex = 0, photoAnalyzer}) async {
          return PickedImage(_tinyPngBytes, 'png', 'pia.png');
        },
      )));
      await t.pumpAndSettle();

      // 1. Cliente toca no microfone -> inicia gravação real de áudio (botão Pause; ZERO escrita ao vivo)
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      expect(audioCapture.recording, isTrue);
      expect(audioCapture.startCalls, 1);
      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      audioCapture.emitLevel(0.75);
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('voice-wave')), findsOneWidget);
      expect(find.byKey(const ValueKey('voice-timer')), findsOneWidget);

      final fieldDuringRec = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(fieldDuringRec.controller!.text, isEmpty);

      // 2. Cliente toca em PAUSE -> encerra gravação e IA começa a trabalhar (microfone bloqueado)
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      expect(audioCapture.stopCalls, 1);
      expect(find.byKey(const ValueKey('voice-refining')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(fieldDuringRec.controller!.text, isEmpty, reason: 'campo só recebe texto após a IA terminar');

      // Toque acidental no microfone durante processamento da IA NÃO cancela nem reinicia
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      expect(audioCapture.startCalls, 1);
      expect(audioCapture.cancelCalls, 0);
      expect(find.byKey(const ValueKey('voice-refining')), findsOneWidget);

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Vazamento no sifão da pia da cozinha desde ontem',
          formattedDescription:
              'Preciso de conserto para o vazamento embaixo da pia da cozinha.\n\n'
              '• Onde fica / Qual item: Cano (sifão) embaixo da pia da cozinha.\n'
              '• O que está acontecendo: A água pinga sem parar toda vez que abro a torneira e está molhando dentro do armário.\n'
              '• Desde quando: Começou ontem à noite.\n'
              '• Observações: Já coloquei um balde embaixo da pia para segurar a água.\n'
              '• Urgência ou melhor horário: Hoje à tarde.',
          problemSummary:
              'Preciso de conserto para o vazamento embaixo da pia da cozinha.',
          locationAndEquipment: 'Pia · Sifão — Cozinha',
          observedSymptoms: [
            'Água pingando continuamente ao abrir a torneira',
            'Umidade acumulando dentro do gabinete',
          ],
          timelineAndContext: 'Começou ontem à noite',
          clientActionsOrNotes: 'Colocou um balde embaixo da pia para conter a água',
          urgencyAndAvailability: 'Hoje à tarde',
          suggestedCategory: 'Encanador',
          safetyRisk: 'attention',
          audioTranscript:
              'Oi, o sifão da pia da cozinha começou a vazar ontem à noite toda vez que abro a torneira. Coloquei um balde embaixo e posso receber hoje à tarde.',
          analysisMode: 'audio_with_context',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.audio, isNotNull);
      expect(requests.first.mode, RequestAiAnalysisMode.audioWithContext);
      expect(requests.first.categoryHint, 'Encanador');

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      final generated = field.controller!.text;
      expect(generated, isNot(contains('RESUMO:')));
      expect(generated, contains('Preciso de conserto para o vazamento embaixo da pia da cozinha.'));
      expect(generated, contains('• Onde fica / Qual item: Cano (sifão) embaixo da pia da cozinha.'));
      expect(generated, contains('• Desde quando: Começou ontem à noite.'));
      expect(generated, contains('• Urgência ou melhor horário: Hoje à tarde.'));

      // Sem Triagem Inteligente Multimodal / sem lista de peças
      expect(find.byType(SmartTriageTriggerBar), findsNothing);
      expect(find.byType(SmartTriageCard), findsNothing);

      // Alternância para ver a transcrição original funciona
      expect(find.byKey(const ValueKey('voice-toggle-structured')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('voice-toggle-structured')));
      await t.pump();
      expect(field.controller!.text, contains('Coloquei um balde embaixo'));
      await t.tap(find.byKey(const ValueKey('voice-toggle-structured')));
      await t.pump();
      expect(field.controller!.text, contains('• Onde fica / Qual item:'));

      // Cliente consegue editar livremente o texto gerado pela IA
      expect(find.byKey(const ValueKey('btn-edit-description')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('btn-edit-description')));
      await t.pump();
      final editedText = '$generated\nPortaria libera entrada até 18h.';
      await t.enterText(find.byKey(const ValueKey('description-field')), editedText);
      await t.pump();
      expect(field.controller!.text, editedText);

      // Anexar foto depois NÃO sobrescreve o texto do cliente nem dispara nova chamada IA
      await t.tap(find.byKey(const ValueKey('media-picker-add-tile')));
      await t.pumpAndSettle();
      expect(requests, hasLength(1));
      expect(field.controller!.text, editedText);

      // Apagar tudo limpa o campo e Desfazer restaura
      await t.tap(find.byKey(const ValueKey('btn-clear-description')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(field.controller!.text, isEmpty);
      expect(find.text('Texto apagado.'), findsOneWidget);
      await t.tap(find.text('Desfazer'));
      await t.pumpAndSettle();
      expect(field.controller!.text, editedText);
    });

    testWidgets('Fallback STT no RequestWizardScreen estrutura automaticamente sem exibir Triagem Inteligente Multimodal', (t) async {
      _bigScreen(t);
      final speech = _FakeSpeech();
      final requests = <MultimodalStructureRequest>[];

      final aiService = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          requests.add(req);
          return const StructuredVoiceBrief(
            headline: 'Chuveiro não esquenta no banheiro',
            problemSummary: 'Chuveiro elétrico do banheiro parou de esquentar a água hoje cedo.',
            serviceScope: 'Avaliar o chuveiro elétrico do banheiro para restabelecer o aquecimento.',
            locationAndEquipment: 'Chuveiro — Banheiro',
            observedSymptoms: ['Sai apenas água fria'],
            suggestedCategory: 'Elétrica',
            safetyRisk: 'none',
            analysisMode: 'audio_with_context',
            source: 'ai_gemini',
          );
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Elétrica',
        speechEngine: speech,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      speech.say('meu chuveiro do banheiro parou de esquentar a água hoje cedo', isFinal: true);
      final fieldBeforePause = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(fieldBeforePause.controller!.text, isEmpty, reason: 'ZERO escrita ao vivo no fallback STT');
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.transcript, contains('chuveiro do banheiro parou de esquentar'));
      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, contains('Chuveiro elétrico do banheiro parou de esquentar'));
      expect(field.controller!.text, isNot(contains('RESUMO:')));
      expect(find.byType(SmartTriageCard), findsNothing);
    });

    testWidgets('Envio de arquivo de áudio estrutura automaticamente e protege edição feita durante processamento com copy correta de áudio', (t) async {
      _bigScreen(t);
      final requests = <MultimodalStructureRequest>[];
      final completer = Completer<StructuredVoiceBrief?>();
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (req) {
          requests.add(req);
          return completer.future;
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Portões e Interfones',
        speechEngine: _FakeSpeech(),
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        audioFilePickerOverride: () async => AiAudioAttachment.fromBytes(
          bytes: Uint8List.fromList(List<int>.filled(40, 3)),
          fileName: 'portao.m4a',
        ),
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-upload-audio-btn')));
      await t.pump();
      expect(find.byKey(const ValueKey('multimodal-ai-loading')), findsOneWidget);

      // Cliente edita manualmente enquanto a IA ainda analisa o arquivo de áudio
      await t.enterText(
        find.byKey(const ValueKey('description-field')),
        'Texto manual escrito durante o envio do áudio.',
      );
      await t.pump();

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Portão eletrônico travando ao abrir',
          problemSummary: 'Motor do portão eletrônico trava na metade do percurso e faz estalo.',
          serviceScope: 'Avaliar o motor e o trilho do portão eletrônico para eliminar o travamento.',
          observedSymptoms: ['Trava na metade da abertura', 'Estalo no motor'],
          suggestedCategory: 'Portões e Interfones',
          safetyRisk: 'none',
          audioTranscript: 'O portão eletrônico está travando no meio quando abro.',
          analysisMode: 'audio_with_context',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.audio, isNotNull);
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsOneWidget);
      expect(find.textContaining('áudio'), findsWidgets);
      expect(find.textContaining('analisou a foto'), findsNothing);

      await t.tap(find.byKey(const ValueKey('btn-merge-ai-brief')));
      await t.pumpAndSettle();

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, contains('Motor do portão eletrônico trava'));
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsNothing);
    });

    testWidgets('Microfone sem permissão no modo de áudio real exibe aviso claro orientando escrever abaixo', (t) async {
      _bigScreen(t);
      final denied = _FakeAudioCapture(permitted: false);
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (_) async => null,
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Elétrica',
        audioCaptureEngine: denied,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      expect(denied.startCalls, 0);
      expect(find.byKey(const ValueKey('voice-unavailable')), findsOneWidget);
      expect(find.textContaining('O que precisa ser feito?'), findsWidgets);
    });

    testWidgets('Edição manual enquanto a IA processa áudio do microfone NÃO sobrescreve o texto e oferece aplicar via cartão pendente', (t) async {
      _bigScreen(t);
      final audioCapture = _FakeAudioCapture();
      final completer = Completer<StructuredVoiceBrief?>();
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (_) => completer.future,
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Elétrica',
        audioCaptureEngine: audioCapture,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('voice-mic'))); // Pause -> IA trabalhando
      await t.pump();
      expect(find.byKey(const ValueKey('voice-refining')), findsOneWidget);

      // Cliente digita manualmente enquanto a IA ainda analisa o áudio do microfone
      await t.enterText(
        find.byKey(const ValueKey('description-field')),
        'Prefiro atendimento somente depois das 15h.',
      );
      await t.pump();

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Troca de tomada na sala',
          formattedDescription:
              'Preciso trocar uma tomada da sala que parou de funcionar.\n\n'
              '• Onde fica / Qual item: Tomada da sala perto da TV.',
          problemSummary: 'Preciso trocar uma tomada da sala que parou de funcionar.',
          suggestedCategory: 'Elétrica',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, 'Prefiro atendimento somente depois das 15h.');
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsOneWidget);
      expect(find.byKey(const ValueKey('multimodal-ai-status-banner')), findsNothing);

      await t.tap(find.byKey(const ValueKey('btn-merge-ai-brief')));
      await t.pumpAndSettle();
      expect(field.controller!.text, contains('Preciso trocar uma tomada da sala'));
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsNothing);
    });

    testWidgets('Áudio muito curto e áudio ininteligível exibem orientação clara sem inventar texto', (t) async {
      _bigScreen(t);
      final shortCapture = _FakeAudioCapture(throwTooShort: true);
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (_) async => throw const AudioUnintelligibleException(),
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Encanador',
        audioCaptureEngine: shortCapture,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      final field1 = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field1.controller!.text, isEmpty);
      expect(find.textContaining('Áudio muito curto'), findsOneWidget);

      // Agora simula áudio com tamanho válido porém sem fala inteligível (unintelligible_audio)
      final okCapture = _FakeAudioCapture();
      await t.pumpWidget(_host(RequestWizardScreen(
        key: const ValueKey('wizard-unintelligible'),
        profile: _testProfile,
        category: 'Encanador',
        audioCaptureEngine: okCapture,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      final field2 = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field2.controller!.text, isEmpty);
      expect(find.textContaining('Não conseguimos entender a fala no áudio'), findsOneWidget);
    });

    testWidgets('Segunda gravação com texto pré-existente envia existingText, não altera durante a fala e integra após Pause', (t) async {
      _bigScreen(t);
      final audioCapture = _FakeAudioCapture();
      final requests = <MultimodalStructureRequest>[];
      final completer = Completer<StructuredVoiceBrief?>();
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (req) {
          requests.add(req);
          return completer.future;
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Pintura',
        audioCaptureEngine: audioCapture,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        debugDescription: 'Preciso pintar a sala.',
      )));
      await t.pumpAndSettle();

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, 'Preciso pintar a sala.');

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      expect(field.controller!.text, 'Preciso pintar a sala.');

      await t.tap(find.byKey(const ValueKey('voice-mic'))); // Pause
      await t.pump();
      expect(find.byKey(const ValueKey('voice-refining')), findsOneWidget);
      expect(field.controller!.text, 'Preciso pintar a sala.');

      completer.complete(
        const StructuredVoiceBrief(
          headline: 'Pintura da sala e do corredor',
          formattedDescription:
              'Preciso pintar a sala e o corredor do apartamento.\n\n'
              '• Urgência ou melhor horário: Preferência no sábado de manhã.',
          problemSummary: 'Preciso pintar a sala e o corredor do apartamento.',
          suggestedCategory: 'Pintura',
          source: 'ai_gemini',
        ),
      );
      await t.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.existingText, 'Preciso pintar a sala.');
      expect(field.controller!.text, contains('Preciso pintar a sala e o corredor do apartamento.'));
      expect(field.controller!.text, contains('• Urgência ou melhor horário: Preferência no sábado de manhã.'));
    });

    testWidgets('StructuredClientBriefView em compactMode (visão do cliente) omite chips especulativos de risco e exibe rótulos simples', (t) async {
      _bigScreen(t, w: 360 * 2.0, h: 780 * 2.0);
      const naturalGasDesc =
          'Preciso verificar o fogão da cozinha que está com cheiro de gás.\n\n'
          '• Onde fica / Qual item: Fogão da cozinha.\n'
          '• Desde quando: Começou hoje cedo.\n'
          '• Observações: Já fechei o registro do botijão.';

      await t.pumpWidget(_host(
        const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: StructuredClientBriefView(
              description: naturalGasDesc,
              compactMode: true,
            ),
          ),
        ),
      ));
      await t.pumpAndSettle();

      expect(t.takeException(), isNull);
      expect(find.text('Resumo do pedido'), findsOneWidget);
      expect(find.text('Onde fica / Qual item'), findsOneWidget);
      expect(find.text('Desde quando'), findsOneWidget);
      expect(find.text('Observações'), findsOneWidget);
      expect(find.text('Risco crítico'), findsNothing);
      expect(find.text('Requer atenção técnica'), findsNothing);
    });
  });

  group('6. StructuredClientBriefView Light & Dark em tela compacta', () {
    const sample = 'RESUMO: Sifão da pia da cozinha vazando água.\n'
        'SERVIÇO SOLICITADO: Avaliar vedação e trocar o sifão se necessário.\n'
        'LOCAL E EQUIPAMENTO: Pia · Sifão — Cozinha\n'
        'ANÁLISE DA IMAGEM: Umidade visível na rosca inferior.\n'
        'SINTOMAS: Pinga ao abrir a torneira.\n'
        'HISTÓRICO: Começou ontem à noite.\n'
        'OBSERVAÇÕES: Balde embaixo da pia.\n'
        'URGÊNCIA / HORÁRIO: Hoje à tarde';

    for (final (mode, brightness) in [
      (UserMode.client, Brightness.light),
      (UserMode.provider, Brightness.dark),
    ]) {
      testWidgets('renderiza Serviço solicitado e Identificado nas imagens em $mode / $brightness', (t) async {
        _bigScreen(t, w: 360 * 2.0, h: 780 * 2.0);
        await t.pumpWidget(_host(
          const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: StructuredClientBriefView(description: sample),
            ),
          ),
          mode: mode,
          brightness: brightness,
        ));
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        expect(find.text('Serviço solicitado'), findsOneWidget);
        expect(find.text('Identificado nas imagens'), findsOneWidget);
        expect(find.text('Umidade visível na rosca inferior'), findsOneWidget);
      });
    }
  });

  group('7. Enriquecimento Avançado, Cache LRU & Perguntas Clarificadoras', () {
    test('StructuredVoiceBrief.fromAiJson parseia diagnóstico, materiais, duração e photoQualityTip', () {
      final brief = StructuredVoiceBrief.fromAiJson(
        const <String, dynamic>{
          'headline': 'Curto no disjuntor do chuveiro 220V',
          'problem_summary':
              'Disjuntor bipolar 32A apresenta oxidação térmica e desarma sob carga.',
          'service_scope': 'Testar corrente, revisar cabos de 6mm e trocar disjuntor.',
          'suggested_category': 'Eletricista',
          'safety_risk': 'critical',
          'probable_root_cause': 'Conexão frouxa no borne superior gerando aquecimento excessivo.',
          'estimated_duration_range': '1h a 2h',
          'estimated_complexity': 'alta',
          'probable_materials': [
            {
              'name': 'Disjuntor Bipolar DIN 32A',
              'technical_spec': 'Curva C · 220V',
              'estimated_quantity': '1 un',
              'is_optional': false,
            },
            {
              'name': 'Terminal tubular 6mm',
              'technical_spec': 'Ilhós isolado',
              'estimated_quantity': '4 un',
              'is_optional': true,
            },
          ],
          'recommended_tools': ['Alicate amperímetro', 'Chave isolada 1000V'],
          'clarifying_questions': [
            'O cheiro de queimado ocorre só ao ligar o chuveiro?',
          ],
          'confidence_score': 0.92,
          'photo_quality_tip': 'Aproxime a câmera da etiqueta do disjuntor com o flash ligado.',
          'analysis_mode': 'multimodal_fusion',
        },
        rawTranscript: 'Disjuntor esquentando muito.',
        source: 'ai_gemini',
      );

      expect(brief.hasDiagnosticEnrichment, isTrue);
      expect(brief.probableRootCause, contains('Conexão frouxa'));
      expect(brief.estimatedDurationRange, '1h a 2h');
      expect(brief.estimatedComplexity, 'alta');
      expect(brief.probableMaterials, hasLength(2));
      expect(brief.probableMaterials.first.name, 'Disjuntor Bipolar DIN 32A');
      expect(brief.probableMaterials.last.isOptional, isTrue);
      expect(brief.recommendedTools, contains('Alicate amperímetro'));
      expect(brief.clarifyingQuestions, hasLength(1));
      expect(brief.confidenceScore, closeTo(0.92, 0.001));
      expect(brief.photoQualityTip, contains('Aproxime a câmera'));

      final copied = brief.copyWith(estimatedDurationRange: '45 min a 1h30');
      expect(copied.estimatedDurationRange, '45 min a 1h30');
      expect(copied.probableMaterials, hasLength(2));
    });

    test('repairTechnicalSpeech, structureLocally e SmartOrderHeadlineFormatter strip expandidos funcionam localmente', () {
      final repaired = StructuredVoiceBriefEngine.repairTechnicalSpeech(
        'meu microondas e o guarda roupa precisam de reparo e o ar de 9000 btus falhou na fiacao',
      );
      expect(repaired.toLowerCase(), contains('micro-ondas'));
      expect(repaired.toLowerCase(), contains('guarda-roupa'));
      expect(repaired.toLowerCase(), contains('9000 btus'));
      expect(repaired.toLowerCase(), contains('fiação'));

      final localPlumbing = StructuredVoiceBriefEngine.structureLocally(
        'minha torneira da cozinha está pingando sem parar e o ralo entupiu',
      );
      expect(localPlumbing.suggestedCategory, 'Encanador');
      expect(
        localPlumbing.clarifyingQuestions,
        contains('O vazamento para quando você fecha o registro do ambiente?'),
      );
      expect(
        localPlumbing.clarifyingQuestions,
        contains('Qual o melhor dia ou horário para receber o profissional?'),
      );

      final headlineNoResumo = SmartOrderHeadlineFormatter.formatHeadline(
        'SERVIÇO SOLICITADO: Trocar resistência 220V\nLOCAL E EQUIPAMENTO: Chuveiro — Banheiro',
        category: 'Elétrica',
      );
      expect(headlineNoResumo.startsWith('SERVIÇO SOLICITADO:'), isFalse);
      expect(headlineNoResumo, contains('Trocar resistência 220V'));
    });

    test('MultimodalRequestAiService cache LRU evita chamadas repetidas e supplementalAnswer gera nova análise', () async {
      var remoteCalls = 0;
      final svc = MultimodalRequestAiService(
        enableCache: true,
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          remoteCalls++;
          return StructuredVoiceBrief(
            headline: 'Chamada #$remoteCalls',
            problemSummary: 'Resumo gerado ($remoteCalls): ${req.transcript ?? "foto"}',
            suggestedCategory: 'Elétrica',
            analysisMode: req.mode.wire,
            source: 'ai_gemini',
          );
        },
      );

      final img1 = PickedImage(_tinyPngBytes, 'png', 'quadro.png');
      final first = await svc.analyzePhotosPreAudio(
        images: [img1],
        category: 'Elétrica',
      );
      final second = await svc.analyzePhotosPreAudio(
        images: [img1],
        category: 'Elétrica',
      );

      expect(remoteCalls, 1);
      expect(svc.cacheSize, 1);
      expect(first?.headline, 'Chamada #1');
      expect(second?.headline, 'Chamada #1');

      final fused = await svc.fuseWithUpdatedContext(
        currentText: first!.toStructuredText(),
        images: [img1],
        category: 'Elétrica',
        supplementalAnswer: 'Pergunta: 127V ou 220V? | Resposta: 220V',
      );
      expect(remoteCalls, 2);
      expect(svc.cacheSize, 2);
      expect(fused?.problemSummary, contains('Resposta: 220V'));

      svc.clearCache();
      expect(svc.cacheSize, 0);
      await svc.analyzePhotosPreAudio(images: [img1], category: 'Elétrica');
      expect(remoteCalls, 3);
    });

    test('SmartTriageService.enrichWithAiBrief combina materiais/diagnóstico IA preservando contenção de 60s e posses do cliente', () {
      final base = SmartTriageService.instance.analyze(
        rawText: 'Vazamento forte no registro do banheiro com água saindo sem parar',
        currentCategory: 'Encanador',
      );
      expect(base.probableMaterials, isNotEmpty);
      final ownedFirst = base.copyWith(
        probableMaterials: [
          ProbableMaterialItem(
            id: 'ai-seed',
            name: 'Fita veda rosca 18mm',
            technicalSpec: 'PTFE',
            estimatedQuantity: '1 rolo',
            isOptional: false,
            clientAlreadyHasIt: true,
          ),
          ...base.probableMaterials.skip(1),
        ],
      );

      const aiBrief = StructuredVoiceBrief(
        headline: 'Vazamento no reparo do registro de gaveta',
        problemSummary: 'Registro de gaveta 3/4 com gaxeta desgastada deixando passar água.',
        probableRootCause: 'Ressecamento da borracha de vedação interna do eixo.',
        estimatedDurationRange: '45 min a 1h20',
        probableMaterials: [
          AiMaterialHint(
            name: 'Fita veda rosca 18mm',
            technicalSpec: 'PTFE alta densidade',
            estimatedQuantity: '1 rolo',
          ),
          AiMaterialHint(
            name: 'Kit reparo registro gaveta 3/4',
            technicalSpec: 'Padrão Deca',
            estimatedQuantity: '1 kit',
          ),
        ],
        recommendedTools: ['Chave grifo', 'Chave inglesa 10"'],
        safetyRisk: 'critical',
        confidenceScore: 0.94,
        source: 'ai_gemini',
      );

      final enriched = SmartTriageService.instance.enrichWithAiBrief(ownedFirst, aiBrief);
      expect(enriched.urgencyLevel, UrgencyLevel.criticalEmergency);
      expect(enriched.diagnosticSummary, contains('Registro de gaveta 3/4'));
      expect(enriched.probableRootCause, contains('Ressecamento da borracha'));
      expect(enriched.estimatedDurationRange, '45 min a 1h20');
      expect(enriched.recommendedProviderTools, contains('Chave grifo'));
      expect(enriched.probableMaterials, hasLength(2));
      expect(enriched.probableMaterials.first.clientAlreadyHasIt, isTrue);
      expect(enriched.probableMaterials.last.clientAlreadyHasIt, isFalse);
      expect(enriched.containmentGuide, equals(ownedFirst.containmentGuide));
    });

    testWidgets('RequestWizardScreen em 320x640 @1.5x (Claro e Escuro) com texto estruturado detalhado não dá overflow e respeita teto de 1500 chars', (t) async {
      for (final brightness in [Brightness.light, Brightness.dark]) {
        t.view.physicalSize = const Size(480, 960);
        t.view.devicePixelRatio = 1.5;
        addTearDown(t.view.reset);

        const detailedBrief = StructuredVoiceBrief(
          headline: 'Disjuntor do chuveiro desarmando na suíte',
          problemSummary:
              'O disjuntor do chuveiro elétrico da suíte está desarmando sempre que ligado na temperatura quente.',
          serviceScope:
              'Verificar o circuito do chuveiro elétrico da suíte, checar as conexões do quadro e regularizar o funcionamento com segurança.',
          locationAndEquipment: 'Chuveiro elétrico · Quadro de luz — Suíte',
          observedSymptoms: [
            'Desarma após cerca de 2 minutos no modo quente',
            'Na posição morna funciona normalmente',
          ],
          timelineAndContext: 'Começou há 3 dias',
          clientActionsOrNotes: 'Deixou o disjuntor desligado por precaução; portaria aberta das 8h às 18h',
          urgencyAndAvailability: 'Amanhã pela manhã',
          suggestedCategory: 'Elétrica',
          safetyRisk: 'attention',
          source: 'ai_gemini',
        );
        final formatted = detailedBrief.toStructuredText(maxLength: 1500);
        expect(formatted.length, lessThanOrEqualTo(1500));

        await t.pumpWidget(_host(
          RequestWizardScreen(
            profile: _testProfile,
            category: 'Elétrica',
            speechEngine: _FakeSpeech(),
            openRequestsCounter: () async => 0,
            debugDescription: formatted,
          ),
          brightness: brightness,
        ));
        await t.pumpAndSettle();

        expect(t.takeException(), isNull);
        expect(find.byKey(const ValueKey('voice-or-type-hint')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-edit-description')), findsOneWidget);
        expect(find.byKey(const ValueKey('btn-clear-description')), findsOneWidget);
        expect(find.byType(SmartTriageTriggerBar), findsNothing);
        expect(find.byType(SmartTriageCard), findsNothing);
      }
    });
  });
}
