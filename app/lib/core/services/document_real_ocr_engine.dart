import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'document_ocr_and_liveness_service.dart';
import 'document_real_ocr_engine_stub.dart'
    if (dart.library.io) 'document_real_ocr_engine_mobile.dart' as platform_ocr;
import 'ocr_text_geometry.dart';

export 'ocr_text_geometry.dart';

/// Resultado bruto retornado pela leitura óptica (ML Kit on-device, override de teste ou Edge).
class RawDocumentOcrExtraction {
  const RawDocumentOcrExtraction({
    required this.frontText,
    required this.backText,
    required this.qrPayloads,
    required this.frontRotationDegrees,
    required this.backRotationDegrees,
    required this.sourceEngine,
    this.frontLines = const <OcrTextLineBox>[],
    this.backLines = const <OcrTextLineBox>[],
  });

  final String frontText;
  final String backText;
  final List<String> qrPayloads;
  final int frontRotationDegrees;
  final int backRotationDegrees;
  final String sourceEngine;
  final List<OcrTextLineBox> frontLines;
  final List<OcrTextLineBox> backLines;

  bool get hasAnyText =>
      frontText.trim().isNotEmpty ||
      backText.trim().isNotEmpty ||
      qrPayloads.isNotEmpty;
}

/// Dados estruturados extraídos de forma honesta e determinística de documentos
/// oficiais brasileiros (CNH clássica, CNH 2022+, CIN, RG e Comprovante CPF).
///
/// Nenhum campo civil (nome, CPF, data de nascimento) é inventado quando não lido do documento real.
class ParsedBrazilianDocumentOcr {
  const ParsedBrazilianDocumentOcr({
    required this.detectedDocumentType,
    required this.fullName,
    required this.cpfDigits,
    required this.documentNumber,
    required this.birthDate,
    required this.issuingAuthority,
    required this.renach,
    required this.cnhSecurityCode11,
    required this.mrzLines,
    required this.mrzChecksumValid,
    required this.mrzOrQrPresent,
    required this.qrCodeDetected,
    required this.qrCodeRawPayload,
    required this.officialHeaderDetected,
    required this.estimatedConfidence,
    required this.rawFrontText,
    required this.rawBackText,
    this.birthDateConfidence = 0.0,
    this.sourceEngine = 'mlkit_on_device',
    this.detectedRotationDegrees = 0,
    this.edgeGuidanceMessage,
  });

  final OfficialDocumentType detectedDocumentType;
  final String? fullName;
  final String? cpfDigits;
  final String? documentNumber;
  final DateTime? birthDate;
  final double birthDateConfidence;
  final String? issuingAuthority;
  final String? renach;
  final String? cnhSecurityCode11;
  final List<String> mrzLines;
  final bool mrzChecksumValid;
  final bool mrzOrQrPresent;
  final bool qrCodeDetected;
  final String? qrCodeRawPayload;
  final bool officialHeaderDetected;
  final double estimatedConfidence;
  final String rawFrontText;
  final String rawBackText;
  final String sourceEngine;
  final int detectedRotationDegrees;
  final String? edgeGuidanceMessage;

  /// `true` somente quando o OCR extraiu de fato um Nome Civil válido e um CPF válido Mod-11.
  bool get hasRequiredIdentityFields =>
      fullName != null &&
      DocumentOcrAndLivenessService.isValidCivilFullName(fullName!) &&
      cpfDigits != null &&
      DocumentOcrAndLivenessService.isValidCpfMod11(cpfDigits!);

  /// `true` quando todos os campos críticos (incluindo Data de Nascimento confiável
  /// em CNH/CIN/RG) foram lidos sem necessidade de escalonamento para Vision AI em nuvem.
  bool get hasHighConfidenceCoreFields {
    if (!hasRequiredIdentityFields) return false;
    if (detectedDocumentType == OfficialDocumentType.cpf) return true;
    return birthDate != null && birthDateConfidence >= 0.85;
  }

  /// Verifica se os códigos de segurança (MRZ/QR/RENACH/Cód. Segurança) estão íntegros.
  /// Se linhas completas de MRZ foram detectadas com dígito verificador adulterado, retorna `false`.
  bool get securityCodesIntegrityOk {
    if (mrzLines.length == 3 || mrzLines.length == 2) {
      return mrzChecksumValid;
    }
    if (mrzOrQrPresent || qrCodeDetected) {
      return true;
    }
    if (renach != null &&
        DocumentOcrAndLivenessService.isValidCnhRenach(renach!)) {
      return true;
    }
    if (cnhSecurityCode11 != null &&
        DocumentOcrAndLivenessService.isValidCnhSecurityCode11(
          cnhSecurityCode11!,
        )) {
      return true;
    }
    // RG estadual antigo e Comprovante CPF podem não conter MRZ/QR impresso.
    if (detectedDocumentType == OfficialDocumentType.rg ||
        detectedDocumentType == OfficialDocumentType.cpf) {
      return officialHeaderDetected && hasRequiredIdentityFields;
    }
    // CNH clássica/2022+ ou CIN sem QR/MRZ: ainda aceita se cabeçalho oficial + nº registro + identidade lidos.
    return officialHeaderDetected &&
        hasRequiredIdentityFields &&
        (documentNumber != null && documentNumber!.trim().length >= 5);
  }
}

/// Parser determinístico para documentos oficiais brasileiros (CNH clássica,
/// CNH 2022+, CIN, RG estadual e Comprovante CPF da Receita Federal).
class BrazilianDocumentOcrParser {
  BrazilianDocumentOcrParser._();

  static const Set<String> _ufCodes = <String>{
    'AC', 'AL', 'AM', 'AP', 'BA', 'CE', 'DF', 'ES', 'GO',
    'MA', 'MG', 'MS', 'MT', 'PA', 'PB', 'PE', 'PI', 'PR',
    'RJ', 'RN', 'RO', 'RR', 'RS', 'SC', 'SE', 'SP', 'TO',
  };

  static const Set<String> _nonNameKeywords = <String>{
    'REPUBLICA',
    'FEDERATIVA',
    'MINISTERIO',
    'INFRAESTRUTURA',
    'TRANSPORTES',
    'CIDADES',
    'FAZENDA',
    'JUSTICA',
    'CARTEIRA',
    'NACIONAL',
    'HABILITACAO',
    'IDENTIDADE',
    'SECRETARIA',
    'SEGURANCA',
    'PUBLICA',
    'POLICIA',
    'CIVIL',
    'FEDERAL',
    'INSTITUTO',
    'IDENTIFICACAO',
    'CADASTRO',
    'PESSOAS',
    'FISICAS',
    'RECEITA',
    'COMPROVANTE',
    'INSCRICAO',
    'FILIACAO',
    'OBSERVACOES',
    'ASSINATURA',
    'PORTADOR',
    'TITULAR',
    'VALIDA',
    'VALIDO',
    'TERRITORIO',
    'PROIBIDO',
    'PLASTIFICAR',
    'DETRAN',
    'SENATRAN',
    'DENATRAN',
    'CONTRAN',
    'SERPRO',
    'PERMISSAO',
    'CATEGORIA',
    'VALIDADE',
    'EMISSAO',
    'EXPEDICAO',
    'NATURALIDADE',
    'NACIONALIDADE',
    'REGISTRO',
    'GERAL',
    'ORGAO',
    'EXPEDIDOR',
    'EMISSOR',
    'CPF',
    'RENACH',
    'CODIGO',
    'DOCUMENTO',
    'NOME',
    'SOBRENOME',
    'COMPLETO',
    'COMPLETA',
    'SOCIAL',
    'ABREVIACOES',
    'DATA',
    'LOCAL',
    'PAI',
    'MAE',
    'ACC',
    'CAT',
    'HAB',
    'OBS',
    'DOC',
    'SITUACAO',
    'CADASTRAL',
    'REGULAR',
    // Cabeçalhos bilíngues/trilíngues da CNH 2022+ (Padrão Viena) e siglas de órgão/país
    'DRIVER',
    'LICENSE',
    'DRIVING',
    'LICENCE',
    'PERMISO',
    'CONDUCCION',
    'CONDUCIR',
    'TRANSITO',
    'MERCOSUL',
    'BRASILEIRO',
    'BRASILEIRA',
    'PAIS',
    'MUNICIPIO',
    'NUMERO',
    'ESPELHO',
    'SEGUNDA',
    'PRIMEIRA',
    'GOVERNO',
    'UNIAO',
    'FEDERACAO',
    'ORDEM',
    'PROGRESSO',
    'ESTADO',
    'BRA',
    'SSP',
    'PCMG',
    'SESP',
    'SDS',
    'IFP',
    'IGP',
    'ITEP',
    'SEJUSP',
    'NAME',
    'NOMBRE',
    'SURNAME',
    'GIVEN',
  };

  /// Interpreta texto OCR bruto da Frente, do Verso e eventuais payloads de QR Code.
  /// Nunca inventa Nome ou CPF quando ausentes no texto lido.
  static ParsedBrazilianDocumentOcr parse({
    required String frontText,
    required String backText,
    OfficialDocumentType? expectedDocumentType,
    List<String> qrPayloads = const <String>[],
    List<OcrTextLineBox> frontLines = const <OcrTextLineBox>[],
    List<OcrTextLineBox> backLines = const <OcrTextLineBox>[],
    String sourceEngine = 'mlkit_on_device',
    int detectedRotationDegrees = 0,
    String? typedFullNameHint,
  }) {
    final String qrCombined = qrPayloads.join('\n').trim();
    final String combined = [
      frontText.trim(),
      backText.trim(),
      qrCombined,
    ].where((s) => s.isNotEmpty).join('\n');

    final String asciiUpper = _toAsciiUpper(combined);
    final OfficialDocumentType detectedType = _detectDocumentType(
      asciiUpper: asciiUpper,
      fallback: expectedDocumentType ?? OfficialDocumentType.cnh,
    );

    // 1. Extração e validação de linhas MRZ ICAO 9303 (TD1 3x30 / TD3 2x44)
    final List<String> mrzLines = _extractMrzLines(combined);
    final bool mrzValid = mrzLines.isNotEmpty
        ? DocumentOcrAndLivenessService.validateIcaoMrzLines(mrzLines)
        : false;
    final bool hasQr = qrPayloads.isNotEmpty ||
        asciiUpper.contains('SERPRO') ||
        asciiUpper.contains('VIO-QR') ||
        asciiUpper.contains('VIO.SERPRO') ||
        asciiUpper.contains('VALIDA.GOV.BR');
    final bool hasMrzMarker =
        mrzLines.isNotEmpty || asciiUpper.contains('IDBRA') || asciiUpper.contains('<<<');

    // 2. Cabeçalho oficial brasileiro
    final bool officialHeader = _hasOfficialBrazilianHeader(
      asciiUpper: asciiUpper,
      mrzValid: mrzValid,
      hasQr: hasQr,
    );

    // 3. CPF real (validado matematicamente Mod-11 com reparo OCR e âncora 2D)
    final String? cpfDigits = _extractValidCpfMod11(
      frontText: frontText,
      backText: backText,
      qrText: qrCombined,
      frontLines: frontLines,
      backLines: backLines,
    );

    // 4. RENACH & Código de Segurança da CNH (11 dígitos)
    final String? renach = _extractRenach(asciiUpper);

    // 5. Número do documento / registro
    final String? docNumber = _extractDocumentNumber(
      combinedRaw: combined,
      asciiUpper: asciiUpper,
      docType: detectedType,
      cpfDigits: cpfDigits,
      mrzLines: mrzLines,
      frontLines: frontLines,
      backLines: backLines,
    );

    final String? cnhSecCode = _extractCnhSecurityCode(
      combinedRaw: combined,
      cpfDigits: cpfDigits,
      docNumber: docNumber,
    );

    // 6. Nome Civil Completo (5 camadas: rótulo inline -> âncora 2D -> próximas linhas -> MRZ -> zona superior CNH/CIN)
    final String? fullName = _extractCivilFullName(
      frontText: frontText,
      backText: backText,
      mrzLines: mrzLines,
      frontLines: frontLines,
      backLines: backLines,
      docType: detectedType,
      typedFullNameHint: typedFullNameHint,
    );

    // 7. Data de Nascimento (5 camadas: MRZ/QR -> Âncora Espacial 2D -> Reparo OCR -> Rótulo -> Cronologia CNH)
    final ({DateTime? date, double confidence}) birthResult =
        _extractBirthDateWithConfidence(
      frontRaw: frontText,
      combinedRaw: combined,
      mrzLines: mrzLines,
      qrPayloads: qrPayloads,
      frontLines: frontLines,
      backLines: backLines,
      docType: detectedType,
    );
    final DateTime? birthDate = birthResult.date;
    final double birthDateConfidence = birthResult.confidence;

    // 8. Órgão Emissor / UF
    final String? issuingAuthority = _extractIssuingAuthority(
      combinedRaw: combined,
      asciiUpper: asciiUpper,
      docType: detectedType,
    );

    // 9. Confiança estimada honesta baseada nos campos realmente lidos
    double confidence = 0.0;
    if (officialHeader) confidence += 20.0;
    if (fullName != null) confidence += 28.0;
    if (cpfDigits != null) confidence += 28.0;
    if (docNumber != null) confidence += 8.0;
    if (birthDate != null) confidence += 7.0;
    if (issuingAuthority != null) confidence += 4.0;
    if (mrzValid || hasQr || renach != null || cnhSecCode != null) {
      confidence += 5.0;
    }
    confidence = confidence.clamp(0.0, 99.5);

    return ParsedBrazilianDocumentOcr(
      detectedDocumentType: detectedType,
      fullName: fullName,
      cpfDigits: cpfDigits,
      documentNumber: docNumber,
      birthDate: birthDate,
      birthDateConfidence: birthDateConfidence,
      issuingAuthority: issuingAuthority,
      renach: renach,
      cnhSecurityCode11: cnhSecCode,
      mrzLines: mrzLines,
      mrzChecksumValid: mrzValid,
      mrzOrQrPresent: hasMrzMarker || hasQr,
      qrCodeDetected: hasQr,
      qrCodeRawPayload: qrPayloads.isNotEmpty ? qrPayloads.first : null,
      officialHeaderDetected: officialHeader,
      estimatedConfidence: double.parse(confidence.toStringAsFixed(1)),
      rawFrontText: frontText,
      rawBackText: backText,
      sourceEngine: sourceEngine,
      detectedRotationDegrees: detectedRotationDegrees,
    );
  }

