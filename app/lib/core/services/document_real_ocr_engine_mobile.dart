import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import 'document_ocr_and_liveness_service.dart';
import 'document_real_ocr_engine.dart';

/// Resultado bruto da leitura OCR/QR on-device em plataformas móveis (Android/iOS).
class PlatformDocumentOcrOutput {
  const PlatformDocumentOcrOutput({
    required this.frontText,
    required this.backText,
    required this.qrPayloads,
    required this.frontRotationDegrees,
    required this.backRotationDegrees,
    required this.availableOnPlatform,
    this.frontLines = const <OcrTextLineBox>[],
    this.backLines = const <OcrTextLineBox>[],
  });

  final String frontText;
  final String backText;
  final List<String> qrPayloads;
  final int frontRotationDegrees;
  final int backRotationDegrees;
  final bool availableOnPlatform;
  final List<OcrTextLineBox> frontLines;
  final List<OcrTextLineBox> backLines;
}

typedef _OcrPassOutput = ({
  String text,
  List<OcrTextLineBox> lines,
  int rotation,
});

typedef _FrontParseEval = ({
  ParsedBrazilianDocumentOcr parsed,
  int score,
  bool hasName,
  bool hasCpf,
  bool hasHighConfBirth,
  bool hasAnyBirth,
  bool hasHeader,
});

/// Executa OCR espacial real on-device com Google ML Kit (`TextRecognitionScript.latin`)
/// na Frente e no Verso recortados:
///  * Preserva todas as `TextLine` com suas coordenadas 2D (`OcrTextLineBox`) para
///    pareamento geométrico exato de campos tabulares (CNH Clássica & CNH 2022).
///  * Faz upscaling cúbico para recortes compactos e adiciona margem neutra (quiet zone)
///    para evitar perda de caracteres nas bordas do documento.
///  * Executa normalização local de iluminação (remove sombras sobre a CNH) +
///    supressão de guilloché verde/rosa + recortes ampliados de topo/centro e
///    rotação multi-ângulo (`90°`, `270°`, `180°`) sempre que Nome, CPF,
///    Data de Nascimento ou Cabeçalho oficial ainda estiverem incompletos.
///  * Escaneia QR Code SERPRO/VIO no Verso com `BarcodeScanner` (com fallback
///    ampliado e realçado caso a primeira leitura venha vazia).
Future<PlatformDocumentOcrOutput> extractDocumentOcrOnDevice({
  required Uint8List frontImageBytes,
  required Uint8List backImageBytes,
  OfficialDocumentType? expectedDocumentType,
  String? typedFullNameHint,
}) async {
  if (!(Platform.isAndroid || Platform.isIOS)) {
    return const PlatformDocumentOcrOutput(
      frontText: '',
      backText: '',
      qrPayloads: <String>[],
      frontRotationDegrees: 0,
      backRotationDegrees: 0,
      availableOnPlatform: false,
      frontLines: <OcrTextLineBox>[],
      backLines: <OcrTextLineBox>[],
    );
  }

  final TextRecognizer textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  final BarcodeScanner barcodeScanner = BarcodeScanner(
    formats: const <BarcodeFormat>[
      BarcodeFormat.qrCode,
      BarcodeFormat.pdf417,
      BarcodeFormat.dataMatrix,
    ],
  );

  try {
    final Directory tempDir = await getTemporaryDirectory();
    final int batchId = DateTime.now().microsecondsSinceEpoch;

    final _OcrPassOutput frontRead = await _recognizeFrontSpatialMultiPass(
      recognizer: textRecognizer,
      imageBytes: frontImageBytes,
      tempDir: tempDir,
      prefix: 'dsp_ocr_front_$batchId',
      expectedDocumentType: expectedDocumentType,
      typedFullNameHint: typedFullNameHint,
    );

    final _OcrPassOutput backRead = await _recognizeBackSpatialMultiPass(
      recognizer: textRecognizer,
      imageBytes: backImageBytes,
      tempDir: tempDir,
      prefix: 'dsp_ocr_back_$batchId',
    );

    final List<String> qrPayloads = await _scanQrCodesMultiPassSafe(
      scanner: barcodeScanner,
      imageBytes: backImageBytes,
      tempDir: tempDir,
      prefix: 'dsp_qr_back_$batchId',
    );

    return PlatformDocumentOcrOutput(
      frontText: frontRead.text,
      backText: backRead.text,
      qrPayloads: qrPayloads,
      frontRotationDegrees: frontRead.rotation,
      backRotationDegrees: backRead.rotation,
      availableOnPlatform: true,
      frontLines: frontRead.lines,
      backLines: backRead.lines,
    );
  } finally {
    try {
      await textRecognizer.close();
    } catch (_) {}
    try {
      await barcodeScanner.close();
    } catch (_) {}
  }
}

