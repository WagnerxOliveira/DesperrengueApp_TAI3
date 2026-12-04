import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../ui/image_picking.dart';
import '../utils/address_privacy.dart';
import '../utils/image_metadata_stripper.dart';
import '../utils/structured_voice_brief.dart';
import 'media_service.dart';
import 'text_refine_service.dart';

enum RequestAiAnalysisMode {
  photoPreAudio('photo_pre_audio'),
  audioWithContext('audio_with_context'),
  multimodalFusion('multimodal_fusion'),
  textStructure('text_structure');

  const RequestAiAnalysisMode(this.wire);
  final String wire;
}

@immutable
class AiImageAttachment {
  const AiImageAttachment({
    required this.index,
    required this.mimeType,
    required this.base64Data,
    this.caption,
    this.actionSuggestion,
    this.focalX,
    this.focalY,
  });

  final int index;
  final String mimeType;
  final String base64Data;
  final String? caption;
  final String? actionSuggestion;
  final double? focalX;
  final double? focalY;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'index': index,
        'mime_type': mimeType,
        'data_base64': base64Data,
        if (caption != null && caption!.trim().isNotEmpty)
          'caption': caption!.trim(),
        if (actionSuggestion != null && actionSuggestion!.trim().isNotEmpty)
          'action_suggestion': actionSuggestion!.trim(),
        if (focalX != null && focalY != null)
          'focal_point': <String, double>{
            'x': double.parse(focalX!.toStringAsFixed(3)),
            'y': double.parse(focalY!.toStringAsFixed(3)),
          },
      };
}

@immutable
class AiAudioAttachment {
  const AiAudioAttachment({
    required this.bytes,
    required this.mimeType,
    required this.fileName,
  });

  /// Limite de segurança para upload inline na Edge Function (~4 MB binário).
  static const int maxBytes = 4 * 1024 * 1024;

  static const Set<String> supportedExtensions = <String>{
    'm4a',
    'mp3',
    'wav',
    'ogg',
    'opus',
    'webm',
    'aac',
    'flac',
    'mp4',
  };

  final Uint8List bytes;
  final String mimeType;
  final String fileName;

  static String? mimeTypeForExtension(String ext) {
    final clean = ext.trim().toLowerCase().replaceFirst(RegExp(r'^\.'), '');
    return switch (clean) {
      'm4a' => 'audio/mp4',
      'mp4' => 'audio/mp4',
      'mp3' => 'audio/mpeg',
      'wav' => 'audio/wav',
      'ogg' => 'audio/ogg',
      'opus' => 'audio/opus',
      'webm' => 'audio/webm',
      'aac' => 'audio/aac',
      'flac' => 'audio/flac',
      _ => null,
    };
  }

  static AiAudioAttachment? fromBytes({
    required Uint8List bytes,
    required String fileName,
  }) {
    if (bytes.isEmpty || bytes.lengthInBytes > maxBytes) return null;
    final cleanName = fileName.trim().isEmpty ? 'audio.m4a' : fileName.trim();
    final dot = cleanName.lastIndexOf('.');
    final ext = (dot >= 0 && dot < cleanName.length - 1)
        ? cleanName.substring(dot + 1).toLowerCase()
        : '';
    final mime = mimeTypeForExtension(ext);
    if (mime == null) return null;
    return AiAudioAttachment(
      bytes: bytes,
      mimeType: mime,
      fileName: cleanName,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'mime_type': mimeType,
        'data_base64': base64Encode(bytes),
        'file_name': fileName,
      };
}

@immutable
class MultimodalStructureRequest {
  const MultimodalStructureRequest({
    required this.mode,
    this.transcript,
    this.existingText,
    this.categoryHint,
    this.photoNotes = const [],
    this.images = const [],
    this.audio,
  });