  static String _toAsciiUpper(String raw) {
    const Map<String, String> map = <String, String>{
      'Á': 'A', 'À': 'A', 'Â': 'A', 'Ã': 'A', 'Ä': 'A',
      'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
      'Í': 'I', 'Ì': 'I', 'Î': 'I', 'Ï': 'I',
      'Ó': 'O', 'Ò': 'O', 'Ô': 'O', 'Õ': 'O', 'Ö': 'O',
      'Ú': 'U', 'Ù': 'U', 'Û': 'U', 'Ü': 'U',
      'Ç': 'C', 'Ñ': 'N',
      '\u2013': '-', '\u2014': '-', '\u2212': '-', '\u00A0': ' ',
    };
    final String upper = raw.toUpperCase();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < upper.length; i++) {
      final String ch = upper[i];
      out.write(map[ch] ?? ch);
    }
    return out.toString();
  }

  static OfficialDocumentType _detectDocumentType({
    required String asciiUpper,
    required OfficialDocumentType fallback,
  }) {
    if (asciiUpper.contains('CARTEIRA NACIONAL DE HABILITACAO') ||
        asciiUpper.contains('NACIONAL DE HABILITACAO') ||
        asciiUpper.contains('SENATRAN') ||
        asciiUpper.contains('DENATRAN') ||
        asciiUpper.contains('CONTRAN') ||
        asciiUpper.contains('RENACH') ||
        asciiUpper.contains('CAT. HAB') ||
        asciiUpper.contains('1A HABILITACAO') ||
        (asciiUpper.contains('DRIVER LICENSE') &&
            asciiUpper.contains('PERMISO DE CONDUCCION')) ||
        (asciiUpper.contains('PERMISSAO') && asciiUpper.contains('ACC'))) {
      return OfficialDocumentType.cnh;
    }
    if (asciiUpper.contains('CARTEIRA DE IDENTIDADE NACIONAL') ||
        (asciiUpper.contains('IDENTIDADE NACIONAL') &&
            asciiUpper.contains('IDBRA'))) {
      return OfficialDocumentType.cin;
    }
    if (asciiUpper.contains('CADASTRO DE PESSOAS FISICAS') ||
        asciiUpper.contains('COMPROVANTE DE INSCRICAO NO CPF') ||
        asciiUpper.contains('RECEITA FEDERAL')) {
      return OfficialDocumentType.cpf;
    }
    if (asciiUpper.contains('CARTEIRA DE IDENTIDADE') ||
        asciiUpper.contains('REGISTRO GERAL') ||
        asciiUpper.contains('SECRETARIA DE SEGURANCA') ||
        asciiUpper.contains('INSTITUTO DE IDENTIFICACAO')) {
      return OfficialDocumentType.rg;
    }
    return fallback;
  }

  static bool _hasOfficialBrazilianHeader({
    required String asciiUpper,
    required bool mrzValid,
    required bool hasQr,
  }) {
    if (mrzValid) return true;
    final String ocrRepairedUpper = asciiUpper
        .replaceAll('HABILITACA0', 'HABILITACAO')
        .replaceAll('HABILITACÃO', 'HABILITACAO')
        .replaceAll('REPUBL1CA', 'REPUBLICA')
        .replaceAll('BRAS1L', 'BRASIL');
    const List<String> markers = <String>[
      'REPUBLICA FEDERATIVA DO BRASIL',
      'FEDERATIVA DO BRASIL',
      'CARTEIRA NACIONAL DE HABILITACAO',
      'NACIONAL DE HABILITACAO',
      'CARTEIRA DE IDENTIDADE',
      'SECRETARIA DE SEGURANCA',
      'INSTITUTO DE IDENTIFICACAO',
      'POLICIA CIVIL',
      'CADASTRO DE PESSOAS FISICAS',
      'COMPROVANTE DE INSCRICAO NO CPF',
      'RECEITA FEDERAL',
      'MINISTERIO DA FAZENDA',
      'MINISTERIO DA INFRAESTRUTURA',
      'MINISTERIO DOS TRANSPORTES',
      'MINISTERIO DAS CIDADES',
      'SENATRAN',
      'DENATRAN',
      'CONTRAN',
      'DETRAN',
      'SERPRO',
      'GOV.BR',
      'REGISTRO GERAL',
      'VALIDA EM TODO O TERRITORIO NACIONAL',
      'VALIDA EM TODO',
      'TERRITORIO NACIONAL',
      'PROIBIDO PLASTIFICAR',
      'DOC. IDENTIDADE',
      'DOC IDENTIDADE',
      '1A HABILITACAO',
      'PERMISO DE CONDUCCION',
    ];
    for (final m in markers) {
      if (ocrRepairedUpper.contains(m)) return true;
    }
    if (ocrRepairedUpper.contains('DRIVER LICENSE') &&
        (ocrRepairedUpper.contains('BRASIL') ||
            ocrRepairedUpper.contains('CAT. HAB') ||
            ocrRepairedUpper.contains('CPF'))) {
      return true;
    }
    return hasQr && ocrRepairedUpper.contains('BRASIL');
  }

  static List<String> _extractMrzLines(String rawText) {
    final List<String> rawLines = rawText
        .split(RegExp(r'[\r\n]+'))
        .map(
          (l) => _toAsciiUpper(l)
              .replaceAll('«', '<<')
              .replaceAll(' ', '')
              .replaceAll(RegExp(r'[^A-Z0-9<]'), ''),
        )
        .where((l) => l.length >= 26)
        .toList(growable: false);

    // Procura 3 linhas consecutivas TD1 (30 chars, iniciando com IDBRA/I<BRA/C<BRA)
    for (int i = 0; i <= rawLines.length - 3; i++) {
      final String l1 = rawLines[i];
      final String l2 = rawLines[i + 1];
      final String l3 = rawLines[i + 2];
      if ((l1.startsWith('IDBRA') ||
              l1.startsWith('I<BRA') ||
              l1.startsWith('C<BRA')) &&
          l1.length == 30 &&
          l2.length == 30 &&
          l3.length == 30) {
        return <String>[l1, l2, l3];
      }
    }

    // Procura 2 linhas consecutivas TD3 (44 chars, passaporte)
    for (int i = 0; i <= rawLines.length - 2; i++) {
      final String l1 = rawLines[i];
      final String l2 = rawLines[i + 1];
      if (l1.startsWith('P<BRA') && l1.length == 44 && l2.length == 44) {
        return <String>[l1, l2];
      }
    }

    return const <String>[];
  }

  static String _repairNumericOcrChars(String raw) {
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final String ch = raw[i];
      out.write(switch (ch) {
        'O' || 'o' || 'Q' || 'D' => '0',
        'I' || 'l' || '|' || '!' => '1',
        'Z' || 'z' => '2',
        'S' || 's' => '5',
        'G' => '6',
        'B' => '8',
        'g' || 'q' => '9',
        _ => ch,
      });
    }
    return out.toString();
  }

  static int _countAsciiDigits(String raw) {
    int count = 0;
    for (int i = 0; i < raw.length; i++) {
      final int c = raw.codeUnitAt(i);
      if (c >= 48 && c <= 57) count++;
    }
    return count;
  }

  static String? _extractFirstValidMod11FromSnippet(
    String snippet, {
    bool allowCompact11 = false,
    int minRawDigits = 8,
  }) {
    if (snippet.trim().isEmpty) return null;

    // 1. Formato agrupado 3-3-3-2 com separadores tolerantes (., ; : - – — / espaço)
    //    e reparo conservador de confusão óptica (ex.: "119,787.236-1O", "119 787 236-10").
    final RegExp groupedRe = RegExp(
      r'(?:4\s*[dD]\s*)?(?<![0-9A-Za-z])([0-9OoQDIl|!ZzSsGBgq]{3})[\s.,;:]+([0-9OoQDIl|!ZzSsGBgq]{3})[\s.,;:]+([0-9OoQDIl|!ZzSsGBgq]{3})[\s\-–—.,;:/]+([0-9OoQDIl|!ZzSsGBgq]{2})(?![0-9A-Za-z])',
    );
    for (final m in groupedRe.allMatches(snippet)) {
      final String rawJoined =
          '${m.group(1)!}${m.group(2)!}${m.group(3)!}${m.group(4)!}';
      if (_countAsciiDigits(rawJoined) < minRawDigits) continue;
      final String repaired = _repairNumericOcrChars(rawJoined);
      if (RegExp(r'^\d{11}$').hasMatch(repaired) &&
          DocumentOcrAndLivenessService.isValidCpfMod11(repaired)) {
        return repaired;
      }
    }

    // 2. Fallback para dígitos contíguos ou parcialmente separados sem pontos completos
    if (allowCompact11) {
      final RegExp compactRe = RegExp(
        r'(?<!\d)([0-9OoQDIl|!ZzSsGBgq]{3}\.?[0-9OoQDIl|!ZzSsGBgq]{3}\.?[0-9OoQDIl|!ZzSsGBgq]{3}[\-–—\s]?[0-9OoQDIl|!ZzSsGBgq]{2})(?!\d)',
      );
      for (final m in compactRe.allMatches(snippet)) {
        final String token = m.group(1)!;
        final String stripped = token.replaceAll(RegExp(r'[\s.\-–—]'), '');
        if (stripped.length != 11 || _countAsciiDigits(stripped) < 10) continue;
        final String repaired = _repairNumericOcrChars(stripped);
        if (RegExp(r'^\d{11}$').hasMatch(repaired) &&
            DocumentOcrAndLivenessService.isValidCpfMod11(repaired)) {
          return repaired;
        }
      }
    }
    return null;
  }

  static String? _extractValidCpfMod11({
    required String frontText,
    required String backText,
    required String qrText,
    List<OcrTextLineBox> frontLines = const <OcrTextLineBox>[],
    List<OcrTextLineBox> backLines = const <OcrTextLineBox>[],
  }) {
    final List<String> sources = <String>[frontText, backText, qrText];
    final RegExp cpfLabelRe = RegExp(
      r'(?:^|\b)(?:4\s*D\s*)?C\s*\.?\s*P\s*\.?\s*F\b',
      caseSensitive: false,
    );

    // 1. Prioridade máxima: explicitamente rotulado com CPF ou 4d CPF (mesma linha ou até 2 linhas abaixo)
    for (final src in sources) {
      if (src.trim().isEmpty) continue;
      final List<String> lines = src
          .split(RegExp(r'[\r\n]+'))
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList(growable: false);
      for (int i = 0; i < lines.length; i++) {
        final String up = _toAsciiUpper(lines[i]);
        if (!cpfLabelRe.hasMatch(up)) continue;

        final String? sameLine = _extractFirstValidMod11FromSnippet(
          lines[i],
          allowCompact11: true,
        );
        if (sameLine != null) return sameLine;

        for (int off = 1; off <= 2 && (i + off) < lines.length; off++) {
          final String nextLine = lines[i + off];
          final String nextUp = _toAsciiUpper(nextLine);
          if (nextUp.contains('FILIACAO') || nextUp.contains('ASSINATURA')) {
            break;
          }
          final String? nextHit = _extractFirstValidMod11FromSnippet(
            nextLine,
            allowCompact11: true,
          );
          if (nextHit != null) return nextHit;
        }
      }
    }

    // 2. Prioridade 2: Âncora Espacial 2D (BoundingBox do ML Kit abaixo/direita de "CPF" / "4d CPF")
    final List<OcrTextLineBox> allGeoLines = <OcrTextLineBox>[
      ...frontLines,
      ...backLines,
    ];
    if (allGeoLines.isNotEmpty) {
      final List<OcrTextLineBox> cpfAnchors = allGeoLines.where((l) {
        final String up = _toAsciiUpper(l.text);
        return cpfLabelRe.hasMatch(up) || RegExp(r'^4\s*D\b').hasMatch(up);
      }).toList(growable: false);

      String? bestSpatialCpf;
      double bestSpatialDist = double.infinity;

      for (final anchor in cpfAnchors) {
        final double anchorH = math.max(anchor.normHeight, 0.018);
        for (final cand in allGeoLines) {
          final double dyBelow = cand.normTop - anchor.normBottom;
          final bool inBelowBand =
              dyBelow >= -0.35 * anchorH && dyBelow <= 3.6 * anchorH;
          final bool xAlignedBelow =
              cand.normCenterX >= anchor.normLeft - 0.14 &&
              cand.normCenterX <= anchor.normRight + 0.22;
          final double dySameLine = (cand.normCenterY - anchor.normCenterY).abs();
          final bool inRightBand =
              dySameLine <= 0.90 * anchorH &&
              cand.normLeft >= anchor.normRight - 0.03 &&
              cand.normLeft <= anchor.normRight + 0.35;
          if (!identical(cand, anchor) &&
              !((inBelowBand && xAlignedBelow) || inRightBand)) {
            continue;
          }

          final String? hit = _extractFirstValidMod11FromSnippet(
            cand.text,
            allowCompact11: true,
          );
          if (hit == null) continue;

          final double dist = identical(cand, anchor)
              ? 0.0
              : ((cand.normCenterX - anchor.normCenterX).abs() * 0.85) +
                  (math.max(0.0, inBelowBand ? dyBelow : dySameLine) * 1.4);
          if (dist < bestSpatialDist) {
            bestSpatialDist = dist;
            bestSpatialCpf = hit;
          }
        }
      }
      if (bestSpatialCpf != null) return bestSpatialCpf;
    }

    // 3. Prioridade 3: CPF formatado/agrupado `###.###.###-##` (tolerando , / espaço / – e reparo OCR)
    for (final src in sources) {
      if (src.trim().isEmpty) continue;
      final String? hit = _extractFirstValidMod11FromSnippet(
        src,
        allowCompact11: false,
      );
      if (hit != null) return hit;
    }

    // 4. Prioridade 4: qualquer sequência de 11 dígitos válida Mod-11 fora de linhas de registro/segurança
    for (final src in sources) {
      if (src.trim().isEmpty) continue;
      for (final rawLine in src.split(RegExp(r'[\r\n]+'))) {
        final String up = _toAsciiUpper(rawLine);
        if (up.contains('REGISTRO') && !up.contains('CPF')) continue;
        if (up.contains('SEGURANCA') && !up.contains('CPF')) continue;
        if (up.contains('RENACH') && !up.contains('CPF')) continue;
        final String? hit = _extractFirstValidMod11FromSnippet(
          rawLine,
          allowCompact11: true,
        );
        if (hit != null) return hit;
      }
    }

    return null;
  }

  static String? _extractRenach(String asciiUpper) {
    final RegExp renachRegex = RegExp(r'\b([A-Z]{2})[\s\-]?(\d{9})\b');
    for (final m in renachRegex.allMatches(asciiUpper)) {
      final String candidate = '${m.group(1)!}${m.group(2)!}';
      if (DocumentOcrAndLivenessService.isValidCnhRenach(candidate)) {
        return candidate;
      }
    }
    return null;
  }

  static String? _extractDocumentNumber({
    required String combinedRaw,
    required String asciiUpper,
    required OfficialDocumentType docType,
    required String? cpfDigits,
    required List<String> mrzLines,
    List<OcrTextLineBox> frontLines = const <OcrTextLineBox>[],
    List<OcrTextLineBox> backLines = const <OcrTextLineBox>[],
  }) {
    if (docType == OfficialDocumentType.cpf && cpfDigits != null) {
      return DocumentOcrAndLivenessService.formatCpf(cpfDigits);
    }

    final List<RegExp> patterns = <RegExp>[
      RegExp(
        r'(?:5\s*)?(?:N\s*[º°Oo.]?\s*REGISTRO|REGISTRO)\s*[:\-]?\s*([0-9OoIl|]{9,12})',
        caseSensitive: false,
      ),
      RegExp(
        r'(?:RG|REGISTRO\s+GERAL|DOC\.?\s*IDENTIDADE|4\s*C\s*DOC\.?\s*IDENTIDADE|CNH|DOC)\s*[:\-]?\s*([0-9][0-9A-Z.\-]{4,17})',
        caseSensitive: false,
      ),
    ];

    for (final regex in patterns) {
      for (final m in regex.allMatches(combinedRaw)) {
        final String rawCand = (m.group(1) ?? '').trim();
        final String cand = RegExp(r'^[0-9OoIl|]{9,12}$').hasMatch(rawCand)
            ? _repairNumericOcrChars(rawCand)
            : rawCand;
        final String digits = DocumentOcrAndLivenessService.digitsOnly(cand);
        if (cand.length >= 5 &&
            digits.length >= 5 &&
            (cpfDigits == null || digits != cpfDigits)) {
          return cand;
        }
      }
    }

    // Busca espacial 2D abaixo de "5 Nº REGISTRO" / "DOC. IDENTIDADE"
    final List<OcrTextLineBox> allGeo = <OcrTextLineBox>[
      ...frontLines,
      ...backLines,
    ];
    for (final anchor in allGeo) {
      final String up = _toAsciiUpper(anchor.text);
      if (!(up.contains('REGISTRO') ||
          up.contains('DOC. IDENTIDADE') ||
          up.contains('DOC IDENTIDADE'))) {
        continue;
      }
      final double anchorH = math.max(anchor.normHeight, 0.018);
      for (final cand in allGeo) {
        if (identical(cand, anchor)) continue;
        final double dy = cand.normTop - anchor.normBottom;
        if (dy < -0.3 * anchorH || dy > 3.2 * anchorH) continue;
        if (cand.normCenterX < anchor.normLeft - 0.14 ||
            cand.normCenterX > anchor.normRight + 0.25) {
          continue;
        }
        final RegExpMatch? nm =
            RegExp(r'\b([0-9A-Z]{0,3}[0-9][0-9A-Z.\-]{4,16})\b')
                .firstMatch(cand.text.trim());
        if (nm != null) {
          final String val = nm.group(1)!;
          final String d = DocumentOcrAndLivenessService.digitsOnly(val);
          if (d.length >= 5 && (cpfDigits == null || d != cpfDigits)) {
            return val;
          }
        }
      }
    }

    // Checa até 2 linhas seguintes após rótulo "Nº REGISTRO" ou "REGISTRO GERAL"
    final List<String> lines = combinedRaw
        .split(RegExp(r'[\r\n]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);
    for (int i = 0; i < lines.length - 1; i++) {
      final String up = _toAsciiUpper(lines[i]);
      if (up.contains('REGISTRO') ||
          up == 'RG' ||
          up.contains('DOC. IDENTIDADE') ||
          up.contains('DOC IDENTIDADE')) {
        for (int off = 1; off <= 2 && (i + off) < lines.length; off++) {
          final RegExpMatch? numMatch = RegExp(
            r'\b([0-9][0-9A-Z.\-]{4,16})\b',
          ).firstMatch(lines[i + off]);
          if (numMatch != null) {
            final String cand = numMatch.group(1)!;
            final String d = DocumentOcrAndLivenessService.digitsOnly(cand);
            if (d.length >= 5 && (cpfDigits == null || d != cpfDigits)) {
              return cand;
            }
          }
        }
      }
    }

    // Fallback via MRZ TD1 linha 1 (pos 5..14)
    if (mrzLines.length == 3 && mrzLines[0].length == 30) {
      final String mrzDoc = mrzLines[0].substring(5, 14).replaceAll('<', '').trim();
      if (mrzDoc.length >= 5) return mrzDoc;
    }

    // Na CIN, o número oficial de identificação nacional é o próprio CPF
    if (docType == OfficialDocumentType.cin && cpfDigits != null) {
      return DocumentOcrAndLivenessService.formatCpf(cpfDigits);
    }

    return null;
  }

  static String? _extractCnhSecurityCode({
    required String combinedRaw,
    required String? cpfDigits,
    required String? docNumber,
  }) {
    final String docDigits =
        docNumber != null ? DocumentOcrAndLivenessService.digitsOnly(docNumber) : '';
    final RegExp labeled = RegExp(
      r'(?:SEGURAN[CÇ]A|C[ÓO]D(?:IGO)?\.?\s*(?:DE\s*)?SEG)\s*[:\-]?\s*(\d{11})',
      caseSensitive: false,
    );
    final RegExpMatch? m = labeled.firstMatch(combinedRaw);
    if (m != null) {
      final String cand = m.group(1)!;
      if (cand != cpfDigits &&
          cand != docDigits &&
          DocumentOcrAndLivenessService.isValidCnhSecurityCode11(cand)) {
        return cand;
      }
    }
    return null;
  }

  static bool _isNameLabelLine(String upperAscii) {
    if (upperAscii.contains('PAI') ||
        upperAscii.contains('MAE') ||
        upperAscii.contains('SOCIAL') ||
        upperAscii.contains('EMPRESA')) {
      return false;
    }
    final String normalized = upperAscii
        .replaceAll('N0ME', 'NOME')
        .replaceAll('MOME', 'NOME')
        .replaceAll('NOMF', 'NOME')
        .replaceAll('SOBREN0ME', 'SOBRENOME')
        .replaceAll('SOBRENOMF', 'SOBRENOME');
    return RegExp(
      r'^(?:(?:2\s*[E&/\-]?\s*1|1\s*[E&/\-]?\s*2|2)\s*[\.\-\s]*)?NOME(?:\s+E\s+SOBRENOME|\s+COMPLETO|\s+CIVIL)?(?:\s*[/|]\s*(?:FULL\s+)?(?:NAME|NOMBRE|NOME))?(?:\s+BRA)?\s*[:\-]?$',
    ).hasMatch(normalized.trim());
  }

  /// Detecta rótulos de Data/Local de Nascimento sem rejeitar cidadãos cujo
  /// sobrenome civil seja "NASCIMENTO" ou "DO NASCIMENTO".
  static bool _isBirthLabelBoundary(String upperAscii) {
    final String t = upperAscii.trim();
    if (t == 'NASCIMENTO' || t == 'NASCIMENTO:') return true;
    if (!t.contains('NASCIMENTO')) return false;
    return RegExp(
          r'\b(DATA|DT|LOCAL|UF|MUNICIPIO|PAIS|NATURALIDADE|NASC)\b',
        ).hasMatch(t) ||
        RegExp(r'^3\s*[\.\-\s]').hasMatch(t) ||
        t.contains(':');
  }

  static bool _isFieldSectionBoundary(String upperAscii) {
    return upperAscii.contains('CPF') ||
        upperAscii.contains('FILIACAO') ||
        upperAscii.contains('DATA NASC') ||
        _isBirthLabelBoundary(upperAscii) ||
        upperAscii.contains('3 DATA') ||
        upperAscii.contains('4A ') ||
        upperAscii.contains('4B ') ||
        upperAscii.contains('4C ') ||
        upperAscii.contains('4D ') ||
        upperAscii.contains('DOC. IDENTIDADE') ||
        upperAscii.contains('DOC IDENTIDADE') ||
        upperAscii.contains('REGISTRO') ||
        upperAscii.contains('VALIDADE') ||
        upperAscii.contains('EMISSAO') ||
        upperAscii.contains('CATEGORIA') ||
        upperAscii.contains('ASSINATURA') ||
        upperAscii.contains('OBSERVACOES');
  }

  static bool _isNonNameHeaderOrNoiseLine(String upperAscii) {
    return upperAscii == 'BRA' ||
        upperAscii == '1' ||
        upperAscii == '2' ||
        upperAscii.contains('DRIVER LICENSE') ||
        upperAscii.contains('PERMISO DE CONDUCCION') ||
        upperAscii.contains('PROIBIDO PLASTIFICAR') ||
        upperAscii.contains('VALIDA EM TODO') ||
        upperAscii.contains('TERRITORIO NACIONAL') ||
        upperAscii.contains('CARTEIRA NACIONAL') ||
        upperAscii.contains('REPUBLICA FEDERATIVA') ||
        upperAscii.contains('MINISTERIO') ||
        upperAscii.contains('SENATRAN') ||
        upperAscii.contains('DENATRAN') ||
        upperAscii.contains('CONTRAN');
  }

  static bool _looksLikeCityUfOrDateLine(String rawLine) {
    final String up = _toAsciiUpper(rawLine).trim();
    if (up.isEmpty) return false;
    if (RegExp(r'\d').hasMatch(up)) return true;
    if (up.contains('/')) return true;
    final RegExp trailingUf = RegExp(r'(?:,|/|-|\s)\s*([A-Z]{2})$');
    final RegExpMatch? m = trailingUf.firstMatch(up);
    if (m != null && _ufCodes.contains(m.group(1)!)) {
      return true;
    }
    return false;
  }

  static String? _tryExtendWrappedName(String baseClean, List<String> lines, int nextIdx) {
    if (nextIdx >= lines.length) return baseClean;
    final String rawNext = lines[nextIdx].trim();
    if (rawNext.isEmpty || _looksLikeCityUfOrDateLine(rawNext)) return baseClean;
    final String nextUp = _toAsciiUpper(rawNext);
    if (_isFieldSectionBoundary(nextUp) ||
        _isNonNameHeaderOrNoiseLine(nextUp) ||
        _isNameLabelLine(nextUp)) {
      return baseClean;
    }
    final String nextClean = _cleanNameCandidate(rawNext);
    if (nextClean.length < 3 || _containsNonNameKeyword(nextClean)) {
      return baseClean;
    }
    final List<String> nextWords = nextClean
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    if (nextWords.isEmpty || nextWords.length > 4) return baseClean;
    final String combined = '$baseClean $nextClean'.trim();
    return _isPlausibleCivilName(combined) ? combined : baseClean;
  }

  static String? _extractCivilFullName({
    required String frontText,
    required String backText,
    required List<String> mrzLines,
    List<OcrTextLineBox> frontLines = const <OcrTextLineBox>[],
    List<OcrTextLineBox> backLines = const <OcrTextLineBox>[],
    OfficialDocumentType docType = OfficialDocumentType.cnh,
    String? typedFullNameHint,
  }) {
    final List<String> sources = <String>[frontText, backText];

    // 1. Mesma linha: com ou sem ":" / "-" (ex.: "NOME: FULANO DE TAL",
    //    "NOME FULANO DE TAL", "2 e 1 NOME E SOBRENOME LUCAS FERREIRA DE ALMEIDA")
    final RegExp sameLineColon = RegExp(
      r'(?:^|\n)[ \t]*(?:(?:2[ \t]*[E&/\-]?[ \t]*1|1[ \t]*[E&/\-]?[ \t]*2)[ \t]*[\.\-]?[ \t]*)?(?:[NM][O0]M[EF])(?:[ \t]+E[ \t]+SOBREN[O0]M[EF]|[ \t]+COMPLETO|[ \t]+CIVIL)?(?:[ \t]*[/|][ \t]*(?:NAME|NOMBRE|NOME))?[ \t]*[:\-][ \t]*([^\r\n]{5,80})',
      caseSensitive: false,
    );
    final RegExp sameLineSpace = RegExp(
      r"(?:^|\n)[ \t]*(?:(?:2[ \t]*[E&/\-]?[ \t]*1|1[ \t]*[E&/\-]?[ \t]*2)[ \t]*[\.\-]?[ \t]*)?(?:[NM][O0]M[EF])(?:[ \t]+E[ \t]+SOBREN[O0]M[EF]|[ \t]+COMPLETO|[ \t]+CIVIL)(?:[ \t]*[/|][ \t]*(?:NAME|NOMBRE|NOME))?[ \t]+([A-ZÀ-Ÿa-zà-ÿ][A-ZÀ-Ÿa-zà-ÿ \t']{4,80})(?=\r?$|\n)",
      caseSensitive: false,
    );
    final RegExp plainNomeSpace = RegExp(
      r'(?:^|\n)[ \t]*(?:(?:2[ \t]*[E&/\-]?[ \t]*1|1[ \t]*[E&/\-]?[ \t]*2)[ \t]*[\.\-]?[ \t]*)?(?:[NM][O0]M[EF])[ \t]+([A-ZÀ-Ÿ]{2,}(?:[ \t]+[A-ZÀ-Ÿ]{2,}){1,7})[ \t]*(?=\r?$|\n)',
    );
    for (final src in sources) {
      for (final re in <RegExp>[sameLineColon, sameLineSpace, plainNomeSpace]) {
        for (final m in re.allMatches(src)) {
          final String matchLine = _toAsciiUpper(m.group(0) ?? '');
          if (matchLine.contains('PAI') ||
              matchLine.contains('MAE') ||
              matchLine.contains('SOCIAL')) {
            continue;
          }
          final String rawGrp = m.group(1) ?? '';
          if (RegExp(r'\d').hasMatch(rawGrp)) continue;
          final String cand = _cleanNameCandidate(rawGrp);
          if (_isPlausibleCivilName(cand)) {
            return cand;
          }
        }
      }
    }

    // 2. Âncora Espacial 2D (frontLines / backLines): encontra o valor logo abaixo
    //    ou à direita da caixa do rótulo "NOME" / "2 e 1 NOME E SOBRENOME"
    for (final geoLines in <List<OcrTextLineBox>>[frontLines, backLines]) {
      if (geoLines.isEmpty) continue;
      final List<OcrTextLineBox> anchors = geoLines
          .where((l) => _isNameLabelLine(_toAsciiUpper(l.text)))
          .toList(growable: false);
      if (anchors.isEmpty) continue;

      final List<OcrTextLineBox> sorted = List<OcrTextLineBox>.from(geoLines)
        ..sort((a, b) => a.normTop.compareTo(b.normTop));

      for (final anchor in anchors) {
        final double anchorH = math.max(anchor.normHeight, 0.018);
        OcrTextLineBox? bestBox;
        double bestDist = double.infinity;

        for (final cand in sorted) {
          if (identical(cand, anchor)) continue;
          if (_looksLikeCityUfOrDateLine(cand.text)) continue;
          final String up = _toAsciiUpper(cand.text);
          if (_isFieldSectionBoundary(up) ||
              _isNonNameHeaderOrNoiseLine(up) ||
              _isNameLabelLine(up)) {
            continue;
          }
          final String clean = _cleanNameCandidate(cand.text);
          if (!_isPlausibleCivilName(clean)) continue;

          final double dyBelow = cand.normTop - anchor.normBottom;
          final bool inBelow =
              dyBelow >= -0.35 * anchorH && dyBelow <= 3.8 * anchorH;
          final bool xAligned =
              cand.normLeft <= anchor.normRight + 0.35 &&
              cand.normRight >= anchor.normLeft - 0.15;
          final double dySame = (cand.normCenterY - anchor.normCenterY).abs();
          final bool inRight =
              dySame <= 0.90 * anchorH &&
              cand.normLeft >= anchor.normRight - 0.03;
          if (!((inBelow && xAligned) || inRight)) continue;

          final double dist = inBelow
              ? (math.max(0.0, dyBelow) * 1.4) +
                  ((cand.normLeft - anchor.normLeft).abs() * 0.5)
              : (dySame + (cand.normLeft - anchor.normRight).abs());
          if (dist < bestDist) {
            bestDist = dist;
            bestBox = cand;
          }
        }

        if (bestBox != null) {
          String resolved = _cleanNameCandidate(bestBox.text);
          // Verifica possível 2ª linha de sobrenome quebrado logo abaixo
          for (final next in sorted) {
            if (identical(next, bestBox)) continue;
            final double dyNext = next.normTop - bestBox.normBottom;
            final double boxH = math.max(bestBox.normHeight, 0.016);
            if (dyNext >= -0.2 * boxH &&
                dyNext <= 1.6 * boxH &&
                (next.normLeft - bestBox.normLeft).abs() <= 0.16 &&
                !_looksLikeCityUfOrDateLine(next.text)) {
              final String nextUp = _toAsciiUpper(next.text);
              if (!_isFieldSectionBoundary(nextUp) &&
                  !_isNonNameHeaderOrNoiseLine(nextUp) &&
                  !_isNameLabelLine(nextUp)) {
                final String nextClean = _cleanNameCandidate(next.text);
                if (nextClean.length >= 3 && !_containsNonNameKeyword(nextClean)) {
                  final String combined = '$resolved $nextClean'.trim();
                  if (_isPlausibleCivilName(combined)) {
                    resolved = combined;
                  }
                }
              }
              break;
            }
          }
          return resolved;
        }
      }
    }

    // 3. Próximas 1..3 linhas após rótulo "NOME" / "2 e 1 NOME E SOBRENOME"
    for (final src in sources) {
      final List<String> lines = src
          .split(RegExp(r'[\r\n]+'))
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList(growable: false);

      String? cnh2022Surname;
      String? cnh2022Given;

      for (int i = 0; i < lines.length; i++) {
        final String up = _toAsciiUpper(lines[i]);

        // CNH 2022+ campos separados "1 SOBRENOME" e "2 NOME"
        if (RegExp(r'^1\s*\.?\s*SOBRENOME\b').hasMatch(up) && i + 1 < lines.length) {
          final String s = _cleanNameCandidate(lines[i + 1]);
          if (s.length >= 2 && !_containsNonNameKeyword(s)) {
            cnh2022Surname = s;
          }
        }
        if (RegExp(r'^2\s*\.?\s*NOME\b').hasMatch(up) &&
            !up.contains('SOBRENOME') &&
            i + 1 < lines.length) {
          final String g = _cleanNameCandidate(lines[i + 1]);
          if (g.length >= 2 && !_containsNonNameKeyword(g)) {
            cnh2022Given = g;
          }
        }

        if (_isNameLabelLine(up)) {
          for (int off = 1; off <= 3 && (i + off) < lines.length; off++) {
            final String nextRaw = lines[i + off];
            final String nextUp = _toAsciiUpper(nextRaw);
            if (_isFieldSectionBoundary(nextUp)) break;
            if (_isNonNameHeaderOrNoiseLine(nextUp) ||
                _isNameLabelLine(nextUp) ||
                _looksLikeCityUfOrDateLine(nextRaw)) {
              continue;
            }
            final String cand = _cleanNameCandidate(nextRaw);
            if (_isPlausibleCivilName(cand)) {
              return _tryExtendWrappedName(cand, lines, i + off + 1);
            }
          }
        }
      }

      if (cnh2022Given != null && cnh2022Surname != null) {
        final String merged = '$cnh2022Given $cnh2022Surname'.trim();
        if (_isPlausibleCivilName(merged)) {
          return merged;
        }
      }
    }

    // 4. Fallback via MRZ TD1 linha 3 ("CLAUDIANO<<WAGNER<OLIVEIRA<<<<")
    if (mrzLines.length == 3 && mrzLines[2].contains('<<')) {
      final List<String> parts = mrzLines[2].split('<<');
      if (parts.length >= 2) {
        final String surname = parts[0].replaceAll('<', ' ').trim();
        final String given = parts[1].replaceAll('<', ' ').trim();
        final String reconstructed =
            '$given $surname'.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (_isPlausibleCivilName(reconstructed)) {
          return reconstructed;
        }
      }
    }

    // 5. Fallback Estrutural da Zona Superior (CNH / CIN / RG):
    //    Quando o rótulo minúsculo "2 e 1 NOME E SOBRENOME" ou "NOME" foi omitido
    //    ou corrompido pelo OCR sobre o fundo guilloché, mas o cabeçalho oficial
    //    está presente e o nome impresso em CAIXA ALTA aparece na metade superior
    //    (sempre ACIMA de FILIAÇÃO/PAI/MÃE, sem dígitos e sem palavras-chave).
    if (docType != OfficialDocumentType.cpf && frontText.trim().isNotEmpty) {
      final String frontUpper = _toAsciiUpper(frontText);
      final bool hasFrontHeader = _hasOfficialBrazilianHeader(
        asciiUpper: frontUpper,
        mrzValid: false,
        hasQr: false,
      );
      if (hasFrontHeader) {
        final List<String> orderedFrontLines = frontLines.isNotEmpty
            ? (List<OcrTextLineBox>.from(frontLines)
                  ..sort((a, b) => a.normTop.compareTo(b.normTop)))
                .where((l) => l.normTop <= 0.60)
                .map((l) => l.text.trim())
                .where((t) => t.isNotEmpty)
                .toList(growable: false)
            : frontText
                .split(RegExp(r'[\r\n]+'))
                .map((l) => l.trim())
                .where((l) => l.isNotEmpty)
                .toList(growable: false);

        final List<String> upperZoneCandidates = <String>[];
        bool seenHeader = false;
        bool prevWasNonNamePlaceLabel = false;

        for (int idx = 0; idx < orderedFrontLines.length; idx++) {
          final String rawLine = orderedFrontLines[idx];
          final String up = _toAsciiUpper(rawLine);
          if (up.contains('FILIACAO') ||
              up.startsWith('PAI') ||
              up.startsWith('MAE') ||
              up.contains('OBSERVACOES') ||
              up.contains('ASSINATURA')) {
            break;
          }
          // Na CNH/CIN/RG o nome civil fica sempre acima de CPF / Data de Nascimento
          if (upperZoneCandidates.isNotEmpty &&
              (up.contains('CPF') ||
                  up.contains('DATA NASC') ||
                  up.contains('4A ') ||
                  up.contains('4D '))) {
            break;
          }
          if (_isNonNameHeaderOrNoiseLine(up) ||
              up.contains('IDENTIDADE') ||
              up.contains('HABILITACAO')) {
            seenHeader = true;
            prevWasNonNamePlaceLabel = false;
            continue;
          }
          if (up.contains('LOCAL') ||
              up.contains('NATURALIDADE') ||
              up.contains('ORGAO') ||
              up.contains('EMISSOR') ||
              up.contains('EXPEDIDOR') ||
              up.contains('DOC.')) {
            prevWasNonNamePlaceLabel = true;
            continue;
          }
          if (prevWasNonNamePlaceLabel) {
            prevWasNonNamePlaceLabel = false;
            continue;
          }
          if (!seenHeader) continue;
          if (_looksLikeCityUfOrDateLine(rawLine)) continue;
          if (_isFieldSectionBoundary(up)) continue;

          // Exige formato civil impresso (palavras iniciadas em maiúscula no texto bruto).
          final int titleOrUpperWords = RegExp(r'\b[A-ZÀ-Ÿ][A-Za-zÀ-ÿ]{1,}\b')
              .allMatches(rawLine)
              .length;
          if (titleOrUpperWords < 1) continue;

          final String cand = _cleanNameCandidate(rawLine);
          if (cand.isEmpty || _containsNonNameKeyword(cand)) continue;

          if (_isPlausibleCivilName(cand)) {
            final String extended =
                _tryExtendWrappedName(cand, orderedFrontLines, idx + 1) ?? cand;
            upperZoneCandidates.add(extended);
          } else if (titleOrUpperWords == 1 && idx + 1 < orderedFrontLines.length) {
            final String? mergedWrap =
                _tryExtendWrappedName(cand, orderedFrontLines, idx + 1);
            if (mergedWrap != null && mergedWrap != cand) {
              upperZoneCandidates.add(mergedWrap);
            }
          }
        }

        if (upperZoneCandidates.isNotEmpty) {
          if (typedFullNameHint != null && typedFullNameHint.trim().isNotEmpty) {
            String? bestHintMatch;
            double bestHintScore = 0.0;
            for (final c in upperZoneCandidates) {
              final double sim =
                  DocumentOcrAndLivenessService.computeCivilNameCompatibility(
                typedFullNameHint,
                c,
              );
              if (sim >= 0.80 && sim > bestHintScore) {
                bestHintScore = sim;
                bestHintMatch = c;
              }
            }
            if (bestHintMatch != null) return bestHintMatch;
          }
          return upperZoneCandidates.first;
        }
      }
    }

    return null;
  }

  static String _cleanNameCandidate(String raw) {
    final String firstLine = raw.split(RegExp(r'[\r\n]')).first;
    String stripped = firstLine
        .replaceAll(RegExp(r"[^A-Za-zÀ-ÿ\s']"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .toUpperCase();
    // Remove badge "BRA" da CNH 2022 caso colada no final da linha do nome
    if (stripped.endsWith(' BRA') && stripped.split(' ').length >= 3) {
      stripped = stripped.substring(0, stripped.length - 4).trim();
    }
    return stripped;
  }

  static bool _containsNonNameKeyword(String cleanUpper) {
    final List<String> tokens = _toAsciiUpper(cleanUpper)
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    if (tokens.isEmpty) return true;
    final Set<String> tokenSet = tokens.toSet();

    for (final t in tokens) {
      if (_nonNameKeywords.contains(t)) return true;
    }

    // "NASCIMENTO" e "BRASIL" são sobrenomes brasileiros reais, mas rejeitamos
    // quando compõem rótulos/cabeçalhos ("DATA NASCIMENTO", "REPUBLICA ... BRASIL").
    if (tokenSet.contains('NASCIMENTO')) {
      const Set<String> birthLabelCtx = <String>{
        'DATA', 'DT', 'LOCAL', 'UF', 'MUNICIPIO', 'PAIS', 'NATURALIDADE',
      };
      if (tokens.any(birthLabelCtx.contains) || tokens.length < 2) {
        return true;
      }
    }
    if (tokenSet.contains('BRASIL')) {
      const Set<String> headerBrasilCtx = <String>{
        'REPUBLICA', 'FEDERATIVA', 'GOVERNO', 'RECEITA', 'MINISTERIO',
        'CARTEIRA', 'IDENTIDADE', 'TERRITORIO', 'ORDEM', 'PROGRESSO', 'BANCO',
      };
      if (tokens.any(headerBrasilCtx.contains) || tokens.length < 2) {
        return true;
      }
    }
    return false;
  }

  static bool _isPlausibleCivilName(String cleanUpper) {
    if (!DocumentOcrAndLivenessService.isValidCivilFullName(cleanUpper)) {
      return false;
    }
    if (RegExp(r'\d').hasMatch(cleanUpper)) return false;
    if (_containsNonNameKeyword(cleanUpper)) return false;
    final List<String> words = cleanUpper
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    if (words.length < 2 || words.length > 8) return false;
    const Set<String> stop = <String>{'DE', 'DA', 'DO', 'DOS', 'DAS', 'E'};
    final int meaningful = words.where((w) => !stop.contains(w) && w.length >= 2).length;
    return meaningful >= 2;
  }

  /// Extração cirúrgica de Data de Nascimento em 5 prioridades com score de confiança:
  ///  1. MRZ ICAO 9303 TD1 (linha 2 com dígito verificador) ou payload estruturado de QR Code;
  ///  2. Âncora Espacial 2D (`frontLines` / `backLines` com `OcrTextLineBox`) — resolve o layout
  ///     tabular da CNH Clássica (`CPF` à esquerda, `DATA NASCIMENTO` à direita) e CNH 2022
  ///     (Campo `3 DATA, LOCAL E UF DE NASCIMENTO`) sem confundir com Emissão/Validade/1ª Hab.;
  ///  3. Reparo conservador de confusão óptica OCR (`O↔0`, `I/l↔1`, `S↔5`, `B↔8`, `Z↔2`, espaços);
  ///  4. Rótulo textual com janela tolerante (excluindo rótulos de validade/emissão/1ª hab.);
  ///  5. Desambiguação cronológica forense da CNH ($D_{\text{nasc}} \le D_{\text{1hab}} - 17.5\text{a} < D_{\text{val}}$).
  static ({DateTime? date, double confidence}) _extractBirthDateWithConfidence({
    required String frontRaw,
    required String combinedRaw,
    required List<String> mrzLines,
    required List<String> qrPayloads,
    required List<OcrTextLineBox> frontLines,
    required List<OcrTextLineBox> backLines,
    required OfficialDocumentType docType,
  }) {
    final int currentYear = DateTime.now().year;
    final int minAgeYears = docType == OfficialDocumentType.cnh ? 17 : 10;

    DateTime? parsePlausibleBirthDate(int? d, int? m, int? y) {
      if (d == null || m == null || y == null) return null;
      if (y < 1915 || y > currentYear - minAgeYears) return null;
      if (m < 1 || m > 12 || d < 1 || d > 31) return null;
      try {
        final DateTime dt = DateTime.utc(y, m, d);
        if (dt.year == y && dt.month == m && dt.day == d) return dt;
      } catch (_) {}
      return null;
    }

    // Repara confusão clássica de OCR dentro de tokens numéricos de data.
    String repairDateDigits(String raw) {
      final StringBuffer out = StringBuffer();
      for (int i = 0; i < raw.length; i++) {
        final String ch = raw[i];
        out.write(switch (ch) {
          'O' || 'o' || 'Q' || 'D' => '0',
          'I' || 'l' || '|' || '!' => '1',
          'Z' || 'z' => '2',
          'S' || 's' => '5',
          'B' => '8',
          'g' || 'q' => '9',
          _ => ch,
        });
      }
      return out.toString();
    }

    List<DateTime> extractAllValidDatesInText(
      String text, {
      required bool restrictToBirthAge,
    }) {
      final List<DateTime> found = <DateTime>[];

      void tryAddDate(int? d, int? mo, int? y) {
        if (d == null || mo == null || y == null) return;
        if (mo < 1 || mo > 12 || d < 1 || d > 31) return;
        if (y < 1915 || y > currentYear + 20) return;
        if (restrictToBirthAge && y > currentYear - minAgeYears) return;
        try {
          final dt = DateTime.utc(y, mo, d);
          if (dt.year == y && dt.month == mo && dt.day == d && !found.contains(dt)) {
            found.add(dt);
          }
        } catch (_) {}
      }

      // 1. Formato brasileiro padrão DD/MM/AAAA (tolerando letras coladas como
      // "03/01/1995POCOS DE CALDAS/MG" ou confusão óptica O↔0 / I↔1 / S↔5).
      final RegExp sepRe = RegExp(
        r'(?<!\d)([0-9OoQDIl|!ZzSsBgq]{2})[/.\-\s]+([0-9OoQDIl|!ZzSsBgq]{2})[/.\-\s]+([0-9OoQDIl|!ZzSsBgq]{4})(?!\d)',
      );
      for (final m in sepRe.allMatches(text)) {
        tryAddDate(
          int.tryParse(repairDateDigits(m.group(1)!)),
          int.tryParse(repairDateDigits(m.group(2)!)),
          int.tryParse(repairDateDigits(m.group(3)!)),
        );
      }

      // 2. Recuperação de barra '/' lida como '1', 'I', 'l' ou '|' sobre fundo
      // guilloché (ex.: "03101/1995", "03/0111995", "0310111995", "03l01/1995").
      if (found.isEmpty) {
        final RegExp slashConfusedRe = RegExp(
          r'(?<!\d)([0-3][0-9])[/.\-1Il|]([01][0-9])[/.\-1Il|]((?:19|20)\d{2})(?!\d)',
        );
        for (final m in slashConfusedRe.allMatches(text)) {
          tryAddDate(
            int.tryParse(m.group(1)!),
            int.tryParse(m.group(2)!),
            int.tryParse(m.group(3)!),
          );
        }
      }

      // 3. Formato ISO AAAA-MM-DD (presente em QR / CIN / campos digitais).
      if (found.isEmpty) {
        final RegExp isoRe = RegExp(r'(?<!\d)((?:19|20)\d{2})[/.\-](\d{2})[/.\-](\d{2})(?!\d)');
        for (final m in isoRe.allMatches(text)) {
          tryAddDate(
            int.tryParse(m.group(3)!),
            int.tryParse(m.group(2)!),
            int.tryParse(m.group(1)!),
          );
        }
      }

      // 4. Número do campo "3" da CNH 2022 colado à data (ex.: "303/01/1995").
      if (found.isEmpty) {
        final RegExp cnhField3GluedRe = RegExp(
          r'(?<!\d)3([0-3][0-9])[/.\-]([01][0-9])[/.\-]((?:19|20)\d{2})(?!\d)',
        );
        for (final m in cnhField3GluedRe.allMatches(text)) {
          tryAddDate(
            int.tryParse(m.group(1)!),
            int.tryParse(m.group(2)!),
            int.tryParse(m.group(3)!),
          );
        }
      }

      // 5. Fallback para barras fundidas ao fundo guilloché (8 dígitos colados: DDMMAAAA)
      if (found.isEmpty) {
        final RegExp compactRe = RegExp(r'(?<!\d)(\d{2})(\d{2})((?:19|20)\d{2})(?!\d)');
        for (final m in compactRe.allMatches(text)) {
          tryAddDate(
            int.tryParse(m.group(1)!),
            int.tryParse(m.group(2)!),
            int.tryParse(m.group(3)!),
          );
        }
      }
      return found;
    }

    bool isBirthAnchorLabel(String upperAscii) {
      if (upperAscii.contains('DATA NASCIMENTO') ||
          upperAscii.contains('DATA DE NASCIMENTO') ||
          upperAscii.contains('DATA NASC') ||
          upperAscii.contains('DT NASC') ||
          upperAscii.contains('DT. NASC') ||
          upperAscii.contains('LOCAL E UF DE NASC')) {
        return true;
      }
      // CNH 2022 Padrão Viena: Campo "3 DATA, LOCAL E UF DE NASCIMENTO"
      if (RegExp(r'\b3\s*\.?\s*DATA\b').hasMatch(upperAscii) ||
          upperAscii.contains('DATA, LOCAL') ||
          (upperAscii.contains('NASCIMENTO') &&
              !upperAscii.contains('MUNICIPIO DE NASCIMENTO'))) {
        return true;
      }
      return false;
    }

    bool isNonBirthDateLabel(String upperAscii) {
      return upperAscii.contains('VALIDADE') ||
          upperAscii.contains('4B') ||
          upperAscii.contains('EMISSAO') ||
          upperAscii.contains('4A') ||
          upperAscii.contains('EXPEDICAO') ||
          upperAscii.contains('VENCIMENTO') ||
          upperAscii.contains('1A HAB') ||
          upperAscii.contains('1ª HAB') ||
          upperAscii.contains('PRIMEIRA HAB') ||
          upperAscii.contains('PRIMEIRA');
    }

    // -------------------------------------------------------------------------
    // PRIORIDADE 1: MRZ TD1 linha 2 com check digit validado / QR estruturado
    // -------------------------------------------------------------------------
    if (mrzLines.length == 3 && mrzLines[1].length >= 7) {
      final String yymmdd = mrzLines[1].substring(0, 6);
      final int? checkDigit = int.tryParse(mrzLines[1][6]);
      if (RegExp(r'^\d{6}$').hasMatch(yymmdd) &&
          checkDigit != null &&
          DocumentOcrAndLivenessService.computeIcaoMrzCheckDigit(yymmdd) == checkDigit) {
        final int yy = int.parse(yymmdd.substring(0, 2));
        final int mm = int.parse(yymmdd.substring(2, 4));
        final int dd = int.parse(yymmdd.substring(4, 6));
        final int pivot = currentYear % 100;
        final int fullYear = (yy <= pivot - minAgeYears) ? (2000 + yy) : (1900 + yy);
        final DateTime? dt = parsePlausibleBirthDate(dd, mm, fullYear);
        if (dt != null) {
          return (date: dt, confidence: 0.99);
        }
      }
    }

    // Verifica QR payloads com data de nascimento explícita (ex.: query/JSON)
    for (final qr in qrPayloads) {
      final m = RegExp(
        r'(?:birth|nascimento|dtNasc|dataNascimento)[^0-9]{0,12}(\d{4}-\d{2}-\d{2}|\d{2}/\d{2}/\d{4})',
        caseSensitive: false,
      ).firstMatch(qr);
      if (m != null) {
        final raw = m.group(1)!;
        if (raw.contains('-')) {
          final p = raw.split('-');
          final dt = parsePlausibleBirthDate(
            int.tryParse(p[2]),
            int.tryParse(p[1]),
            int.tryParse(p[0]),
          );
          if (dt != null) return (date: dt, confidence: 0.99);
        } else {
          final p = raw.split('/');
          final dt = parsePlausibleBirthDate(
            int.tryParse(p[0]),
            int.tryParse(p[1]),
            int.tryParse(p[2]),
          );
          if (dt != null) return (date: dt, confidence: 0.99);
        }
      }
    }

    // -------------------------------------------------------------------------
    // PRIORIDADE 1B: PADRÃO ESTRUTURAL CNH 2022+ "<DD/MM/AAAA> <MUNICÍPIO>/<UF>"
    // Ex.: "03/01/1995 POCOS DE CALDAS/MG" (Campo 3 da CNH Padrão Viena).
    // Nenhuma outra data do documento (Emissão, Validade, 1ª Hab.) vem seguida
    // de "CIDADE/UF" na mesma linha — altíssima certeza mesmo se o rótulo
    // pequeno acima ("3 DATA, LOCAL E UF DE NASCIMENTO") ficar borrado.
    // -------------------------------------------------------------------------
    final List<String> allStructuralLines = <String>[
      ...frontLines.map((l) => l.text),
      ...frontRaw.split(RegExp(r'[\r\n]+')),
      ...combinedRaw.split(RegExp(r'[\r\n]+')),
    ];
    final RegExp cityUfSuffixRe = RegExp(
      r'([A-ZÀ-Ÿ][A-ZÀ-Ÿ\s\-\.]{2,36})\s*[,/\-\s]+\s*([A-Z]{2})\b',
    );
    for (final rawLine in allStructuralLines) {
      final String trimmed = rawLine.trim();
      if (trimmed.isEmpty) continue;
      final String up = _toAsciiUpper(trimmed);
      if (isNonBirthDateLabel(up)) continue;
      final List<DateTime> birthDates = extractAllValidDatesInText(
        trimmed,
        restrictToBirthAge: true,
      );
      if (birthDates.isEmpty) continue;
      for (final cityMatch in cityUfSuffixRe.allMatches(up)) {
        final String uf = cityMatch.group(2)!;
        final String prefixCity = cityMatch.group(1)!.trim();
        if (_ufCodes.contains(uf) &&
            prefixCity.replaceAll(RegExp(r'[^A-Z]'), '').length >= 3 &&
            !prefixCity.contains('DETRAN') &&
            !prefixCity.contains('SSP') &&
            !prefixCity.contains('SENATRAN') &&
            !prefixCity.contains('DENATRAN')) {
          return (date: birthDates.first, confidence: 0.97);
        }
      }
    }

    // -------------------------------------------------------------------------
    // PRIORIDADE 2: ÂNCORA ESPACIAL 2D (BoundingBox do Google ML Kit)
    // -------------------------------------------------------------------------
    final List<OcrTextLineBox> allGeoLines = <OcrTextLineBox>[
      ...frontLines,
      ...backLines,
    ];
    if (allGeoLines.isNotEmpty) {
      final List<OcrTextLineBox> birthAnchors = <OcrTextLineBox>[];
      final List<OcrTextLineBox> nonBirthAnchors = <OcrTextLineBox>[];

      for (final line in allGeoLines) {
        final String up = _toAsciiUpper(line.text);
        if (isBirthAnchorLabel(up)) {
          // Se a própria linha da âncora já contém a data (ex.: "DATA NASCIMENTO 03/01/1995")
          final inlineDates = extractAllValidDatesInText(
            line.text,
            restrictToBirthAge: true,
          );
          if (inlineDates.isNotEmpty) {
            return (date: inlineDates.first, confidence: 0.97);
          }
          birthAnchors.add(line);
        } else if (isNonBirthDateLabel(up)) {
          nonBirthAnchors.add(line);
        }
      }

      DateTime? bestSpatialDate;
      double bestSpatialScore = double.infinity;

      for (final anchor in birthAnchors) {
        final double anchorH = math.max(anchor.normHeight, 0.018);
        for (final cand in allGeoLines) {
          if (identical(cand, anchor)) continue;
          final String candUp = _toAsciiUpper(cand.text);
          if (isNonBirthDateLabel(candUp)) continue;

          final dates = extractAllValidDatesInText(
            cand.text,
            restrictToBirthAge: true,
          );
          if (dates.isEmpty) continue;

          // Zona A: diretamente ABAIXO da âncora (padrão CNH Clássica e CNH 2022)
          final double dyBelow = cand.normTop - anchor.normBottom;
          final bool inBelowBand =
              dyBelow >= -0.45 * anchorH && dyBelow <= 3.2 * anchorH;
          final bool xAlignedBelow =
              cand.normCenterX >= anchor.normLeft - 0.14 &&
              cand.normCenterX <= anchor.normRight + 0.22;

          // Zona B: à DIREITA na mesma linha horizontal
          final double dySameLine = (cand.normCenterY - anchor.normCenterY).abs();
          final bool inRightBand =
              dySameLine <= 0.90 * anchorH &&
              cand.normLeft >= anchor.normRight - 0.03 &&
              cand.normLeft <= anchor.normRight + 0.35;

          if (!((inBelowBand && xAlignedBelow) || inRightBand)) continue;

          final double dx = (cand.normCenterX - anchor.normCenterX).abs();
          final double dy = inBelowBand
              ? math.max(0.0, dyBelow)
              : dySameLine;
          final double distToBirth = (dx * 0.85) + (dy * 1.4);

          // Proteção anti-contaminação: garante que a data não pertença a um
          // rótulo vizinho (ex.: VALIDADE ou 1ª HABILITAÇÃO mais próximo acima).
          bool closerToNonBirth = false;
          for (final bad in nonBirthAnchors) {
            final double badDy = cand.normTop - bad.normBottom;
            final double badDx = (cand.normCenterX - bad.normCenterX).abs();
            if (badDy >= -0.35 * anchorH && badDy <= 2.4 * anchorH) {
              final double distToBad = (badDx * 0.85) + (math.max(0.0, badDy) * 1.4);
              if (distToBad < distToBirth * 0.92) {
                closerToNonBirth = true;
                break;
              }
            }
          }
          if (closerToNonBirth) continue;

          if (distToBirth < bestSpatialScore) {
            bestSpatialScore = distToBirth;
            bestSpatialDate = dates.first;
          }
        }
      }

      if (bestSpatialDate != null) {
        return (date: bestSpatialDate, confidence: 0.96);
      }
    }

    // -------------------------------------------------------------------------
    // PRIORIDADE 3 & 4: Rótulo Textual com Reparo OCR + Janela Tolerante
    // -------------------------------------------------------------------------
    final List<String> lines = (frontRaw.trim().isNotEmpty ? frontRaw : combinedRaw)
        .split(RegExp(r'[\r\n]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList(growable: false);

    for (int i = 0; i < lines.length; i++) {
      final String up = _toAsciiUpper(lines[i]);
      if (!isBirthAnchorLabel(up)) continue;

      // Mesma linha do rótulo
      final sameLineDates = extractAllValidDatesInText(
        lines[i],
        restrictToBirthAge: true,
      );
      if (sameLineDates.isNotEmpty) {
        return (date: sameLineDates.first, confidence: 0.94);
      }

      // Até 3 linhas adiante (no ML Kit linearizado, CPF ou RG pode aparecer
      // entre o rótulo "DATA NASCIMENTO" e o valor da data!)
      for (int offset = 1; offset <= 3 && (i + offset) < lines.length; offset++) {
        final String nextLine = lines[i + offset];
        final String nextUp = _toAsciiUpper(nextLine);
        if (isNonBirthDateLabel(nextUp)) break;
        final nextDates = extractAllValidDatesInText(
          nextLine,
          restrictToBirthAge: true,
        );
        if (nextDates.isNotEmpty) {
          return (date: nextDates.first, confidence: offset == 1 ? 0.93 : 0.89);
        }
      }
    }

    // Regex direta no texto combinado (compatibilidade com formatos corridos)
    final RegExp labeledDate = RegExp(
      r'(?:DATA\s*(?:DE\s*)?NASCIMENTO|NASCIMENTO|DATA\s*NASC\.?|3\s*\.?\s*DATA[^\n]{0,30})[^\d]{0,32}([0-9OoQDIl|!ZzSsBgq]{2})[/.\-\s]+([0-9OoQDIl|!ZzSsBgq]{2})[/.\-\s]+([0-9OoQDIl|!ZzSsBgq]{4})',
      caseSensitive: false,
    );
    final RegExpMatch? lm = labeledDate.firstMatch(combinedRaw);
    if (lm != null) {
      final DateTime? dt = parsePlausibleBirthDate(
        int.tryParse(repairDateDigits(lm.group(1)!)),
        int.tryParse(repairDateDigits(lm.group(2)!)),
        int.tryParse(repairDateDigits(lm.group(3)!)),
      );
      if (dt != null) {
        return (date: dt, confidence: 0.92);
      }
    }

    // -------------------------------------------------------------------------
    // PRIORIDADE 5: Desambiguação Cronológica Forense da CNH
    // -------------------------------------------------------------------------
    final List<DateTime> allDatesOnDoc = <DateTime>[];
    final List<DateTime> nonBadLineBirthCandidates = <DateTime>[];

    for (final rawLine in combinedRaw.split(RegExp(r'[\r\n]+'))) {
      final String up = _toAsciiUpper(rawLine);
      final lineAll = extractAllValidDatesInText(rawLine, restrictToBirthAge: false);
      for (final d in lineAll) {
        if (!allDatesOnDoc.contains(d)) allDatesOnDoc.add(d);
      }
      if (isNonBirthDateLabel(up)) continue;
      final lineBirths = extractAllValidDatesInText(rawLine, restrictToBirthAge: true);
      for (final d in lineBirths) {
        if (!nonBadLineBirthCandidates.contains(d)) {
          nonBadLineBirthCandidates.add(d);
        }
      }
    }

    if (nonBadLineBirthCandidates.isEmpty) {
      return (date: null, confidence: 0.0);
    }

    nonBadLineBirthCandidates.sort();
    allDatesOnDoc.sort();
    final DateTime earliest = nonBadLineBirthCandidates.first;

    // Se é uma CNH com múltiplas datas (ex.: Nascimento + 1ª Hab. + Emissão + Validade),
    // a data mais antiga separada por >= 17,5 anos da próxima data mais antiga (1ª Hab.)
    // tem altíssima certeza matemática de ser a Data de Nascimento!
    if (docType == OfficialDocumentType.cnh && allDatesOnDoc.length >= 2) {
      final DateTime? secondDate = allDatesOnDoc
          .where((d) => d.isAfter(earliest))
          .firstOrNull;
      if (secondDate != null) {
        final int gapDays = secondDate.difference(earliest).inDays;
        if (gapDays >= 6380) {
          // >= ~17.5 anos entre Nascimento e 1ª Habilitação/Emissão
          return (date: earliest, confidence: 0.90);
        }
        // Ambiguidade (ex.: só leu 1ª Hab. e Emissão, sem ler o Nascimento!) ->
        // confiança baixa para obrigar o escalonamento ao Vision AI em nuvem!
        return (date: earliest, confidence: 0.55);
      }
    }

    // Documento não-CNH ou apenas 1 data isolada sem rótulo explícito:
    // confiança moderada (0.72) para escalonar ao Vision AI se online, mas nunca inventar 1990!
    return (date: earliest, confidence: 0.72);
  }

  static String? _extractIssuingAuthority({
    required String combinedRaw,
    required String asciiUpper,
    required OfficialDocumentType docType,
  }) {
    final RegExp labeled = RegExp(
      r'(?:[ÓO]RG[ÃA]O\s*(?:EMISSOR|EXPEDIDOR)|EMISSOR|EXPEDIDOR)\s*[:\-]\s*([A-Z0-9/\-\s]{3,28})',
      caseSensitive: false,
    );
    final RegExpMatch? lm = labeled.firstMatch(combinedRaw);
    if (lm != null) {
      final String val = lm.group(1)!.split(RegExp(r'[\r\n]')).first.trim();
      if (val.length >= 3) return val;
    }

    final RegExp knownAgencyWithUf = RegExp(
      r'\b(DETRAN|SSP|SESP|SDS|PC|IIPM|IFP|IGP|ITEP|SEJUSP|SENATRAN)\s*[/\-\s]?\s*([A-Z]{2})\b',
    );
    String? firstAgencyMatch;
    for (final m in knownAgencyWithUf.allMatches(asciiUpper)) {
      final String agency = m.group(1)!;
      final String uf = m.group(2)!;
      if (_ufCodes.contains(uf)) {
        final String formatted = '$agency/$uf';
        // Na CNH, prioriza DETRAN/UF ou SENATRAN sobre o órgão emissor do RG listado no campo 4c
        if (docType == OfficialDocumentType.cnh &&
            (agency == 'DETRAN' || agency == 'SENATRAN')) {
          return formatted;
        }
        firstAgencyMatch ??= formatted;
      }
    }
    if (firstAgencyMatch != null) return firstAgencyMatch;

    if (asciiUpper.contains('RECEITA FEDERAL')) {
      return 'Receita Federal';
    }
    if (asciiUpper.contains('SENATRAN')) {
      return 'SENATRAN';
    }
    if (asciiUpper.contains('DETRAN')) {
      return 'DETRAN';
    }
    if (asciiUpper.contains('POLICIA CIVIL')) {
      return 'Polícia Civil';
    }
    if (asciiUpper.contains('SECRETARIA DE SEGURANCA')) {
      return 'SSP';
    }
    return docType == OfficialDocumentType.cpf ? 'Receita Federal' : null;
  }
}

/// Orquestrador de OCR Real (On-Device via Google ML Kit no Mobile + reforço online
/// opcional na Edge Function `kyc-argon-vision-gate` quando necessário, como na Web).
class DocumentRealOcrEngine {
  DocumentRealOcrEngine._();

  /// Executa a leitura bruta on-device (ou usa overrides em testes unitários).
  static Future<RawDocumentOcrExtraction> extractRawFromImages({
    required Uint8List frontImageBytes,
    required Uint8List backImageBytes,
    OfficialDocumentType? expectedDocumentType,
    String? typedFullNameHint,
    String? rawOcrFrontTextOverride,
    String? rawOcrBackTextOverride,
    List<String>? qrPayloadsOverride,
  }) async {
    if (rawOcrFrontTextOverride != null || rawOcrBackTextOverride != null) {
      return RawDocumentOcrExtraction(
        frontText: rawOcrFrontTextOverride ?? '',
        backText: rawOcrBackTextOverride ?? '',
        qrPayloads: qrPayloadsOverride ?? const <String>[],
        frontRotationDegrees: 0,
        backRotationDegrees: 0,
        sourceEngine: 'override',
      );
    }

    final platform_ocr.PlatformDocumentOcrOutput onDevice =
        await platform_ocr.extractDocumentOcrOnDevice(
      frontImageBytes: frontImageBytes,
      backImageBytes: backImageBytes,
      expectedDocumentType: expectedDocumentType,
      typedFullNameHint: typedFullNameHint,
    );

    return RawDocumentOcrExtraction(
      frontText: onDevice.frontText,
      backText: onDevice.backText,
      qrPayloads: qrPayloadsOverride ?? onDevice.qrPayloads,
      frontRotationDegrees: onDevice.frontRotationDegrees,
      backRotationDegrees: onDevice.backRotationDegrees,
      sourceEngine:
          onDevice.availableOnPlatform ? 'mlkit_on_device' : 'unavailable',
      frontLines: onDevice.frontLines,
      backLines: onDevice.backLines,
    );
  }

  /// Extrai e interpreta os campos reais do documento (Frente + Verso).
  /// Se o motor on-device não conseguir ler todos os campos críticos com alta
  /// confiança (incluindo Data de Nascimento na CNH/CIN/RG) e houver reforço
  /// online autenticado (`kyc-argon-vision-gate`), consulta a Edge Function e
  /// preenche exclusivamente com os campos extraídos reais retornados pelo servidor.
  /// **NUNCA fabrica dados sintéticos (jamais inventa 01/01/1990).**
  static Future<ParsedBrazilianDocumentOcr> extractAndParse({
    required Uint8List frontImageBytes,
    required Uint8List backImageBytes,
    required OfficialDocumentType expectedDocumentType,
    String? rawOcrFrontTextOverride,
    String? rawOcrBackTextOverride,
    List<String>? qrPayloadsOverride,
    List<OcrTextLineBox>? frontLinesOverride,
    List<OcrTextLineBox>? backLinesOverride,
    Future<Map<String, dynamic>> Function(Map<String, dynamic> payload)?
        edgeVisionGateInvoker,
    String? typedFullNameHint,
    String? typedCpfHint,
    bool allowSupabaseEdgeFallback = true,
  }) async {
    final RawDocumentOcrExtraction raw = await extractRawFromImages(
      frontImageBytes: frontImageBytes,
      backImageBytes: backImageBytes,
      expectedDocumentType: expectedDocumentType,
      typedFullNameHint: typedFullNameHint,
      rawOcrFrontTextOverride: rawOcrFrontTextOverride,
      rawOcrBackTextOverride: rawOcrBackTextOverride,
      qrPayloadsOverride: qrPayloadsOverride,
    );

    final ParsedBrazilianDocumentOcr parsed = BrazilianDocumentOcrParser.parse(
      frontText: raw.frontText,
      backText: raw.backText,
      expectedDocumentType: expectedDocumentType,
      qrPayloads: raw.qrPayloads,
      frontLines: frontLinesOverride ?? raw.frontLines,
      backLines: backLinesOverride ?? raw.backLines,
      sourceEngine: raw.sourceEngine,
      detectedRotationDegrees: raw.frontRotationDegrees,
      typedFullNameHint: typedFullNameHint,
    );

    if (parsed.hasHighConfidenceCoreFields) {
      return parsed;
    }

    // Se o OCR local veio incompleto OU sem Data de Nascimento de alta confiança,
    // aciona o reforço Vision AI (`kyc-argon-vision-gate`) para precisão bancária.
    final Future<Map<String, dynamic>> Function(Map<String, dynamic>)? invoker =
        edgeVisionGateInvoker ??
            (allowSupabaseEdgeFallback ? _defaultSupabaseEdgeInvoker() : null);

    final bool canUseEdge = invoker != null &&
        (edgeVisionGateInvoker != null ||
            (rawOcrFrontTextOverride == null && rawOcrBackTextOverride == null));

    if (canUseEdge) {
      try {
        final Map<String, dynamic> payload = <String, dynamic>{
          'mode': 'kyc_document',
          'frontBase64': base64Encode(frontImageBytes),
          'backBase64': base64Encode(backImageBytes),
          'typedCpf': DocumentOcrAndLivenessService.digitsOnly(typedCpfHint ?? ''),
          'typedFullName': (typedFullNameHint ?? '').trim(),
          'document_type': expectedDocumentType.code,
          'persistSubmission': false,
        };
        final Map<String, dynamic> resp = await invoker(payload);
        final ParsedBrazilianDocumentOcr? fromEdge = _parseFromEdgeResponse(
          resp: resp,
          fallbackType: expectedDocumentType,
          existing: parsed,
        );
        if (fromEdge != null) {
          if (fromEdge.hasRequiredIdentityFields) {
            return fromEdge;
          }
          if (fromEdge.edgeGuidanceMessage != null &&
              fromEdge.edgeGuidanceMessage!.isNotEmpty) {
            return fromEdge;
          }
        }
      } catch (_) {
        // Sem conexão ou Edge indisponível: retorna o resultado local honesto
      }
    }

    return parsed;
  }

  static Future<Map<String, dynamic>> Function(Map<String, dynamic>)?
      _defaultSupabaseEdgeInvoker() {
    try {
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) return null;
      return (Map<String, dynamic> payload) async {
        final res = await client.functions.invoke(
          'kyc-argon-vision-gate',
          body: payload,
        );
        final dynamic data = res.data;
        if (data is Map<String, dynamic>) return data;
        if (data is Map) return Map<String, dynamic>.from(data);
        return const <String, dynamic>{};
      };
    } catch (_) {
      return null;
    }
  }

  static ParsedBrazilianDocumentOcr? _parseFromEdgeResponse({
    required Map<String, dynamic> resp,
    required OfficialDocumentType fallbackType,
    required ParsedBrazilianDocumentOcr existing,
  }) {
    // Nunca sobrescrever o OCR real local com resposta mock/stub sem IA faturada
    // (ex.: quando GEMINI_API_KEY não está configurada no servidor).
    if (resp['api_billed'] == false && resp['reused_valid_kyc'] != true) {
      return null;
    }

    final Object? qgObj = resp['quality_gate'];
    final Map<String, dynamic> qg =
        qgObj is Map ? Map<String, dynamic>.from(qgObj) : const <String, dynamic>{};
    final String rawGuidance =
        (resp['user_friendly_retake_guidance'] ?? '').toString().trim();

    final String edgeName = (resp['extracted_full_name'] ?? '').toString().trim();
    final String edgeCpf = DocumentOcrAndLivenessService.digitsOnly(
      (resp['extracted_cpf_11_digits'] ?? '').toString(),
    );
    final String edgeBirthIso =
        (resp['extracted_birth_date_iso'] ?? '').toString().trim();
    final String edgeDocNum =
        (resp['extracted_document_number'] ?? '').toString().trim();
    final String edgeIssuer =
        (resp['extracted_issuing_authority'] ?? '').toString().trim();
    final String edgeTypeCode =
        (qg['detected_document_type'] ?? fallbackType.code).toString();

    final String? finalName =
        DocumentOcrAndLivenessService.isValidCivilFullName(edgeName)
            ? edgeName.toUpperCase()
            : existing.fullName;
    final String? finalCpf =
        DocumentOcrAndLivenessService.isValidCpfMod11(edgeCpf)
            ? edgeCpf
            : existing.cpfDigits;

    // Se a IA declarou ilegível E não extraiu ambos Nome+CPF, preserva apenas
    // a orientação humana da Edge para diagnosticar ao usuário sem perder erro real.
    if (qg['is_readable'] == false) {
      if (rawGuidance.isEmpty) return null;
      return ParsedBrazilianDocumentOcr(
        detectedDocumentType: existing.detectedDocumentType,
        fullName: existing.fullName,
        cpfDigits: existing.cpfDigits,
        documentNumber: existing.documentNumber,
        birthDate: existing.birthDate,
        birthDateConfidence: existing.birthDateConfidence,
        issuingAuthority: existing.issuingAuthority,
        renach: existing.renach,
        cnhSecurityCode11: existing.cnhSecurityCode11,
        mrzLines: existing.mrzLines,
        mrzChecksumValid: existing.mrzChecksumValid,
        mrzOrQrPresent: existing.mrzOrQrPresent,
        qrCodeDetected: existing.qrCodeDetected,
        qrCodeRawPayload: existing.qrCodeRawPayload,
        officialHeaderDetected: existing.officialHeaderDetected,
        estimatedConfidence: existing.estimatedConfidence,
        rawFrontText: existing.rawFrontText,
        rawBackText: existing.rawBackText,
        sourceEngine: existing.sourceEngine,
        detectedRotationDegrees: existing.detectedRotationDegrees,
        edgeGuidanceMessage: rawGuidance,
      );
    }

    if (finalName == null || finalCpf == null) {
      if (resp['ready_for_serpro_and_carbon'] == false && rawGuidance.isNotEmpty) {
        return ParsedBrazilianDocumentOcr(
          detectedDocumentType: existing.detectedDocumentType,
          fullName: finalName,
          cpfDigits: finalCpf,
          documentNumber: existing.documentNumber,
          birthDate: existing.birthDate,
          birthDateConfidence: existing.birthDateConfidence,
          issuingAuthority: existing.issuingAuthority,
          renach: existing.renach,
          cnhSecurityCode11: existing.cnhSecurityCode11,
          mrzLines: existing.mrzLines,
          mrzChecksumValid: existing.mrzChecksumValid,
          mrzOrQrPresent: existing.mrzOrQrPresent,
          qrCodeDetected: existing.qrCodeDetected,
          qrCodeRawPayload: existing.qrCodeRawPayload,
          officialHeaderDetected: existing.officialHeaderDetected,
          estimatedConfidence: existing.estimatedConfidence,
          rawFrontText: existing.rawFrontText,
          rawBackText: existing.rawBackText,
          sourceEngine: 'edge_vision_gate',
          detectedRotationDegrees: existing.detectedRotationDegrees,
          edgeGuidanceMessage: rawGuidance,
        );
      }
      return null;
    }

    DateTime? parsedBirth = existing.birthDate;
    double birthConf = existing.birthDateConfidence;
    final String effectiveBirthIso = edgeBirthIso.isNotEmpty
        ? edgeBirthIso
        : ((resp['dossier'] is Map ? (resp['dossier'] as Map)['birth_date_iso'] : null) ?? '')
            .toString()
            .trim();
    if (effectiveBirthIso.isNotEmpty) {
      final DateTime? iso = DateTime.tryParse(effectiveBirthIso);
      if (iso != null && iso.year >= 1915 && iso.year <= DateTime.now().year - 10) {
        parsedBirth = DateTime.utc(iso.year, iso.month, iso.day);
        birthConf = 0.98;
      }
    }

    final int rot = (qg['canonical_rotation_deg'] is num)
        ? (qg['canonical_rotation_deg'] as num).toInt()
        : existing.detectedRotationDegrees;

    final bool mrzValidFromEdge = resp['mrz_checksums_valid'] == true;
    final bool mrzExplicitlyInvalid = resp['mrz_checksums_valid'] == false;

    return ParsedBrazilianDocumentOcr(
      detectedDocumentType: OfficialDocumentType.fromCode(edgeTypeCode),
      fullName: finalName,
      cpfDigits: finalCpf,
      documentNumber: edgeDocNum.isNotEmpty ? edgeDocNum : existing.documentNumber,
      birthDate: parsedBirth,
      birthDateConfidence: birthConf,
      issuingAuthority:
          edgeIssuer.isNotEmpty ? edgeIssuer : existing.issuingAuthority,
      renach: existing.renach,
      cnhSecurityCode11: existing.cnhSecurityCode11,
      mrzLines: existing.mrzLines,
      mrzChecksumValid: mrzExplicitlyInvalid
          ? false
          : (mrzValidFromEdge || existing.mrzChecksumValid),
      mrzOrQrPresent:
          mrzValidFromEdge || existing.mrzOrQrPresent,
      qrCodeDetected: existing.qrCodeDetected,
      qrCodeRawPayload: existing.qrCodeRawPayload,
      officialHeaderDetected: true,
      estimatedConfidence: math.max(existing.estimatedConfidence, 94.0),
      rawFrontText: existing.rawFrontText,
      rawBackText: existing.rawBackText,
      sourceEngine: 'edge_vision_gate',
      detectedRotationDegrees: rot,
      edgeGuidanceMessage: rawGuidance.isNotEmpty ? rawGuidance : null,
    );
  }
}
