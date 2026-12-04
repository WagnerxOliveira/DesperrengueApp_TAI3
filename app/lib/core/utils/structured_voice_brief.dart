/// Motor semântico de estruturação multimodal (áudio + imagem + categoria) -> texto em PT-BR.
///
/// Combina:
///  1. **Restauração fonética técnica** (`repairTechnicalSpeech`): corrige ruídos
///     comuns do reconhecimento de voz no domínio de serviços residenciais;
///  2. **Extração estruturada determinística** (`structureLocally` e
///     `structureFromPhotosLocally`): organiza fala coloquial e notas reais de
///     fotos em blocos objetivos (`RESUMO`, `SERVIÇO SOLICITADO`,
///     `LOCAL E EQUIPAMENTO`, `ANÁLISE DA IMAGEM`, `SINTOMAS`, `HISTÓRICO`,
///     `OBSERVAÇÕES`, `URGÊNCIA / HORÁRIO`) sem nunca inventar fatos ausentes;
///  3. **Parser reverso** (`StructuredVoiceBrief.tryParseStructuredText`): lê o
///     texto estruturado (inclusive com notas `Foto N:`) para exibição rica
///     nas telas do cliente e do profissional.
///
/// Tudo Dart puro, testável, determinístico e 100% resiliente offline.
library;

import 'package:flutter/foundation.dart';

import '../models/marketplace_models.dart';
import 'provider_filters.dart';
import 'smart_transcript_formatter.dart';
import 'tag_normalizer.dart' show normalizeTag;

@immutable
class AiPhotoSummary {
  const AiPhotoSummary({
    required this.photoIndex,
    required this.caption,
    this.suggestedAction,
  });

  final int photoIndex;
  final String caption;
  final String? suggestedAction;
}

@immutable
class AiMaterialHint {
  const AiMaterialHint({
    required this.name,
    required this.technicalSpec,
    required this.estimatedQuantity,
    this.isOptional = true,
  });

  final String name;
  final String technicalSpec;
  final String estimatedQuantity;
  final bool isOptional;
}

@immutable
class StructuredVoiceBrief {
  const StructuredVoiceBrief({
    required this.headline,
    required this.problemSummary,
    this.formattedDescription,
    this.serviceScope,
    this.locationAndEquipment,
    this.observedSymptoms = const [],
    this.visualFindings = const [],
    this.photoSummaries = const [],
    this.timelineAndContext,
    this.clientActionsOrNotes,
    this.urgencyAndAvailability,
    this.suggestedCategory,
    this.safetyRisk = 'none',
    this.rawTranscript = '',
    this.source = 'local_semantic',
    this.analysisMode = 'local_semantic',
    this.audioTranscript,
    this.clientGuidance,
    this.probableRootCause,
    this.estimatedDurationRange,
    this.estimatedComplexity,
    this.probableMaterials = const [],
    this.recommendedTools = const [],
    this.clarifyingQuestions = const [],
    this.confidenceScore,
    this.photoQualityTip,
    this.photoNotes = const [],
  });

  final String headline;
  final String problemSummary;

  /// Texto final reformulado pela IA com pontuação PT-BR impecável, linguagem
  /// simples de fácil entendimento e estrutura clara sem repetições.
  final String? formattedDescription;
  final String? serviceScope;
  final String? locationAndEquipment;
  final List<String> observedSymptoms;
  final List<String> visualFindings;
  final List<AiPhotoSummary> photoSummaries;
  final String? timelineAndContext;
  final String? clientActionsOrNotes;
  final String? urgencyAndAvailability;
  final String? suggestedCategory;

  /// `'none' | 'attention' | 'critical'`
  final String safetyRisk;
  final String rawTranscript;

  /// `'ai_gemini' | 'ai_groq' | 'ai_openai' | 'ai_openrouter' | 'local_semantic' | 'parsed'`
  final String source;

  /// `'photo_pre_audio' | 'audio_with_context' | 'multimodal_fusion' | 'text_structure' | 'local_semantic'`
  final String analysisMode;
  final String? audioTranscript;
  final String? clientGuidance;
  final String? probableRootCause;
  final String? estimatedDurationRange;
  final String? estimatedComplexity;
  final List<AiMaterialHint> probableMaterials;
  final List<String> recommendedTools;
  final List<String> clarifyingQuestions;
  final double? confidenceScore;
  final String? photoQualityTip;
  final List<String> photoNotes;

  bool get hasUsableText =>
      (formattedDescription?.trim().isNotEmpty ?? false) ||
      problemSummary.trim().isNotEmpty;

  bool get isRemoteAiSource => source.startsWith('ai_');

  bool get isPhotoPreAudio => analysisMode == 'photo_pre_audio';

  bool get hasVisualAnalysis =>
      visualFindings.isNotEmpty || photoSummaries.isNotEmpty;

  bool get hasDiagnosticEnrichment =>
      (probableRootCause?.trim().isNotEmpty ?? false) ||
      probableMaterials.isNotEmpty ||
      recommendedTools.isNotEmpty ||
      (estimatedDurationRange?.trim().isNotEmpty ?? false);

  bool get hasExtraStructure =>
      (serviceScope?.trim().isNotEmpty ?? false) ||
      (locationAndEquipment?.trim().isNotEmpty ?? false) ||
      observedSymptoms.isNotEmpty ||
      visualFindings.isNotEmpty ||
      (timelineAndContext?.trim().isNotEmpty ?? false) ||
      (clientActionsOrNotes?.trim().isNotEmpty ?? false) ||
      (urgencyAndAvailability?.trim().isNotEmpty ?? false);

  StructuredVoiceBrief copyWith({
    String? headline,
    String? problemSummary,
    String? formattedDescription,
    String? serviceScope,
    String? locationAndEquipment,
    List<String>? observedSymptoms,
    List<String>? visualFindings,
    List<AiPhotoSummary>? photoSummaries,
    String? timelineAndContext,
    String? clientActionsOrNotes,
    String? urgencyAndAvailability,
    String? suggestedCategory,
    String? safetyRisk,
    String? rawTranscript,
    String? source,
    String? analysisMode,
    String? audioTranscript,
    String? clientGuidance,
    String? probableRootCause,
    String? estimatedDurationRange,
    String? estimatedComplexity,
    List<AiMaterialHint>? probableMaterials,
    List<String>? recommendedTools,
    List<String>? clarifyingQuestions,
    double? confidenceScore,
    String? photoQualityTip,
    List<String>? photoNotes,
  }) {
    return StructuredVoiceBrief(
      headline: headline ?? this.headline,
      problemSummary: problemSummary ?? this.problemSummary,
      formattedDescription: formattedDescription ?? this.formattedDescription,
      serviceScope: serviceScope ?? this.serviceScope,
      locationAndEquipment: locationAndEquipment ?? this.locationAndEquipment,
      observedSymptoms: observedSymptoms ?? this.observedSymptoms,
      visualFindings: visualFindings ?? this.visualFindings,
      photoSummaries: photoSummaries ?? this.photoSummaries,
      timelineAndContext: timelineAndContext ?? this.timelineAndContext,
      clientActionsOrNotes: clientActionsOrNotes ?? this.clientActionsOrNotes,
      urgencyAndAvailability:
          urgencyAndAvailability ?? this.urgencyAndAvailability,
      suggestedCategory: suggestedCategory ?? this.suggestedCategory,
      safetyRisk: safetyRisk ?? this.safetyRisk,
      rawTranscript: rawTranscript ?? this.rawTranscript,
      source: source ?? this.source,
      analysisMode: analysisMode ?? this.analysisMode,
      audioTranscript: audioTranscript ?? this.audioTranscript,
      clientGuidance: clientGuidance ?? this.clientGuidance,
      probableRootCause: probableRootCause ?? this.probableRootCause,
      estimatedDurationRange:
          estimatedDurationRange ?? this.estimatedDurationRange,
      estimatedComplexity: estimatedComplexity ?? this.estimatedComplexity,
      probableMaterials: probableMaterials ?? this.probableMaterials,
      recommendedTools: recommendedTools ?? this.recommendedTools,
      clarifyingQuestions: clarifyingQuestions ?? this.clarifyingQuestions,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      photoQualityTip: photoQualityTip ?? this.photoQualityTip,
      photoNotes: photoNotes ?? this.photoNotes,
    );
  }