  final RequestAiAnalysisMode mode;
  final String? transcript;
  final String? existingText;
  final String? categoryHint;
  final List<String> photoNotes;
  final List<AiImageAttachment> images;
  final AiAudioAttachment? audio;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'mode': mode.wire,
        if (transcript != null && transcript!.trim().isNotEmpty)
          'transcript': transcript!.trim(),
        if (existingText != null && existingText!.trim().isNotEmpty)
          'existing_text': existingText!.trim(),
        if (categoryHint != null && categoryHint!.trim().isNotEmpty)
          'category_hint': categoryHint!.trim(),
        if (photoNotes.isNotEmpty) 'photo_notes': photoNotes,
        if (images.isNotEmpty)
          'images': [for (final img in images) img.toJson()],
        if (audio != null) 'audio': audio!.toJson(),
      };
}

/// Exceção tipada lançada quando a IA identifica áudio vazio, silencioso ou ininteligível
/// (sem fala humana compreensível), evitando inventar um pedido fictício.
class AudioUnintelligibleException implements Exception {
  const AudioUnintelligibleException([
    this.message = 'Não foi possível entender a fala no áudio enviado.',
  ]);

  final String message;

  @override
  String toString() => message;
}

typedef RemoteMultimodalStructurer = Future<StructuredVoiceBrief?> Function(
  MultimodalStructureRequest request,
);

/// Prepara fotos do pedido para análise visual pela IA:
/// 1. Aplica `bakeOrientation` e redimensiona para no máximo 1024px no maior lado;
/// 2. Re-codifica em JPEG leve (qualidade 76 -> ~60-180 KB);
/// 3. Passa por [ImageMetadataStripper.strip] para garantir 0% de EXIF/GPS (LGPD).
class ServiceImageAiPreparer {
  const ServiceImageAiPreparer._();

  static const int maxAiSidePx = 1024;
  static const int maxBase64Chars = 700000;
  static const int _isolateThresholdBytes = 256 * 1024;

  static Future<AiImageAttachment?> prepare(
    PickedImage image, {
    required int index,
  }) async {
    if (image.bytes.isEmpty) return null;

    final prepared = await _prepareBytes(image.bytes, image.ext);
    if (prepared == null) return null;

    var b64 = base64Encode(prepared.bytes);
    if (b64.length > maxBase64Chars) {
      final compact = _reencodeCompactJpeg(image.bytes);
      if (compact == null) return null;
      b64 = base64Encode(compact);
      if (b64.length > maxBase64Chars) return null;
      return AiImageAttachment(
        index: index,
        mimeType: 'image/jpeg',
        base64Data: b64,
        caption: image.caption,
        actionSuggestion: image.actionSuggestion,
        focalX: image.focalPoint?.dx,
        focalY: image.focalPoint?.dy,
      );
    }

    return AiImageAttachment(
      index: index,
      mimeType: prepared.mimeType,
      base64Data: b64,
      caption: image.caption,
      actionSuggestion: image.actionSuggestion,
      focalX: image.focalPoint?.dx,
      focalY: image.focalPoint?.dy,
    );
  }

  static Future<({Uint8List bytes, String mimeType})?> _prepareBytes(
    Uint8List rawBytes,
    String ext,
  ) async {
    final encoded = (!kIsWeb && rawBytes.lengthInBytes >= _isolateThresholdBytes)
        ? await compute(_decodeResizeAndStripJpeg, rawBytes)
        : _decodeResizeAndStripJpeg(rawBytes);

    if (encoded != null) {
      return (bytes: encoded, mimeType: 'image/jpeg');
    }

    // Fallback seguro para fixtures mínimas/testes que não sejam decodificáveis:
    // ainda passa pela higienização obrigatória de metadados (LGPD).
    try {
      final sanitized = await MediaService.sanitizeForUpload(rawBytes, ext);
      return (bytes: sanitized.bytes, mimeType: sanitized.mime);
    } catch (_) {
      return null;
    }
  }

