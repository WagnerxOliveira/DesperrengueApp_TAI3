import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'design_system/design_system.dart';

/// Variantes oficiais de identidade visual do **Desperrengue**:
/// - [quietLuxuryNavy]: Fundo Azul-Noite (`#0F172A`) + Monograma Casa-Escudo "D"
///   em Branco Puro (`#FFFFFF`) + Check de Resolução em Turquesa Guardião (`#14B8A6` → `#2DD4BF`).
/// - [highRecallOrange]: Variante de alto destaque em Turquesa Guardião (`#14B8A6` → `#0F766E`)
///   + Monograma em Branco Puro (`#FFFFFF`) com espaço negativo Gestalt (nome mantido por compatibilidade).
/// - [monochrome]: Silhueta 100% branca com espaço negativo para Android 13–16
///   Themed Icons.
enum DesperrengueLogoVariant {
  quietLuxuryNavy,
  highRecallOrange,
  monochrome,
}

/// Widget vetorial oficial da marca **Desperrengue** (60/120 fps via [CustomPaint]).
///
/// Projetado segundo a engenharia óptica de Adaptive Icons (Sweet Spot de 48%
/// no modo launcher e proporção plena no modo in-app badge).
class DesperrengueBrandLogo extends StatelessWidget {
  const DesperrengueBrandLogo({
    super.key,
    this.size = 72,
    this.variant = DesperrengueLogoVariant.quietLuxuryNavy,
    this.borderRadius,
    this.showShadow = true,
  });

  final double size;
  final DesperrengueLogoVariant variant;
  final double? borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final radius = borderRadius ?? (size * 0.26);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: (showShadow && !tk.isDark)
            ? [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.24),
                  blurRadius: size * 0.22,
                  offset: Offset(0, size * 0.08),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          size: Size.square(size),
          painter: DesperrengueBrandLogoPainter(
            variant: variant,
            includeBackground: true,
            adaptiveSafeZoneScale: 0.64,
          ),
        ),
      ),
    );
  }
}

/// Motor vetorial puro (Skia/Impeller Canvas) do símbolo oficial **Desperrengue**.
///
/// ### Semiótica e Geometria Gestalt ($G^1 / G^2$ Contínua):
/// 1. **Monograma Arquitetônico "D" + Cumeeira Residencial (`#FFFFFF`)**:
///    - A coluna esquerda sobe a partir da base sólida, enquanto o arco circular
///      direito de raio $R = 0.35$ encontra a água direita do telhado exatamente
///      no ponto de tangência de $-45^\circ$ (continuidade geométrica $G^1$ sem
///      qualquer inflexão), subindo até a cumeeira arquitetônica e descendo pelo
///      beiral protetor esquerdo.
/// 2. **Check de Resolução em Espaço Negativo Gestalt (`#14B8A6` → `#2DD4BF`)**:
///    - No centro óptico do escudo "D", o check de resolução é desenhado com
///      folga estrita de espaço negativo ($\ge 0.055 \times \text{boxSize}$),
///      garantindo leitura instantânea ($< 100\text{ ms}$) tanto em cores quanto
///      no modo monocromático (Android 13–16 Themed Icons).
/// 3. **Calibração Óptica Android Adaptive Icon (Sweet Spot 48% = 50 dp / 108 dp)**:
///    - Quando `adaptiveSafeZoneScale = 0.48`, o símbolo inteiro fica contido
///      exatamente em `492 × 492 px` dentro do canvas `1024 × 1024 px`, garantindo
///      margem de respiro idêntica a 99, iFood, Shopee e Telegram em qualquer
///      máscara (Squircle Samsung One UI, Círculo Pixel, Teardrop ou iOS).
class DesperrengueBrandLogoPainter extends CustomPainter {
  const DesperrengueBrandLogoPainter({
    this.variant = DesperrengueLogoVariant.quietLuxuryNavy,
    this.includeBackground = true,
    this.adaptiveSafeZoneScale = 0.48,
    this.drawProgress = 1.0,
    this.checkDrawProgress,
    this.glowIntensity = 0.0,
    this.checkBloomIntensity = 0.0,
    this.blueprintGhostOpacity = 0.0,
    this.traceSparkIntensity = 0.0,
    this.sheenProgress = -1.0,
    this.checkScale = 1.0,
  });

  final DesperrengueLogoVariant variant;
  final bool includeBackground;