  /// Normaliza nomes/aliases de categoria vindos de IA para uma das 33 categorias
  /// oficiais de [kCategories].
  static String? normalizeCategoryName(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    final norm = normalizeTag(trimmed);
    if (norm.isEmpty || norm == 'null' || norm == 'nao informado') return null;

    final direct = categoryNameForTerm(trimmed);
    if (direct != null) return direct;

    const extraAliases = <String, String>{
      'telhado / calha': 'Telhados e Calhas',
      'telhado calha': 'Telhados e Calhas',
      'marido de aluguel': 'Pequenos Reparos',
      'eletricista': 'Elétrica',
      'hidraulica': 'Encanador',
      'pintor': 'Pintura',
      'montador': 'Montagem',
      'ar condicionado': 'Ar-condicionado',
    };
    final aliased = extraAliases[norm];
    if (aliased != null) return aliased;

    for (final c in kCategories) {
      if (normalizeTag(c.name) == norm) return c.name;
    }
    return null;
  }

  /// Emite o texto canônico estruturado em linguagem simples e bem pontuada (PT-BR),
  /// priorizando [formattedDescription] quando fornecido pela IA e respeitando [maxLength]
  /// sem cortar palavras no meio.
  String toStructuredText({int maxLength = 1500}) {
    final custom = formattedDescription?.trim();
    if (custom != null && custom.isNotEmpty) {
      final normalized = _normalizeMultilineDescription(custom);
      if (normalized.isNotEmpty) {
        return _clampMultilineCleanly(normalized, maxLength);
      }
    }

    final summary = problemSummary.trim();
    if (summary.isEmpty) return rawTranscript.trim();

    // Para falas curtíssimas (< 5 palavras e sem campos extras), mantém frase direta.
    final rawWords = rawTranscript.trim().isNotEmpty
        ? rawTranscript.trim().split(RegExp(r'\s+')).length
        : summary.split(RegExp(r'\s+')).length;
    if (!isPhotoPreAudio && rawWords < 5 && !hasExtraStructure) {
      return _clampCleanly(_ensurePeriod(summary), maxLength);
    }

    final opening = _ensurePeriod(summary);
    final bullets = <String>[];

    final scope = serviceScope?.trim();
    if (scope != null &&
        scope.isNotEmpty &&
        normalizeTag(scope) != normalizeTag(summary)) {
      bullets.add('• O que precisa ser feito: ${_ensurePeriod(scope)}');
    }

    final loc = locationAndEquipment?.trim();
    if (loc != null && loc.isNotEmpty) {
      bullets.add('• Onde fica / Qual item: ${_ensurePeriod(loc)}');
    }

    final cleanVisual = visualFindings
        .map((s) => s.trim().replaceAll(RegExp(r'[.;]+$'), ''))
        .where((s) => s.isNotEmpty)
        .toList();
    if (cleanVisual.isNotEmpty) {
      bullets.add('• Detalhes na foto: ${cleanVisual.join('; ')}.');
    }

    final cleanSymptoms = observedSymptoms
        .map((s) => s.trim().replaceAll(RegExp(r'[.;]+$'), ''))
        .where((s) =>
            s.isNotEmpty && normalizeTag(s) != normalizeTag(summary))
        .toList();
    if (cleanSymptoms.isNotEmpty) {
      bullets.add('• O que está acontecendo: ${cleanSymptoms.join('; ')}.');
    }

    final timeline = timelineAndContext?.trim();
    if (timeline != null && timeline.isNotEmpty) {
      bullets.add('• Desde quando: ${_ensurePeriod(timeline)}');
    }

    final actions = clientActionsOrNotes?.trim();
    if (actions != null && actions.isNotEmpty) {
      bullets.add('• Observações: ${_ensurePeriod(actions)}');
    }

    final urgency = urgencyAndAvailability?.trim();
    if (urgency != null && urgency.isNotEmpty) {
      bullets.add('• Urgência ou melhor horário: ${_ensurePeriod(urgency)}');
    }

    if (bullets.isEmpty) {
      return _clampCleanly(opening, maxLength);
    }

    final joined = '$opening\n\n${bullets.join('\n')}';
    if (joined.length <= maxLength) return joined;

    // Compactação progressiva mantendo sempre a frase inicial + tópicos principais.
    final lines = <String>[opening, '', ...bullets];
    final compacted = <String>[];
    var totalLen = 0;
    for (final line in lines) {
      final sep = compacted.isEmpty ? 0 : 1;
      if (totalLen + sep + line.length <= maxLength) {
        compacted.add(line);
        totalLen += sep + line.length;
      } else if (compacted.isEmpty) {
        return _clampCleanly(line, maxLength);
      } else {
        final remaining = maxLength - totalLen - sep;
        if (remaining >= 24 && line.isNotEmpty) {
          compacted.add(_clampCleanly(line, remaining));
        }
        break;
      }
    }
    return compacted.join('\n').trimRight();
  }