  static Uint8List? _decodeResizeAndStripJpeg(Uint8List rawBytes) {
    try {
      final decoded = img.decodeImage(rawBytes);
      if (decoded == null) return null;
      final baked = img.bakeOrientation(decoded);
      final img.Image resized;
      if (baked.width > maxAiSidePx || baked.height > maxAiSidePx) {
        resized = baked.width >= baked.height
            ? img.copyResize(baked, width: maxAiSidePx)
            : img.copyResize(baked, height: maxAiSidePx);
      } else {
        resized = baked;
      }
      final jpg = Uint8List.fromList(img.encodeJpg(resized, quality: 76));
      return ImageMetadataStripper.strip(jpg);
    } catch (_) {
      return null;
    }
  }

  static Uint8List? _reencodeCompactJpeg(Uint8List rawBytes) {
    try {
      final decoded = img.decodeImage(rawBytes);
      if (decoded == null) return null;
      final baked = img.bakeOrientation(decoded);
      final resized = baked.width >= baked.height
          ? img.copyResize(baked, width: 768)
          : img.copyResize(baked, height: 768);
      final jpg = Uint8List.fromList(img.encodeJpg(resized, quality: 60));
      return ImageMetadataStripper.strip(jpg);
    } catch (_) {
      return null;
    }
  }
}

/// Orquestrador multimodal para estruturação de pedidos:
///  - Pré-análise automática de foto(s) + categoria antes do áudio (`photo_pre_audio`);
///  - Sugestão automática para a foto no Estúdio Pós-Captura;
///  - Estruturação de áudio (voz ao vivo ou arquivo) + foto(s) + categoria (`multimodal_fusion`);
///  - Fallback determinístico local sem nunca inventar fatos visuais.
class MultimodalRequestAiService {
  MultimodalRequestAiService({
    this.remoteStructurer,
    TextRefiner? grammarRefiner,
    this.textTimeout = const Duration(seconds: 18),
    this.multimodalTimeout = const Duration(seconds: 35),
    this.enableCache = true,
  }) : _grammarRefiner = grammarRefiner ??
            LanguageToolRefiner(timeout: const Duration(milliseconds: 3500));

  final RemoteMultimodalStructurer? remoteStructurer;
  final TextRefiner _grammarRefiner;
  final Duration textTimeout;
  final Duration multimodalTimeout;
  final bool enableCache;

  static const int _maxCacheEntries = 16;
  final Map<String, StructuredVoiceBrief> _cache =
      <String, StructuredVoiceBrief>{};

  @visibleForTesting
  int get cacheSize => _cache.length;

  void clearCache() => _cache.clear();

  /// Mascara e-mails/ruas/números longos (CPF/telefone), preservando medidas
  /// técnicas de 2-5 dígitos seguidas de unidade (110V, 220V, 32A, 9000 BTUs).
  static String maskPiiPreservingTechnicalSpecs(String input) {
    final protected = <String, String>{};
    var idx = 0;
    final withTokens = input.replaceAllMapped(
      RegExp(
        r'\b\d{2,5}\s*(?:V|A|W|BTUs?|mm|cm|m)\b',
        caseSensitive: false,
      ),
      (m) {
        final token = '__SPEC_${idx++}__';
        protected[token] = m.group(0)!;
        return token;
      },
    );
    var masked = AddressPrivacy.maskForThirdParty(withTokens);
    for (final entry in protected.entries) {
      masked = masked.replaceAll(entry.key, entry.value);
    }
    return masked;
  }