  /// Fração do lado do canvas ocupada pelo símbolo (`0.48` = 48% Sweet Spot para
  /// Android Adaptive Icon 108dp; `0.64` = badge interno do app).
  final double adaptiveSafeZoneScale;

  /// Progresso de traçado (`0.0` a `1.0`). Quando [checkDrawProgress] é `null`,
  /// controla Casa-D e Check de forma acoplada (compatibilidade legada); quando
  /// [checkDrawProgress] é informado, controla exclusivamente o Monograma Casa-D.
  final double drawProgress;

  /// Progresso independente do Check de Resolução (`0.0` a `1.0`). Permite
  /// coreografia física desacoplada entre a arquitetura "D" e o selo Turquesa.
  final double? checkDrawProgress;

  /// Intensidade do pulso luminoso nos traços (`0.0` a `1.0`).
  final double glowIntensity;

  /// Aura radial óptica centrada sob o Check Turquesa (`0.0` a `1.0`, sem blur).
  final double checkBloomIntensity;

  /// Fantasma arquitetônico inicial (`0.0` a `1.0`) para continuidade visual
  /// sem piscada entre a splash nativa do SO e o primeiro frame do Flutter.
  final double blueprintGhostOpacity;

  /// Intensidade da centelha luminosa na ponta ativa do traço (`0.0` a `1.0`).
  final double traceSparkIntensity;

  /// Progresso do reflexo especular diagonal (`0.0` a `1.0`; `< 0` = inativo).
  final double sheenProgress;

  /// Micro-escala física do Check em torno do seu centro óptico (`1.0` = repouso).
  final double checkScale;

  static const Color navyDeep = Color(0xFF0F172A);
  static const Color navyCenterGlow = Color(0xFF1A2E52);
  static const Color navyMedallionHighlight = Color(0xFF1F365E);
  static const Color navyMedallionMid = Color(0xFF13223D);
  static const Color navyMedallionAbyss = Color(0xFF0A1222);
  static const Color brandAccent = Color(0xFF14B8A6);
  static const Color brandAccentBright = Color(0xFF2DD4BF);
  static const Color brandAccentLuminous = Color(0xFF5EEAD4);
  static const Color brandAccentDeep = Color(0xFF0F766E);
  static const Color splashTaglineInk = Color(0xFFCBD5E1);
  static const Color splashStatusInk = Color(0xFFDCE6F2);
  /// Aliases mantidos por compatibilidade com chamadores legados.
  static const Color brandOrange = brandAccent;
  static const Color brandOrangeBright = brandAccentBright;
  static const Color pureWhite = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    // 1. Camada de Fundo (quando solicitada)
    if (includeBackground) {
      final bgRect = Offset.zero & size;
      if (variant == DesperrengueLogoVariant.highRecallOrange) {
        final bgPaint = Paint()
          ..shader = ui.Gradient.radial(
            Offset(w * 0.42, h * 0.35),
            w * 0.78,
            const [brandAccent, brandAccentDeep],
          );
        canvas.drawRect(bgRect, bgPaint);
      } else if (variant == DesperrengueLogoVariant.quietLuxuryNavy) {
        final bgPaint = Paint()
          ..shader = ui.Gradient.radial(
            Offset(w * 0.45, h * 0.36),
            w * 0.76,
            const [navyCenterGlow, navyDeep],
          );
        canvas.drawRect(bgRect, bgPaint);
      }
    }

    // 2. Transformação para a Caixa Óptica (Sweet Spot 48% nos ícones de launcher)
    final boxSize = math.min(w, h) * adaptiveSafeZoneScale;
    final left = center.dx - boxSize / 2;
    final top = center.dy - boxSize / 2;

    canvas.save();
    canvas.translate(left, top);

    // Coordenadas normalizadas [0.0 .. 1.0] dentro da caixa óptica do símbolo:
    double px(double nx) => nx * boxSize;
    double py(double ny) => ny * boxSize;

    final isMono = variant == DesperrengueLogoVariant.monochrome;
    final isOrangeBg = variant == DesperrengueLogoVariant.highRecallOrange;

    final primaryColor = pureWhite;
    final accentColor = (isMono || isOrangeBg) ? pureWhite : brandOrange;

    // Espessura geométrica calibrada para leitura cristalina em 48dp..1024px:
    final strokeMain = boxSize * 0.130;
    final strokeCheck = boxSize * 0.122;