_FrontParseEval _evaluateFrontCompleteness(
  String text,
  List<OcrTextLineBox> lines, {
  OfficialDocumentType? expectedDocumentType,
  String? typedFullNameHint,
}) {
  final ParsedBrazilianDocumentOcr parsed = BrazilianDocumentOcrParser.parse(
    frontText: text,
    backText: '',
    expectedDocumentType: expectedDocumentType,
    frontLines: lines,
    typedFullNameHint: typedFullNameHint,
  );

  final bool hasName = parsed.fullName != null &&
      DocumentOcrAndLivenessService.isValidCivilFullName(parsed.fullName!);
  final bool hasCpf = parsed.cpfDigits != null &&
      DocumentOcrAndLivenessService.isValidCpfMod11(parsed.cpfDigits!);
  final bool isCpfOnlyDoc = expectedDocumentType == OfficialDocumentType.cpf;
  final bool hasHighConfBirth = isCpfOnlyDoc ||
      (parsed.birthDate != null && parsed.birthDateConfidence >= 0.85);
  final bool hasAnyBirth = isCpfOnlyDoc || parsed.birthDate != null;
  final bool hasHeader = parsed.officialHeaderDetected;

  int score = 0;
  if (hasName) score += 120;
  if (hasCpf) score += 120;
  if (hasHighConfBirth) {
    score += 60;
  } else if (hasAnyBirth) {
    score += 25;
  }
  if (hasHeader) score += 30;
  if (parsed.documentNumber != null) score += 15;
  if (parsed.issuingAuthority != null) score += 10;
  score += math.min(25, _meaningfulCharCount(text) ~/ 4);

  return (
    parsed: parsed,
    score: score,
    hasName: hasName,
    hasCpf: hasCpf,
    hasHighConfBirth: hasHighConfBirth,
    hasAnyBirth: hasAnyBirth,
    hasHeader: hasHeader,
  );
}

bool _isFrontComplete(_FrontParseEval eval) =>
    eval.hasName && eval.hasCpf && eval.hasHighConfBirth && eval.hasHeader;

_OcrPassOutput _mergeSameOrientationPasses(
  _OcrPassOutput primary,
  _OcrPassOutput secondary,
) {
  final String mergedText = [
    primary.text.trim(),
    secondary.text.trim(),
  ].where((s) => s.isNotEmpty).join('\n');
  return (
    text: mergedText,
    lines: <OcrTextLineBox>[...primary.lines, ...secondary.lines],
    rotation: primary.rotation,
  );
}

Future<_OcrPassOutput> _runPreparedVariant({
  required TextRecognizer recognizer,
  required img.Image source,
  required double baseWidth,
  required double baseHeight,
  required int rotation,
  required Directory tempDir,
  required String fileName,
  double offsetXInBase = 0.0,
  double offsetYInBase = 0.0,
  int minLongEdge = 1500,
  int maxLongEdge = 2200,
  int padPx = 32,
}) async {
  final int longEdge = math.max(source.width, source.height);
  final double scale = longEdge < minLongEdge
      ? (minLongEdge / math.max(1, longEdge))
      : (longEdge > maxLongEdge ? (maxLongEdge / longEdge) : 1.0);

  final img.Image scaled = (scale - 1.0).abs() > 0.01
      ? img.copyResize(
          source,
          width: math.max(32, (source.width * scale).round()),
          height: math.max(32, (source.height * scale).round()),
          interpolation:
              scale > 1.0 ? img.Interpolation.cubic : img.Interpolation.linear,
        )
      : source;

  final img.Image canvas;
  if (padPx > 0) {
    canvas = img.Image(
      width: scaled.width + (2 * padPx),
      height: scaled.height + (2 * padPx),
    );
    _fillLightQuietBorder(canvas, scaled, padPx);
  } else {
    canvas = scaled;
  }

  final Uint8List bytes = Uint8List.fromList(img.encodeJpg(canvas, quality: 95));
  final _OcrPassOutput rawPass = await _processSingleBytesSpatial(
    recognizer: recognizer,
    bytes: bytes,
    imageWidth: canvas.width.toDouble(),
    imageHeight: canvas.height.toDouble(),
    rotation: rotation,
    tempDir: tempDir,
    fileName: fileName,
  );

  final List<OcrTextLineBox> remappedLines = rawPass.lines
      .map(
        (l) => OcrTextLineBox(
          text: l.text,
          left: offsetXInBase + ((l.left - padPx) / scale),
          top: offsetYInBase + ((l.top - padPx) / scale),
          right: offsetXInBase + ((l.right - padPx) / scale),
          bottom: offsetYInBase + ((l.bottom - padPx) / scale),
          imageWidth: baseWidth,
          imageHeight: baseHeight,
        ),
      )
      .toList(growable: false);

  return (
    text: rawPass.text,
    lines: remappedLines,
    rotation: rotation,
  );
}