  /// Analisa automaticamente as imagens anexadas + categoria ANTES mesmo de o
  /// cliente gravar ou enviar áudio.
  Future<StructuredVoiceBrief?> analyzePhotosPreAudio({
    required List<PickedImage> images,
    String? category,
    String? existingText,
  }) async {
    if (images.isEmpty) return null;

    final preparedImages = await _prepareImages(images);
    final photoNotes = _collectPhotoNotes(images);

    if (preparedImages.isNotEmpty) {
      final request = MultimodalStructureRequest(
        mode: RequestAiAnalysisMode.photoPreAudio,
        existingText: existingText != null && existingText.trim().isNotEmpty
            ? maskPiiPreservingTechnicalSpecs(existingText.trim())
            : null,
        categoryHint: _cleanCategory(category),
        photoNotes: photoNotes,
        images: preparedImages,
      );
      final remote = await _callRemote(request, timeout: multimodalTimeout);
      if (remote != null && remote.problemSummary.trim().isNotEmpty) {
        return remote.copyWith(analysisMode: 'photo_pre_audio');
      }
    }

    return StructuredVoiceBriefEngine.structureFromPhotosLocally(
      photos: [
        for (final img in images)
          (
            caption: img.caption,
            actionSuggestion: img.actionSuggestion,
            hasFocalPoint: img.focalPoint != null,
          ),
      ],
      currentCategory: _cleanCategory(category),
    );
  }

  /// Analisa uma única foto no Estúdio Pós-Captura para sugerir legenda e ação.
  Future<StructuredVoiceBrief?> analyzeSinglePhotoForStudio({
    required PickedImage image,
    required int photoIndex,
    String? category,
  }) async {
    final prepared = await ServiceImageAiPreparer.prepare(
      image,
      index: photoIndex + 1,
    );
    if (prepared == null) return null;

    final request = MultimodalStructureRequest(
      mode: RequestAiAnalysisMode.photoPreAudio,
      categoryHint: _cleanCategory(category),
      images: [prepared],
    );
    final remote = await _callRemote(request, timeout: multimodalTimeout);
    if (remote != null && remote.problemSummary.trim().isNotEmpty) {
      return remote.copyWith(analysisMode: 'photo_pre_audio');
    }
    return null;
  }

  /// Estrutura áudio (transcrição ou arquivo de áudio bruto) combinado com as
  /// fotos do serviço e a categoria escolhida.
  Future<StructuredVoiceBrief?> structureAudioAndContext({
    String? transcript,
    AiAudioAttachment? audioFile,
    List<PickedImage> images = const [],
    List<String> extraPhotoNotes = const [],
    String? category,
    String? existingText,
  }) async {
    final rawTranscript = (transcript ?? '').trim();
    final hasTranscript = rawTranscript.length >= 4;
    if (!hasTranscript && audioFile == null) {
      return analyzePhotosPreAudio(
        images: images,
        category: category,
        existingText: existingText,
      );
    }

    final repaired = hasTranscript
        ? StructuredVoiceBriefEngine.repairTechnicalSpeech(rawTranscript)
        : '';
    final preparedImages = await _prepareImages(images);
    final photoNotes = <String>[
      ..._collectPhotoNotes(images),
      for (final n in extraPhotoNotes)
        if (n.trim().isNotEmpty) n.trim(),
    ];
    final mode = (preparedImages.isNotEmpty || photoNotes.isNotEmpty)
        ? RequestAiAnalysisMode.multimodalFusion
        : RequestAiAnalysisMode.audioWithContext;
    final timeout = (preparedImages.isNotEmpty || audioFile != null)
        ? multimodalTimeout
        : textTimeout;

    final request = MultimodalStructureRequest(
      mode: mode,
      transcript:
          hasTranscript ? maskPiiPreservingTechnicalSpecs(repaired) : null,
      existingText: existingText != null && existingText.trim().isNotEmpty
          ? maskPiiPreservingTechnicalSpecs(existingText.trim())
          : null,
      categoryHint: _cleanCategory(category),
      photoNotes: photoNotes,
      images: preparedImages,
      audio: audioFile,
    );

    final remote = await _callRemote(request, timeout: timeout);
    if (remote != null && remote.hasUsableText) {
      return remote.copyWith(
        analysisMode: mode.wire,
        photoNotes: photoNotes,
      );
    }

    // Se havia APENAS arquivo de áudio sem transcrição e a nuvem falhou,
    // retorna null para a UI informar com transparência sem inventar texto.
    if (!hasTranscript) return null;

    var polished = repaired;
    try {
      polished = await _grammarRefiner.refine(repaired);
    } catch (_) {
      polished = repaired;
    }

    final local = StructuredVoiceBriefEngine.structureLocally(
      polished,
      currentCategory: _cleanCategory(category),
      photoNotes: photoNotes,
    );
    if (local.problemSummary.trim().isEmpty) return null;
    return local.copyWith(
      analysisMode: mode.wire,
      photoNotes: photoNotes,
    );
  }

