import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../core/models/marketplace_models.dart';
import '../../../core/models/structured_service_address.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/models/wallet_models.dart';
import '../../../core/services/audio_capture_service.dart';
import '../../../core/services/geocoding_service.dart';
import '../../../core/services/job_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/services/multimodal_request_ai_service.dart';
import '../../../core/services/provider_service.dart';
import '../../../core/services/scheduling_service.dart';
import '../../../core/services/text_refine_service.dart';
import '../../../core/utils/structured_voice_brief.dart';
import '../../../core/ui/app_scaffold.dart';
import '../../../core/ui/design_system/design_system.dart';
import '../../../core/ui/image_picking.dart';
import '../../../core/ui/media_widgets.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/order_utils.dart';
import '../../../core/utils/provider_filters.dart';
import '../../shared/presentation/live_location_map.dart';
import '../../shared/presentation/smart_triage_widgets.dart' show StructuredClientBriefView;
import 'address_form.dart';
import 'client_job_screen.dart';
import 'client_setup_screen.dart';
import 'payment_widgets.dart';
import 'published_overlay.dart';
import 'request_category_chooser.dart';
import 'voice_dictation.dart';

/// Assistente de pedido (protótipos 6, 7, 8 e emergência b2/c).
///
///  * [provider] != null  -> pedido DIRETO a um profissional (convite 2h/5min).
///  * [provider] == null  -> pedido PÚBLICO: até 3 profissionais da região orçam.
class RequestWizardScreen extends StatefulWidget {
  const RequestWizardScreen({
    super.key,
    required this.profile,
    this.provider,
    this.category,
    @visibleForTesting this.speechEngine,
    @visibleForTesting this.audioCaptureEngine,
    @visibleForTesting this.textRefiner,
    @visibleForTesting this.multimodalAiService,
    @visibleForTesting this.imagePickerOverride,
    @visibleForTesting this.audioFilePickerOverride,
    @visibleForTesting this.openRequestsCounter,
    @visibleForTesting this.mapOpener,
    @visibleForTesting this.debugStep = 0,
    @visibleForTesting this.debugImages = const [],
    @visibleForTesting this.debugDescription,
  });

  final UserProfile profile;
  final ProviderCard? provider;
  final String? category;

  /// Só para testes: abre direto numa etapa, já com fotos e descrição preenchidas.
  final int debugStep;
  final List<PickedImage> debugImages;
  final String? debugDescription;

  /// Injetáveis nos testes (padrão: microfone real / Supabase / mapa real).
  final SpeechEngine? speechEngine;
  final AudioCaptureEngine? audioCaptureEngine;
  final TextRefiner? textRefiner;
  final MultimodalRequestAiService? multimodalAiService;
  final Future<PickedImage?> Function(
    BuildContext context, {
    String? categoryName,
    int photoIndex,
    PhotoContextAnalyzer? photoAnalyzer,
  })? imagePickerOverride;
  final Future<AiAudioAttachment?> Function()? audioFilePickerOverride;
  final Future<int> Function()? openRequestsCounter;
  final Future<void> Function(BuildContext context, String addressLine, String summary, double? lat, double? lng)? mapOpener;

  /// Sanitiza o resumo público do endereço (`jobs.address_summary`) para que
  /// contenha EXCLUSIVAMENTE `Bairro, Cidade - UF` (ou `Cidade - UF`), jamais
  /// vazando logradouro, número, complemento (`Apto`, `Bloco`, `Casa`, etc.),
  /// CEP ou ponto de referência para o feed público antes do desbloqueio.
  static String sanitizePublicAddressSummary(
    String rawAddress, {
    String? fallbackCity,
  }) {
    bool isPrivateSegment(String seg) {
      final s = seg.trim();
      if (s.isEmpty) return true;
      final lower = s.toLowerCase();
      // Número isolado ou S/N
      if (RegExp(r'^(?:n[º°.]?\s*)?\d+[a-zA-Z\-]*$').hasMatch(s) ||
          lower == 's/n' ||
          lower == 'sn') {
        return true;
      }
      // CEP
      if (RegExp(r'\b\d{5}-?\d{3}\b').hasMatch(s) || lower.startsWith('cep ')) {
        return true;
      }
      // Complemento residencial ou referência
      if (RegExp(
        r'\b(?:apto\.?|apartamento|ap\.?\s*\d+|bloco|bl\.?\s*[a-z0-9]+|casa\s*\d*|lote|lt\.?\s*\d+|quadra|qd\.?\s*[a-z0-9]+|sala\s*\d*|conj(?:unto)?|andar|fundos|sobrado|cobertura|port[aã]o|ref(?:er[eê]ncia)?|condom[ií]nio|edif[ií]cio|torre)\b',
        caseSensitive: false,
      ).hasMatch(s)) {
        return true;
      }
      // Logradouro ou segmento com vírgula + número ("Rua X, 203")
      if (RegExp(
            r'^(?:rua|r\.|av\.?|avenida|travessa|tv\.|alameda|al\.|estrada|rodovia|rod\.|pra[cç]a|p[cç]a\.|largo|beco|viela|servid[aã]o)\b',
            caseSensitive: false,
          ).hasMatch(s) ||
          RegExp(r',\s*(?:n[º°.]?\s*)?\d+\b').hasMatch(s)) {
        return true;
      }
      return false;
    }

    final cleanRaw = rawAddress.split(RegExp(r'\s*\|\s*Ref:', caseSensitive: false)).first.trim();
    final cleanFallback = (fallbackCity ?? '').trim();

    // Tenta extrair via parser estruturado e filtra qualquer resíduo privado.
    final parsed = StructuredServiceAddress.parse(
      cleanRaw,
      summary: cleanFallback.isNotEmpty && !isPrivateSegment(cleanFallback)
          ? cleanFallback
          : null,
    );

    String neighborhood = parsed.neighborhood.trim();
    if (isPrivateSegment(neighborhood)) {
      neighborhood = '';
    }

    // Se o endereço tiver múltiplos " - " (ex.: "Rua X, 203 - Apto 402 - Centro - Machado - MG"),
    // removemos CEPs isolados antes de varrer os blocos para recuperar cidade/UF e bairro legítimos.
    final dashParts = cleanRaw
        .replaceAll(RegExp(r'\b(?:cep[:\s]*)?\d{5}-?\d{3}\b', caseSensitive: false), '')
        .split(RegExp(r'\s+-\s+'))
        .map((p) => p.replaceAll(RegExp(r'^[,;\-\s]+|[,;\-\s]+$'), '').trim())
        .where((p) => p.isNotEmpty)
        .toList();

    String city = parsed.city.trim();
    String uf = parsed.uf.trim().toUpperCase();

    if (dashParts.length >= 2) {
      // Verifica se o último bloco é UF de 2 letras
      var endIndex = dashParts.length;
      if (RegExp(r'^[A-Za-z]{2}$').hasMatch(dashParts.last)) {
        uf = dashParts.last.toUpperCase();
        endIndex = dashParts.length - 1;
      }
      if (endIndex >= 2) {
        final maybeCity = dashParts[endIndex - 1];
        final ufSlashMatch = RegExp(r'^(.+?)\s*[/\-]\s*([A-Za-z]{2})$').firstMatch(maybeCity);
        if (ufSlashMatch != null) {
          final cCandidate = ufSlashMatch.group(1)!.trim();
          if (!isPrivateSegment(cCandidate)) {
            city = cCandidate;
            uf = ufSlashMatch.group(2)!.toUpperCase();
          }
        } else if (!isPrivateSegment(maybeCity)) {
          city = maybeCity;
        }
      }
      // Procura o primeiro bloco intermediário (após o logradouro) que NÃO seja privado nem igual à cidade
      for (var idx = 1; idx < endIndex; idx++) {
        final candidate = dashParts[idx];
        if (candidate.toLowerCase() == city.toLowerCase()) continue;
        if (!isPrivateSegment(candidate)) {
          neighborhood = candidate;
          break;
        }
      }
    }

    if (isPrivateSegment(city)) {
      city = '';
    }
    if (city.isEmpty && cleanFallback.isNotEmpty && !isPrivateSegment(cleanFallback)) {
      city = cleanFallback;
    }

    final cityUf = city.isEmpty
        ? ''
        : (uf.isNotEmpty && !city.toUpperCase().endsWith(' - $uf') && !city.toUpperCase().endsWith('/$uf')
            ? '$city - $uf'
            : city);

    if (neighborhood.isNotEmpty && cityUf.isNotEmpty) {
      if (neighborhood.toLowerCase() == city.toLowerCase()) return cityUf;
      return '$neighborhood, $cityUf';
    }
    if (cityUf.isNotEmpty) return cityUf;
    if (neighborhood.isNotEmpty) return neighborhood;
    return 'Localização protegida';
  }