  factory StructuredVoiceBrief.fromAiJson(
    Map<String, dynamic> map, {
    required String rawTranscript,
    String source = 'ai_groq',
    String? fallbackAnalysisMode,
  }) {
    String? optStr(String key) {
      final v = map[key];
      if (v is! String) return null;
      final t = v.trim();
      final lower = t.toLowerCase();
      if (t.isEmpty ||
          lower == 'null' ||
          lower == 'não informado' ||
          lower == 'nao informado' ||
          lower == 'n/a') {
        return null;
      }
      return t;
    }

    List<String> optStringList(String snakeKey, String camelKey) {
      final rawList = map[snakeKey] ?? map[camelKey];
      if (rawList is! List) return const [];
      final out = <String>[];
      final seen = <String>{};
      for (final item in rawList) {
        if (item is! String) continue;
        final trimmed = item.trim();
        if (trimmed.isEmpty) continue;
        final key = normalizeTag(trimmed);
        if (seen.contains(key)) continue;
        seen.add(key);
        out.add(trimmed);
      }
      return out;
    }

    final audioTranscript =
        optStr('audio_transcript') ?? optStr('audioTranscript');
    final formattedDescRaw =
        optStr('formatted_description') ?? optStr('formattedDescription');
    final formattedDescription = formattedDescRaw != null
        ? _normalizeMultilineDescription(formattedDescRaw)
        : null;
    final effectiveRaw = rawTranscript.trim().isNotEmpty
        ? rawTranscript.trim()
        : (audioTranscript ?? '');

    final summary = optStr('problem_summary') ??
        optStr('problemSummary') ??
        (formattedDescription != null && formattedDescription.isNotEmpty
            ? formattedDescription.split('\n').first.trim()
            : effectiveRaw);
    final headline = optStr('headline') ?? summary;
    final symptoms = optStringList('observed_symptoms', 'observedSymptoms');
    final visualFindings = optStringList('visual_findings', 'visualFindings');

    final rawPhotoSummaries =
        map['photo_summaries'] ?? map['photoSummaries'];
    final photoSummaries = <AiPhotoSummary>[];
    if (rawPhotoSummaries is List) {
      for (var i = 0; i < rawPhotoSummaries.length; i++) {
        final item = rawPhotoSummaries[i];
        if (item is! Map) continue;
        final rec = Map<String, dynamic>.from(item);
        final caption = (rec['caption'] is String)
            ? (rec['caption'] as String).trim()
            : '';
        if (caption.isEmpty) continue;
        final rawIdx = rec['photo_index'] ?? rec['photoIndex'];
        final photoIndex = rawIdx is num && rawIdx >= 1 ? rawIdx.round() : i + 1;
        final sugRaw =
            rec['suggested_action'] ?? rec['suggestedAction'];
        final sug = sugRaw is String &&
                sugRaw.trim().isNotEmpty &&
                sugRaw.trim().toLowerCase() != 'null'
            ? sugRaw.trim()
            : null;
        photoSummaries.add(
          AiPhotoSummary(
            photoIndex: photoIndex,
            caption: _capitalizeFirst(caption),
            suggestedAction: sug != null ? _capitalizeFirst(sug) : null,
          ),
        );
      }
    }

    final riskRaw = (optStr('safety_risk') ?? optStr('safetyRisk') ?? 'none')
        .toLowerCase();
    final risk = const {'none', 'attention', 'critical'}.contains(riskRaw)
        ? riskRaw
        : 'none';

    final rawCategory =
        optStr('suggested_category') ?? optStr('suggestedCategory');
    final normalizedCategory =
        normalizeCategoryName(rawCategory) ?? rawCategory;

    final mode = optStr('analysis_mode') ??
        optStr('analysisMode') ??
        fallbackAnalysisMode ??
        'audio_with_context';

    final scope = optStr('service_scope') ?? optStr('serviceScope');
    final guidance = optStr('client_guidance') ?? optStr('clientGuidance');
    final rootCause =
        optStr('probable_root_cause') ?? optStr('probableRootCause');
    final duration = optStr('estimated_duration_range') ??
        optStr('estimatedDurationRange');
    final complexity =
        optStr('estimated_complexity') ?? optStr('estimatedComplexity');
    final qualityTip =
        optStr('photo_quality_tip') ?? optStr('photoQualityTip');
    final rawConf = map['confidence_score'] ?? map['confidenceScore'];
    final confidenceScore =
        rawConf is num ? rawConf.toDouble().clamp(0.25, 0.99) : null;

    final rawMaterials =
        map['probable_materials'] ?? map['probableMaterials'];
    final probableMaterials = <AiMaterialHint>[];
    if (rawMaterials is List) {
      for (final item in rawMaterials) {
        if (item is! Map) continue;
        final rec = Map<String, dynamic>.from(item);
        final name = (rec['name'] is String) ? (rec['name'] as String).trim() : '';
        if (name.isEmpty) continue;
        final specRaw = rec['technical_spec'] ?? rec['technicalSpec'];
        final qtyRaw = rec['estimated_quantity'] ?? rec['estimatedQuantity'];
        final optRaw = rec['is_optional'] ?? rec['isOptional'];
        probableMaterials.add(
          AiMaterialHint(
            name: _capitalizeFirst(name),
            technicalSpec: specRaw is String && specRaw.trim().isNotEmpty
                ? _capitalizeFirst(specRaw.trim())
                : 'Verificação e eventual reposição no local',
            estimatedQuantity: qtyRaw is String && qtyRaw.trim().isNotEmpty
                ? qtyRaw.trim()
                : '1 un',
            isOptional: optRaw is bool ? optRaw : true,
          ),
        );
        if (probableMaterials.length >= 5) break;
      }
    }

    final recommendedTools =
        optStringList('recommended_tools', 'recommendedTools')
            .take(4)
            .toList();
    final clarifyingQuestions =
        optStringList('clarifying_questions', 'clarifyingQuestions')
            .take(3)
            .toList();

    return StructuredVoiceBrief(
      headline: _capitalizeFirst(headline),
      problemSummary: _capitalizeFirst(summary),
      formattedDescription: formattedDescription,
      serviceScope: scope != null ? _capitalizeFirst(scope) : null,
      locationAndEquipment:
          optStr('location_and_equipment') ?? optStr('locationAndEquipment'),
      observedSymptoms: symptoms,
      visualFindings: visualFindings,
      photoSummaries: photoSummaries,
      timelineAndContext:
          optStr('timeline_and_context') ?? optStr('timelineAndContext'),
      clientActionsOrNotes:
          optStr('client_actions_or_notes') ?? optStr('clientActionsOrNotes'),
      urgencyAndAvailability: optStr('urgency_and_availability') ??
          optStr('urgencyAndAvailability'),
      suggestedCategory: normalizedCategory,
      safetyRisk: risk,
      rawTranscript: effectiveRaw,
      source: source,
      analysisMode: mode,
      audioTranscript: audioTranscript,
      clientGuidance: guidance,
      probableRootCause: rootCause != null ? _capitalizeFirst(rootCause) : null,
      estimatedDurationRange: duration,
      estimatedComplexity: complexity,
      probableMaterials: probableMaterials,
      recommendedTools: recommendedTools,
      clarifyingQuestions: clarifyingQuestions,
      confidenceScore: confidenceScore,
      photoQualityTip: qualityTip,
    );
  }

