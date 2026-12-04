import 'dart:js_interop';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

/// Na Web o `record_web` grava em memória (`blob:`) e ignora o parâmetro `path`.
Future<String> createTempAudioRecordingPath(String extension) async => '';

/// Lê os bytes e o MIME real (`content-type`) da URL `blob:` devolvida pelo `record_web`
/// ao encerrar a gravação e revoga imediatamente o objeto em memória para evitar vazamentos.
Future<({Uint8List bytes, String? mimeType})?> readAndDeleteRecordedAudioWithMeta(
  String path,
) async {
  final trimmed = path.trim();
  if (trimmed.isEmpty) return null;
  try {
    final res = await http.get(Uri.parse(trimmed));
    if (res.statusCode < 200 || res.statusCode >= 300 || res.bodyBytes.isEmpty) {
      return null;
    }
    final rawContentType = res.headers['content-type']?.trim().toLowerCase();
    final baseMime = rawContentType != null && rawContentType.isNotEmpty
        ? rawContentType.split(';').first.trim()
        : null;
    return (
      bytes: res.bodyBytes,
      mimeType: (baseMime != null && baseMime.startsWith('audio/'))
          ? baseMime
          : null,
    );
  } catch (_) {
    return null;
  } finally {
    await deleteRecordedAudioIfExists(trimmed);
  }
}

/// Lê os bytes da URL `blob:` devolvida pelo `record_web` ao encerrar a gravação.
Future<Uint8List?> readAndDeleteRecordedAudio(String path) async {
  final loaded = await readAndDeleteRecordedAudioWithMeta(path);
  return loaded?.bytes;
}

Future<void> deleteRecordedAudioIfExists(String? path) async {
  final trimmed = path?.trim() ?? '';
  if (trimmed.isEmpty || !trimmed.startsWith('blob:')) return;
  try {
    _revokeObjectUrl(trimmed.toJS);
  } catch (_) {}
}
