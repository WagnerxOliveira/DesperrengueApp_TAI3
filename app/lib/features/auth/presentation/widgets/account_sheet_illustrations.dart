import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/ui/design_system/design_system.dart';

/// Variantes visuais do emblema herói exibido nos bottom-sheets de conta e CPF.
enum AccountEmblemKind {
  cpfVault,
  verifiedAccount,
  pendingEmail,
}

/// Variantes de glifos vetoriais duotone para ladrilhos ([AccountDuotoneIconTile]).
enum AccountTileGlyph {
  cpfDocument,
  shieldLock,
  dualProfiles,
  mailEnvelope,
  activeProtection,
}

/// Emblema vetorial escultural em 5 camadas (aura radial, anel orbital com
/// centelhas, medalhão em gradiente, arte central duotone e selo flutuante)
/// para sheets de proteção de conta e conflito de CPF.
///
/// Isolado em [RepaintBoundary] e [ExcludeSemantics]; deriva 100% das cores
/// dos tokens semânticos de `context.tk`.
class AccountSheetHeroEmblem extends StatelessWidget {
  const AccountSheetHeroEmblem({
    super.key,
    required this.kind,
    this.size = 88,
  });

  final AccountEmblemKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final bool isPending = kind == AccountEmblemKind.pendingEmail;
    final Color primary = isPending ? tk.warning : tk.accent;
    final Color primaryInk = isPending ? tk.warningInk : tk.accentInk;
    final Color primarySoft = isPending ? tk.warningSoft : tk.accentSoft;
    final Color badgeFill = isPending ? tk.warning : tk.success;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _AccountHeroEmblemPainter(
              kind: kind,
              primary: primary,
              primaryInk: primaryInk,
              primarySoft: primarySoft,
              badgeFill: badgeFill,
              badgeOnColor: AppTokens.onColor(badgeFill),
              card: tk.card,
              surface: tk.surface,
              raised: tk.raised,
              isDark: tk.isDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountHeroEmblemPainter extends CustomPainter {
  const _AccountHeroEmblemPainter({
    required this.kind,
    required this.primary,
    required this.primaryInk,
    required this.primarySoft,
    required this.badgeFill,
    required this.badgeOnColor,
    required this.card,
    required this.surface,
    required this.raised,
    required this.isDark,
  });

  final AccountEmblemKind kind;
  final Color primary;
  final Color primaryInk;
  final Color primarySoft;
  final Color badgeFill;
  final Color badgeOnColor;
  final Color card;
  final Color surface;
  final Color raised;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2;

    // Camada 1: Aura radial sutil sem halation
    final auraRect = Rect.fromCircle(center: center, radius: r);
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          primary.withValues(alpha: isDark ? 0.24 : 0.14),
          primarySoft.withValues(alpha: isDark ? 0.10 : 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.58, 1.0],
      ).createShader(auraRect);
    canvas.drawCircle(center, r, auraPaint);

    // Camada 2: Anel orbital arquitetônico + arco especular + 3 centelhas
    final orbitR = r * 0.80;
    canvas.drawCircle(
      center,
      orbitR,
      Paint()
        ..color = primaryInk.withValues(alpha: isDark ? 0.26 : 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: orbitR),
      -math.pi * 0.82,
      math.pi * 0.42,
      false,
      Paint()
        ..color = primaryInk.withValues(alpha: isDark ? 0.55 : 0.36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    final glintPaint = Paint()
      ..color = primaryInk.withValues(alpha: isDark ? 0.62 : 0.44)
      ..style = PaintingStyle.fill;
    _drawFourPointSpark(
      canvas,
      Offset(center.dx - r * 0.64, center.dy - r * 0.58),
      r * 0.082,
      glintPaint,
    );
    _drawFourPointSpark(
      canvas,
      Offset(center.dx + r * 0.66, center.dy - r * 0.50),
      r * 0.062,
      glintPaint,
    );
    _drawFourPointSpark(
      canvas,
      Offset(center.dx - r * 0.72, center.dy + r * 0.42),
      r * 0.056,
      glintPaint,
    );

    // Camada 3: Medalhão central elevado com borda hairline e brilho de topo
    final medR = r * 0.62;
    final medRect = Rect.fromCircle(center: center, radius: medR);
    final Color medBottom = Color.lerp(
      surface,
      primarySoft,
      isDark ? 0.32 : 0.40,
    )!;
    canvas.drawCircle(
      center,
      medR,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [card, medBottom],
        ).createShader(medRect),
    );
    canvas.drawCircle(
      center,
      medR,
      Paint()
        ..color = primaryInk.withValues(alpha: isDark ? 0.40 : 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: medR - 1.5),
      -math.pi * 0.84,
      math.pi * 0.54,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.16 : 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round,
    );

    // Camada 4: Arte central vetorial duotone
    switch (kind) {
      case AccountEmblemKind.cpfVault:
        final shieldPath = _buildShieldPath(center, medR);
        _paintDuotoneShield(canvas, center, medR, shieldPath);
        _paintKeyholeCrest(canvas, center, medR);
      case AccountEmblemKind.verifiedAccount:
        final shieldPath = _buildShieldPath(center, medR);
        _paintDuotoneShield(canvas, center, medR, shieldPath);
        _paintPersonSilhouette(canvas, center, medR);
      case AccountEmblemKind.pendingEmail:
        _paintDuotoneEnvelope(canvas, center, medR);
    }

    // Camada 5: Selo flutuante no canto inferior direito com recorte limpo
    final double badgeR = r * 0.27;
    final Offset badgeCenter = Offset(
      center.dx + medR * 0.72,
      center.dy + medR * 0.72,
    );
    canvas.drawCircle(
      badgeCenter,
      badgeR + 2.4,
      Paint()..color = raised,
    );
    canvas.drawCircle(
      badgeCenter,
      badgeR,
      Paint()..color = badgeFill,
    );
    canvas.drawCircle(
      badgeCenter,
      badgeR,
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.24 : 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    final badgeGlyphPaint = Paint()
      ..color = badgeOnColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (badgeR * 0.20).clamp(1.8, 2.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (kind == AccountEmblemKind.pendingEmail) {
      final clockPath = Path()
        ..moveTo(badgeCenter.dx, badgeCenter.dy - badgeR * 0.38)
        ..lineTo(badgeCenter.dx, badgeCenter.dy + badgeR * 0.04)
        ..lineTo(badgeCenter.dx + badgeR * 0.30, badgeCenter.dy + badgeR * 0.20);
      canvas.drawPath(clockPath, badgeGlyphPaint);
    } else {
      final checkPath = Path()
        ..moveTo(badgeCenter.dx - badgeR * 0.36, badgeCenter.dy + badgeR * 0.02)
        ..lineTo(badgeCenter.dx - badgeR * 0.08, badgeCenter.dy + badgeR * 0.30)
        ..lineTo(badgeCenter.dx + badgeR * 0.38, badgeCenter.dy - badgeR * 0.24);
      canvas.drawPath(checkPath, badgeGlyphPaint);
    }
  }

  Path _buildShieldPath(Offset center, double medR) {
    final double sw = medR * 0.92;
    final double sh = medR * 1.06;
    final double topY = center.dy - sh * 0.48;
    final double shoulderY = center.dy - sh * 0.34;
    final double midY = center.dy + sh * 0.06;
    final double tipY = center.dy + sh * 0.50;
    final double halfW = sw * 0.48;

    return Path()
      ..moveTo(center.dx, topY)
      ..quadraticBezierTo(
        center.dx + halfW * 0.54,
        topY + sh * 0.02,
        center.dx + halfW,
        shoulderY,
      )
      ..cubicTo(
        center.dx + halfW,
        midY - sh * 0.06,
        center.dx + halfW * 0.86,
        tipY - sh * 0.22,
        center.dx,
        tipY,
      )
      ..cubicTo(
        center.dx - halfW * 0.86,
        tipY - sh * 0.22,
        center.dx - halfW,
        midY - sh * 0.06,
        center.dx - halfW,
        shoulderY,
      )
      ..quadraticBezierTo(
        center.dx - halfW * 0.54,
        topY + sh * 0.02,
        center.dx,
        topY,
      )
      ..close();
  }

  void _paintDuotoneShield(
    Canvas canvas,
    Offset center,
    double medR,
    Path shieldPath,
  ) {
    canvas.save();
    canvas.clipPath(shieldPath);
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx - medR,
        center.dy - medR,
        center.dx,
        center.dy + medR,
      ),
      Paint()..color = primary.withValues(alpha: isDark ? 0.32 : 0.20),
    );
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        center.dy - medR,
        center.dx + medR,
        center.dy + medR,
      ),
      Paint()..color = primary.withValues(alpha: isDark ? 0.14 : 0.09),
    );
    canvas.restore();