  @override
  State<RequestWizardScreen> createState() => _RequestWizardScreenState();
}

class _RequestWizardScreenState extends State<RequestWizardScreen> {
  // Preguiçoso: só toca o Supabase quando realmente usado (envio do pedido).
  late final _jobs = JobService();
  final _description = TextEditingController();
  final _images = <PickedImage>[];

  int _step = 0; // 0 descrição, 1 quando, 2 revisão
  String? _category;
  bool _emergency = false;
  bool _ackEmergency = false;
  DateTime _date = DateTime.now();
  int? _hour;
  bool _submitting = false;
  List<DateTime> _busy = const [];

  /// Pedidos que o cliente já tem em aberto (para o contador 1º/2º/3º da revisão).
  int? _openRequests;

  /// Ponto exato confirmado pelo cliente no mapa (vale para o pedido em criação).
  double? _pinLat;
  double? _pinLng;

  /// Estado da IA de estruturação de áudio -> texto detalhado em "O que precisa ser feito?".
  StructuredVoiceBrief? _latestBrief;
  StructuredVoiceBrief? _pendingAiBrief;
  bool _analyzingAudioAi = false;
  bool _processingAudioFile = false;
  bool _structuringTypedText = false;
  String? _audioStatusLabel;
  int _aiRequestSeq = 0;

  final FocusNode _descriptionFocus = FocusNode();

  late final MultimodalRequestAiService? _lazyDefaultAiService =
      (widget.multimodalAiService == null && widget.textRefiner == null)
          ? MultimodalRequestAiService()
          : null;

  MultimodalRequestAiService? get _effectiveAiService =>
      widget.multimodalAiService ?? _lazyDefaultAiService;

  static const _hours = [8, 9, 10, 11, 12, 13, 14, 15, 16, 17];
  static const int _descriptionMaxLength = 1500;

  ProviderCard? get _provider => widget.provider;

  @override
  void initState() {
    super.initState();
    _step = widget.debugStep;
    _images.addAll(widget.debugImages);
    if (widget.debugDescription != null) _description.text = widget.debugDescription!;
    final firstSpecialty = _provider?.specialties.firstOrNull;
    // Normaliza o rótulo livre do profissional ("hidráulica") para a categoria do app ("Encanador").
    _category = widget.category ?? (firstSpecialty == null ? null : (categoryNameForTerm(firstSpecialty) ?? firstSpecialty));
    final p = _provider;
    if (p != null) {
      ProviderService().busySlots(p.id).then((b) {
        if (mounted) setState(() => _busy = b);
      }).catchError((_) {});
    }
    _loadOpenRequests();
  }

  Future<void> _loadOpenRequests() async {
    try {
      final n = await (widget.openRequestsCounter ?? _jobs.countMyOpenRequests)();
      if (mounted) setState(() => _openRequests = n);
    } catch (_) {
      // Sem a contagem a revisão continua funcionando (só omite a posição do pedido).
    }
  }