  /// Faz parse de um texto já estruturado (como gravado em `jobs.description`),
  /// reconhecendo tanto o formato natural atual com tópicos `•` quanto o formato
  /// legado (`RESUMO:`, `LOCAL E EQUIPAMENTO:`, etc.), separando inclusive linhas
  /// `Foto N: ...`. Retorna `null` se for texto livre sem marcações estruturadas.
  static StructuredVoiceBrief? tryParseStructuredText(String rawDescription) {
    final text = rawDescription.trim();
    if (text.isEmpty) return null;

    String? summary;
    String? serviceScope;
    String? location;
    List<String> visualFindings = const [];
    List<String> symptoms = const [];
    String? timeline;
    String? notes;
    String? urgency;
    final photos = <String>[];
    final looseLines = <String>[];

    final photoRe = RegExp(r'^Foto\s+\d+\s*:\s*(.+)$', caseSensitive: false);
    final labelRe = RegExp(
      r'^(?:[•\-]\s*)?(RESUMO|SERVI[ÇC]O\s+SOLICITADO|O\s+QUE\s+PRECISA\s+SER\s+FEITO|LOCAL\s+E\s+EQUIPAMENTO|ONDE\s+FICA(?:\s*/\s*QUAL\s+ITEM)?|AN[ÁA]LISE\s+DA\s+IMAGEM|DETALHES\s+NA\s+FOTO|SINTOMAS|O\s+QUE\s+EST[ÁA]\s+ACONTECENDO|HIST[ÓO]RICO|DESDE\s+QUANDO|OBSERVA[ÇC][ÕO]ES|URG[ÊE]NCIA\s*/\s*HOR[ÁA]RIO|URG[ÊE]NCIA\s+OU\s+MELHOR\s+HOR[ÁA]RIO|MELHOR\s+HOR[ÁA]RIO)\s*:\s*(.+)$',
      caseSensitive: false,
    );

    for (final rawLine in text.split(RegExp(r'\r?\n'))) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final photoMatch = photoRe.firstMatch(line);
      if (photoMatch != null) {
        photos.add(line);
        continue;
      }
      final m = labelRe.firstMatch(line);
      if (m == null) {
        looseLines.add(line);
        continue;
      }
      final key = normalizeTag(m.group(1)!).toUpperCase();
      final val = m.group(2)!.trim();
      if (val.isEmpty) continue;

      if (key.startsWith('RESUMO')) {
        summary = val;
      } else if (key.startsWith('SERVICO') || key.startsWith('O QUE PRECISA')) {
        serviceScope = val;
      } else if (key.startsWith('LOCAL') || key.startsWith('ONDE FICA')) {
        location = val;
      } else if (key.startsWith('ANALISE') || key.startsWith('DETALHES NA FOTO')) {
        visualFindings = val
            .split(RegExp(r'\s*;\s*'))
            .map((e) => e.replaceAll(RegExp(r'[.]+$'), '').trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } else if (key.startsWith('SINTOMAS') || key.startsWith('O QUE ESTA ACONTECENDO')) {
        symptoms = val
            .split(RegExp(r'\s*;\s*'))
            .map((e) => e.replaceAll(RegExp(r'[.]+$'), '').trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } else if (key.startsWith('HISTORICO') || key.startsWith('DESDE QUANDO')) {
        timeline = val;
      } else if (key.startsWith('OBSERVACOES')) {
        notes = val;
      } else if (key.startsWith('URGENCIA') || key.startsWith('MELHOR HORARIO')) {
        urgency = val;
      }
    }

    if (summary == null &&
        serviceScope == null &&
        location == null &&
        visualFindings.isEmpty &&
        symptoms.isEmpty &&
        timeline == null &&
        notes == null &&
        urgency == null) {
      return null;
    }

    final effectiveSummary =
        summary ?? (looseLines.isNotEmpty ? looseLines.join(' ') : (serviceScope ?? text));
    final norm = normalizeTag(text);
    final safetyRisk = _classifySafetyRisk(norm);

    return StructuredVoiceBrief(
      headline: effectiveSummary,
      problemSummary: effectiveSummary,
      formattedDescription: text,
      serviceScope: serviceScope,
      locationAndEquipment: location,
      observedSymptoms: symptoms,
      visualFindings: visualFindings,
      timelineAndContext: timeline,
      clientActionsOrNotes: notes,
      urgencyAndAvailability: urgency,
      safetyRisk: safetyRisk,
      rawTranscript: text,
      source: 'parsed',
      analysisMode: visualFindings.isNotEmpty && symptoms.isEmpty
          ? 'photo_pre_audio'
          : 'parsed',
      photoNotes: photos,
    );
  }
}

/// Engine pura em Dart que realiza restauração fonética PT-BR e estruturação
/// semântica determinística (fallback offline ou sem chaves de IA).
class StructuredVoiceBriefEngine {
  const StructuredVoiceBriefEngine._();

  static final List<(RegExp, String)> _phoneticRepairs = [
    (
      RegExp(
        r'\b(?:disjutor|dijuntor|desjuntor|disjunt[ôo])\b',
        caseSensitive: false,
      ),
      'disjuntor',
    ),
    (
      RegExp(
        r'\b(?:choveiro|xuveiro|chuvero)\b',
        caseSensitive: false,
      ),
      'chuveiro',
    ),
    (
      RegExp(
        r'\b(?:lorenzete|lorenzeti|lorezetti|lorenzetti)\b',
        caseSensitive: false,
      ),
      'Lorenzetti',
    ),
    (
      RegExp(r'\b(?:hidra|ydra)\b', caseSensitive: false),
      'Hydra',
    ),
    (
      RegExp(r'\b(?:sifao|cefao|cifao|sif[ãa]u)\b', caseSensitive: false),
      'sifão',
    ),
    (
      RegExp(r'\bgaz\b', caseSensitive: false),
      'gás',
    ),
    (
      RegExp(r'\b(?:infiltracao|infiltrasao|enfiltracao)\b', caseSensitive: false),
      'infiltração',
    ),
    (
      RegExp(r'\b(?:feixadura|fexadura)\b', caseSensitive: false),
      'fechadura',
    ),
    (
      RegExp(r'\b(?:botijao|butijao)\b', caseSensitive: false),
      'botijão',
    ),
    (
      RegExp(r'\bar\s+condicionado\b', caseSensitive: false),
      'ar-condicionado',
    ),
    (
      RegExp(r'\bcurto\s+circuito\b', caseSensitive: false),
      'curto-circuito',
    ),
    (
      RegExp(
        r'\b(110|127|220|380)\s*(?:volts?|v)\b',
        caseSensitive: false,
      ),
      '__VOLTAGE__',
    ),
    (
      RegExp(
        r'\b(\d{4,5})\s*btus?\b',
        caseSensitive: false,
      ),
      '__BTU__',
    ),
    (
      RegExp(r'\b(?:fiacao|fiassao)\b', caseSensitive: false),
      'fiação',
    ),
    (
      RegExp(r'\b(?:interrupitor|enterruptor)\b', caseSensitive: false),
      'interruptor',
    ),
    (
      RegExp(r'\b(?:vasamento|vazamentu)\b', caseSensitive: false),
      'vazamento',
    ),
    (
      RegExp(r'\b(?:vedacao|vedassao)\b', caseSensitive: false),
      'vedação',
    ),
    (
      RegExp(r'\brejunti\b', caseSensitive: false),
      'rejunte',
    ),
    (
      RegExp(r'\bmicroondas\b', caseSensitive: false),
      'micro-ondas',
    ),
    (
      RegExp(r'\bguarda\s+roupa\b', caseSensitive: false),
      'guarda-roupa',
    ),
    (
      RegExp(r'\bblindex\b', caseSensitive: false),
      'Blindex',
    ),
  ];