void _fillLightQuietBorder(img.Image canvas, img.Image inner, int padPx) {
  final int cw = canvas.width;
  final int ch = canvas.height;
  final int iw = inner.width;
  final int ih = inner.height;
  for (int y = 0; y < ch; y++) {
    final int sy = y - padPx;
    final bool inY = sy >= 0 && sy < ih;
    for (int x = 0; x < cw; x++) {
      final int sx = x - padPx;
      if (inY && sx >= 0 && sx < iw) {
        final p = inner.getPixel(sx, sy);
        canvas.setPixelRgb(x, y, p.r, p.g, p.b);
      } else {
        canvas.setPixelRgb(x, y, 245, 245, 245);
      }
    }
  }
}

Future<_OcrPassOutput> _runFrontRescuePassesAtOrientation({
  required TextRecognizer recognizer,
  required img.Image uprightImage,
  required int rotation,
  required _OcrPassOutput initialPass,
  required _FrontParseEval initialEval,
  required Directory tempDir,
  required String prefix,
  OfficialDocumentType? expectedDocumentType,
  String? typedFullNameHint,
}) async {
  _OcrPassOutput best = initialPass;
  _FrontParseEval bestEval = initialEval;
  final double baseW = uprightImage.width.toDouble();
  final double baseH = uprightImage.height.toDouble();

  void adoptIfBetter(_OcrPassOutput candidate) {
    if (candidate.text.trim().isEmpty) return;
    final _FrontParseEval candEval = _evaluateFrontCompleteness(
      candidate.text,
      candidate.lines,
      expectedDocumentType: expectedDocumentType,
      typedFullNameHint: typedFullNameHint,
    );
    final _OcrPassOutput merged = _mergeSameOrientationPasses(best, candidate);
    final _FrontParseEval mergedEval = _evaluateFrontCompleteness(
      merged.text,
      merged.lines,
      expectedDocumentType: expectedDocumentType,
      typedFullNameHint: typedFullNameHint,
    );

    if (candEval.score > bestEval.score && candEval.score >= mergedEval.score) {
      best = candidate;
      bestEval = candEval;
    } else if (mergedEval.score > bestEval.score) {
      best = merged;
      bestEval = mergedEval;
    }
  }

  // Passada 2A: Normalização local de iluminação (elimina sombras) + supressão
  // de fundo guilloché verde/rosa + estiramento de contraste em 1650..1900px.
  if (!_isFrontComplete(bestEval)) {
    final int currentLong = math.max(uprightImage.width, uprightImage.height);
    final int targetLong = currentLong.clamp(1650, 1900);
    final double inkScale = targetLong / math.max(1, currentLong);
    final img.Image upscaledForInk = (inkScale - 1.0).abs() > 0.02
        ? img.copyResize(
            uprightImage,
            width: math.max(32, (uprightImage.width * inkScale).round()),
            height: math.max(32, (uprightImage.height * inkScale).round()),
            interpolation: inkScale > 1.0
                ? img.Interpolation.cubic
                : img.Interpolation.linear,
          )
        : uprightImage;
    final img.Image enhanced = _enhanceDocumentInkContrast(upscaledForInk);
    final _OcrPassOutput enhRaw = await _runPreparedVariant(
      recognizer: recognizer,
      source: enhanced,
      baseWidth: baseW * inkScale,
      baseHeight: baseH * inkScale,
      rotation: rotation,
      tempDir: tempDir,
      fileName: '${prefix}_${rotation}_enh.jpg',
      minLongEdge: enhanced.width,
      padPx: 32,
    );
    final _OcrPassOutput enhNormalized = (
      text: enhRaw.text,
      lines: enhRaw.lines
          .map(
            (l) => OcrTextLineBox(
              text: l.text,
              left: l.left / inkScale,
              top: l.top / inkScale,
              right: l.right / inkScale,
              bottom: l.bottom / inkScale,
              imageWidth: baseW,
              imageHeight: baseH,
            ),
          )
          .toList(growable: false),
      rotation: rotation,
    );
    adoptIfBetter(enhNormalized);
  }

  // Passada 2B: Zoom proporcional na faixa superior (62%): resgata Cabeçalho, Nome
  // ("2 e 1 NOME E SOBRENOME") e Nascimento ("3 DATA, LOCAL E UF DE NASCIMENTO").
  if (!bestEval.hasName || !bestEval.hasHighConfBirth || !bestEval.hasHeader) {
    final int cropH = math.max(64, (uprightImage.height * 0.62).round());
    final img.Image topCrop = img.copyCrop(
      uprightImage,
      x: 0,
      y: 0,
      width: uprightImage.width,
      height: math.min(cropH, uprightImage.height),
    );
    final int topLong = math.max(topCrop.width, topCrop.height);
    final double cropScale = (1800.0 / math.max(1, topLong)).clamp(1.25, 3.0);
    final img.Image topEnhanced = _enhanceDocumentInkContrast(
      img.copyResize(
        topCrop,
        width: math.min(2050, math.max(64, (topCrop.width * cropScale).round())),
        height: math.min(1550, math.max(64, (topCrop.height * cropScale).round())),
        interpolation: img.Interpolation.cubic,
      ),
    );
    final double sx = topEnhanced.width / baseW;
    final double sy = topEnhanced.height / cropH;
    final _OcrPassOutput topRaw = await _runPreparedVariant(
      recognizer: recognizer,
      source: topEnhanced,
      baseWidth: topEnhanced.width.toDouble(),
      baseHeight: topEnhanced.height.toDouble(),
      rotation: rotation,
      tempDir: tempDir,
      fileName: '${prefix}_${rotation}_top_zoom.jpg',
      minLongEdge: topEnhanced.width,
      padPx: 28,
    );
    final _OcrPassOutput topRemapped = (
      text: topRaw.text,
      lines: topRaw.lines
          .map(
            (l) => OcrTextLineBox(
              text: l.text,
              left: l.left / sx,
              top: l.top / sy,
              right: l.right / sx,
              bottom: l.bottom / sy,
              imageWidth: baseW,
              imageHeight: baseH,
            ),
          )
          .toList(growable: false),
      rotation: rotation,
    );
    adoptIfBetter(topRemapped);
  }

  // Passada 2C: Zoom proporcional na faixa central/inferior (y=[0.24..0.96]): resgata
  // CPF ("4d CPF" / "119.787.236-10"), Data de Nascimento tabular e Nº Registro.
  if (!bestEval.hasCpf || !bestEval.hasAnyBirth || bestEval.parsed.documentNumber == null) {
    final int cropY = (uprightImage.height * 0.24).round().clamp(0, math.max(0, uprightImage.height - 64));
    final int cropH = math.max(
      64,
      math.min(uprightImage.height - cropY, (uprightImage.height * 0.72).round()),
    );
    final img.Image midCrop = img.copyCrop(
      uprightImage,
      x: 0,
      y: cropY,
      width: uprightImage.width,
      height: cropH,
    );
    final int midLong = math.max(midCrop.width, midCrop.height);
    final double cropScale = (1800.0 / math.max(1, midLong)).clamp(1.25, 3.0);
    final img.Image midEnhanced = _enhanceDocumentInkContrast(
      img.copyResize(
        midCrop,
        width: math.min(2050, math.max(64, (midCrop.width * cropScale).round())),
        height: math.min(1550, math.max(64, (midCrop.height * cropScale).round())),
        interpolation: img.Interpolation.cubic,
      ),
    );
    final double sx = midEnhanced.width / baseW;
    final double sy = midEnhanced.height / cropH;
    final _OcrPassOutput midRaw = await _runPreparedVariant(
      recognizer: recognizer,
      source: midEnhanced,
      baseWidth: midEnhanced.width.toDouble(),
      baseHeight: midEnhanced.height.toDouble(),
      rotation: rotation,
      tempDir: tempDir,
      fileName: '${prefix}_${rotation}_mid_zoom.jpg',
      minLongEdge: midEnhanced.width,
      padPx: 28,
    );
    final _OcrPassOutput midRemapped = (
      text: midRaw.text,
      lines: midRaw.lines
          .map(
            (l) => OcrTextLineBox(
              text: l.text,
              left: l.left / sx,
              top: cropY + (l.top / sy),
              right: l.right / sx,
              bottom: cropY + (l.bottom / sy),
              imageWidth: baseW,
              imageHeight: baseH,
            ),
          )
          .toList(growable: false),
      rotation: rotation,
    );
    adoptIfBetter(midRemapped);
  }

  return best;
}

