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
import 'package:desperrengue_app/core/services/multimodal_request_ai_service.dart';
import 'package:desperrengue_app/core/services/smart_triage_service.dart';
import 'package:desperrengue_app/core/services/speech_service.dart';
import 'package:desperrengue_app/core/services/text_refine_service.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/core/ui/duotone_service_icons.dart';
import 'package:desperrengue_app/core/ui/image_picking.dart';
import 'package:desperrengue_app/core/utils/image_metadata_stripper.dart';
import 'package:desperrengue_app/core/utils/structured_voice_brief.dart';
import 'package:desperrengue_app/features/client/presentation/request_wizard.dart';
import 'package:desperrengue_app/features/shared/presentation/smart_triage_widgets.dart';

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
      expect(text, contains('RESUMO:'));
      expect(text, contains('SERVIÇO SOLICITADO:'));
      expect(text, contains('LOCAL E EQUIPAMENTO:'));
      expect(text, contains('ANÁLISE DA IMAGEM:'));
      expect(text, contains('SINTOMAS:'));
      expect(text, contains('HISTÓRICO:'));
      expect(text, contains('OBSERVAÇÕES:'));
      expect(text, contains('URGÊNCIA / HORÁRIO:'));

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
      expect(headline, contains('Disjuntor'));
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

  group('5. Fluxo Completo Automático no RequestWizardScreen', () {
    testWidgets('Foto antes do áudio estrutura automaticamente e gravação de voz posterior funde sem duplicar', (t) async {
      _bigScreen(t);
      final speech = _FakeSpeech();
      final requests = <MultimodalStructureRequest>[];

      final aiService = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          requests.add(req);
          if (req.mode == RequestAiAnalysisMode.photoPreAudio) {
            return const StructuredVoiceBrief(
              headline: 'Vazamento na conexão embaixo da pia',
              problemSummary:
                  'Vazamento de água visível na conexão do sifão embaixo da pia da cozinha.',
              serviceScope: 'Verificar vedação e substituir conexão ou sifão se necessário.',
              locationAndEquipment: 'Sifão — Pia da cozinha',
              visualFindings: [
                'Umidade acumulada ao redor da rosca do sifão',
                'Mancha escura no fundo do gabinete',
              ],
              photoSummaries: [
                AiPhotoSummary(
                  photoIndex: 1,
                  caption: 'Sifão branco pingando na junção inferior',
                  suggestedAction: 'Trocar anel de vedação',
                ),
              ],
              suggestedCategory: 'Encanador',
            ).copyWith(
              safetyRisk: 'attention',
              analysisMode: 'photo_pre_audio',
              source: 'ai_gemini',
              clientGuidance: 'Se quiser, grave um áudio dizendo quando começou ou seu melhor horário.',
            );
          }

          return const StructuredVoiceBrief(
            headline: 'Sifão da pia da cozinha vazando desde ontem',
            problemSummary:
                'Sifão da pia da cozinha soltou a vedação e está vazando água no gabinete.',
            serviceScope: 'Refazer vedação ou substituir o conjunto do sifão e testar sem vazamento.',
            locationAndEquipment: 'Pia · Sifão — Cozinha',
            visualFindings: ['Umidade acumulada ao redor da rosca do sifão'],
            observedSymptoms: ['Água pingando toda vez que abre a torneira'],
            timelineAndContext: 'Começou ontem à noite',
            clientActionsOrNotes: 'Balde colocado embaixo da pia',
            urgencyAndAvailability: 'Hoje à tarde',
            suggestedCategory: 'Encanador',
            safetyRisk: 'attention',
            analysisMode: 'multimodal_fusion',
            source: 'ai_gemini',
          );
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Encanador',
        speechEngine: speech,
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        imagePickerOverride: (_, {categoryName, photoIndex = 0, photoAnalyzer}) async {
          return PickedImage(_tinyPngBytes, 'png', 'pia.png');
        },
      )));
      await t.pumpAndSettle();

      // 1. Cliente adiciona foto ANTES de gravar áudio -> IA pré-estrutura automaticamente
      await t.tap(find.byKey(const ValueKey('media-picker-add-tile')));
      await t.pumpAndSettle();

      expect(
        requests.where((r) => r.mode == RequestAiAnalysisMode.photoPreAudio),
        hasLength(1),
      );
      expect(find.byKey(const ValueKey('multimodal-ai-status-banner')), findsOneWidget);
      expect(
        find.text('Texto inicial estruturado automaticamente • Foto + Categoria'),
        findsOneWidget,
      );
      expect(
        find.textContaining('grave um áudio dizendo quando começou'),
        findsOneWidget,
      );

      final fieldAfterPhoto = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      final textAfterPhoto = fieldAfterPhoto.controller!.text;
      expect(textAfterPhoto, contains('RESUMO:'));
      expect(textAfterPhoto, contains('ANÁLISE DA IMAGEM:'));

      // 2. Agora o cliente grava áudio -> IA funde áudio + foto + categoria em 1 único texto
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      speech.say(
        'oi começou ontem à noite coloquei um balde embaixo e preciso hoje à tarde',
        isFinal: true,
      );
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      final fusionReqs =
          requests.where((r) => r.mode == RequestAiAnalysisMode.multimodalFusion).toList();
      expect(fusionReqs, hasLength(1));
      expect(fusionReqs.first.images, hasLength(1));
      expect(fusionReqs.first.existingText, contains('RESUMO:'));
      expect(fusionReqs.first.categoryHint, 'Encanador');

      final finalText = fieldAfterPhoto.controller!.text;
      expect(RegExp(r'RESUMO:').allMatches(finalText), hasLength(1));
      expect(finalText, contains('HISTÓRICO: Começou ontem à noite.'));
      expect(finalText, contains('URGÊNCIA / HORÁRIO: Hoje à tarde'));
      expect(find.byKey(const ValueKey('voice-toggle-structured')), findsOneWidget);
    });

    testWidgets('Voz gravada antes da foto funde automaticamente ao anexar a imagem depois', (t) async {
      _bigScreen(t);
      final speech = _FakeSpeech();
      final requests = <MultimodalStructureRequest>[];

      final aiService = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          requests.add(req);
          if (req.images.isEmpty) {
            return const StructuredVoiceBrief(
              headline: 'Chuveiro não esquenta',
              problemSummary: 'Chuveiro elétrico parou de esquentar a água.',
              locationAndEquipment: 'Chuveiro — Banheiro',
              observedSymptoms: ['Sai apenas água fria'],
              suggestedCategory: 'Elétrica',
              safetyRisk: 'none',
              analysisMode: 'audio_with_context',
              source: 'ai_gemini',
            );
          }
          return const StructuredVoiceBrief(
            headline: 'Resistência queimada no chuveiro elétrico',
            problemSummary: 'Chuveiro Lorenzetti 220V parou de esquentar e precisa de troca de resistência.',
            visualFindings: ['Etiqueta visível indicando modelo 220V'],
            observedSymptoms: ['Sai apenas água fria'],
            suggestedCategory: 'Elétrica',
            safetyRisk: 'none',
            analysisMode: 'multimodal_fusion',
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
        imagePickerOverride: (_, {categoryName, photoIndex = 0, photoAnalyzer}) async {
          return PickedImage(_tinyPngBytes, 'png', 'chuveiro.png');
        },
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pump();
      speech.say('meu chuveiro parou de esquentar a água hoje cedo', isFinal: true);
      await t.tap(find.byKey(const ValueKey('voice-mic')));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('media-picker-add-tile')));
      await t.pumpAndSettle();

      expect(requests, hasLength(2));
      expect(requests.last.mode, RequestAiAnalysisMode.multimodalFusion);
      expect(requests.last.transcript, contains('chuveiro parou de esquentar'));
      expect(requests.last.images, hasLength(1));

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, contains('ANÁLISE DA IMAGEM: Etiqueta visível indicando modelo 220V.'));
    });

    testWidgets('Envio de arquivo de áudio estrutura o pedido com foto e categoria', (t) async {
      _bigScreen(t);
      final requests = <MultimodalStructureRequest>[];
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (req) async {
          requests.add(req);
          return const StructuredVoiceBrief(
            headline: 'Portão eletrônico travando ao abrir',
            problemSummary: 'Motor do portão eletrônico trava na metade do percurso e faz estalo.',
            serviceScope: 'Lubrificar trilho, revisar fim de curso e placa do motor.',
            observedSymptoms: ['Trava na metade da abertura', 'Estalo no motor'],
            suggestedCategory: 'Portões e Interfones',
            safetyRisk: 'none',
            audioTranscript: 'O portão eletrônico está travando no meio quando abro.',
            analysisMode: 'audio_with_context',
            source: 'ai_gemini',
          );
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
      await t.pumpAndSettle();

      expect(requests, hasLength(1));
      expect(requests.first.audio, isNotNull);
      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, contains('Motor do portão eletrônico trava'));
    });

    testWidgets('Edição manual não é sobrescrita ao anexar foto; oferece integração em 1 toque', (t) async {
      _bigScreen(t);
      final aiService = MultimodalRequestAiService(
        remoteStructurer: (_) async => const StructuredVoiceBrief(
          headline: 'Tomada derretida na sala',
          problemSummary: 'Tomada da sala apresenta sinal de derretimento e precisa de troca.',
          visualFindings: ['Espelho da tomada escurecido no pino direito'],
          suggestedCategory: 'Elétrica',
          safetyRisk: 'attention',
          analysisMode: 'multimodal_fusion',
          source: 'ai_gemini',
        ),
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Elétrica',
        speechEngine: _FakeSpeech(),
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        imagePickerOverride: (_, {categoryName, photoIndex = 0, photoAnalyzer}) async {
          return PickedImage(_tinyPngBytes, 'png', 'tomada.png');
        },
      )));
      await t.pumpAndSettle();

      await t.enterText(
        find.byKey(const ValueKey('description-field')),
        'Meu texto digitado manualmente sobre a tomada da sala.',
      );
      await t.pump();

      await t.tap(find.byKey(const ValueKey('media-picker-add-tile')));
      await t.pumpAndSettle();

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(
        field.controller!.text,
        'Meu texto digitado manualmente sobre a tomada da sala.',
      );
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('btn-merge-ai-brief')));
      await t.pumpAndSettle();

      expect(field.controller!.text, contains('ANÁLISE DA IMAGEM: Espelho da tomada escurecido'));
      expect(find.byKey(const ValueKey('multimodal-ai-pending-merge')), findsNothing);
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

    testWidgets('RequestWizardScreen exibe dica de foto e permite responder pergunta clarificadora refinando o relato e a triagem', (t) async {
      _bigScreen(t);
      final requests = <MultimodalStructureRequest>[];
      final aiService = MultimodalRequestAiService(
        grammarRefiner: LanguageToolRefiner(
          client: MockClient((_) async => http.Response('{"matches":[]}', 200)),
        ),
        remoteStructurer: (req) async {
          requests.add(req);
          if (req.mode == RequestAiAnalysisMode.photoPreAudio) {
            return const StructuredVoiceBrief(
              headline: 'Aquecimento no disjuntor do banheiro',
              problemSummary: 'Quadro apresenta disjuntor escurecido no circuito do chuveiro.',
              visualFindings: ['Borne superior com sinal de aquecimento'],
              suggestedCategory: 'Elétrica',
              safetyRisk: 'attention',
              probableRootCause: 'Mau contato nos terminais do disjuntor.',
              estimatedDurationRange: '1h a 2h',
              probableMaterials: [
                AiMaterialHint(
                  name: 'Disjuntor Bipolar 32A',
                  technicalSpec: 'Curva C',
                  estimatedQuantity: '1 un',
                ),
              ],
              clarifyingQuestions: [
                'O chuveiro é 127V ou 220V?',
                'Qual o melhor horário para a visita?',
              ],
              photoQualityTip: 'Se puder, tire outra foto mais perto dos números do disjuntor.',
              confidenceScore: 0.88,
              analysisMode: 'photo_pre_audio',
              source: 'ai_gemini',
            );
          }
          return const StructuredVoiceBrief(
            headline: 'Troca de disjuntor 32A em circuito 220V',
            problemSummary: 'Chuveiro 220V fazendo disjuntor de 32A aquecer e desarmar.',
            serviceScope: 'Inspecionar cabos e trocar disjuntor bipolar 32A 220V.',
            visualFindings: ['Borne superior com sinal de aquecimento'],
            clientActionsOrNotes: 'Tensão informada pelo cliente: 220V.',
            suggestedCategory: 'Elétrica',
            safetyRisk: 'attention',
            probableRootCause: 'Sobrecarga e mau contato em circuito 220V.',
            estimatedDurationRange: '1h a 1h30',
            probableMaterials: [
              AiMaterialHint(
                name: 'Disjuntor Bipolar 32A 220V',
                technicalSpec: 'DIN Curva C',
                estimatedQuantity: '1 un',
              ),
            ],
            clarifyingQuestions: [
              'Qual o melhor horário para a visita?',
            ],
            confidenceScore: 0.95,
            analysisMode: 'multimodal_fusion',
            source: 'ai_gemini',
          );
        },
      );

      await t.pumpWidget(_host(RequestWizardScreen(
        profile: _testProfile,
        category: 'Elétrica',
        speechEngine: _FakeSpeech(),
        multimodalAiService: aiService,
        openRequestsCounter: () async => 0,
        imagePickerOverride: (_, {categoryName, photoIndex = 0, photoAnalyzer}) async {
          return PickedImage(_tinyPngBytes, 'png', 'quadro.png');
        },
      )));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('media-picker-add-tile')));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('multimodal-photo-quality-tip')), findsOneWidget);
      expect(find.textContaining('números do disjuntor'), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-clarifying-questions-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-question-chip-0')), findsOneWidget);
      expect(find.byType(SmartTriageCard), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('ai-question-chip-0')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-clarifying-answer-box')), findsOneWidget);

      await t.enterText(
        find.byKey(const ValueKey('ai-clarifying-answer-field')),
        'É 220V e desarma em 2 minutos.',
      );
      await t.tap(find.byKey(const ValueKey('btn-submit-clarifying-answer')));
      await t.pumpAndSettle();

      expect(requests, hasLength(2));
      expect(requests.last.mode, RequestAiAnalysisMode.multimodalFusion);
      expect(requests.last.transcript, contains('220V'));

      final field = t.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('description-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, contains('Chuveiro 220V'));
      expect(find.byKey(const ValueKey('ai-clarifying-answer-box')), findsNothing);
      expect(find.textContaining('Disjuntor Bipolar 32A 220V'), findsOneWidget);
    });
  });
}