  /// Corrige erros fonéticos comuns do STT Android/Web em termos técnicos PT-BR.
  static String repairTechnicalSpeech(String raw) {
    var out = raw;
    for (final (re, repl) in _phoneticRepairs) {
      if (repl == '__VOLTAGE__') {
        out = out.replaceAllMapped(re, (m) => '${m.group(1)}V');
      } else if (repl == '__BTU__') {
        out = out.replaceAllMapped(re, (m) => '${m.group(1)} BTUs');
      } else {
        out = out.replaceAll(re, repl);
      }
    }
    return out;
  }

  /// Remove saudações/preenchimentos iniciais apenas para produzir um resumo
  /// limpo e objetivo do problema, sem alterar a fala original em outros usos.
  static String stripPoliteOpeners(String text) {
    var t = text.trim();
    final patterns = [
      RegExp(
        r'^(?:ol[áa]|oi+|opa|e\s+a[íi]|bom\s+dia|boa\s+tarde|boa\s+noite|tudo\s+(?:bem|bom))[\s,!.;:-]*',
        caseSensitive: false,
      ),
      RegExp(
        r'^(?:ent[ãa]o|olha|seguinte|tipo\s+assim|tipo|assim|gostaria\s+de\s+falar\s+que|preciso\s+falar\s+que|quero\s+falar\s+que|queria\s+pedir\s+ajuda\s+porque|preciso\s+de\s+ajuda\s+porque)[\s,!.;:-]*',
        caseSensitive: false,
      ),
    ];
    for (var pass = 0; pass < 4; pass++) {
      var changed = false;
      for (final p in patterns) {
        final m = p.firstMatch(t);
        if (m != null && m.start == 0 && m.end < t.length) {
          final rest = t.substring(m.end).trimLeft();
          if (rest.length >= 6) {
            t = rest;
            changed = true;
          }
        }
      }
      if (!changed) break;
    }
    return t;
  }