Future<_OcrPassOutput> _recognizeFrontSpatialMultiPass({
  required TextRecognizer recognizer,
  required Uint8List imageBytes,
  required Directory tempDir,
  required String prefix,
  OfficialDocumentType? expectedDocumentType,
  String? typedFullNameHint,
}) async {
  if (imageBytes.isEmpty) {
    return (text: '', lines: const <OcrTextLineBox>[], rotation: 0);
  }

  final img.Image? rawDecoded = img.decodeImage(imageBytes);
  final img.Image? baked =
      rawDecoded != null ? img.bakeOrientation(rawDecoded) : null;

  if (baked == null) {
    return _processSingleBytesSpatial(
      recognizer: recognizer,
      bytes: imageBytes,
      imageWidth: 1000.0,
      imageHeight: 1000.0,
      rotation: 0,
      tempDir: tempDir,
      fileName: '${prefix}_0_raw.jpg',
    );
  }

  final double baseW = baked.width.toDouble();
  final double baseH = baked.height.toDouble();

  // Passada 0: Imagem natural com upscaling mínimo (1500px) + quiet-zone padding (32px).
  final _OcrPassOutput pass0 = await _runPreparedVariant(
    recognizer: recognizer,
    source: baked,
    baseWidth: baseW,
    baseHeight: baseH,
    rotation: 0,
    tempDir: tempDir,
    fileName: '${prefix}_0.jpg',
    minLongEdge: 1500,
    padPx: 32,
  );
  _FrontParseEval bestEval = _evaluateFrontCompleteness(
    pass0.text,
    pass0.lines,
    expectedDocumentType: expectedDocumentType,
    typedFullNameHint: typedFullNameHint,
  );
  if (_isFrontComplete(bestEval)) {
    return (
      text: pass0.text.trim(),
      lines: pass0.lines,
      rotation: 0,
    );
  }

  _OcrPassOutput best = await _runFrontRescuePassesAtOrientation(
    recognizer: recognizer,
    uprightImage: baked,
    rotation: 0,
    initialPass: pass0,
    initialEval: bestEval,
    tempDir: tempDir,
    prefix: prefix,
    expectedDocumentType: expectedDocumentType,
    typedFullNameHint: typedFullNameHint,
  );
  bestEval = _evaluateFrontCompleteness(
    best.text,
    best.lines,
    expectedDocumentType: expectedDocumentType,
    typedFullNameHint: typedFullNameHint,
  );
  if (_isFrontComplete(bestEval)) {
    return (
      text: best.text.trim(),
      lines: best.lines,
      rotation: best.rotation,
    );
  }

  // Passada 3 (multi-orientação 90°, 270°, 180°): dispara SEMPRE que ainda
  // faltar Nome, CPF, Cabeçalho oficial ou Data de Nascimento, ou texto curto.
  final bool needsRotationRetry = !bestEval.hasName ||
      !bestEval.hasCpf ||
      !bestEval.hasHeader ||
      !bestEval.hasAnyBirth ||
      _meaningfulCharCount(best.text) < 36;

  if (needsRotationRetry) {
    for (final int angle in const <int>[90, 270, 180]) {
      final img.Image rotated = img.copyRotate(baked, angle: angle);
      final double rotW = rotated.width.toDouble();
      final double rotH = rotated.height.toDouble();

      final _OcrPassOutput rotPass0 = await _runPreparedVariant(
        recognizer: recognizer,
        source: rotated,
        baseWidth: rotW,
        baseHeight: rotH,
        rotation: angle,
        tempDir: tempDir,
        fileName: '${prefix}_$angle.jpg',
        minLongEdge: 1500,
        padPx: 32,
      );
      _FrontParseEval rotEval = _evaluateFrontCompleteness(
        rotPass0.text,
        rotPass0.lines,
        expectedDocumentType: expectedDocumentType,
        typedFullNameHint: typedFullNameHint,
      );

      // Se a rotação mostrou sinal de documento ou ainda faltam campos críticos,
      // executa realce anti-guilloché nessa orientação também.
      _OcrPassOutput rotBest = rotPass0;
      if (!_isFrontComplete(rotEval) &&
          (_meaningfulCharCount(rotPass0.text) >= 12 || rotEval.score > 10)) {
        rotBest = await _runFrontRescuePassesAtOrientation(
          recognizer: recognizer,
          uprightImage: rotated,
          rotation: angle,
          initialPass: rotPass0,
          initialEval: rotEval,
          tempDir: tempDir,
          prefix: prefix,
          expectedDocumentType: expectedDocumentType,
          typedFullNameHint: typedFullNameHint,
        );
        rotEval = _evaluateFrontCompleteness(
          rotBest.text,
          rotBest.lines,
          expectedDocumentType: expectedDocumentType,
          typedFullNameHint: typedFullNameHint,
        );
      }

      if (rotEval.score > bestEval.score) {
        best = rotBest;
        bestEval = rotEval;
        if (_isFrontComplete(bestEval)) {
          break;
        }
      }
    }
  }

  return (
    text: best.text.trim(),
    lines: best.lines,
    rotation: best.rotation,
  );
}