  /// Funde o relato atual (voz original ou texto digitado) com novas/atualizadas
  /// imagens, mudança de categoria ou resposta rápida a uma pergunta de triagem.
  Future<StructuredVoiceBrief?> fuseWithUpdatedContext({
    required String currentText,
    String? rawVoiceTranscript,
    required List<PickedImage> images,
    String? category,
    String? supplementalAnswer,
  }) async {
    final cleanCurrent = currentText.trim();
    final cleanVoice = (rawVoiceTranscript ?? '').trim();
    final cleanSupplement = (supplementalAnswer ?? '').trim();
    final parsedCurrent = cleanCurrent.isNotEmpty
        ? StructuredVoiceBrief.tryParseStructuredText(cleanCurrent)
        : null;

    // Se o rascunho atual era apenas uma pré-análise de foto (sem fala do cliente
    // e sem resposta complementar), reanalisamos todas as fotos atuais + categoria.
    if (cleanVoice.isEmpty &&
        cleanSupplement.isEmpty &&
        (cleanCurrent.isEmpty ||
            (parsedCurrent != null && parsedCurrent.isPhotoPreAudio))) {
      return analyzePhotosPreAudio(images: images, category: category);
    }

    final combinedUserInput = [
      if (cleanVoice.isNotEmpty) cleanVoice else if (cleanCurrent.isNotEmpty) cleanCurrent,
      if (cleanSupplement.isNotEmpty) cleanSupplement,
    ].join('\n');
    final speechOrTyped = combinedUserInput.trim();
    final preparedImages = await _prepareImages(images);
    final photoNotes = _collectPhotoNotes(images);
    final mode = preparedImages.isNotEmpty
        ? RequestAiAnalysisMode.multimodalFusion
        : RequestAiAnalysisMode.textStructure;

    final request = MultimodalStructureRequest(
      mode: mode,
      transcript: speechOrTyped.length >= 4
          ? maskPiiPreservingTechnicalSpecs(
              StructuredVoiceBriefEngine.repairTechnicalSpeech(speechOrTyped),
            )
          : null,
      existingText: cleanVoice.isNotEmpty &&
              cleanCurrent.isNotEmpty &&
              cleanCurrent != cleanVoice
          ? maskPiiPreservingTechnicalSpecs(cleanCurrent)
          : null,
      categoryHint: _cleanCategory(category),
      photoNotes: photoNotes,
      images: preparedImages,
    );

    final remote = await _callRemote(
      request,
      timeout: preparedImages.isNotEmpty ? multimodalTimeout : textTimeout,
    );
    if (remote != null && remote.problemSummary.trim().isNotEmpty) {
      return remote.copyWith(analysisMode: mode.wire, photoNotes: photoNotes);
    }

    // Fallback determinístico preservando briefing já estruturado sem re-parsear rótulos.
    if (cleanVoice.isEmpty && parsedCurrent != null) {
      return parsedCurrent.copyWith(
        visualFindings: photoNotes.isNotEmpty
            ? photoNotes
            : parsedCurrent.visualFindings,
        suggestedCategory: _cleanCategory(category) ?? parsedCurrent.suggestedCategory,
        analysisMode: mode.wire,
        photoNotes: photoNotes,
      );
    }

    if (speechOrTyped.length < 4) return null;

    var polished = StructuredVoiceBriefEngine.repairTechnicalSpeech(speechOrTyped);
    try {
      polished = await _grammarRefiner.refine(polished);
    } catch (_) {}

    final local = StructuredVoiceBriefEngine.structureLocally(
      polished,
      currentCategory: _cleanCategory(category),
      photoNotes: photoNotes,
    );
    if (local.problemSummary.trim().isEmpty) return null;
    return local.copyWith(analysisMode: mode.wire, photoNotes: photoNotes);
  }