    canvas.drawPath(
      shieldPath,
      Paint()
        ..color = primaryInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.85
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintKeyholeCrest(Canvas canvas, Offset center, double medR) {
    final double holeR = medR * 0.105;
    final Offset holeCenter = Offset(center.dx, center.dy - medR * 0.08);
    final fillPaint = Paint()
      ..color = primaryInk
      ..style = PaintingStyle.fill;

    canvas.drawCircle(holeCenter, holeR, fillPaint);

    final stemTop = holeCenter.dy + holeR * 0.45;
    final stemBottom = center.dy + medR * 0.22;
    final stemPath = Path()
      ..moveTo(center.dx - holeR * 0.52, stemTop)
      ..lineTo(center.dx + holeR * 0.52, stemTop)
      ..lineTo(center.dx + holeR * 0.78, stemBottom)
      ..quadraticBezierTo(
        center.dx,
        stemBottom + holeR * 0.30,
        center.dx - holeR * 0.78,
        stemBottom,
      )
      ..close();
    canvas.drawPath(stemPath, fillPaint);
  }

  void _paintPersonSilhouette(Canvas canvas, Offset center, double medR) {
    final fillPaint = Paint()
      ..color = primaryInk
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(center.dx, center.dy - medR * 0.12),
      medR * 0.115,
      fillPaint,
    );
    final shouldersRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + medR * 0.22),
      width: medR * 0.44,
      height: medR * 0.34,
    );
    canvas.drawArc(
      shouldersRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = primaryInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintDuotoneEnvelope(Canvas canvas, Offset center, double medR) {
    final double ew = medR * 1.06;
    final double eh = medR * 0.76;
    final Rect envRect = Rect.fromCenter(center: center, width: ew, height: eh);
    final RRect envRRect = RRect.fromRectAndRadius(
      envRect,
      const Radius.circular(4.5),
    );

    canvas.drawRRect(
      envRRect,
      Paint()..color = primarySoft.withValues(alpha: isDark ? 0.65 : 0.90),
    );

    canvas.save();
    canvas.clipRRect(envRRect);
    final flapFillPath = Path()
      ..moveTo(envRect.left, envRect.top)
      ..lineTo(envRect.right, envRect.top)
      ..lineTo(center.dx, center.dy + eh * 0.10)
      ..close();
    canvas.drawPath(
      flapFillPath,
      Paint()..color = primary.withValues(alpha: isDark ? 0.30 : 0.22),
    );
    canvas.restore();

    final strokePaint = Paint()
      ..color = primaryInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(envRRect, strokePaint);
    final flapLine = Path()
      ..moveTo(envRect.left + 2, envRect.top + 2)
      ..lineTo(center.dx, center.dy + eh * 0.10)
      ..lineTo(envRect.right - 2, envRect.top + 2);
    canvas.drawPath(flapLine, strokePaint);
  }

  void _drawFourPointSpark(
    Canvas canvas,
    Offset c,
    double radius,
    Paint paint,
  ) {
    final double inner = radius * 0.24;
    final path = Path()
      ..moveTo(c.dx, c.dy - radius)
      ..quadraticBezierTo(c.dx + inner, c.dy - inner, c.dx + radius, c.dy)
      ..quadraticBezierTo(c.dx + inner, c.dy + inner, c.dx, c.dy + radius)
      ..quadraticBezierTo(c.dx - inner, c.dy + inner, c.dx - radius, c.dy)
      ..quadraticBezierTo(c.dx - inner, c.dy - inner, c.dx, c.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AccountHeroEmblemPainter old) =>
      old.kind != kind ||
      old.primary != primary ||
      old.primaryInk != primaryInk ||
      old.primarySoft != primarySoft ||
      old.badgeFill != badgeFill ||
      old.badgeOnColor != badgeOnColor ||
      old.card != card ||
      old.surface != surface ||
      old.raised != raised ||
      old.isDark != isDark;
}

/// Ladrilho squircle vetorial duotone (`40x40 dp` por padrão) para cartões de
/// credencial e benefícios em sheets de conta e CPF.
class AccountDuotoneIconTile extends StatelessWidget {
  const AccountDuotoneIconTile({
    super.key,
    required this.glyph,
    required this.accentColor,
    this.softFillColor,
    this.size = 40,
    this.radius = AppGeometry.iconTileRadius,
  });

  final AccountTileGlyph glyph;
  final Color accentColor;
  final Color? softFillColor;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tk = context.tk;
    final Color topTint = softFillColor ??
        Color.lerp(tk.surface, accentColor, tk.isDark ? 0.18 : 0.12)!;
    final Color bottomTint = Color.lerp(
      topTint,
      tk.card,
      tk.isDark ? 0.35 : 0.45,
    )!;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topTint, bottomTint],
            ),
            border: Border.all(
              color: accentColor.withValues(alpha: tk.isDark ? 0.34 : 0.24),
            ),
          ),
          child: SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _AccountTileGlyphPainter(
                glyph: glyph,
                accentColor: accentColor,
                isDark: tk.isDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountTileGlyphPainter extends CustomPainter {
  const _AccountTileGlyphPainter({
    required this.glyph,
    required this.accentColor,
    required this.isDark,
  });

  final AccountTileGlyph glyph;
  final Color accentColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final double strokeWidth = (s * 0.044).clamp(1.4, 2.0);
    final Color duotone = accentColor.withValues(alpha: isDark ? 0.26 : 0.18);

    final stroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = duotone
      ..style = PaintingStyle.fill;

    final solidFill = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    switch (glyph) {
      case AccountTileGlyph.cpfDocument:
        final cardRect = Rect.fromLTRB(s * 0.16, s * 0.24, s * 0.84, s * 0.76);
        final cardRRect = RRect.fromRectAndRadius(
          cardRect,
          Radius.circular(s * 0.09),
        );
        final photoRect = RRect.fromRectAndRadius(
          Rect.fromLTRB(s * 0.23, s * 0.35, s * 0.43, s * 0.65),
          Radius.circular(s * 0.045),
        );
        canvas.drawRRect(photoRect, fill);
        canvas.drawRRect(
          photoRect,
          Paint()
            ..color = accentColor.withValues(alpha: 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth * 0.8,
        );
        canvas.drawRRect(cardRRect, stroke);
        canvas.drawLine(
          Offset(s * 0.51, s * 0.39),
          Offset(s * 0.74, s * 0.39),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.51, s * 0.50),
          Offset(s * 0.74, s * 0.50),
          stroke,
        );
        canvas.drawLine(
          Offset(s * 0.51, s * 0.61),
          Offset(s * 0.67, s * 0.61),
          stroke,
        );

      case AccountTileGlyph.shieldLock:
        final shield = Path()
          ..moveTo(s * 0.50, s * 0.18)
          ..quadraticBezierTo(s * 0.68, s * 0.20, s * 0.77, s * 0.27)
          ..cubicTo(s * 0.77, s * 0.56, s * 0.69, s * 0.73, s * 0.50, s * 0.83)
          ..cubicTo(s * 0.31, s * 0.73, s * 0.23, s * 0.56, s * 0.23, s * 0.27)
          ..quadraticBezierTo(s * 0.32, s * 0.20, s * 0.50, s * 0.18)
          ..close();
        canvas.drawPath(shield, fill);
        canvas.drawPath(shield, stroke);
        canvas.drawCircle(Offset(s * 0.50, s * 0.45), s * 0.065, solidFill);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.50),
          Offset(s * 0.50, s * 0.62),
          stroke,
        );

      case AccountTileGlyph.dualProfiles:
        // Perfil secundário à direita (camada duotone)
        canvas.drawCircle(Offset(s * 0.63, s * 0.36), s * 0.085, fill);
        canvas.drawCircle(Offset(s * 0.63, s * 0.36), s * 0.085, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(s * 0.63, s * 0.60),
            width: s * 0.32,
            height: s * 0.24,
          ),
          math.pi * 1.05,
          math.pi * 0.90,
          false,
          stroke,
        );

        // Perfil principal à esquerda
        canvas.drawCircle(Offset(s * 0.38, s * 0.38), s * 0.095, fill);
        canvas.drawCircle(Offset(s * 0.38, s * 0.38), s * 0.095, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(s * 0.38, s * 0.64),
            width: s * 0.36,
            height: s * 0.26,
          ),
          math.pi,
          math.pi,
          false,
          stroke,
        );

        // Arco sutil de vínculo único entre os modos
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(s * 0.50, s * 0.68),
            width: s * 0.44,
            height: s * 0.18,
          ),
          math.pi * 0.18,
          math.pi * 0.64,
          false,
          Paint()
            ..color = accentColor.withValues(alpha: 0.72)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth * 0.85
            ..strokeCap = StrokeCap.round,
        );

      case AccountTileGlyph.mailEnvelope:
        final envRect = Rect.fromLTRB(s * 0.16, s * 0.26, s * 0.84, s * 0.74);
        final envRRect = RRect.fromRectAndRadius(
          envRect,
          Radius.circular(s * 0.09),
        );
        canvas.save();
        canvas.clipRRect(envRRect);
        final flap = Path()
          ..moveTo(envRect.left, envRect.top)
          ..lineTo(envRect.right, envRect.top)
          ..lineTo(s * 0.50, s * 0.54)
          ..close();
        canvas.drawPath(flap, fill);
        canvas.restore();
        canvas.drawRRect(envRRect, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(envRect.left + s * 0.03, envRect.top + s * 0.04)
            ..lineTo(s * 0.50, s * 0.54)
            ..lineTo(envRect.right - s * 0.03, envRect.top + s * 0.04),
          stroke,
        );

      case AccountTileGlyph.activeProtection:
        canvas.drawArc(
          Rect.fromLTRB(s * 0.34, s * 0.18, s * 0.66, s * 0.50),
          math.pi,
          math.pi,
          false,
          stroke,
        );
        final bodyRRect = RRect.fromRectAndRadius(
          Rect.fromLTRB(s * 0.24, s * 0.41, s * 0.76, s * 0.81),
          Radius.circular(s * 0.10),
        );
        canvas.drawRRect(bodyRRect, fill);
        canvas.drawRRect(bodyRRect, stroke);
        canvas.drawPath(
          Path()
            ..moveTo(s * 0.39, s * 0.62)
            ..lineTo(s * 0.47, s * 0.69)
            ..lineTo(s * 0.62, s * 0.53),
          stroke,
        );
    }
  }

  @override
  bool shouldRepaint(_AccountTileGlyphPainter old) =>
      old.glyph != glyph ||
      old.accentColor != accentColor ||
      old.isDark != isDark;
}