Future<_OcrPassOutput> _recognizeBackSpatialMultiPass({
  required TextRecognizer recognizer,
  required Uint8List imageBytes,
  required Directory tempDir,
  required String prefix,
}) async {
  if (imageBytes.isEmpty) {
    return (text: '', lines: const <OcrTextLineBox>[], rotation: 0);
  }

  final img.Image? rawDecoded = img.decodeImage(imageBytes);
  final img.Image? baked =
      rawDecoded != null ? img.bakeOrientation(rawDecoded) : null;
  if (baked == null) {
    return _processSingleBytesSpatial(
      recognizer: recognizer,
      bytes: imageBytes,
      imageWidth: 1000.0,
      imageHeight: 1000.0,
      rotation: 0,
      tempDir: tempDir,
      fileName: '${prefix}_0_raw.jpg',
    );
  }

  final double baseW = baked.width.toDouble();
  final double baseH = baked.height.toDouble();
  _OcrPassOutput best = await _runPreparedVariant(
    recognizer: recognizer,
    source: baked,
    baseWidth: baseW,
    baseHeight: baseH,
    rotation: 0,
    tempDir: tempDir,
    fileName: '${prefix}_0.jpg',
    minLongEdge: 1500,
    padPx: 32,
  );
  int bestScore = _backOcrQualityScore(best.text);

  if (bestScore < 70 || _meaningfulCharCount(best.text) < 30) {
    final img.Image enhanced = _enhanceDocumentInkContrast(baked);
    final _OcrPassOutput enh = await _runPreparedVariant(
      recognizer: recognizer,
      source: enhanced,
      baseWidth: baseW,
      baseHeight: baseH,
      rotation: 0,
      tempDir: tempDir,
      fileName: '${prefix}_0_enh.jpg',
      minLongEdge: 1500,
      padPx: 32,
    );
    final int enhScore = _backOcrQualityScore(enh.text);
    if (enhScore > bestScore) {
      best = _mergeSameOrientationPasses(enh, best);
      bestScore = _backOcrQualityScore(best.text);
    } else if (_meaningfulCharCount(enh.text) > 16) {
      best = _mergeSameOrientationPasses(best, enh);
      bestScore = _backOcrQualityScore(best.text);
    }
  }

  if (bestScore < 55 || _meaningfulCharCount(best.text) < 28) {
    for (final int angle in const <int>[90, 270, 180]) {
      final img.Image rotated = img.copyRotate(baked, angle: angle);
      final _OcrPassOutput cand = await _runPreparedVariant(
        recognizer: recognizer,
        source: rotated,
        baseWidth: rotated.width.toDouble(),
        baseHeight: rotated.height.toDouble(),
        rotation: angle,
        tempDir: tempDir,
        fileName: '${prefix}_$angle.jpg',
        minLongEdge: 1500,
        padPx: 32,
      );
      final int candScore = _backOcrQualityScore(cand.text);
      if (candScore > bestScore) {
        best = cand;
        bestScore = candScore;
        if (bestScore >= 85) break;
      }
    }
  }

  return (
    text: best.text.trim(),
    lines: best.lines,
    rotation: best.rotation,
  );
}