  Future<List<AiImageAttachment>> _prepareImages(List<PickedImage> images) async {
    final prepared = <AiImageAttachment>[];
    final count = images.length > 4 ? 4 : images.length;
    for (var i = 0; i < count; i++) {
      final item = await ServiceImageAiPreparer.prepare(images[i], index: i + 1);
      if (item != null) prepared.add(item);
    }
    return prepared;
  }

  List<String> _collectPhotoNotes(List<PickedImage> images) => [
        for (final img in images)
          if (img.hasContextAnnotation && img.combinedSummary.isNotEmpty)
            img.combinedSummary,
      ];

  String? _cleanCategory(String? category) {
    final t = (category ?? '').trim();
    return t.isEmpty ? null : t;
  }

  String _cacheKeyFor(MultimodalStructureRequest request) {
    final parts = <String>[
      request.mode.wire,
      request.categoryHint ?? '',
      request.transcript ?? '',
      request.existingText ?? '',
      request.photoNotes.join('|'),
      for (final img in request.images)
        '${img.index}:${img.mimeType}:${img.caption ?? ''}:${img.actionSuggestion ?? ''}:${img.focalX ?? ''}:${img.focalY ?? ''}:${sha256.convert(utf8.encode(img.base64Data))}',
      if (request.audio != null)
        '${request.audio!.mimeType}:${request.audio!.fileName}:${sha256.convert(request.audio!.bytes)}',
    ];
    return sha256.convert(utf8.encode(parts.join('\n'))).toString();
  }

  Future<StructuredVoiceBrief?> _callRemote(
    MultimodalStructureRequest request, {
    required Duration timeout,
  }) async {
    final key = enableCache ? _cacheKeyFor(request) : null;
    if (key != null && _cache.containsKey(key)) {
      final hit = _cache.remove(key)!;
      _cache[key] = hit; // Move para mais recente (LRU)
      return hit;
    }
    try {
      final runner = remoteStructurer ?? _defaultRemoteStructurer;
      final res = await runner(request).timeout(timeout);
      if (res != null &&
          res.hasUsableText &&
          key != null) {
        if (_cache.length >= _maxCacheEntries) {
          _cache.remove(_cache.keys.first);
        }
        _cache[key] = res;
      }
      return res;
    } on AudioUnintelligibleException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  static Future<StructuredVoiceBrief?> _defaultRemoteStructurer(
    MultimodalStructureRequest request,
  ) async {
    try {
      final client = Supabase.instance.client;
      final session = client.auth.currentSession;
      if (session == null) return null;
      final res = await client.functions.invoke(
        'voice-triage-structurer',
        body: request.toJson(),
      );
      if (res.status < 200 || res.status >= 300 || res.data is! Map) {
        return null;
      }
      final data = Map<String, dynamic>.from(res.data as Map);
      if (data['reason'] == 'unintelligible_audio') {
        throw const AudioUnintelligibleException();
      }
      final structured = data['structured'];
      if (structured is! Map) return null;
      final provider = (data['provider'] as String?) ?? 'ai_gemini';
      return StructuredVoiceBrief.fromAiJson(
        Map<String, dynamic>.from(structured),
        rawTranscript: request.transcript ?? '',
        source: provider,
        fallbackAnalysisMode: request.mode.wire,
      );
    } on AudioUnintelligibleException {
      rethrow;
    } catch (_) {
      return null;
    }
  }
}
