import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Cria um caminho temporário exclusivo no cache privado do app para gravação de áudio.
Future<String> createTempAudioRecordingPath(String extension) async {
  final dir = await getTemporaryDirectory();
  final cleanExt = extension.replaceFirst(RegExp(r'^\.'), '').trim();
  final ext = cleanExt.isEmpty ? 'm4a' : cleanExt;
  final stamp = DateTime.now().microsecondsSinceEpoch;
  return '${dir.path}${Platform.pathSeparator}dsp_voice_$stamp.$ext';
}

/// Lê os bytes do áudio gravado e apaga imediatamente o arquivo temporário (LGPD).
Future<({Uint8List bytes, String? mimeType})?> readAndDeleteRecordedAudioWithMeta(
  String path,
) async {
  final bytes = await readAndDeleteRecordedAudio(path);
  if (bytes == null) return null;
  return (bytes: bytes, mimeType: null);
}

/// Lê os bytes do áudio gravado e apaga imediatamente o arquivo temporário (LGPD).
Future<Uint8List?> readAndDeleteRecordedAudio(String path) async {
  if (path.trim().isEmpty) return null;
  final file = File(path);
  try {
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    return bytes.isEmpty ? null : bytes;
  } catch (_) {
    return null;
  } finally {
    await deleteRecordedAudioIfExists(path);
  }
}

/// Remove com segurança um arquivo temporário de áudio, ignorando falhas de E/S.
Future<void> deleteRecordedAudioIfExists(String? path) async {
  if (path == null || path.trim().isEmpty) return;
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {}
}