  @override
  void dispose() {
    _descriptionFocus.dispose();
    _description.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------- helpers

  AddressData? _override;

  String get _currentAddress => _override?.fullLine ?? (widget.profile.addressLine ?? '').split(' | ').first;
  String get _reference {
    if (_override != null) return _override!.reference;
    final line = widget.profile.addressLine ?? '';
    final i = line.indexOf(' | Ref: ');
    return i < 0 ? '' : line.substring(i + 8);
  }

  String get _summary {
    if (_override != null && _override!.summary.trim().isNotEmpty) {
      return RequestWizardScreen.sanitizePublicAddressSummary(
        _override!.summary,
        fallbackCity: _override!.cityUf,
      );
    }
    return RequestWizardScreen.sanitizePublicAddressSummary(
      _currentAddress,
      fallbackCity: _override?.cityUf ?? widget.profile.addressCity,
    );
  }

  bool _slotBusy(int hour) {
    for (final b in _busy) {
      if (b.year == _date.year && b.month == _date.month && b.day == _date.day && b.hour == hour) return true;
    }
    return false;
  }

  bool _slotPast(int hour) {
    final now = DateTime.now();
    final isToday = _date.year == now.year && _date.month == now.month && _date.day == now.day;
    return isToday && hour <= now.hour;
  }

  DateTime? get _scheduled => _hour == null ? null : DateTime(_date.year, _date.month, _date.day, _hour!);

  bool get _step0Valid => _description.text.trim().length >= 10 && _images.isNotEmpty && _category != null;

  bool get _step1Valid => _emergency ? _ackEmergency : _hour != null;

  // ------------------------------------------------------------------- ações

  Future<void> _addImage() async {
    final img = widget.imagePickerOverride != null
        ? await widget.imagePickerOverride!(
            context,
            categoryName: _category,
            photoIndex: _images.length,
          )
        : await pickImage(
            context,
            promptContextStudio: true,
            categoryName: _category,
            photoIndex: _images.length,
          );
    if (img == null || !mounted) return;
    setState(() => _images.add(img));
  }

  Future<void> _editImage(int index) async {
    if (index < 0 || index >= _images.length) return;
    final updated = await showPhotoContextStudioSheet(
      context,
      image: _images[index],
      photoIndex: index,
      categoryName: _category,
    );
    if (updated == null || !mounted) return;
    setState(() => _images[index] = updated);
  }

  Future<void> _removeImage(int index) async {
    if (index < 0 || index >= _images.length) return;
    setState(() => _images.removeAt(index));
  }

  void _applyAudioBriefResult(
    StructuredVoiceBrief brief, {
    required String textBeforeCall,
    bool forceApplyDirect = false,
  }) {
    final suggestedCat = StructuredVoiceBrief.normalizeCategoryName(
      brief.suggestedCategory,
    );
    if (_category == null &&
        suggestedCat != null &&
        kCategories.any((c) => c.name == suggestedCat)) {
      _category = suggestedCat;
    }

    final formatted = brief.toStructuredText(maxLength: _descriptionMaxLength).trim();
    if (formatted.isEmpty) return;

    final nowText = _description.text.trim();
    final canApplyDirectly = forceApplyDirect || nowText == textBeforeCall;

    if (canApplyDirectly) {
      setState(() {
        _description.value = TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
        _latestBrief = brief;
        _pendingAiBrief = null;
      });
    } else {
      setState(() {
        _pendingAiBrief = brief;
      });
    }
  }

  void _acceptPendingAiBrief() {
    final pending = _pendingAiBrief;
    if (pending == null) return;
    final formatted = pending.toStructuredText(maxLength: _descriptionMaxLength).trim();
    if (formatted.isEmpty) return;
    setState(() {
      _description.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
      _latestBrief = pending;
      _pendingAiBrief = null;
    });
  }

  void _focusDescriptionForEdit() {
    _descriptionFocus.requestFocus();
    _description.selection = TextSelection.collapsed(
      offset: _description.text.length,
    );
  }

  Future<void> _pickAndStructureAudioFile() async {
    final ai = _effectiveAiService;
    if (ai == null || _processingAudioFile) return;

    AiAudioAttachment? attachment;
    if (widget.audioFilePickerOverride != null) {
      attachment = await widget.audioFilePickerOverride!();
    } else {
      try {
        final picked = await FilePicker.pickFile(
          dialogTitle: 'Selecionar áudio do relato',
          type: FileType.custom,
          allowedExtensions: AiAudioAttachment.supportedExtensions.toList(),
        );
        if (picked == null) return;
        final bytes = await picked.readAsBytes();
        if (bytes.isEmpty) {
          if (mounted) {
            AppSnackbar.show(
              context,
              'Não foi possível ler o arquivo de áudio selecionado.',
              kind: AppSnackKind.error,
            );
          }
          return;
        }
        if (bytes.lengthInBytes > AiAudioAttachment.maxBytes) {
          if (mounted) {
            AppSnackbar.show(
              context,
              'Escolha um arquivo de áudio com até 4 MB.',
              kind: AppSnackKind.error,
            );
          }
          return;
        }
        attachment = AiAudioAttachment.fromBytes(
          bytes: bytes,
          fileName: picked.name,
        );
        if (attachment == null) {
          if (mounted) {
            AppSnackbar.show(
              context,
              'Formato de áudio não suportado. Use M4A, MP3, WAV, OGG ou WebM.',
              kind: AppSnackKind.error,
            );
          }
          return;
        }
      } catch (_) {
        if (mounted) {
          AppSnackbar.show(
            context,
            'Não foi possível abrir o seletor de áudio.',
            kind: AppSnackKind.error,
          );
        }
        return;
      }
    }

    if (attachment == null || !mounted) return;

    final seq = ++_aiRequestSeq;
    final textBefore = _description.text.trim();
    setState(() {
      _processingAudioFile = true;
      _analyzingAudioAi = true;
      _audioStatusLabel =
          'A IA está analisando seu áudio com cuidado e organizando o pedido...';
    });

    try {
      final brief = await ai.structureAudioAndContext(
        audioFile: attachment,
        category: _category,
        existingText: textBefore.isNotEmpty ? textBefore : null,
      );
      if (!mounted || seq != _aiRequestSeq) return;
      if (brief == null || !brief.hasUsableText) {
        AppSnackbar.show(
          context,
          'Não foi possível analisar o arquivo de áudio agora. Você pode gravar pelo microfone ou escrever abaixo.',
          kind: AppSnackKind.error,
        );
        return;
      }
      _applyAudioBriefResult(brief, textBeforeCall: textBefore);
    } on AudioUnintelligibleException {
      if (!mounted || seq != _aiRequestSeq) return;
      AppSnackbar.show(
        context,
        'Não conseguimos entender a fala nesse áudio. Tente outro áudio ou escreva abaixo.',
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted && seq == _aiRequestSeq) {
        setState(() {
          _processingAudioFile = false;
          _analyzingAudioAi = false;
          _audioStatusLabel = null;
        });
      }
    }
  }

  /// Organiza com a IA o relato digitado manualmente (mesmo motor usado pelo áudio).
  Future<void> _structureTypedText() async {
    final raw = _description.text.trim();
    if (raw.length < 15) return;
    final seq = ++_aiRequestSeq;
    setState(() => _structuringTypedText = true);
    try {
      StructuredVoiceBrief? capturedBrief;
      final refiner = widget.textRefiner ??
          StructuredVoiceRefiner(
            categoryProvider: () => _category,
            multimodalService: _effectiveAiService,
            maxLength: _descriptionMaxLength,
            onBriefReady: (b) => capturedBrief = b,
          );
      final structured = await refiner.refine(raw);
      if (!mounted || seq != _aiRequestSeq) return;
      if (structured.trim().isNotEmpty && _description.text.trim() == raw) {
        _description.value = TextEditingValue(
          text: structured,
          selection: TextSelection.collapsed(offset: structured.length),
        );
        if (capturedBrief != null) {
          _latestBrief = capturedBrief;
        }
      }
    } finally {
      if (mounted) setState(() => _structuringTypedText = false);
    }
  }

  /// "Apagar tudo": limpa o relato (digitado, falado ou organizado pela IA) e cancela
  /// qualquer análise pendente. O painel de voz percebe o campo vazio e descarta a versão
  /// organizada/fala original. Sem diálogo de confirmação: o snackbar oferece **Desfazer**.
  void _clearDescription() {
    final previous = _description.text;
    if (previous.isEmpty) return;
    final prevLatestBrief = _latestBrief;
    final prevPendingAiBrief = _pendingAiBrief;
    _aiRequestSeq++;
    FocusManager.instance.primaryFocus?.unfocus();
    _description.clear();
    setState(() {
      _analyzingAudioAi = false;
      _processingAudioFile = false;
      _audioStatusLabel = null;
      _latestBrief = null;
      _pendingAiBrief = null;
    });
    AppSnackbar.show(
      context,
      'Texto apagado.',
      actionLabel: 'Desfazer',
      onAction: () {
        if (!mounted || _description.text.isNotEmpty) return;
        _description.value = TextEditingValue(
          text: previous,
          selection: TextSelection.collapsed(offset: previous.length),
        );
        setState(() {
          _latestBrief = prevLatestBrief;
          _pendingAiBrief = prevPendingAiBrief;
        });
      },
    );
  }

  Future<void> _submit() async {
    if (_provider?.id == widget.profile.id) {
      AppSnackbar.show(context, 'Você não pode solicitar um serviço a si mesmo.', kind: AppSnackKind.error);
      return;
    }
    if (_currentAddress.isEmpty) {
      AppSnackbar.show(context, 'Informe o endereço do atendimento.', kind: AppSnackKind.error);
      return;
    }
    // Emergência = reserva a taxa de visita/atendimento na hora: trava de saldo ANTES de criar o pedido.
    // Suporta tanto convite direto (`_provider != null`) quanto despacho aberto regional (`_provider == null` — DIV-02).
    if (_emergency) {
      final double emergencyReserveReais = _provider?.visitFee ?? 120.0;
      setState(() => _submitting = true);
      final enough = await ensureFunds(context, Money.fromReais(emergencyReserveReais));
      if (!mounted) return;
      setState(() => _submitting = false);
      if (!enough) return;
    }
    setState(() => _submitting = true);
    String? jobId;
    try {
      final media = MediaService();
      final paths = <String>[];
      final photoAnnotations = <Map<String, dynamic>>[];
      for (var i = 0; i < _images.length; i++) {
        final path = await media.uploadPrivate(_images[i].bytes, _images[i].ext, prefix: 'job');
        paths.add(path);
        photoAnnotations.add(_images[i].toAnnotationMap(path: path, index: i));
      }

      final text = _description.text.trim();
      final title = SmartOrderHeadlineFormatter.formatHeadline(text, category: _category, maxChars: 48);
      final annotatedLines = <String>[
        for (var i = 0; i < _images.length; i++)
          if (_images[i].hasContextAnnotation)
            'Foto ${i + 1}: ${_images[i].combinedSummary}',
      ];
      var fullDescription = annotatedLines.isEmpty
          ? text
          : '$text\n\n${annotatedLines.join('\n')}';
      if (fullDescription.length > 1950) {
        fullDescription = fullDescription.substring(0, 1950).trimRight();
      }

      final effectiveLat = _pinLat ?? (_override != null ? _override!.latitude : widget.profile.latitude);
      final effectiveLng = _pinLng ?? (_override != null ? _override!.longitude : widget.profile.longitude);

      jobId = await _jobs.createJob(
        title: title,
        description: fullDescription,
        category: _category!,
        emergency: _emergency,
        direct: _provider != null,
        addressSummary: _summary,
        addressLine: _currentAddress,
        complement: _override?.complement.trim().isNotEmpty == true ? _override!.complement.trim() : null,
        reference: _reference.isEmpty ? null : _reference,
        scheduledFor: _emergency ? null : _scheduled,
        // Se o cliente escolheu OUTRO endereço, nunca herda as coordenadas do perfil (seriam de outra casa):
        // sem coordenadas, o servidor geocodifica (Nominatim) e o cliente confirma o pino no mapa.
        latitude: effectiveLat,
        longitude: effectiveLng,
        photoPaths: paths,
        photoAnnotations: photoAnnotations,
      );

      // Sem coordenadas no pedido: o app do cliente geocodifica (Nominatim) e registra o ponto em
      // segundo plano. O serviço agendado pede depois a confirmação do pino no mapa.
      if (_pinLat != null && _pinLng != null) {
        // O cliente arrastou o mapa até a porta: grava como PINO CONFIRMADO (prevalece sobre geocodificação).
        unawaited(SupabaseSchedulingBackend().setLocation(jobId, _pinLat!, _pinLng!, source: 'client_pin', precision: 'house').then<void>((_) {}).catchError((Object _) {}));
      } else if (effectiveLat != null && effectiveLng != null) {
        unawaited(SupabaseSchedulingBackend().setLocation(jobId, effectiveLat, effectiveLng, source: 'client', precision: 'house').then<void>((_) {}).catchError((Object _) {}));
      } else if (_currentAddress.isNotEmpty) {
        unawaited(registerGeocodedLocation(jobId: jobId, addressLine: _currentAddress, summary: _summary, cep: _override?.cep));
      }
      if (_provider != null) {
        final n = await _jobs.invite(jobId, [_provider!.id]);
        if (n == 0) throw 'Não foi possível convidar o profissional. Tente outro.';
      }
      if (_emergency) await _jobs.requestEmergency(jobId, 'wallet');

      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.popUntil((r) => r.isFirst);
      if (_emergency) {
        // Emergência: o radar de 5 minutos precisa ficar na frente (resposta imediata do profissional).
        nav.push(AppRoute(builder: (_) => ClientJobScreen(jobId: jobId!)));
      } else {
        // Volta IMEDIATAMENTE ao Painel do Cliente e celebra por cima dele (overlay circular).
        // O contexto do Navigator continua válido depois que o wizard saiu da árvore.
        final overlayContext = nav.context;
        final category = _category ?? 'serviço';
        final direct = _provider != null;
        final providerName = _provider?.fullName;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!overlayContext.mounted) return;
          showPublishedOrderOverlay(overlayContext, categoryName: category, direct: direct, providerName: providerName);
        });
      }
    } catch (e) {
      // Falhou depois de criar: não deixa um pedido "fantasma" aberto.
      if (jobId != null) {
        try {
          await _jobs.cancelJob(jobId);
        } catch (_) {}
      }
      if (mounted) AppSnackbar.show(context, friendlyError(e), kind: AppSnackKind.error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _editAddress() async {
    final result = await Navigator.of(context).push<AddressData>(
      AppRoute(builder: (_) => EditAddressScreen(currentLine: widget.profile.addressLine)),
    );
    if (result != null && mounted) {
      setState(() {
        _override = result;
        _pinLat = null; // outro endereço: o pino anterior não vale mais
        _pinLng = null;
      });
    }
  }

  /// Abre o mapa interativo (OSM + GPS ao vivo + menor rota pelas ruas) no endereço do serviço.
  Future<void> _openMap() async {
    final line = _currentAddress;
    if (line.isEmpty) {
      AppSnackbar.show(context, 'Informe o endereço do atendimento para ver no mapa.', kind: AppSnackKind.error);
      return;
    }
    final lat = _pinLat ?? (_override != null ? _override!.latitude : widget.profile.latitude);
    final lng = _pinLng ?? (_override != null ? _override!.longitude : widget.profile.longitude);
    final opener = widget.mapOpener;
    if (opener != null) {
      await opener(context, line, _summary, lat, lng);
      return;
    }
    await LiveLocationMapSheet.show(
      context,
      addressLine: line,
      summary: _summary,
      latitude: lat,
      longitude: lng,
      pinConfirmed: _pinLat != null,
      // Ajustar o ponto aqui vale para o pedido que está sendo criado e atualiza o endereço automaticamente.
      onAdjustPin: (la, ln) async {
        if (!mounted) return;
        setState(() {
          _pinLat = la;
          _pinLng = ln;
        });
      },
      onAddressChanged: (addr) async {
        if (!mounted) return;
        final prevParts = StructuredServiceAddress.parse(
          _currentAddress,
          summary: _summary,
        );
        final resolvedNum = addr.number.trim();
        final preservedNumber = (resolvedNum.isNotEmpty && resolvedNum.toUpperCase() != 'S/N')
            ? resolvedNum
            : (_override?.number.trim().isNotEmpty == true ? _override!.number.trim() : prevParts.houseNumber);
        final updated = AddressData(
          cep: addr.cep.isNotEmpty ? addr.cep : (_override?.cep ?? prevParts.cep),
          street: addr.street.trim().isNotEmpty ? addr.street.trim() : (_override?.street ?? prevParts.streetName),
          number: preservedNumber,
          neighborhood: addr.neighborhood.trim().isNotEmpty
              ? addr.neighborhood.trim()
              : (_override?.neighborhood ?? prevParts.neighborhood),
          city: addr.city.trim().isNotEmpty ? addr.city.trim() : (_override?.city ?? prevParts.city),
          uf: addr.uf.trim().isNotEmpty ? addr.uf.trim().toUpperCase() : (_override?.uf ?? prevParts.uf),
          reference: _reference,
          latitude: addr.lat,
          longitude: addr.lng,
        );
        setState(() {
          _override = updated;
          _pinLat = addr.lat;
          _pinLng = addr.lng;
        });
        unawaited(saveProfileAddress(updated).then<void>((_) {}, onError: (_) {}));
      },
    );
  }

  void _next() {
    if (_step == 0 && !_step0Valid) {
      AppSnackbar.show(
        context,
        _images.isEmpty ? 'Anexe ao menos 1 foto para o profissional avaliar.' : 'Descreva o problema (mín. 10 caracteres).',
        kind: AppSnackKind.error,
      );
      return;
    }
    if (_step == 1 && !_step1Valid) {
      AppSnackbar.show(
        context,
        _emergency ? 'Confirme que está ciente das condições.' : 'Escolha data e horário.',
        kind: AppSnackKind.error,
      );
      return;
    }
    setState(() => _step++);
  }

  // ---------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final margin = context.layout.margin;
    final titles = ['1 de 3: O que precisa ser feito?', '2 de 3: Quando será o serviço?', '3 de 3: Revisão'];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: AppScaffold(
        appBar: AppAppBar(
          leading: AppIconButton(
            tooltip: 'Voltar',
            icon: Icons.arrow_back_ios_new_rounded,
            onPressed: () => _step == 0 ? Navigator.pop(context) : setState(() => _step--),
          ),
          title: titles[_step],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(margin, AppSpace.s8, margin, AppSpace.s24),
          children: [
            AppStepper(total: 3, current: _step + 1),
            const SizedBox(height: AppSpace.s16),
            if (_provider != null) _ProviderMini(provider: _provider!) else const _PublicRequestHeader(),
            const SizedBox(height: AppSpace.s16),
            AnimatedSwitcher(
              duration: AppMotion.d(context, AppMotion.fadeShort),
              switchInCurve: AppMotion.fadeCurve,
              switchOutCurve: AppMotion.fadeCurve,
              child: KeyedSubtree(
                key: ValueKey('wizard-step-$_step'),
                child: switch (_step) {
                  0 => _buildDescribe(),
                  1 => _buildWhen(),
                  _ => _buildReview(),
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomBar(
          child: _step < 2
              ? AppButton(
                  label: _step == 0 ? 'Avançar para Data e Hora' : (_emergency ? 'Estou ciente, avançar' : 'Avançar para o Resumo'),
                  trailingArrow: true,
                  onPressed: _next,
                )
              : AppButton(
                  label: _emergency
                      ? 'Pagar e solicitar urgência'
                      : (_provider != null ? 'Enviar pedido de orçamento' : 'Publicar pedido'),
                  icon: _emergency ? Icons.bolt_rounded : Icons.send_rounded,
                  loading: _submitting,
                  onPressed: _submit,
                ),
        ),
      ),
    );
  }

  Widget _buildDescribe() {
    final tk = context.tk;
    // A categoria já foi escolhida na tela anterior ("Do que você precisa hoje?"): não repetimos
    // a seleção. O seletor só reaparece como último recurso (entrada sem categoria definida).
    final needsChooser = widget.category == null && (_provider == null || _provider!.specialties.length > 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (needsChooser) ...[
          // Seletor compacto (v2.37.0): busca + "mais pedidos" + "ver todas" no lugar
          // das 32 pílulas em sequência; ao escolher, vira um cartão de 1 linha.
          RequestCategoryChooser(
            key: const ValueKey('request-category-chooser'),
            selected: _category,
            allowed: _provider != null && _provider!.specialties.isNotEmpty
                ? [
                    for (final c in kCategories)
                      if (_provider!.matchesCategory(c.name)) c,
                  ]
                : null,
            onSelected: (name) => setState(() => _category = name),
          ),
          const SizedBox(height: AppSpace.s20),
        ] else if (_category != null) ...[
          _CategoryBanner(name: _category!),
          const SizedBox(height: AppSpace.s20),
        ],
        VoiceDictationPanel(
          textController: _description,
          maxLength: _descriptionMaxLength,
          engine: widget.speechEngine,
          audioCapture: widget.audioCaptureEngine,
          refiner: widget.textRefiner,
          enableStructuredBrief: widget.textRefiner == null,
          showWriteOptionHint: true,
          category: _category,
          multimodalAiService: _effectiveAiService,
          onPickAudioFile:
              _effectiveAiService != null ? _pickAndStructureAudioFile : null,
          audioFileProcessing: _processingAudioFile,
          onStructuredBriefReady: (brief) {
            if (!mounted) return;
            setState(() {
              _latestBrief = brief;
              _pendingAiBrief = null;
              final suggested = StructuredVoiceBrief.normalizeCategoryName(
                    brief.suggestedCategory,
                  ) ??
                  brief.suggestedCategory;
              if (_category == null &&
                  suggested != null &&
                  kCategories.any((c) => c.name == suggested)) {
                _category = suggested;
              }
            });
          },
          onPendingBriefReady: (brief) {
            if (!mounted) return;
            setState(() {
              _pendingAiBrief = brief;
              final suggested = StructuredVoiceBrief.normalizeCategoryName(
                    brief.suggestedCategory,
                  ) ??
                  brief.suggestedCategory;
              if (_category == null &&
                  suggested != null &&
                  kCategories.any((c) => c.name == suggested)) {
                _category = suggested;
              }
            });
          },
          onChanged: () {
            if (!mounted) return;
            setState(() {});
          },
        ),
        const SizedBox(height: AppSpace.s20),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'O que precisa ser feito? ', style: AppType.titleSm.copyWith(color: tk.text)),
              TextSpan(text: '(Obrigatório)', style: AppType.bodySm.copyWith(color: tk.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          'Preenchido pela IA assim que você pausar o microfone — você também pode escrever, editar ou apagar tudo livremente.',
          style: AppType.bodySm.copyWith(color: tk.textMuted),
        ),
        if (_analyzingAudioAi) ...[
          const SizedBox(height: AppSpace.s8),
          AppCard(
            key: const ValueKey('multimodal-ai-loading'),
            variant: AppCardVariant.tonal,
            color: tk.accentSoft,
            borderColor: tk.accent.withValues(alpha: 0.35),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s12,
              vertical: AppSpace.s8 + 2,
            ),
            child: Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const AppSkeleton(width: 16, height: 16, circle: true),
                  const SizedBox(width: AppSpace.s12),
                  Expanded(
                    child: Text(
                      _audioStatusLabel ??
                          'A IA está analisando seu áudio com cuidado e estruturando o pedido...',
                      style: AppType.bodySm.copyWith(
                        color: tk.accentInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpace.s8),
        AppTextField(
          key: const ValueKey('description-field'),
          controller: _description,
          focusNode: _descriptionFocus,
          maxLines: 12,
          minLines: 5,
          maxLength: _descriptionMaxLength,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          hint: 'Você pode mandar um áudio acima ou escrever aqui com detalhes o que precisa ser feito...',
        ),
        if (_pendingAiBrief != null) ...[
          const SizedBox(height: AppSpace.s8),
          AppCard(
            key: const ValueKey('multimodal-ai-pending-merge'),
            variant: AppCardVariant.tonal,
            color: tk.accentSoft,
            borderColor: tk.accent.withValues(alpha: 0.45),
            padding: const EdgeInsets.all(AppSpace.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 18, color: tk.accentInk),
                    const SizedBox(width: AppSpace.s8),
                    Expanded(
                      child: Text(
                        'A IA organizou o seu áudio sem alterar o que você digitou agora. Deseja aplicar o texto estruturado?',
                        style: AppType.bodySm.copyWith(
                          color: tk.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.s8),
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    AppButton(
                      key: const ValueKey('btn-merge-ai-brief'),
                      label: 'Aplicar texto do áudio',
                      icon: Icons.check_circle_outline_rounded,
                      variant: AppButtonVariant.secondary,
                      compact: true,
                      expand: false,
                      onPressed: _acceptPendingAiBrief,
                    ),
                    AppButton(
                      key: const ValueKey('btn-dismiss-ai-brief'),
                      label: 'Manter meu texto',
                      variant: AppButtonVariant.tertiary,
                      compact: true,
                      expand: false,
                      onPressed: () => setState(() => _pendingAiBrief = null),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (_latestBrief != null && _description.text.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpace.s8),
          _AudioAiStatusBanner(brief: _latestBrief!),
        ],
        if (_description.text.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s4),
          Wrap(
            key: const ValueKey('description-actions'),
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s4,
            children: [
              if (_latestBrief != null ||
                  StructuredVoiceBrief.tryParseStructuredText(_description.text) != null)
                Row(
                  key: const ValueKey('description-organized-chip'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded, size: 16, color: tk.successInk),
                    const SizedBox(width: AppSpace.s4),
                    Text(
                      'Organizado pela IA',
                      style: AppType.bodySm.copyWith(color: tk.successInk, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              AppButton(
                key: const ValueKey('btn-edit-description'),
                label: 'Editar',
                icon: Icons.edit_outlined,
                variant: AppButtonVariant.tertiary,
                compact: true,
                expand: false,
                onPressed: _focusDescriptionForEdit,
              ),
              if (_description.text.trim().length >= 15 &&
                  _latestBrief == null &&
                  StructuredVoiceBrief.tryParseStructuredText(_description.text) == null)
                AppButton(
                  key: const ValueKey('btn-structure-typed-text'),
                  label: _structuringTypedText ? 'Organizando relato…' : 'Organizar relato digitado',
                  icon: Icons.auto_awesome_outlined,
                  variant: AppButtonVariant.tertiary,
                  compact: true,
                  expand: false,
                  loading: _structuringTypedText,
                  onPressed: _structuringTypedText ? null : _structureTypedText,
                ),
              AppButton(
                key: const ValueKey('btn-clear-description'),
                label: 'Apagar tudo',
                icon: Icons.delete_outline_rounded,
                variant: AppButtonVariant.tertiary,
                compact: true,
                expand: false,
                onPressed: _clearDescription,
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpace.s20),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Anexar fotos (até 4) ', style: AppType.titleSm.copyWith(color: tk.text)),
              TextSpan(text: '(Obrigatório) ', style: AppType.bodySm.copyWith(color: tk.textMuted)),
              TextSpan(text: '(${_images.length}/4)', style: AppType.tabular(AppType.bodySm).copyWith(color: tk.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          'Fotos ajudam o profissional a avaliar o problema e a enviar um orçamento justo.',
          style: AppType.bodySm.copyWith(color: tk.textMuted),
        ),
        const SizedBox(height: AppSpace.s12),
        MediaPickerRow(
          images: _images,
          onAdd: _addImage,
          onEdit: _editImage,
          onRemove: _removeImage,
        ),
        if (_images.isNotEmpty) ...[
          const SizedBox(height: AppSpace.s8),
          Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 16, color: tk.accentInk),
              const SizedBox(width: AppSpace.s4),
              Expanded(
                child: Text(
                  'Toque em uma foto anexada para adicionar ou editar a descrição breve ou sugestão.',
                  style: AppType.bodySm.copyWith(color: tk.textMuted, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildWhen() {
    final tk = context.tk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quando deseja o atendimento?', style: AppType.title.copyWith(color: tk.text)),
        const SizedBox(height: AppSpace.s12),
        AppSegmented<bool>(
          segments: const [
            AppSegment(value: true, label: 'Para Agora', icon: Icons.bolt_rounded),
            AppSegment(value: false, label: 'Agendar', icon: Icons.calendar_month_rounded),
          ],
          selected: _emergency,
          onChanged: (isUrgent) {
            setState(() => _emergency = isUrgent);
          },
        ),
        const SizedBox(height: AppSpace.s16),
        AnimatedSwitcher(
          duration: AppMotion.d(context, AppMotion.fadeShort),
          switchInCurve: AppMotion.fadeCurve,
          switchOutCurve: AppMotion.fadeCurve,
          child: _emergency
              ? Column(
                  key: const ValueKey('when-emergency'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      variant: AppCardVariant.tonal,
                      color: tk.warningSoft,
                      borderColor: tk.warning.withValues(alpha: 0.5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bolt_rounded, color: tk.warningInk),
                              const SizedBox(width: AppSpace.s8),
                              Expanded(
                                child: Text('Serviço de Emergência', style: AppType.titleSm.copyWith(color: tk.text)),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.s8),
                          Text(
                            _provider != null
                                ? "O modo 'Para Agora' é exclusivo para situações críticas que exigem atenção imediata. "
                                    'Seu pedido será enviado com prioridade máxima e o profissional terá 5 minutos para avaliar a gravidade pelas fotos e descrição.'
                                : "O modo 'Para Agora' dispara seu chamado com prioridade máxima para os especialistas verificados e disponíveis na sua região (reserva padrão de R\$ 120,00 em custódia protegida).",
                            style: AppType.bodySm.copyWith(color: tk.text),
                          ),
                          const SizedBox(height: AppSpace.s12),
                          _Bullet(Icons.check_circle_rounded, 'Se aprovado: o profissional se desloca de imediato.', tk.successInk),
                          _Bullet(Icons.check_circle_rounded, 'Se recusado ou sem resposta: a reserva é estornada na hora.', tk.successInk),
                          _Bullet(Icons.warning_amber_rounded, 'Atenção: taxas de urgência podem ser combinadas no local.', tk.dangerInk),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.s8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _ackEmergency,
                      onChanged: (v) => setState(() => _ackEmergency = v ?? false),
                      title: Text(
                        'Estou ciente das condições do atendimento de emergência.',
                        style: AppType.bodySm.copyWith(color: tk.text),
                      ),
                    ),
                  ],
                )
              : Column(
                  key: const ValueKey('when-scheduled'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text('Escolha o dia', style: AppType.titleSm.copyWith(color: tk.text)),
                        ),
                        AppButton(
                          label: 'Calendário',
                          icon: Icons.calendar_month_rounded,
                          variant: AppButtonVariant.tertiary,
                          expand: false,
                          onPressed: () async {
                            final now = DateTime.now();
                            final first = DateTime(now.year, now.month, now.day);
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _date.isBefore(first) ? first : _date,
                              firstDate: first,
                              lastDate: first.add(const Duration(days: 90)),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _date = picked;
                                _hour = null;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.s8),
                    _DateStripPicker(
                      selected: _date,
                      days: 90,
                      onSelected: (d) => setState(() {
                        _date = d;
                        _hour = null;
                      }),
                    ),
                    const SizedBox(height: AppSpace.s16),
                    Text(
                      'Horários para ${weekdayName(_date)}, ${_date.day} de ${monthName(_date.month)}',
                      style: AppType.titleSm.copyWith(color: tk.text),
                    ),
                    const SizedBox(height: AppSpace.s12),
                    Wrap(
                      spacing: AppSpace.s8,
                      runSpacing: AppSpace.s8,
                      children: [
                        for (final h in _hours)
                          Builder(
                            builder: (context) {
                              final disabled = _slotBusy(h) || _slotPast(h);
                              final selected = _hour == h;
                              return ChoiceChip(
                                label: Text(
                                  '${two(h)}:00',
                                  style: AppType.tabular(AppType.bodySm).copyWith(
                                    decoration: disabled ? TextDecoration.lineThrough : null,
                                    color: disabled ? tk.textMuted : (selected ? tk.onAccent : tk.text),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                selected: selected,
                                showCheckmark: false,
                                backgroundColor: tk.surface,
                                selectedColor: tk.accent,
                                materialTapTargetSize: MaterialTapTargetSize.padded,
                                visualDensity: VisualDensity.standard,
                                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12, vertical: AppSpace.s12),
                                labelPadding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
                                onSelected: disabled ? null : (_) => setState(() => _hour = h),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildReview() {
    final tk = context.tk;
    final p = _provider;
    final hasAddress = _currentAddress.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resumo do Pedido (Aguardando Publicação)', style: AppType.headline.copyWith(color: tk.text)),
        const SizedBox(height: AppSpace.s12),
        AppCard(
          variant: AppCardVariant.elevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(categoryIcon(_category ?? ''), color: tk.accentInk),
                  const SizedBox(width: AppSpace.s8),
                  Expanded(
                    child: Text(_category ?? '', style: AppType.titleSm.copyWith(color: tk.text)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s8),
              StructuredClientBriefView(
                description: _description.text.trim(),
                compactMode: true,
              ),
              const SizedBox(height: AppSpace.s12),
              Wrap(
                spacing: AppSpace.s8,
                runSpacing: AppSpace.s8,
                children: [
                  for (final img in _images)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppGeometry.iconTileRadius),
                      child: Image.memory(img.bytes, width: 56, height: 56, fit: BoxFit.cover),
                    ),
                ],
              ),
              if (_images.any((i) => i.hasContextAnnotation)) ...[
                const SizedBox(height: AppSpace.s12),
                AppCard(
                  key: const ValueKey('review-photo-annotations'),
                  variant: AppCardVariant.tonal,
                  borderColor: tk.border,
                  padding: const EdgeInsets.all(AppSpace.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _images.length; i++)
                        if (_images[i].hasContextAnnotation)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpace.s4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.photo_camera_outlined, size: 16, color: tk.accentInk),
                                const SizedBox(width: AppSpace.s8 - 2),
                                Expanded(
                                  child: Text(
                                    'Foto ${i + 1}: ${_images[i].combinedSummary}',
                                    style: AppType.bodySm.copyWith(fontWeight: FontWeight.w600, color: tk.text),
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s12),
        if (_emergency)
          const AppStatusChip('EMERGÊNCIA: PARA AGORA', tone: AppTone.danger, icon: Icons.bolt_rounded)
        else
          AppCard(
            variant: AppCardVariant.tonal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.calendar_month_rounded, color: tk.accentInk),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Data e horário solicitados', style: AppType.bodyStrong.copyWith(color: tk.text)),
                      const SizedBox(height: AppSpace.s2),
                      Text(_scheduled == null ? '' : dateLong(_scheduled!), style: AppType.bodySm.copyWith(color: tk.text)),
                      const SizedBox(height: AppSpace.s8),
                      // O pedido ainda NÃO foi publicado: nada está "agendado" até um profissional aceitar.
                      const AppStatusChip('AGUARDANDO PUBLICAÇÃO', tone: AppTone.warning, icon: Icons.hourglass_top_rounded),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.s12),
        if (_emergency)
          InfoBanner(
            p != null
                ? '${p.fullName} terá 5 minutos para aceitar. Se recusar ou não responder, a reserva é estornada.'
                : 'Os especialistas elegíveis da região receberão alerta prioritário imediato (até 15 min). Se nenhum aceitar no prazo, a reserva volta integralmente para sua carteira.',
            title: p != null ? 'Resposta em até 5 minutos' : 'Despacho regional imediato',
          )
        else
          _QuoteInfoCard(
            title: 'Orçamento sem compromisso',
            text: p != null
                ? '${firstName(p.fullName)} terá até 2 horas para analisar o seu pedido e enviar o orçamento final.'
                : 'Até 3 profissionais da região poderão enviar orçamentos. Você compara e escolhe.',
            counter: _openRequests == null ? null : orderPositionMessage(_openRequests!),
          ),
        const SizedBox(height: AppSpace.s20),
        AppSection(
          title: 'Localização',
          action: AppButton(
            label: 'Editar',
            icon: Icons.edit_rounded,
            variant: AppButtonVariant.tertiary,
            expand: false,
            compact: true,
            onPressed: _editAddress,
          ),
          child: AppCard(
            key: const ValueKey('location-card'),
            variant: AppCardVariant.elevated,
            onTap: hasAddress ? _openMap : null,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: tk.accentSoft,
                  child: Icon(Icons.place_rounded, color: tk.accentInk),
                ),
                const SizedBox(width: AppSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasAddress ? _currentAddress : 'Nenhum endereço cadastrado. Toque em Editar.',
                        style: AppType.bodySm.copyWith(color: hasAddress ? tk.text : tk.dangerInk),
                      ),
                      if (hasAddress) ...[
                        const SizedBox(height: AppSpace.s4),
                        Text(
                          'Toque para ver no mapa em tempo real',
                          style: AppType.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: tk.accentInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasAddress) ...[
                  const SizedBox(width: AppSpace.s8),
                  Icon(Icons.map_rounded, color: tk.accentInk),
                ],
              ],
            ),
          ),
        ),
        if (_emergency && p != null) ...[
          const SizedBox(height: AppSpace.s20),
          AppSection(
            title: 'Resumo financeiro',
            child: AppCard(
              variant: AppCardVariant.tonal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppInfoRow(
                    label: 'Reserva de garantia (taxa de visita)',
                    valueWidget: AppPrice(value: p.visitFee, size: AppPriceSize.sm),
                    strong: true,
                  ),
                  const SizedBox(height: AppSpace.s4),
                  Text(
                    'Valor bloqueado para garantir a ida do profissional. Reembolsável se ele recusar ou não responder. '
                    'O orçamento final é combinado no local.',
                    style: AppType.bodySm.copyWith(color: tk.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s16),
          AppSection(
            title: 'Forma de pagamento',
            child: WalletPayCard(priceCents: Money.fromReais(p.visitFee)),
          ),
        ],
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.icon, this.text, this.color);

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpace.s8),
            Expanded(child: Text(text, style: AppType.bodySm.copyWith(fontWeight: FontWeight.w600, color: context.tk.text))),
          ],
        ),
      );
}

class _ProviderMini extends StatelessWidget {
  const _ProviderMini({required this.provider});

  final ProviderCard provider;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return AppCard(
      variant: AppCardVariant.tonal,
      child: Row(
        children: [
          AppAvatar(url: provider.avatarUrl, name: provider.fullName, radius: 24, verified: true),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(provider.fullName, style: AppType.titleSm.copyWith(color: tk.text)),
                Text(provider.title, style: AppType.bodySm.copyWith(color: tk.textMuted)),
              ],
            ),
          ),
          if (provider.ratingCount > 0) ...[
            const SizedBox(width: AppSpace.s8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.ratingAvg.toStringAsFixed(1).replaceAll('.', ','),
                  style: AppType.tabular(AppType.bodyStrong).copyWith(color: tk.text),
                ),
                const SizedBox(width: AppSpace.s4),
                Icon(Icons.star_rounded, size: 16, color: tk.star),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DateStripPicker extends StatelessWidget {
  const _DateStripPicker({
    required this.selected,
    required this.days,
    required this.onSelected,
  });

  final DateTime selected;
  final int days;
  final ValueChanged<DateTime> onSelected;

  static String _shortWeekday(DateTime d) {
    final full = weekdayName(d);
    return full.length <= 3 ? full : full.substring(0, 3);
  }

  static String _shortMonth(DateTime d) {
    final full = monthName(d.month);
    return full.length <= 3 ? full : full.substring(0, 3);
  }

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final stripHeight = MediaQuery.textScalerOf(context).scale(84).clamp(84.0, 118.0);
    return SizedBox(
      height: stripHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s8),
        itemBuilder: (context, i) {
          final d = today.add(Duration(days: i));
          final isSelected = d.year == selected.year && d.month == selected.month && d.day == selected.day;
          final fg = isSelected ? tk.onAccent : tk.text;
          final muted = isSelected ? tk.onAccent.withValues(alpha: 0.92) : tk.textMuted;
          return Semantics(
            button: true,
            selected: isSelected,
            label: '${weekdayName(d)}, ${d.day} de ${monthName(d.month)}',
            child: AppPressable(
              onTap: () => onSelected(d),
              borderRadius: BorderRadius.circular(AppGeometry.itemRadius),
              isButton: false,
              child: AnimatedContainer(
                duration: AppMotion.d(context, AppMotion.fadeShort),
                curve: AppMotion.fadeCurve,
                constraints: const BoxConstraints(minWidth: 64, minHeight: AppGeometry.minTarget),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12, vertical: AppSpace.s8),
                decoration: BoxDecoration(
                  color: isSelected ? tk.accent : tk.card,
                  borderRadius: BorderRadius.circular(AppGeometry.itemRadius),
                  border: Border.all(
                    color: isSelected ? tk.accent : tk.border,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      i == 0 ? 'Hoje' : _shortWeekday(d),
                      style: AppType.caption.copyWith(fontWeight: FontWeight.w600, color: muted),
                    ),
                    const SizedBox(height: AppSpace.s2),
                    Text(
                      two(d.day),
                      style: AppType.tabular(AppType.title).copyWith(color: fg),
                    ),
                    Text(
                      _shortMonth(d),
                      style: AppType.caption.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PublicRequestHeader extends StatelessWidget {
  const _PublicRequestHeader();

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return AppCard(
      variant: AppCardVariant.tonal,
      color: tk.accentSoft,
      borderColor: tk.accent.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.groups_rounded, color: tk.accentInk, size: 22),
          const SizedBox(width: AppSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pedido para profissionais da área',
                  style: AppType.bodyStrong.copyWith(color: tk.text),
                ),
                const SizedBox(height: AppSpace.s2),
                Text(
                  'Seu pedido ficará visível apenas para profissionais verificados da região que atendem esta especialidade. Você recebe até 3 orçamentos e escolhe o melhor.',
                  style: AppType.bodySm.copyWith(color: tk.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Confirmação compacta da categoria já escolhida na tela anterior.
class _CategoryBanner extends StatelessWidget {
  const _CategoryBanner({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return AppCard(
      key: const ValueKey('category-banner'),
      variant: AppCardVariant.tonal,
      color: tk.accentSoft,
      borderColor: tk.accent.withValues(alpha: 0.4),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s12, vertical: AppSpace.s12),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Categoria selecionada: ', style: AppType.bodySm.copyWith(color: tk.textMuted, fontWeight: FontWeight.w600)),
            WidgetSpan(alignment: PlaceholderAlignment.middle, child: Icon(categoryIcon(name), size: 20, color: tk.accentInk)),
            TextSpan(text: ' $name', style: AppType.titleSm.copyWith(color: tk.text)),
          ],
        ),
      ),
    );
  }
}

/// Card "Orçamento sem compromisso" + posição dinâmica do pedido (1º, 2º, 3º…).
class _QuoteInfoCard extends StatelessWidget {
  const _QuoteInfoCard({required this.title, required this.text, this.counter});

  final String title;
  final String text;

  /// Ex.: "Este é o 1º de até 3 pedidos/orçamentos simultâneos." (null enquanto carrega).
  final String? counter;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoBanner(text, title: title),
        if (counter != null) ...[
          const SizedBox(height: AppSpace.s8),
          AppCard(
            key: const ValueKey('order-position'),
            variant: AppCardVariant.tonal,
            color: tk.accentSoft,
            borderColor: tk.accent.withValues(alpha: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s16, vertical: AppSpace.s12),
            child: Row(
              children: [
                Icon(Icons.format_list_numbered_rounded, color: tk.accentInk),
                const SizedBox(width: AppSpace.s12),
                Expanded(child: Text(counter!, style: AppType.bodyStrong.copyWith(color: tk.text))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _AudioAiStatusBanner extends StatelessWidget {
  const _AudioAiStatusBanner({required this.brief});

  final StructuredVoiceBrief brief;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final guidance = brief.clientGuidance?.trim();
    final helper = (guidance != null && guidance.isNotEmpty)
        ? guidance
        : 'Revise o texto acima: você pode editar qualquer detalhe ou apagar tudo quando quiser.';

    return AppCard(
      key: const ValueKey('multimodal-ai-status-banner'),
      variant: AppCardVariant.tonal,
      color: tk.successSoft,
      borderColor: tk.success.withValues(alpha: 0.35),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.s12,
        vertical: AppSpace.s8 + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: tk.successInk),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: Text(
                  'Texto estruturado pela IA a partir do seu áudio',
                  style: AppType.bodySm.copyWith(
                    color: tk.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s4),
          Text(
            helper,
            style: AppType.bodySm.copyWith(color: tk.textMuted),
          ),
        ],
      ),
    );
  }
}
