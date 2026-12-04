import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback, kIsWeb;
import 'package:record/record.dart';

import 'audio_clip_loader.dart';
import 'multimodal_request_ai_service.dart';

/// Exceção tipada lançada quando a gravação encerrada é curta demais ou vazia demais
/// para conter fala útil (evita enviar silêncio/cabeçalho vazio à IA).
class AudioClipTooShortException implements Exception {
  const AudioClipTooShortException([
    this.message = 'Áudio muito curto para análise.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Abstração para gravação real do áudio do cliente (testável sem microfone físico).
///
/// Captura o áudio real gravado pelo cliente e devolve um [AiAudioAttachment] pronto
/// para análise cuidadosa pela IA (Gemini nativo multimodal / Whisper), sem depender
/// exclusivamente de STT local impreciso.
abstract class AudioCaptureEngine {
  bool get isRecording;

  /// Verifica/solicita permissão de microfone. Retorna `false` se negada ou indisponível.
  Future<bool> hasPermission({bool request = true});

  /// Inicia a gravação real do microfone e emite o nível normalizado `0..1` em [onLevel].
  Future<void> start({void Function(double level)? onLevel});

  /// Encerra a gravação e devolve o áudio pronto para envio à IA (ou `null` se vazio/muito grande).
  Future<AiAudioAttachment?> stop();

  /// Interrompe e descarta imediatamente a gravação atual (limpando arquivo temporário).
  Future<void> cancel();

  Future<void> dispose();
}

/// Implementação multiplataforma (Android, iOS, Web, Desktop) sobre `package:record`.
class PlatformAudioCaptureEngine implements AudioCaptureEngine {
  PlatformAudioCaptureEngine({
    AudioRecorder? recorder,
    this.minDuration = defaultMinRecordingDuration,
    this.minBytes = defaultMinRecordingBytes,
    this.maxDuration = maxRecordingDuration,
    this.onMaxDurationReached,
  }) : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;
  final Duration minDuration;
  final int minBytes;
  final Duration maxDuration;
  final VoidCallback? onMaxDurationReached;
  final Stopwatch _durationClock = Stopwatch();
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _maxDurationTimer;
  Completer<void>? _autoStopCompleter;
  bool _recording = false;
  String? _activePath;
  String? _autoStoppedPath;
  Duration? _autoStoppedElapsed;
  String _activeExt = 'm4a';
  String _activeMime = 'audio/mp4';

  /// Teto seguro de gravação contínua (3 min a ~48 kbps = ~1,08 MB, bem abaixo de 4 MB).
  static const Duration maxRecordingDuration = Duration(minutes: 3);

  /// Duração mínima para evitar envio acidental de cliques/silêncio instantâneo.
  static const Duration defaultMinRecordingDuration = Duration(milliseconds: 700);

  /// Tamanho mínimo de payload binário de áudio válido.
  static const int defaultMinRecordingBytes = 1024;

  static const Set<String> _supportedCapturedMimes = <String>{
    'audio/mp4',
    'audio/m4a',
    'audio/x-m4a',
    'audio/mpeg',
    'audio/mp3',
    'audio/wav',
    'audio/x-wav',
    'audio/ogg',
    'audio/opus',
    'audio/webm',
    'audio/aac',
    'audio/flac',
  };

  @override
  bool get isRecording => _recording;

  @override
  Future<bool> hasPermission({bool request = true}) async {
    try {
      return await _recorder.hasPermission(request: request);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> start({void Function(double level)? onLevel}) async {
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
    if (_autoStoppedPath != null) {
      await deleteRecordedAudioIfExists(_autoStoppedPath);
      _autoStoppedPath = null;
      _autoStoppedElapsed = null;
    }

    final profile = await _selectEncoder();
    _activeExt = profile.ext;
    _activeMime = profile.mime;
    final path = await createTempAudioRecordingPath(profile.ext);
    _activePath = path.isEmpty ? null : path;

    final config = RecordConfig(
      encoder: profile.encoder,
      bitRate: 48000,
      sampleRate: 16000,
      numChannels: 1,
    );

    await _recorder.start(config, path: path);
    _recording = true;
    _durationClock
      ..reset()
      ..start();

    _maxDurationTimer = Timer(maxDuration, () {
      unawaited(_triggerDefensiveAutoStop());
    });

    await _ampSub?.cancel();
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen(
          (amp) {
            if (_durationClock.elapsed >= maxDuration) {
              unawaited(_triggerDefensiveAutoStop());
              return;
            }
            onLevel?.call(_normalizeDb(amp.current));
          },
          onError: (Object _) {},
        );
  }

  Future<void> _triggerDefensiveAutoStop() async {
    if (!_recording || _autoStopCompleter != null) return;
    final completer = Completer<void>();
    _autoStopCompleter = completer;
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
    await _ampSub?.cancel();
    _ampSub = null;
    _durationClock.stop();
    final elapsed = _durationClock.elapsed;
    _recording = false;
    final fallbackPath = _activePath;
    _activePath = null;

    try {
      final recordedPath = await _recorder.stop();
      final effectivePath = (recordedPath != null && recordedPath.trim().isNotEmpty)
          ? recordedPath
          : fallbackPath;
      if (fallbackPath != null && fallbackPath != effectivePath) {
        await deleteRecordedAudioIfExists(fallbackPath);
      }
      _autoStoppedPath = effectivePath;
      _autoStoppedElapsed = elapsed;
    } catch (_) {
      await deleteRecordedAudioIfExists(fallbackPath);
      _autoStoppedPath = null;
      _autoStoppedElapsed = null;
    } finally {
      _autoStopCompleter = null;
      completer.complete();
      onMaxDurationReached?.call();
    }
  }

  @override
  Future<AiAudioAttachment?> stop() async {
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
    if (_autoStopCompleter != null) {
      await _autoStopCompleter!.future;
    }
    await _ampSub?.cancel();
    _ampSub = null;

    if (!_recording && _autoStoppedPath != null) {
      final autoPath = _autoStoppedPath;
      final autoElapsed = _autoStoppedElapsed ?? maxDuration;
      _autoStoppedPath = null;
      _autoStoppedElapsed = null;
      return _finalizeCapturedPath(
        effectivePath: autoPath,
        fallbackPath: null,
        elapsed: autoElapsed,
      );
    }

    _durationClock.stop();
    final elapsed = _durationClock.elapsed;
    if (!_recording) {
      await deleteRecordedAudioIfExists(_activePath);
      _activePath = null;
      return null;
    }
    _recording = false;
    final fallbackPath = _activePath;
    _activePath = null;

    String? recordedPath;
    try {
      recordedPath = await _recorder.stop();
    } catch (_) {
      await deleteRecordedAudioIfExists(fallbackPath);
      return null;
    }

    final effectivePath = (recordedPath != null && recordedPath.trim().isNotEmpty)
        ? recordedPath
        : fallbackPath;
    return _finalizeCapturedPath(
      effectivePath: effectivePath,
      fallbackPath: fallbackPath,
      elapsed: elapsed,
    );
  }

  Future<AiAudioAttachment?> _finalizeCapturedPath({
    required String? effectivePath,
    required String? fallbackPath,
    required Duration elapsed,
  }) async {
    if (effectivePath == null || effectivePath.trim().isEmpty) {
      if (elapsed < minDuration) throw const AudioClipTooShortException();
      return null;
    }

    final loaded = await readAndDeleteRecordedAudioWithMeta(effectivePath);
    if (fallbackPath != null && fallbackPath != effectivePath) {
      await deleteRecordedAudioIfExists(fallbackPath);
    }
    if (loaded == null || loaded.bytes.isEmpty) {
      if (elapsed < minDuration) throw const AudioClipTooShortException();
      return null;
    }
    if (elapsed < minDuration || loaded.bytes.lengthInBytes < minBytes) {
      throw const AudioClipTooShortException();
    }
    if (loaded.bytes.lengthInBytes > AiAudioAttachment.maxBytes) {
      return null;
    }

    final resolvedMime = _resolveEffectiveMime(loaded.mimeType, _activeMime);
    final resolvedExt = _extForMime(resolvedMime, _activeExt);

    return AiAudioAttachment(
      bytes: loaded.bytes,
      mimeType: resolvedMime,
      fileName: 'gravacao_cliente.$resolvedExt',
    );
  }

  @override
  Future<void> cancel() async {
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
    if (_autoStopCompleter != null) {
      await _autoStopCompleter!.future;
    }
    await _ampSub?.cancel();
    _ampSub = null;
    _durationClock.stop();
    final pathToClean = _activePath;
    final autoPathToClean = _autoStoppedPath;
    _activePath = null;
    _autoStoppedPath = null;
    _autoStoppedElapsed = null;
    _recording = false;
    try {
      await _recorder.cancel();
    } catch (_) {}
    await deleteRecordedAudioIfExists(pathToClean);
    await deleteRecordedAudioIfExists(autoPathToClean);
  }

  @override
  Future<void> dispose() async {
    _maxDurationTimer?.cancel();
    _maxDurationTimer = null;
    if (_autoStopCompleter != null) {
      await _autoStopCompleter!.future;
    }
    await _ampSub?.cancel();
    _ampSub = null;
    _durationClock.stop();
    final pathToClean = _activePath;
    final autoPathToClean = _autoStoppedPath;
    _activePath = null;
    _autoStoppedPath = null;
    _autoStoppedElapsed = null;
    _recording = false;
    try {
      await _recorder.dispose();
    } catch (_) {}
    await deleteRecordedAudioIfExists(pathToClean);
    await deleteRecordedAudioIfExists(autoPathToClean);
  }

  static String _resolveEffectiveMime(String? detected, String fallback) {
    final clean = detected?.trim().toLowerCase() ?? '';
    if (clean.isNotEmpty && _supportedCapturedMimes.contains(clean)) {
      return clean == 'audio/x-m4a' || clean == 'audio/m4a'
          ? 'audio/mp4'
          : (clean == 'audio/x-wav' ? 'audio/wav' : clean);
    }
    return fallback;
  }

  static String _extForMime(String mime, String fallback) => switch (mime) {
        'audio/mp4' => 'm4a',
        'audio/webm' => 'webm',
        'audio/ogg' || 'audio/opus' => 'ogg',
        'audio/wav' => 'wav',
        'audio/mpeg' || 'audio/mp3' => 'mp3',
        'audio/aac' => 'aac',
        'audio/flac' => 'flac',
        _ => fallback,
      };

  Future<({AudioEncoder encoder, String ext, String mime})> _selectEncoder() async {
    final candidates = kIsWeb
        ? const [
            (encoder: AudioEncoder.opus, ext: 'webm', mime: 'audio/webm'),
            (encoder: AudioEncoder.aacLc, ext: 'm4a', mime: 'audio/mp4'),
            (encoder: AudioEncoder.wav, ext: 'wav', mime: 'audio/wav'),
          ]
        : const [
            (encoder: AudioEncoder.aacLc, ext: 'm4a', mime: 'audio/mp4'),
            (encoder: AudioEncoder.opus, ext: 'ogg', mime: 'audio/ogg'),
            (encoder: AudioEncoder.wav, ext: 'wav', mime: 'audio/wav'),
          ];
    for (final c in candidates) {
      try {
        if (await _recorder.isEncoderSupported(c.encoder)) {
          return c;
        }
      } catch (_) {}
    }
    return candidates.first;
  }

  /// Converte amplitude em dBFS (~ -55..0) para escala visual suave `0..1`.
  static double _normalizeDb(double dbfs) {
    if (!dbfs.isFinite) return 0.0;
    return ((dbfs + 55.0) / 55.0).clamp(0.0, 1.0);
  }
}