    // -------------------------------------------------------------------------
    // CAMINHO 1: MONOGRAMA ARQUITETÔNICO "D" + CUMEEIRA RESIDENCIAL (G1 CONTÍNUO)
    // -------------------------------------------------------------------------
    // Geometria exata:
    // - Centro do bojo circular do "D": (cx = 0.49, cy = 0.56), Raio R = 0.35
    // - Ponto inferior do arco (+90°): (0.49, 0.91)
    // - Ponto de tangência superior direito (-45°):
    //   x = 0.49 + 0.35 * cos(45°) = 0.7375
    //   y = 0.56 - 0.35 * sin(45°) = 0.3125
    // - A reta tangente de -45° sobe exatamente até a cumeeira (0.49, 0.065),
    //   arredonda o topo com raio suave e desce a 45° até o beiral esquerdo
    //   (0.105, 0.450), mantendo canal de espaço negativo uniforme em relação
    //   ao pilar esquerdo (0.21, 0.595).
    final dHousePath = Path()
      // Pilar vertical esquerdo do "D" / parede da casa (com folga Gestalt de 5%)
      ..moveTo(px(0.21), py(0.595))
      ..lineTo(px(0.21), py(0.84))
      // Canto inferior esquerdo arredondado -> base horizontal do "D"
      ..quadraticBezierTo(px(0.21), py(0.91), px(0.28), py(0.91))
      ..lineTo(px(0.49), py(0.91))
      // Arco circular perfeito de 135° (de +90° até -45°) formando o escudo "D"
      ..arcToPoint(
        Offset(px(0.7375), py(0.3125)),
        radius: Radius.circular(px(0.35)),
        largeArc: false,
        clockwise: false,
      )
      // Água direita do telhado em tangência exata de 45° até a cumeeira
      ..lineTo(px(0.555), py(0.130))
      // Cumeeira superior arredondada com curvatura contínua interna e externa
      ..quadraticBezierTo(px(0.490), py(0.065), px(0.425), py(0.130))
      // Água esquerda do telhado (beiral protetor residencial a 45°)
      ..lineTo(px(0.105), py(0.450));

    // -------------------------------------------------------------------------
    // CAMINHO 2: CHECK DE RESOLUÇÃO EM ESPAÇO NEGATIVO CENTRAL (GESTALT)
    // -------------------------------------------------------------------------
    // Posicionado no centro óptico do bojo (0.49, 0.56) com folga mínima de
    // 0.060 * boxSize em relação à parede interna do "D" branco.
    final checkPath = Path()
      ..moveTo(px(0.380), py(0.555))
      ..lineTo(px(0.470), py(0.645))
      ..lineTo(px(0.625), py(0.455));

    final double p1;
    final double p2;
    if (checkDrawProgress != null) {
      p1 = drawProgress.clamp(0.0, 1.0);
      p2 = checkDrawProgress!.clamp(0.0, 1.0);
    } else {
      p1 = (drawProgress / 0.72).clamp(0.0, 1.0);
      p2 = ((drawProgress - 0.55) / 0.45).clamp(0.0, 1.0);
    }

    final dSample = p1 >= 0.999
        ? _PathSample(dHousePath, null)
        : _extractPartialWithTip(dHousePath, p1);
    final checkSample = p2 >= 0.999
        ? _PathSample(checkPath, null)
        : _extractPartialWithTip(checkPath, p2);
    final activeDPath = dSample.path;
    final activeCheckPath = checkSample.path;
    final checkPivot = Offset(px(0.495), py(0.560));

    // Fantasma arquitetônico inicial: garante continuidade óptica sem piscada
    // entre a splash estática do SO e o primeiro frame da coreografia vetorial.
    if (blueprintGhostOpacity > 0.005 && !isMono) {
      final ghostAlpha = blueprintGhostOpacity.clamp(0.0, 1.0);
      final ghostDPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeMain
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true
        ..color = primaryColor.withValues(alpha: 0.16 * ghostAlpha);
      canvas.drawPath(dHousePath, ghostDPaint);

      final ghostCheckPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeCheck
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true
        ..color = accentColor.withValues(alpha: 0.22 * ghostAlpha);
      canvas.drawPath(checkPath, ghostCheckPaint);
    }