int _backOcrQualityScore(String text) {
  int score = math.min(50, _meaningfulCharCount(text) ~/ 2);
  final String up = text.toUpperCase();
  if (up.contains('IDBRA') || up.contains('<<<')) score += 45;
  if (RegExp(r'\b[A-Z]{2}\d{9}\b').hasMatch(up)) score += 25; // RENACH
  if (up.contains('OBSERVA') || up.contains('VALIDA') || up.contains('DETRAN')) {
    score += 15;
  }
  if (RegExp(r'\d{3}\.?\d{3}\.?\d{3}[\-\s]?\d{2}').hasMatch(up)) score += 20;
  return score;
}

/// Realça tinta preta de campos impressos sobre o fundo verde/rosa guilloché
/// de CNHs, CINs e RGs brasileiros com:
///  1. Normalização local de iluminação em grade `16x12` (neutraliza sombras
///     do celular ou iluminação irregular sobre o documento).
///  2. Luminância ponderada (`0.34*R + 0.48*G + 0.18*B`) para suprimir o padrão
///     guilloché preservando traços pretos finos de 5pt–7pt.
///  3. Estiramento adaptativo de contraste (percentis 2%..90%) para fundo limpo.
img.Image _enhanceDocumentInkContrast(img.Image source) {
  final img.Image work = source.clone();
  final int w = work.width;
  final int h = work.height;
  if (w < 8 || h < 8) return work;

  // 1. Grade grosseira de fundo local (16x12 células) para remover sombras
  const int gridCols = 16;
  const int gridRows = 12;
  final Float64List bgGrid = Float64List(gridCols * gridRows);
  for (int gy = 0; gy < gridRows; gy++) {
    final int y0 = (gy * h) ~/ gridRows;
    final int y1 = math.max(y0 + 1, ((gy + 1) * h) ~/ gridRows);
    final int stepY = math.max(1, (y1 - y0) ~/ 8);
    for (int gx = 0; gx < gridCols; gx++) {
      final int x0 = (gx * w) ~/ gridCols;
      final int x1 = math.max(x0 + 1, ((gx + 1) * w) ~/ gridCols);
      final int stepX = math.max(1, (x1 - x0) ~/ 8);
      double maxLum = 48.0;
      double sumLum = 0.0;
      int cnt = 0;
      for (int y = y0; y < y1; y += stepY) {
        for (int x = x0; x < x1; x += stepX) {
          final p = work.getPixel(x, y);
          final double lum = (0.34 * p.r) + (0.48 * p.g) + (0.18 * p.b);
          if (lum > maxLum) maxLum = lum;
          sumLum += lum;
          cnt++;
        }
      }
      final double meanLum = cnt > 0 ? (sumLum / cnt) : maxLum;
      // Combina pico local e média para resistir a brilho especular pontual
      bgGrid[gy * gridCols + gx] = math.max(52.0, (0.72 * maxLum) + (0.28 * meanLum));
    }
  }

  // Suavização 3x3 da grade de fundo
  final Float64List smoothBg = Float64List(gridCols * gridRows);
  for (int gy = 0; gy < gridRows; gy++) {
    for (int gx = 0; gx < gridCols; gx++) {
      double acc = 0.0;
      int n = 0;
      for (int dy = -1; dy <= 1; dy++) {
        final int ny = (gy + dy).clamp(0, gridRows - 1);
        for (int dx = -1; dx <= 1; dx++) {
          final int nx = (gx + dx).clamp(0, gridCols - 1);
          acc += bgGrid[ny * gridCols + nx];
          n++;
        }
      }
      smoothBg[gy * gridCols + gx] = acc / n;
    }
  }

  double sampleLocalBg(int x, int y) {
    final double fx = ((x + 0.5) * gridCols / w) - 0.5;
    final double fy = ((y + 0.5) * gridRows / h) - 0.5;
    final int x0 = fx.floor().clamp(0, gridCols - 1);
    final int y0 = fy.floor().clamp(0, gridRows - 1);
    final int x1 = math.min(gridCols - 1, x0 + 1);
    final int y1 = math.min(gridRows - 1, y0 + 1);
    final double tx = (fx - x0).clamp(0.0, 1.0);
    final double ty = (fy - y0).clamp(0.0, 1.0);
    final double top = smoothBg[y0 * gridCols + x0] * (1.0 - tx) +
        smoothBg[y0 * gridCols + x1] * tx;
    final double bot = smoothBg[y1 * gridCols + x0] * (1.0 - tx) +
        smoothBg[y1 * gridCols + x1] * tx;
    return math.max(48.0, top * (1.0 - ty) + bot * ty);
  }

  // 2. Histograma da luminância normalizada [0..255] para estiramento adaptativo
  final List<int> hist = List<int>.filled(256, 0);
  final int step = math.max(1, (w * h) ~/ 28000);
  int samples = 0;
  for (int i = 0; i < w * h; i += step) {
    final int x = i % w;
    final int y = i ~/ w;
    final p = work.getPixel(x, y);
    final double lum = (0.34 * p.r) + (0.48 * p.g) + (0.18 * p.b);
    final double bg = sampleLocalBg(x, y);
    final int bin = ((lum / bg) * 215.0).round().clamp(0, 255);
    hist[bin]++;
    samples++;
  }

  int lo = 0;
  int hi = 235;
  final int loTarget = (samples * 0.02).round();
  final int hiTarget = (samples * 0.90).round();
  int acc = 0;
  for (int v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= loTarget) {
      lo = v;
      break;
    }
  }
  acc = 0;
  for (int v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= hiTarget) {
      hi = v;
      break;
    }
  }

  final int span = math.max(28, hi - lo);
  for (int y = 0; y < h; y++) {
    for (int x = 0; x < w; x++) {
      final p = work.getPixel(x, y);
      final double lum = (0.34 * p.r) + (0.48 * p.g) + (0.18 * p.b);
      final double bg = sampleLocalBg(x, y);
      final double normBin = ((lum / bg) * 215.0).clamp(0.0, 255.0);
      final int stretched =
          (((normBin - lo) * 255.0) / span).round().clamp(0, 255);
      work.setPixelRgb(x, y, stretched, stretched, stretched);
    }
  }
  return work;
}