  /// Remove vícios de oralidade típicos da fala brasileira (`tipo assim`,
  /// `, tá ligado,`, `né`, `meio que`, `então assim`, `aí tipo`) sem remover
  /// nenhum fato técnico ou sintoma relatado pelo cliente.
  static String stripColloquialFillers(String text) {
    var out = text;
    final fillerPatterns = <RegExp>[
      RegExp(
        r'(?:,\s*|\s+)(?:tipo\s+assim|ent[ãa]o\s+assim|a[íi]\s+tipo|sei\s+l[áa])(?:\s*,|\s+)',
        caseSensitive: false,
      ),
      // Somente como intercalação coloquial entre vírgulas (nunca remove "o disjuntor está ligado")
      RegExp(
        r',\s*(?:t[áa]|est[áa])\s+ligado\s*,',
        caseSensitive: false,
      ),
      RegExp(
        r'(?:,\s*|\s+)n[ée](?=\s*[,.;!?]|\s+)',
        caseSensitive: false,
      ),
      RegExp(
        r'\bmeio\s+que\s+',
        caseSensitive: false,
      ),
    ];
    for (final re in fillerPatterns) {
      out = out.replaceAll(re, ' ');
    }
    return out
        .replaceAllMapped(RegExp(r'\s+([,.;!?])'), (m) => m.group(1)!)
        .replaceAll(RegExp(r',\s*,+'), ',')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  static final List<(RegExp, String)> _roomLexicon = [
    (RegExp(r'\bsu[íi]te\b', caseSensitive: false), 'Suíte'),
    (RegExp(r'\bbanheiro(?:\s+social|\s+de\s+cima|\s+de\s+baixo)?\b', caseSensitive: false), 'Banheiro'),
    (RegExp(r'\bcozinha\b', caseSensitive: false), 'Cozinha'),
    (RegExp(r'\b[áa]rea\s+de\s+servi[çc]o\b', caseSensitive: false), 'Área de serviço'),
    (RegExp(r'\blavanderia\b', caseSensitive: false), 'Lavanderia'),
    (RegExp(r'\blavabo\b', caseSensitive: false), 'Lavabo'),
    (RegExp(r'\bsala(?:\s+de\s+estar|\s+de\s+jantar)?\b', caseSensitive: false), 'Sala'),
    (RegExp(r'\bquarto(?:\s+do\s+casal|\s+de\s+h[óo]spedes)?\b', caseSensitive: false), 'Quarto'),
    (RegExp(r'\bescrit[óo]rio\b', caseSensitive: false), 'Escritório'),
    (RegExp(r'\bgaragem\b', caseSensitive: false), 'Garagem'),
    (RegExp(r'\bquintal\b', caseSensitive: false), 'Quintal'),
    (RegExp(r'\bvaranda\b', caseSensitive: false), 'Varanda'),
    (RegExp(r'\bcorredor\b', caseSensitive: false), 'Corredor'),
    (RegExp(r'\btelhado\b', caseSensitive: false), 'Telhado'),
    (RegExp(r'\blaje\b', caseSensitive: false), 'Laje'),
    (RegExp(r"\bcaixa\s+d'?[áa]gua\b", caseSensitive: false), "Caixa d'água"),
    (RegExp(r'\bport[ãa]o\b', caseSensitive: false), 'Portão'),
    (RegExp(r'\bquadro\s+(?:de\s+luz|el[ée]trico|de\s+distribui[çc][ãa]o)\b', caseSensitive: false), 'Quadro elétrico'),
    (RegExp(r'\bsacada\b', caseSensitive: false), 'Sacada'),
    (RegExp(r'\bterra[çc]o\b', caseSensitive: false), 'Terraço'),
    (RegExp(r'\bforro(?:\s+de\s+gesso)?\b', caseSensitive: false), 'Forro'),
    (RegExp(r'\bpiscina\b', caseSensitive: false), 'Piscina'),
  ];

  static final List<(RegExp, String)> _equipmentLexicon = [
    (RegExp(r'\bchuveiro(?:\s+el[ée]trico)?\b', caseSensitive: false), 'Chuveiro'),
    (RegExp(r'\btorneira\b', caseSensitive: false), 'Torneira'),
    (RegExp(r'\bmisturador\b', caseSensitive: false), 'Misturador'),
    (RegExp(r'\bsif[ãa]o\b', caseSensitive: false), 'Sifão'),
    (RegExp(r'\bpia\b', caseSensitive: false), 'Pia'),
    (RegExp(r'\btanque\b', caseSensitive: false), 'Tanque'),
    (RegExp(r'\bvaso(?:\s+sanit[áa]rio)?\b', caseSensitive: false), 'Vaso sanitário'),
    (RegExp(r'\bcaixa\s+acoplada\b', caseSensitive: false), 'Caixa acoplada'),
    (RegExp(r'\bv[áa]lvula\s+hydra\b|\bhydra\b', caseSensitive: false), 'Válvula Hydra'),
    (RegExp(r'\bregistro(?:\s+geral|\s+de\s+gaveta|\s+de\s+press[ãa]o)?\b', caseSensitive: false), 'Registro'),
    (RegExp(r'\bdisjuntor(?:\s+bipolar|\s+monopolar)?\b', caseSensitive: false), 'Disjuntor'),
    (RegExp(r'\btomada\b', caseSensitive: false), 'Tomada'),
    (RegExp(r'\binterruptor\b', caseSensitive: false), 'Interruptor'),
    (RegExp(r'\bar[- ]?condicionado(?:\s+split)?\b', caseSensitive: false), 'Ar-condicionado'),
    (RegExp(r'\bevaporadora\b', caseSensitive: false), 'Evaporadora'),
    (RegExp(r'\bcondensadora\b', caseSensitive: false), 'Condensadora'),
    (RegExp(r'\baquecedor(?:\s+a\s+g[áa]s)?\b', caseSensitive: false), 'Aquecedor'),
    (RegExp(r'\bfog[ãa]o(?:\s+cooktop)?\b|\bcooktop\b', caseSensitive: false), 'Fogão'),
    (RegExp(r'\bbotij[ãa]o\b', caseSensitive: false), 'Botijão GLP'),
    (RegExp(r'\bfechadura\b', caseSensitive: false), 'Fechadura'),
    (RegExp(r'\bmotor\s+do?\s+port[ãa]o\b|\bport[ãa]o\s+eletr[ôo]nico\b', caseSensitive: false), 'Motor do portão'),
    (RegExp(r'\btelha\b', caseSensitive: false), 'Telha'),
    (RegExp(r'\bcalha\b', caseSensitive: false), 'Calha'),
    (RegExp(r'\bm[áa]quina\s+de\s+lavar\b|\blava\s+e\s+seca\b', caseSensitive: false), 'Máquina de lavar'),
    (RegExp(r'\bgeladeira\b', caseSensitive: false), 'Geladeira'),
    (RegExp(r'\bmicro-ondas\b', caseSensitive: false), 'Micro-ondas'),
    (RegExp(r'\bguarda-roupa\b', caseSensitive: false), 'Guarda-roupa'),
    (RegExp(r'\binterfone\b', caseSensitive: false), 'Interfone'),
    (RegExp(r'\broteador\b', caseSensitive: false), 'Roteador Wi-Fi'),
    (RegExp(r'\bbox\b|\bblindex\b', caseSensitive: false), 'Box de vidro'),
    (RegExp(r'\bral[oo]\b', caseSensitive: false), 'Ralo'),
  ];

  static final RegExp _brandRe = RegExp(
    r'\b(Lorenzetti|Hydra|Deca|Docol|Tigre|Amanco|Electrolux|Brastemp|Consul|Samsung|LG|Midea|Springer|Carrier|Gree|Daikin|Fujitsu|Elgin|Philco|Rinnai|Komeco|Rheem|Bosch|Makita|Tramontina|Intelbras|Papaiz|Pado|Stam|Steck|Schneider|Siemens)\b',
    caseSensitive: false,
  );

  static final RegExp _specRe = RegExp(
    r'\b(\d{2,3}\s*V|\d{1,2}\s*A|\d{3,5}\s*W|\d{4,5}\s*BTUs?|1/2\b|3/4\b|\d{2}\s*mm)\b',
    caseSensitive: false,
  );

  /// Gera uma pré-estruturação honesta a partir das anotações reais das fotos
  /// + categoria quando a IA remota estiver indisponível antes do áudio.
  ///
  /// Nunca inventa achados visuais para foto crua sem legenda/sugestão.
  static StructuredVoiceBrief? structureFromPhotosLocally({
    required List<({String? caption, String? actionSuggestion, bool hasFocalPoint})> photos,
    String? currentCategory,
  }) {
    if (photos.isEmpty) return null;

    final captions = <String>[];
    final suggestions = <String>[];
    final visualFindings = <String>[];
    final summaries = <AiPhotoSummary>[];
    var anyFocal = false;

    for (var i = 0; i < photos.length; i++) {
      final p = photos[i];
      final cap = (p.caption ?? '').trim();
      final sug = (p.actionSuggestion ?? '').trim();
      if (p.hasFocalPoint) anyFocal = true;

      if (cap.isNotEmpty) {
        final cleanCap = _capitalizeFirst(cap);
        captions.add(cleanCap);
        visualFindings.add(cleanCap);
        summaries.add(
          AiPhotoSummary(
            photoIndex: i + 1,
            caption: cleanCap,
            suggestedAction: sug.isEmpty ? null : _capitalizeFirst(sug),
          ),
        );
      } else if (sug.isNotEmpty) {
        final cleanSug = _capitalizeFirst(sug);
        summaries.add(
          AiPhotoSummary(
            photoIndex: i + 1,
            caption: cleanSug,
          ),
        );
      }
      if (sug.isNotEmpty) {
        suggestions.add(_capitalizeFirst(sug));
      }
    }

    if (captions.isEmpty && suggestions.isEmpty) {
      // Sem IA na nuvem e sem legendas reais na foto, não inventa fatos visuais.
      return null;
    }

    if (anyFocal && visualFindings.isNotEmpty) {
      visualFindings.add('Ponto específico de atenção marcado na imagem pelo cliente');
    }

    final normCat = StructuredVoiceBrief.normalizeCategoryName(currentCategory);
    final combinedRaw = [...captions, ...suggestions].join('. ');
    final locEquip = _extractLocationAndEquipment(combinedRaw);
    final safetyRisk = _classifySafetyRisk(normalizeTag(combinedRaw));

    final primaryCaption = captions.isNotEmpty ? captions.first : suggestions.first;
    final summary = normCat != null
        ? 'Solicitação na categoria $normCat: ${_decapitalizeForJoin(primaryCaption)}'
        : primaryCaption;
    final scope = suggestions.isNotEmpty ? suggestions.join('; ') : null;

    final localClarifying = _buildLocalClarifyingQuestions(
      norm: normalizeTag(combinedRaw),
      category: normCat,
    );

    return StructuredVoiceBrief(
      headline: _capitalizeFirst(_clampCleanly(summary, 64)),
      problemSummary: _capitalizeFirst(summary),
      serviceScope: scope != null ? _capitalizeFirst(scope) : null,
      locationAndEquipment: locEquip,
      visualFindings: visualFindings.take(4).toList(),
      photoSummaries: summaries,
      suggestedCategory: normCat ?? currentCategory,
      safetyRisk: safetyRisk,
      rawTranscript: '',
      source: 'local_semantic',
      analysisMode: 'photo_pre_audio',
      clientGuidance:
          'Se quiser, grave ou envie um áudio contando há quanto tempo começou ou o melhor horário.',
      clarifyingQuestions: localClarifying,
    );
  }

  static StructuredVoiceBrief structureLocally(
    String input, {
    String? currentCategory,
    List<String> photoNotes = const [],
  }) {
    final cleanedSpeech = repairTechnicalSpeech(
      SmartTranscriptFormatter.format(input),
    ).trim();
    if (cleanedSpeech.isEmpty) {
      return const StructuredVoiceBrief(
        headline: '',
        problemSummary: '',
        rawTranscript: '',
      );
    }

    final withoutOpeners = stripColloquialFillers(
      stripPoliteOpeners(cleanedSpeech),
    );
    final effective =
        withoutOpeners.isNotEmpty ? withoutOpeners : cleanedSpeech;
    final norm = normalizeTag(effective);

    final locationAndEquipment = _extractLocationAndEquipment(effective);

    // 3. Separar frases e cláusulas coloquiais para classificar sintomas, histórico, ações e disponibilidade
    final sentences = effective
        .split(
          RegExp(
            r'(?<=[.!?])\s+|\s*;\s*|\s+(?:(?:e|mas)\s+)?(?=(?:eu\s+)?j[áa]\s+(?:desliguei|fechei|tentei|troquei|comprei|chamei)\b|voc[êe]s?\s+(?:consegue[ms]?|pode[ms]?)\b|consegue[ms]?\s+vir\b|d[áa]\s+pra\s+vir\b|preciso\s+para\s+(?:hoje|amanh[ãa]))',
            caseSensitive: false,
          ),
        )
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final symptoms = <String>[];
    final timelineParts = <String>[];
    final actionParts = <String>[];
    final urgencyParts = <String>[];

    // Comparadas contra `normalizeTag(s)` (minúsculas ASCII sem acentos),
    // garantindo que `\b` funcione em palavras acentuadas como `amanhã`, `há`, `já` e `terça`.
    final timelineRe = RegExp(
      r'\b(?:comecou|desde\s+(?:ontem|anteontem|segunda|terca|quarta|quinta|sexta|sabado|domingo|a\s+semana|o\s+mes)|ha\s+\d+\s+(?:horas?|dias?|semanas?|meses?)|faz\s+\d+\s+(?:horas?|dias?|semanas?)|toda\s+vez\s+que|quando\s+eu\s+ligo|depois\s+d[aoe]\s+chuva)\b',
    );
    final actionRe = RegExp(
      r'\b(?:ja\s+(?:desliguei|fechei|tentei|troquei|comprei|tenho|chamei)|nao\s+(?:tentei|tenho)|tenho\s+a?\s*peca|moro\s+no|portaria|escada)\b',
    );
    final urgencyRe = RegExp(
      r'\b(?:urgente|emergencia|agora|o\s+quanto\s+antes|para\s+hoje|ainda\s+hoje|amanha|de\s+manha|(?<!ontem\s)(?<!anteontem\s)a\s+tarde|(?<!ontem\s)(?<!anteontem\s)a\s+noite|fim\s+de\s+semana|segunda|terca|quarta|quinta|sexta|sabado|domingo|consegue[ms]?\s+vir|pode[ms]?\s+vir|qual\s+o?\s+horario)\b',
    );

    for (final s in sentences) {
      final normSentence = normalizeTag(s);
      var classified = false;
      if (actionRe.hasMatch(normSentence)) {
        actionParts.add(_cleanClause(s));
        classified = true;
      }
      if (timelineRe.hasMatch(normSentence)) {
        timelineParts.add(_cleanClause(s));
        classified = true;
      }
      if (urgencyRe.hasMatch(normSentence)) {
        final cleanedU = _cleanClause(s);
        if (!urgencyParts.contains(cleanedU)) urgencyParts.add(cleanedU);
        // Se for apenas pergunta de disponibilidade pura, não polui sintomas.
        if (_isPureAvailabilityQuestion(s)) classified = true;
      }
      if (!classified || _hasSymptomSignal(s)) {
        for (final sub in s.split(RegExp(r'\s*,\s*(?=(?:mas|e|por[ée]m|s[óo]\s+que|tamb[ée]m)\b)', caseSensitive: false))) {
          final clean = _cleanClause(sub);
          if (clean.length >= 6 &&
              !_isPureAvailabilityQuestion(clean) &&
              !symptoms.any((x) => normalizeTag(x) == normalizeTag(clean))) {
            symptoms.add(_capitalizeFirst(clean));
          }
        }
      }
    }

    final summaryCandidate = _buildSummary(
      sentences: sentences,
      symptoms: symptoms,
      fallback: effective,
    );

    final filteredSymptoms = symptoms
        .where((s) =>
            symptoms.length > 1 ||
            _hasSymptomSignal(s) ||
            normalizeTag(s) != normalizeTag(summaryCandidate))
        .take(8)
        .toList();

    final cleanVisualNotes = <String>[];
    final seenNotes = <String>{normalizeTag(summaryCandidate)};
    for (final note in photoNotes) {
      final trimmed = note.trim();
      if (trimmed.isEmpty) continue;
      final key = normalizeTag(trimmed);
      if (seenNotes.add(key)) {
        cleanVisualNotes.add(_capitalizeFirst(trimmed));
      }
    }

    final safetyRisk = _classifySafetyRisk(norm);

    String? urgencySummary;
    if (urgencyParts.isNotEmpty) {
      urgencySummary = urgencyParts.join('; ');
    } else if (safetyRisk == 'critical') {
      urgencySummary = 'Atenção imediata recomendada pelo risco relatado';
    }

    final resolvedCategory =
        StructuredVoiceBrief.normalizeCategoryName(currentCategory) ??
            currentCategory ??
            _inferCategoryLocally(norm);

    return StructuredVoiceBrief(
      headline: _capitalizeFirst(
        _clampCleanly(summaryCandidate, 68),
      ),
      problemSummary: _capitalizeFirst(summaryCandidate),
      locationAndEquipment: locationAndEquipment,
      observedSymptoms: filteredSymptoms,
      visualFindings: cleanVisualNotes.take(4).toList(),
      timelineAndContext:
          timelineParts.isEmpty ? null : _capitalizeFirst(timelineParts.join('. ')),
      clientActionsOrNotes:
          actionParts.isEmpty ? null : _capitalizeFirst(actionParts.join('. ')),
      urgencyAndAvailability: urgencySummary != null
          ? _capitalizeFirst(urgencySummary)
          : null,
      suggestedCategory: resolvedCategory,
      safetyRisk: safetyRisk,
      rawTranscript: cleanedSpeech,
      source: 'local_semantic',
      analysisMode: cleanVisualNotes.isNotEmpty
          ? 'multimodal_fusion'
          : 'local_semantic',
      clarifyingQuestions: _buildLocalClarifyingQuestions(
        norm: norm,
        category: resolvedCategory,
      ),
    );
  }

  static String? _inferCategoryLocally(String norm) {
    if (_hasAny(norm, const ['cheiro de gas', 'botijao', 'aquecedor a gas', 'vazamento de gas'])) {
      return 'Gás e Aquecedores';
    }
    if (_hasAny(norm, const ['disjuntor', 'tomada', 'curto', 'faisca', 'chuveiro', 'fiacao'])) {
      return 'Elétrica';
    }
    if (_hasAny(norm, const ['sifao', 'torneira', 'registro', 'cano', 'vazando', 'hydra'])) {
      return 'Encanador';
    }
    if (_hasAny(norm, const ['ar condicionado', 'ar-condicionado', 'evaporadora', 'condensadora', 'split'])) {
      return 'Ar-condicionado';
    }
    if (_hasAny(norm, const ['fechadura', 'chave quebrou', 'porta trancada', 'chaveiro'])) {
      return 'Chaveiro';
    }
    if (_hasAny(norm, const ['telha', 'telhado', 'calha', 'goteira'])) {
      return 'Telhados e Calhas';
    }
    if (_hasAny(norm, const ['pintar', 'pintura', 'tinta', 'massa corrida'])) {
      return 'Pintura';
    }
    if (_hasAny(norm, const ['portao eletronico', 'motor do portao', 'interfone'])) {
      return 'Portões e Interfones';
    }
    return null;
  }

  static List<String> _buildLocalClarifyingQuestions({
    required String norm,
    String? category,
  }) {
    final questions = <String>[];
    final catNorm = normalizeTag(category ?? '');
    if (catNorm == 'eletrica' &&
        !_hasAny(norm, const ['110v', '127v', '220v', '380v'])) {
      questions.add('A instalação ou aparelho é 127V ou 220V?');
    } else if (catNorm == 'encanador' &&
        !_hasAny(norm, const ['registro', 'fechei'])) {
      questions.add('O vazamento para quando você fecha o registro do ambiente?');
    } else if (catNorm == 'ar-condicionado' &&
        !_hasAny(norm, const ['btu', 'andar', 'altura', 'escada'])) {
      questions.add('A parte externa fica acessível ou precisa de escada alta?');
    }
    if (!_hasAny(norm, const ['hoje', 'amanha', 'urgente', 'manha', 'tarde', 'noite'])) {
      questions.add('Qual o melhor dia ou horário para receber o profissional?');
    }
    return questions.take(2).toList();
  }

  static String? _extractLocationAndEquipment(String effective) {
    final rooms = <String>[];
    for (final (re, label) in _roomLexicon) {
      if (re.hasMatch(effective) && !rooms.contains(label)) {
        rooms.add(label);
      }
    }
    final floorMatch = RegExp(
      r'\b(\d+[º°]?\s*andar|t[ée]rreo|apartamento|ap\.?\s*\d+|sobrado|casa)\b',
      caseSensitive: false,
    ).firstMatch(effective);
    if (floorMatch != null) {
      final f = _capitalizeFirst(floorMatch.group(1)!.trim());
      if (!rooms.any((r) => r.toLowerCase() == f.toLowerCase())) {
        rooms.add(f);
      }
    }

    final equipments = <String>[];
    for (final (re, label) in _equipmentLexicon) {
      if (re.hasMatch(effective) && !equipments.contains(label)) {
        equipments.add(label);
      }
    }
    final brands = <String>{
      for (final m in _brandRe.allMatches(effective))
        _capitalizeFirst(m.group(1)!.trim()),
    };
    final specs = <String>{
      for (final m in _specRe.allMatches(effective))
        m.group(1)!.replaceAll(RegExp(r'\s+'), '').toUpperCase(),
    };

    final locEquipParts = <String>[];
    if (equipments.isNotEmpty) {
      final equipLabel = [
        equipments.take(2).join(' / '),
        if (brands.isNotEmpty) brands.first,
        if (specs.isNotEmpty) specs.take(2).join(', '),
      ].join(' · ');
      locEquipParts.add(equipLabel);
    }
    if (rooms.isNotEmpty) {
      locEquipParts.add(rooms.take(2).join(', '));
    }
    return locEquipParts.isEmpty ? null : locEquipParts.join(' — ');
  }

  static String _buildSummary({
    required List<String> sentences,
    required List<String> symptoms,
    required String fallback,
  }) {
    if (sentences.isEmpty) return fallback;
    final first = _cleanClause(sentences.first);
    if (first.split(RegExp(r'\s+')).length >= 4 &&
        !_isPureAvailabilityQuestion(first)) {
      return first;
    }
    if (symptoms.isNotEmpty) return symptoms.first;
    return _cleanClause(fallback);
  }

  static bool _isPureAvailabilityQuestion(String s) {
    final n = normalizeTag(s);
    return n.startsWith('voces conseguem') ||
        n.startsWith('voce consegue') ||
        n.startsWith('consegue vir') ||
        n.startsWith('da pra vir') ||
        n.startsWith('da para vir') ||
        n.startsWith('que horas') ||
        n.startsWith('quando voces');
  }

  static bool _hasSymptomSignal(String s) {
    final n = normalizeTag(s);
    return _hasAny(n, const [
      'nao liga',
      'nao esquenta',
      'nao gela',
      'nao funciona',
      'parou',
      'desarma',
      'desarmando',
      'vazando',
      'vaza',
      'pingando',
      'pinga',
      'queimou',
      'quebrou',
      'entupiu',
      'entupido',
      'curto',
      'faisca',
      'choque',
      'cheiro',
      'barulho',
      'solta',
      'solto',
      'travou',
      'emperrou',
      'infiltracao',
      'mofo',
    ]);
  }

  static String _cleanClause(String s) => s
      .trim()
      .replaceAll(RegExp(r'^[,\s]+'), '')
      .replaceAll(RegExp(r'[.!?,\s]+$'), '')
      .trim();
}

String _classifySafetyRisk(String norm) {
  if (_hasAny(norm, const [
    'cheiro de gas',
    'cheiro forte de gas',
    'vazamento de gas',
    'vazando gas',
    'gas vazando',
    'faisca',
    'soltando faisca',
    'pegando fogo',
    'fumaca',
    'cano estourou',
    'estourou o cano',
    'alagando',
  ])) {
    return 'critical';
  }
  if (_hasAny(norm, const [
    'choque',
    'disjuntor',
    'desarmando',
    'desarma',
    'curto',
    'vazando',
    'vazamento',
    'goteira',
    'cheiro de queimado',
  ])) {
    return 'attention';
  }
  return 'none';
}

bool _hasAny(String norm, List<String> terms) {
  for (final t in terms) {
    if (norm.contains(t)) return true;
  }
  return false;
}

String _ensurePeriod(String s) {
  final t = s.trim();
  if (t.isEmpty) return t;
  return RegExp(r'[.!?]$').hasMatch(t) ? t : '$t.';
}

String _capitalizeFirst(String s) {
  final t = s.trimLeft();
  if (t.isEmpty) return t;
  final first = t[0].toUpperCase();
  return '$first${t.substring(1)}';
}

String _decapitalizeForJoin(String s) {
  final t = s.trimLeft();
  if (t.length < 2) return t.toLowerCase();
  if (t[0] == t[0].toUpperCase() && t[1] == t[1].toLowerCase()) {
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }
  return t;
}

String _normalizeMultilineDescription(String raw) {
  final lines = raw
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trimRight())
      .toList();
  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

String _clampMultilineCleanly(String s, int maxLen) {
  final t = s.trim();
  if (t.length <= maxLen) return t;
  final slice = t.substring(0, maxLen).trimRight();
  final lastBreak = slice.lastIndexOf('\n');
  if (lastBreak > (maxLen * 0.65).round()) {
    return slice.substring(0, lastBreak).trimRight();
  }
  final lastSpace = slice.lastIndexOf(' ');
  if (lastSpace > (maxLen * 0.55).round()) {
    return '${slice.substring(0, lastSpace).replaceAll(RegExp(r'[,;:\s]+$'), '')}.';
  }
  return slice;
}

String _clampCleanly(String s, int maxLen) {
  final t = s.trim();
  if (t.length <= maxLen) return t;
  final slice = t.substring(0, maxLen).trimRight();
  final lastSpace = slice.lastIndexOf(' ');
  if (lastSpace > (maxLen * 0.55).round()) {
    return '${slice.substring(0, lastSpace).replaceAll(RegExp(r'[,;:\s]+$'), '')}.';
  }
  return slice;
}