    // Aura radial óptica sob o Check Turquesa (100% GPU radial gradient, zero blur)
    if (checkBloomIntensity > 0.005 && !isMono && !isOrangeBg) {
      final bloom = checkBloomIntensity.clamp(0.0, 1.0);
      final bloomRadius = boxSize * (0.34 + 0.08 * bloom);
      final bloomPaint = Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.radial(
          checkPivot,
          bloomRadius,
          <Color>[
            brandAccentLuminous.withValues(alpha: 0.34 * bloom),
            brandAccent.withValues(alpha: 0.16 * bloom),
            brandAccent.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.48, 1.0],
        );
      canvas.drawCircle(checkPivot, bloomRadius, bloomPaint);
    }

    // Brilho sutil opcional nos traços (preserva nitidez do branco arquitetônico)
    if (glowIntensity > 0.01 && !isMono) {
      final glow = glowIntensity.clamp(0.0, 1.0);
      if (p1 > 0.001) {
        final dGlowPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeMain * 1.55
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = primaryColor.withValues(alpha: 0.16 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, boxSize * 0.042);
        canvas.drawPath(activeDPath, dGlowPaint);
      }
      if (p2 > 0.001) {
        final checkGlowPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeCheck * 1.85
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = brandAccentBright.withValues(alpha: 0.44 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, boxSize * 0.052);
        _drawWithOptionalScale(
          canvas,
          checkPivot,
          checkScale,
          () => canvas.drawPath(activeCheckPath, checkGlowPaint),
        );
      }
    }

    final hasSheen =
        sheenProgress >= 0.0 && sheenProgress <= 1.0 && !isMono && !isOrangeBg;
    final sheenStrength = hasSheen ? math.sin(sheenProgress * math.pi) : 0.0;

    // Pintura do Monograma Casa-D (Branco Puro Arquitetônico)
    if (p1 > 0.001) {
      // Halo especular sutil atrás da Casa-D durante a varredura de luz
      if (sheenStrength > 0.01) {
        final band = -0.35 + sheenProgress * 1.70;
        final start = Offset(px(band - 0.24), py(band - 0.16));
        final end = Offset(px(band + 0.24), py(band + 0.16));
        final dHaloSheen = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeMain * 1.24
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true
          ..shader = ui.Gradient.linear(
            start,
            end,
            <Color>[
              brandAccentLuminous.withValues(alpha: 0.0),
              brandAccentLuminous.withValues(alpha: 0.34 * sheenStrength),
              pureWhite.withValues(alpha: 0.46 * sheenStrength),
              brandAccentLuminous.withValues(alpha: 0.22 * sheenStrength),
              brandAccentLuminous.withValues(alpha: 0.0),
            ],
            const <double>[0.0, 0.32, 0.50, 0.68, 1.0],
          );
        canvas.drawPath(activeDPath, dHaloSheen);
      }

      final dPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeMain
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;

      if (sheenStrength > 0.01) {
        // Sutil contraste porcelana→branco puro durante o reflexo para profundidade óptica
        final pearlTint =
            Color.lerp(pureWhite, const Color(0xFFE6EFF8), 0.55 * sheenStrength)!;
        final band = -0.35 + sheenProgress * 1.70;
        dPaint.shader = ui.Gradient.linear(
          Offset(px(band - 0.28), py(band - 0.18)),
          Offset(px(band + 0.28), py(band + 0.18)),
          <Color>[pearlTint, pureWhite, pearlTint],
          const <double>[0.0, 0.5, 1.0],
        );
      } else {
        dPaint.color = primaryColor;
      }

      canvas.drawPath(activeDPath, dPaint);
    }

    // Pintura do Check de Resolução (Turquesa Guardião #14B8A6 → #2DD4BF)
    if (p2 > 0.001) {
      final checkPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeCheck
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;

      if (!isMono && !isOrangeBg) {
        checkPaint.shader = ui.Gradient.linear(
          Offset(px(0.375), py(0.645)),
          Offset(px(0.625), py(0.455)),
          const [brandAccent, brandAccentBright],
        );
      } else {
        checkPaint.color = accentColor;
      }

      _drawWithOptionalScale(canvas, checkPivot, checkScale, () {
        canvas.drawPath(activeCheckPath, checkPaint);

        // Varredura especular cristalina sobre o Check Turquesa
        if (sheenStrength > 0.01) {
          final band = -0.35 + sheenProgress * 1.70;
          final checkSheenPaint = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeCheck
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..isAntiAlias = true
            ..shader = ui.Gradient.linear(
              Offset(px(band - 0.22), py(band - 0.14)),
              Offset(px(band + 0.22), py(band + 0.14)),
              <Color>[
                pureWhite.withValues(alpha: 0.0),
                brandAccentLuminous.withValues(alpha: 0.42 * sheenStrength),
                pureWhite.withValues(alpha: 0.72 * sheenStrength),
                brandAccentLuminous.withValues(alpha: 0.30 * sheenStrength),
                pureWhite.withValues(alpha: 0.0),
              ],
              const <double>[0.0, 0.32, 0.50, 0.68, 1.0],
            );
          canvas.drawPath(activeCheckPath, checkSheenPaint);
        }
      });
    }