Future<_OcrPassOutput> _processSingleBytesSpatial({
  required TextRecognizer recognizer,
  required Uint8List bytes,
  required double imageWidth,
  required double imageHeight,
  required int rotation,
  required Directory tempDir,
  required String fileName,
}) async {
  final File tempFile = File('${tempDir.path}${Platform.pathSeparator}$fileName');
  try {
    await tempFile.writeAsBytes(bytes, flush: true);
    final InputImage inputImage = InputImage.fromFilePath(tempFile.path);
    final RecognizedText recognized = await recognizer.processImage(inputImage);

    final List<OcrTextLineBox> lines = <OcrTextLineBox>[];
    for (final TextBlock block in recognized.blocks) {
      for (final TextLine line in block.lines) {
        final String clean = line.text.trim();
        if (clean.isEmpty) continue;
        final box = line.boundingBox;
        lines.add(
          OcrTextLineBox(
            text: clean,
            left: box.left,
            top: box.top,
            right: box.right,
            bottom: box.bottom,
            imageWidth: imageWidth,
            imageHeight: imageHeight,
          ),
        );
      }
    }

    return (
      text: recognized.text,
      lines: lines,
      rotation: rotation,
    );
  } catch (_) {
    return (text: '', lines: const <OcrTextLineBox>[], rotation: rotation);
  } finally {
    try {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (_) {}
  }
}

Future<List<String>> _scanQrCodesMultiPassSafe({
  required BarcodeScanner scanner,
  required Uint8List imageBytes,
  required Directory tempDir,
  required String prefix,
}) async {
  final List<String> pass0 = await _scanQrCodesSafe(
    scanner: scanner,
    imageBytes: imageBytes,
    tempDir: tempDir,
    prefix: '${prefix}_0',
  );
  if (pass0.isNotEmpty) return pass0;

  try {
    final img.Image? rawDecoded = img.decodeImage(imageBytes);
    if (rawDecoded == null) return const <String>[];
    final img.Image baked = img.bakeOrientation(rawDecoded);
    final int longEdge = math.max(baked.width, baked.height);
    final img.Image upscaled = longEdge < 1400
        ? img.copyResize(
            baked,
            width: baked.width >= baked.height
                ? 1600
                : (baked.width * (1600 / baked.height)).round(),
            height: baked.height > baked.width
                ? 1600
                : (baked.height * (1600 / baked.width)).round(),
            interpolation: img.Interpolation.cubic,
          )
        : baked;
    final Uint8List upBytes =
        Uint8List.fromList(img.encodeJpg(upscaled, quality: 96));
    final List<String> passUp = await _scanQrCodesSafe(
      scanner: scanner,
      imageBytes: upBytes,
      tempDir: tempDir,
      prefix: '${prefix}_up',
    );
    if (passUp.isNotEmpty) return passUp;

    final img.Image enh = _enhanceDocumentInkContrast(upscaled);
    final Uint8List enhBytes =
        Uint8List.fromList(img.encodeJpg(enh, quality: 96));
    return await _scanQrCodesSafe(
      scanner: scanner,
      imageBytes: enhBytes,
      tempDir: tempDir,
      prefix: '${prefix}_enh',
    );
  } catch (_) {
    return const <String>[];
  }
}

Future<List<String>> _scanQrCodesSafe({
  required BarcodeScanner scanner,
  required Uint8List imageBytes,
  required Directory tempDir,
  required String prefix,
}) async {
  if (imageBytes.isEmpty) return const <String>[];

  final File tempFile = File('${tempDir.path}${Platform.pathSeparator}$prefix.jpg');
  try {
    await tempFile.writeAsBytes(imageBytes, flush: true);
    final InputImage inputImage = InputImage.fromFilePath(tempFile.path);
    final List<Barcode> barcodes = await scanner.processImage(inputImage);
    final List<String> payloads = <String>[];
    for (final b in barcodes) {
      final String raw = (b.rawValue ?? b.displayValue ?? '').trim();
      if (raw.isNotEmpty) {
        payloads.add(raw);
      }
    }
    return payloads;
  } catch (_) {
    return const <String>[];
  } finally {
    try {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (_) {}
  }
}

int _meaningfulCharCount(String text) =>
    text.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ0-9]'), '').length;