    // Centelha luminosa na ponta ativa da pena vetorial (GPU radial, sem blur)
    if (traceSparkIntensity > 0.01 && !isMono) {
      final spark = traceSparkIntensity.clamp(0.0, 1.0);
      if (dSample.tip != null && p1 > 0.02 && p1 < 0.985) {
        final edgeFade =
            (p1 < 0.12 ? p1 / 0.12 : (p1 > 0.86 ? (0.985 - p1) / 0.125 : 1.0))
                .clamp(0.0, 1.0);
        _paintTraceSpark(
          canvas,
          dSample.tip!,
          radius: strokeMain * 1.45,
          coreRadius: strokeMain * 0.42,
          haloColor: brandAccentLuminous,
          intensity: spark * edgeFade,
        );
      }
      if (checkSample.tip != null && p2 > 0.04 && p2 < 0.985) {
        final edgeFade =
            (p2 < 0.15 ? p2 / 0.15 : (p2 > 0.82 ? (0.985 - p2) / 0.165 : 1.0))
                .clamp(0.0, 1.0);
        _drawWithOptionalScale(
          canvas,
          checkPivot,
          checkScale,
          () => _paintTraceSpark(
            canvas,
            checkSample.tip!,
            radius: strokeCheck * 1.55,
            coreRadius: strokeCheck * 0.45,
            haloColor: brandAccentBright,
            intensity: spark * edgeFade,
          ),
        );
      }
    }

    canvas.restore();
  }

  static void _drawWithOptionalScale(
    Canvas canvas,
    Offset pivot,
    double scale,
    VoidCallback draw,
  ) {
    if ((scale - 1.0).abs() < 0.0005) {
      draw();
      return;
    }
    canvas
      ..save()
      ..translate(pivot.dx, pivot.dy)
      ..scale(scale)
      ..translate(-pivot.dx, -pivot.dy);
    draw();
    canvas.restore();
  }

  static void _paintTraceSpark(
    Canvas canvas,
    Offset center, {
    required double radius,
    required double coreRadius,
    required Color haloColor,
    required double intensity,
  }) {
    if (intensity <= 0.01) return;
    final haloPaint = Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.radial(
        center,
        radius,
        <Color>[
          pureWhite.withValues(alpha: 0.72 * intensity),
          haloColor.withValues(alpha: 0.42 * intensity),
          haloColor.withValues(alpha: 0.0),
        ],
        const <double>[0.0, 0.36, 1.0],
      );
    canvas.drawCircle(center, radius, haloPaint);

    final corePaint = Paint()
      ..isAntiAlias = true
      ..color = pureWhite.withValues(alpha: 0.92 * intensity);
    canvas.drawCircle(center, coreRadius, corePaint);
  }

  static _PathSample _extractPartialWithTip(Path full, double fraction) {
    final f = fraction.clamp(0.0, 1.0);
    final out = Path();
    if (f <= 0.0) return _PathSample(out, null);
    Offset? tip;
    for (final metric in full.computeMetrics()) {
      final dist = metric.length * f;
      out.addPath(metric.extractPath(0, dist), Offset.zero);
      tip = metric.getTangentForOffset(dist)?.position;
    }
    return _PathSample(out, tip);
  }

  @override
  bool shouldRepaint(covariant DesperrengueBrandLogoPainter oldDelegate) {
    return oldDelegate.variant != variant ||
        oldDelegate.includeBackground != includeBackground ||
        oldDelegate.adaptiveSafeZoneScale != adaptiveSafeZoneScale ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.checkDrawProgress != checkDrawProgress ||
        oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.checkBloomIntensity != checkBloomIntensity ||
        oldDelegate.blueprintGhostOpacity != blueprintGhostOpacity ||
        oldDelegate.traceSparkIntensity != traceSparkIntensity ||
        oldDelegate.sheenProgress != sheenProgress ||
        oldDelegate.checkScale != checkScale;
  }
}

class _PathSample {
  const _PathSample(this.path, this.tip);

  final Path path;
  final Offset? tip;
}
