import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/boot/app_initialization_service.dart';
import '../../core/ui/app_scaffold.dart';
import '../../core/ui/design_system/design_system.dart';
import '../../core/ui/desperrengue_brand_logo.dart';

/// Estado matemático imutável de um quadro `t ∈ [0, 1]` da coreografia de
/// entrada do **Desperrengue** (4 Atos em 1,8 s a 60/90/120 FPS).
///
/// Projetado sem alocações pesadas nem `repeat()`:
/// - **Ato I (`0%–46%`) — Continuidade Nativa & Arquitetura Casa-D**:
///   fantasma arquitetônico inicial elimina o piscar pós-splash do SO; o
///   medalhão squircle em safira fumê emerge enquanto o monograma Casa-Escudo
///   "D" é traçado com desaceleração ponderada e centelha óptica na ponta.
/// - **Ato II (`33%–68%`) — Selo Turquesa Guardião & Assentamento Físico**:
///   o Check de Resolução entra com curva cinética firme, assentamento por mola
///   subamortecida (`checkSpringScale` + `emblemSpringScale`), pulso háptico
///   discreto, anel concêntrico de ressonância e aura Turquesa controlada.
/// - **Ato III (`42%–86%`) — Varredura Especular & Tipografia Cinética**:
///   reflexo especular diagonal a 35° percorre os vetores sem `saveLayer`;
///   a marca `Desperrengue` sobe por máscara limpa com refinamento de kerning,
///   seguida pela linha-joia Turquesa e assinatura editorial.
/// - **Ato IV (`86%–100%`) — Repouso Sereno & Saída Espacial**:
///   repouso de ~250 ms para fixação óptica antes da dissolução espacial para o
///   `AuthGate` (ou aviso discreto `Conectando...` se o boot passar de 3,2 s).
@immutable
class SplashChoreographyFrame {
  const SplashChoreographyFrame({
    required this.t,
    required this.blueprintGhost,
    required this.atmosphereDepth,
    required this.medallionReveal,
    required this.bezelSweep,
    required this.houseDraw,
    required this.checkDraw,
    required this.checkSpringScale,
    required this.emblemSpringScale,
    required this.traceSpark,
    required this.glow,
    required this.checkBloom,
    required this.rippleProgress,
    required this.sheenProgress,
    required this.motesProgress,
    required this.wordmarkSlide,
    required this.wordmarkOpacity,
    required this.dividerReveal,
    required this.taglineReveal,
  });

  /// Curva arquitetônica ponderada (entrada ágil, desaceleração longa e nobre).
  static const Cubic _easeArchitectural = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Curva cinética firme para chegada do Check e da tipografia.
  static const Cubic _easeStrike = Cubic(0.16, 1.0, 0.30, 1.0);

  /// Curva suave simétrica para varredura de luz especular.
  static const Cubic _easeSilk = Cubic(0.40, 0.0, 0.20, 1.0);

  final double t;
  final double blueprintGhost;
  final double atmosphereDepth;
  final double medallionReveal;
  final double bezelSweep;
  final double houseDraw;
  final double checkDraw;
  final double checkSpringScale;
  final double emblemSpringScale;
  final double traceSpark;
  final double glow;
  final double checkBloom;
  final double rippleProgress;
  final double sheenProgress;
  final double motesProgress;
  final double wordmarkSlide;
  final double wordmarkOpacity;
  final double dividerReveal;
  final double taglineReveal;

  static double segment(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  factory SplashChoreographyFrame.evaluate(double rawT) {
    final t = rawT.clamp(0.0, 1.0);

    // Ato I: continuidade sem piscada + abertura atmosférica + Casa-D
    final blueprintGhost =
        (1.0 - Curves.easeOutCubic.transform(segment(t, 0.0, 0.22))) * 0.85;
    final atmosphereDepth =
        _easeArchitectural.transform(segment(t, 0.0, 0.74));
    final medallionReveal =
        0.22 + 0.78 * _easeArchitectural.transform(segment(t, 0.0, 0.42));
    final bezelSweep = _easeArchitectural.transform(segment(t, 0.04, 0.48));
    final houseDraw = _easeArchitectural.transform(segment(t, 0.02, 0.46));

    // Ato II: Check Turquesa Guardião + micro-assentamento físico (mola)
    final checkDraw = _easeStrike.transform(segment(t, 0.33, 0.56));
    final double checkSpringScale;
    if (t < 0.46) {
      checkSpringScale = 0.94 + 0.06 * segment(t, 0.33, 0.46);
    } else if (t < 0.74) {
      final u = segment(t, 0.46, 0.74);
      checkSpringScale =
          1.0 + 0.052 * math.exp(-5.4 * u) * math.sin(u * math.pi * 2.0);
    } else {
      checkSpringScale = 1.0;
    }

    final double emblemSpringScale;
    if (t < 0.48) {
      emblemSpringScale = 0.935 + 0.065 * medallionReveal;
    } else if (t < 0.78) {
      final u = segment(t, 0.48, 0.78);
      emblemSpringScale =
          1.0 + 0.022 * math.exp(-5.8 * u) * math.sin(u * math.pi * 1.85);
    } else {
      emblemSpringScale = 1.0;
    }

    final traceSpark = t < 0.02 || t > 0.58
        ? 0.0
        : (t > 0.50 ? (1.0 - segment(t, 0.50, 0.58)) : 1.0);

    final glow = math.sin(segment(t, 0.42, 0.84) * math.pi) * 0.65;

    final double checkBloom;
    if (t < 0.38) {
      checkBloom = 0.0;
    } else if (t < 0.58) {
      checkBloom = Curves.easeOutCubic.transform(segment(t, 0.38, 0.58));
    } else {
      final settle = Curves.easeInOutCubic.transform(segment(t, 0.58, 0.90));
      checkBloom = ui.lerpDouble(1.0, 0.44, settle)!;
    }

    final rippleProgress =
        _easeArchitectural.transform(segment(t, 0.47, 0.92));

    // Ato III: varredura especular diagonal + tipografia cinética
    final sheenProgress = (t < 0.52 || t > 0.84)
        ? -1.0
        : _easeSilk.transform(segment(t, 0.52, 0.84));
    final motesProgress = segment(t, 0.42, 1.0);

    final wordmarkSlide = _easeStrike.transform(segment(t, 0.42, 0.74));
    final wordmarkOpacity = Curves.easeOut.transform(segment(t, 0.42, 0.65));
    final dividerReveal = _easeArchitectural.transform(segment(t, 0.54, 0.80));
    final taglineReveal = _easeStrike.transform(segment(t, 0.58, 0.86));

    return SplashChoreographyFrame(
      t: t,
      blueprintGhost: blueprintGhost,
      atmosphereDepth: atmosphereDepth,
      medallionReveal: medallionReveal,
      bezelSweep: bezelSweep,
      houseDraw: houseDraw,
      checkDraw: checkDraw,
      checkSpringScale: checkSpringScale,
      emblemSpringScale: emblemSpringScale,
      traceSpark: traceSpark,
      glow: glow,
      checkBloom: checkBloom,
      rippleProgress: rippleProgress,
      sheenProgress: sheenProgress,
      motesProgress: motesProgress,
      wordmarkSlide: wordmarkSlide,
      wordmarkOpacity: wordmarkOpacity,
      dividerReveal: dividerReveal,
      taglineReveal: taglineReveal,
    );
  }
}

/// Splash coreografada de entrada do **Desperrengue** (Fase 2).
///
/// A Fase 1 é a splash NATIVA do SO (mesmo Azul-Noite Quiet Luxury `#0F172A` +
/// símbolo oficial com Check em Turquesa Guardião `#14B8A6 → #2DD4BF`), sem
/// tela branca nem salto cromático no cold start. O Flutter assume a 60/90/120
/// FPS e coreografa o símbolo oficial Casa-Escudo "D" + Check em 4 Atos
/// (`1,8 s`), executando [init] em paralelo.
class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({
    super.key,
    required this.init,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 1800),
  });

  /// Tarefas concorrentes de inicialização (rodam enquanto a animação toca).
  final Future<BootResult> init;
  final void Function(BootResult result) onFinished;
  final Duration duration;

  static const Color navy = DesperrengueBrandLogoPainter.navyDeep;

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _taglineColor =
      DesperrengueBrandLogoPainter.splashTaglineInk;
  static const Color _statusTextColor =
      DesperrengueBrandLogoPainter.splashStatusInk;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  bool _started = false;
  bool _hapticFired = false;
  bool _reduceMotion = false;
  bool _slowElapsed = false;
  bool _slow = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    _c
      ..addListener(_onTick)
      ..addStatusListener(_onStatus);
    // Se a inicialização demorar (rede/armazenamento lentos), avisa discretamente
    // assim que a coreografia inicial assentar (nunca perde o evento por jank).
    _slowTimer = Timer(const Duration(milliseconds: 3200), () {
      _slowElapsed = true;
      if (mounted && !_c.isAnimating && !_slow) {
        setState(() => _slow = true);
      }
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        _slowElapsed &&
        mounted &&
        !_slow) {
      setState(() => _slow = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = AppMotion.reduced(context) ||
        WidgetsBinding
            .instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    _run();
  }

  void _onTick() {
    if (_hapticFired || _reduceMotion || kIsWeb) return;
    // Pulso háptico tátil único no instante exato em que o Check Turquesa trava.
    if (_c.value >= 0.48) {
      _hapticFired = true;
      unawaited(HapticFeedback.lightImpact().catchError((_) {}));
    }
  }

  Future<void> _run() async {
    // Acessibilidade: com "remover animações", exibe a composição final nítida
    // imediatamente e aguarda apenas a inicialização (nunca pisca nem trava).
    final anim = _reduceMotion
        ? Future<void>.sync(() => _c.value = 1.0)
        : _c.forward().orCancel.catchError((_) {});
    final results = await Future.wait<Object?>([
      anim,
      widget.init,
      if (_reduceMotion) Future<void>.delayed(const Duration(milliseconds: 420)),
    ]);
    if (!mounted) return;
    widget.onFinished(results[1] as BootResult);
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _c
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secondaryAnim = ModalRoute.of(context)?.secondaryAnimation;
    final listenable = secondaryAnim == null
        ? _c
        : Listenable.merge(<Listenable>[_c, secondaryAnim]);
    final reduced = _reduceMotion || AppMotion.reduced(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: AppScaffold(
        backgroundColor: AnimatedSplashScreen.navy,
        extendBody: true,
        body: AnimatedBuilder(
          animation: listenable,
          builder: (context, _) {
            final frame = SplashChoreographyFrame.evaluate(
              reduced ? 1.0 : _c.value,
            );
            final exitRaw =
                reduced ? 0.0 : (secondaryAnim?.value ?? 0.0).clamp(0.0, 1.0);
            final exitT = Curves.easeInCubic.transform(exitRaw);
            final contentOpacity = (1.0 - exitT).clamp(0.0, 1.0);
            final contentScale = 1.0 + 0.032 * exitT;
            final contentOffsetY = -12.0 * exitT;

            final wordmarkSpacing = ui.lerpDouble(
              1.35,
              AppType.display.letterSpacing ?? -0.5,
              frame.wordmarkSlide,
            )!;
            final wordmarkDy = 16.0 * (1.0 - frame.wordmarkSlide);
            final taglineDy = 10.0 * (1.0 - frame.taglineReveal);

            return Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: <Widget>[
                // Warm-up silencioso da fonte de ícones: pré-rasteriza os glifos
                // das primeiras telas para evitar pop-in/jank no 1º frame.
                const Positioned(
                  left: 0,
                  top: 0,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: 0.01,
                        child: SizedBox(
                          width: 1,
                          height: 1,
                          child: OverflowBox(
                            maxWidth: 160,
                            maxHeight: 28,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(Icons.manage_search_rounded),
                                Icon(Icons.handyman_rounded),
                                Icon(Icons.arrow_back_ios_new_rounded),
                                Icon(Icons.visibility_rounded),
                                Icon(Icons.dashboard_rounded),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Camada 1: Claraboia radial profunda Quiet Luxury (bordas 100% em #0F172A)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _SplashBackdropPainter(
                            depth: frame.atmosphereDepth,
                            exitFade: contentOpacity,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Camada 2: Lockup central (Órbita concêntrica + Medalhão + Marca + Assinatura)
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.s24,
                        vertical: AppSpace.s16,
                      ),
                      child: Opacity(
                        opacity: contentOpacity,
                        child: Transform.translate(
                          offset: Offset(0, contentOffsetY),
                          child: Transform.scale(
                            scale: contentScale,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                SizedBox(
                                  width: 144,
                                  height: 144,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    clipBehavior: Clip.none,
                                    children: <Widget>[
                                      // Campo concêntrico (cáustica Turquesa, anéis de
                                      // compasso, onda de confirmação e motas luminosas)
                                      // ancorado exatamente no eixo óptico do medalhão.
                                      Positioned(
                                        width: 420,
                                        height: 420,
                                        child: IgnorePointer(
                                          child: ExcludeSemantics(
                                            child: RepaintBoundary(
                                              child: CustomPaint(
                                                painter:
                                                    _ConcentricAuraPainter(
                                                  depth: frame.atmosphereDepth,
                                                  checkBloom: frame.checkBloom,
                                                  rippleProgress:
                                                      frame.rippleProgress,
                                                  motesProgress:
                                                      frame.motesProgress,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Semantics(
                                        image: true,
                                        label: 'Logotipo Desperrengue',
                                        child: Transform.scale(
                                          scale: frame.emblemSpringScale,
                                          child: RepaintBoundary(
                                            child: SizedBox(
                                              key: const ValueKey<String>(
                                                'splash-brand-medallion',
                                              ),
                                              width: 144,
                                              height: 144,
                                              child: CustomPaint(
                                                painter:
                                                    _EmblemMedallionPainter(
                                                  reveal: frame.medallionReveal,
                                                  bezelSweep: frame.bezelSweep,
                                                  checkBloom: frame.checkBloom,
                                                  sheen: frame.sheenProgress,
                                                ),
                                                foregroundPainter:
                                                    SplashSymbolPainter(
                                                  draw: frame.houseDraw,
                                                  checkDraw: frame.checkDraw,
                                                  glow: frame.glow,
                                                  checkBloom: frame.checkBloom,
                                                  blueprintGhost:
                                                      frame.blueprintGhost,
                                                  traceSpark: frame.traceSpark,
                                                  sheen: frame.sheenProgress,
                                                  checkScale:
                                                      frame.checkSpringScale,
                                                  adaptiveSafeZoneScale: 0.66,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s24),
                                ClipRect(
                                  clipBehavior: frame.wordmarkSlide >= 0.999
                                      ? Clip.none
                                      : Clip.hardEdge,
                                  child: Opacity(
                                    opacity: frame.wordmarkOpacity,
                                    child: Transform.translate(
                                      offset: Offset(0, wordmarkDy),
                                      child: Text(
                                        'Desperrengue',
                                        textAlign: TextAlign.center,
                                        style: AppType.display.copyWith(
                                          color: DesperrengueBrandLogoPainter
                                              .pureWhite,
                                          letterSpacing: wordmarkSpacing,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s12),
                                // Linha-joia Turquesa expandindo simetricamente
                                ExcludeSemantics(
                                  child: Opacity(
                                    opacity: frame.dividerReveal,
                                    child: SizedBox(
                                      width: 56 * frame.dividerReveal,
                                      height: 2,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          gradient: LinearGradient(
                                            colors: <Color>[
                                              DesperrengueBrandLogoPainter
                                                  .brandAccent
                                                  .withValues(alpha: 0.0),
                                              DesperrengueBrandLogoPainter
                                                  .brandAccent,
                                              DesperrengueBrandLogoPainter
                                                  .brandAccentBright,
                                              DesperrengueBrandLogoPainter
                                                  .brandAccent,
                                              DesperrengueBrandLogoPainter
                                                  .brandAccent
                                                  .withValues(alpha: 0.0),
                                            ],
                                            stops: const <double>[
                                              0.0,
                                              0.20,
                                              0.50,
                                              0.80,
                                              1.0,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s12),
                                ClipRect(
                                  clipBehavior: frame.taglineReveal >= 0.999
                                      ? Clip.none
                                      : Clip.hardEdge,
                                  child: Opacity(
                                    opacity: frame.taglineReveal,
                                    child: Transform.translate(
                                      offset: Offset(0, taglineDy),
                                      child: Text(
                                        'Sua casa resolvida com segurança',
                                        key: const ValueKey<String>(
                                          'splash-brand-tagline',
                                        ),
                                        textAlign: TextAlign.center,
                                        style: AppType.bodySm.copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: _taglineColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpace.s20),
                                AnimatedOpacity(
                                  opacity: _slow ? 1.0 : 0.0,
                                  duration: AppMotion.d(context, AppMotion.fade),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const ExcludeSemantics(
                                        child: SizedBox.square(
                                          dimension: 14,
                                          child: CustomPaint(
                                            painter: _SplashStatusRingPainter(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpace.s8),
                                      Text(
                                        'Conectando...',
                                        style: AppType.caption.copyWith(
                                          color: _statusTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Símbolo oficial: Monograma Casa-Escudo "D" (`#FFFFFF`) + Check de Resolução
/// em Turquesa Guardião (`#14B8A6 → #2DD4BF`).
///
/// Delega ao motor vetorial [DesperrengueBrandLogoPainter] para paridade
/// matemática 1:1 com a splash nativa (`assets/splash/logo.png`) e com o
/// Adaptive Icon, expondo canais independentes para coreografia de alta
/// precisão a 120 FPS.
class SplashSymbolPainter extends CustomPainter {
  SplashSymbolPainter({
    required this.draw,
    required this.glow,
    this.checkDraw,
    this.checkBloom = 0.0,
    this.blueprintGhost = 0.0,
    this.traceSpark = 0.0,
    this.sheen = -1.0,
    this.checkScale = 1.0,
    this.adaptiveSafeZoneScale = 0.90,
  });

  /// `0..1`: progresso de traçado da Casa-D (ou acoplado quando [checkDraw] é null).
  final double draw;

  /// `0..1`: intensidade do pulso luminoso nos traços.
  final double glow;

  /// `0..1`: progresso independente do Check Turquesa (opcional).
  final double? checkDraw;

  /// `0..1`: aura radial sob o Check Turquesa (GPU radial, sem blur).
  final double checkBloom;

  /// `0..1`: fantasma arquitetônico inicial para continuidade pós-splash nativa.
  final double blueprintGhost;

  /// `0..1`: intensidade da centelha luminosa na ponta ativa do traço.
  final double traceSpark;

  /// `0..1` (ou `< 0` inativo): varredura especular diagonal a 35°.
  final double sheen;

  /// Micro-escala física do Check em torno do seu centro óptico.
  final double checkScale;

  /// Fração da caixa ocupada pelo monograma (padrão `0.90` por compatibilidade).
  final double adaptiveSafeZoneScale;

  /// Trecho `[0, fraction]` de um caminho (efeito de traço sendo desenhado).
  static Path partial(Path full, double fraction) {
    final out = Path();
    for (final m in full.computeMetrics()) {
      out.addPath(
        m.extractPath(0, m.length * fraction.clamp(0.0, 1.0)),
        Offset.zero,
      );
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    DesperrengueBrandLogoPainter(
      variant: DesperrengueLogoVariant.quietLuxuryNavy,
      includeBackground: false,
      adaptiveSafeZoneScale: adaptiveSafeZoneScale,
      drawProgress: draw,
      checkDrawProgress: checkDraw,
      glowIntensity: glow,
      checkBloomIntensity: checkBloom,
      blueprintGhostOpacity: blueprintGhost,
      traceSparkIntensity: traceSpark,
      sheenProgress: sheen,
      checkScale: checkScale,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(SplashSymbolPainter old) =>
      old.draw != draw ||
      old.glow != glow ||
      old.checkDraw != checkDraw ||
      old.checkBloom != checkBloom ||
      old.blueprintGhost != blueprintGhost ||
      old.traceSpark != traceSpark ||
      old.sheen != sheen ||
      old.checkScale != checkScale ||
      old.adaptiveSafeZoneScale != adaptiveSafeZoneScale;
}

/// Medalhão arquitetônico em safira fumê (`borderRadius: size * 0.26`, paridade
/// exata com [DesperrengueBrandLogo]), com borda hairline progressiva, bisel
/// superior sutil e profundidade óptica sem alocação de camadas offscreen.
class _EmblemMedallionPainter extends CustomPainter {
  const _EmblemMedallionPainter({
    required this.reveal,
    required this.bezelSweep,
    required this.checkBloom,
    required this.sheen,
  });

  final double reveal;
  final double bezelSweep;
  final double checkBloom;
  final double sheen;

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal <= 0.005) return;
    final minSide = math.min(size.width, size.height);
    final rect = Offset.zero & size;
    final radius = Radius.circular(minSide * 0.26);
    final rrect = RRect.fromRectAndRadius(rect.deflate(1.5), radius);
    final center = rect.center;

    // 1. Sombra atmosférica de elevação + aura Turquesa controlada atrás do cofre
    final outerGlowR = minSide * 0.78;
    if (checkBloom > 0.01) {
      final auraPaint = Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.radial(
          center,
          outerGlowR,
          <Color>[
            DesperrengueBrandLogoPainter.brandAccent
                .withValues(alpha: 0.22 * checkBloom),
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: 0.08 * checkBloom),
            DesperrengueBrandLogoPainter.brandAccent.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.54, 1.0],
        );
      canvas.drawCircle(center, outerGlowR, auraPaint);
    }

    // 2. Superfície safira fumê com claraboia óptica superior-esquerda
    final bgPaint = Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.36, size.height * 0.26),
        minSide * 0.92,
        <Color>[
          DesperrengueBrandLogoPainter.navyMedallionHighlight
              .withValues(alpha: 0.96 * reveal),
          DesperrengueBrandLogoPainter.navyMedallionMid
              .withValues(alpha: 0.96 * reveal),
          DesperrengueBrandLogoPainter.navyMedallionAbyss
              .withValues(alpha: 0.98 * reveal),
        ],
        const <double>[0.0, 0.56, 1.0],
      );
    canvas.drawRRect(rrect, bgPaint);

    // 3. Bisel especular superior discreto (sensação de cristal lapidado)
    canvas.save();
    canvas.clipRRect(rrect);
    final bevelPaint = Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(0, size.height * 0.36),
        <Color>[
          DesperrengueBrandLogoPainter.pureWhite
              .withValues(alpha: 0.11 * reveal),
          DesperrengueBrandLogoPainter.pureWhite.withValues(alpha: 0.0),
        ],
      );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.36),
      bevelPaint,
    );

    // Reflexo diagonal cristalino no vidro do medalhão sincronizado com o logo
    if (sheen >= 0.0 && sheen <= 1.0) {
      final strength = math.sin(sheen * math.pi);
      if (strength > 0.01) {
        final pos = -0.45 + sheen * 1.90;
        final glassSheen = Paint()
          ..isAntiAlias = true
          ..shader = ui.Gradient.linear(
            Offset(size.width * (pos - 0.26), size.height * (pos - 0.16)),
            Offset(size.width * (pos + 0.26), size.height * (pos + 0.16)),
            <Color>[
              DesperrengueBrandLogoPainter.pureWhite.withValues(alpha: 0.0),
              DesperrengueBrandLogoPainter.pureWhite
                  .withValues(alpha: 0.16 * strength),
              DesperrengueBrandLogoPainter.brandAccentLuminous
                  .withValues(alpha: 0.12 * strength),
              DesperrengueBrandLogoPainter.pureWhite.withValues(alpha: 0.0),
            ],
            const <double>[0.0, 0.44, 0.58, 1.0],
          );
        canvas.drawRect(rect, glassSheen);
      }
    }
    canvas.restore();

    // 4. Moldura hairline bilateral simétrica (parte da coroa superior em dois
    // arcos espelhados que se encontram na base do squircle)
    if (bezelSweep > 0.005) {
      final left = rrect.left;
      final top = rrect.top;
      final right = rrect.right;
      final bottom = rrect.bottom;
      final cx = (left + right) * 0.5;
      final r = rrect.tlRadiusX;

      final rightHalf = Path()
        ..moveTo(cx, top)
        ..lineTo(right - r, top)
        ..arcToPoint(
          Offset(right, top + r),
          radius: Radius.circular(r),
          clockwise: true,
        )
        ..lineTo(right, bottom - r)
        ..arcToPoint(
          Offset(right - r, bottom),
          radius: Radius.circular(r),
          clockwise: true,
        )
        ..lineTo(cx, bottom);

      final leftHalf = Path()
        ..moveTo(cx, top)
        ..lineTo(left + r, top)
        ..arcToPoint(
          Offset(left, top + r),
          radius: Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(left, bottom - r)
        ..arcToPoint(
          Offset(left + r, bottom),
          radius: Radius.circular(r),
          clockwise: false,
        )
        ..lineTo(cx, bottom);

      final activeRight = bezelSweep >= 0.999
          ? rightHalf
          : SplashSymbolPainter.partial(rightHalf, bezelSweep);
      final activeLeft = bezelSweep >= 0.999
          ? leftHalf
          : SplashSymbolPainter.partial(leftHalf, bezelSweep);

      final rimPaint = Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          Offset(0, 0),
          Offset(size.width, size.height),
          <Color>[
            DesperrengueBrandLogoPainter.pureWhite
                .withValues(alpha: 0.32 * reveal),
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: 0.44 * (0.45 + 0.55 * checkBloom) * reveal),
            DesperrengueBrandLogoPainter.brandAccent
                .withValues(alpha: 0.20 * reveal),
          ],
          const <double>[0.0, 0.52, 1.0],
        );
      canvas.drawPath(activeRight, rimPaint);
      canvas.drawPath(activeLeft, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EmblemMedallionPainter old) =>
      old.reveal != reveal ||
      old.bezelSweep != bezelSweep ||
      old.checkBloom != checkBloom ||
      old.sheen != sheen;
}

/// Claraboia radial Quiet Luxury no plano de fundo completo (bordas 100% em
/// `#0F172A`, sem emenda em telas largas, notch ou barras de gesto).
class _SplashBackdropPainter extends CustomPainter {
  const _SplashBackdropPainter({
    required this.depth,
    required this.exitFade,
  });

  final double depth;
  final double exitFade;

  @override
  void paint(Canvas canvas, Size size) {
    if (depth <= 0.005 || exitFade <= 0.005) return;
    final skyCenter = Offset(size.width * 0.5, size.height * 0.42);
    final skyRadius = math.min(size.width, size.height) * (0.76 + 0.14 * depth);
    final skyPaint = Paint()
      ..isAntiAlias = true
      ..shader = ui.Gradient.radial(
        skyCenter,
        skyRadius,
        <Color>[
          DesperrengueBrandLogoPainter.navyCenterGlow
              .withValues(alpha: 0.52 * depth * exitFade),
          DesperrengueBrandLogoPainter.navyMedallionMid
              .withValues(alpha: 0.24 * depth * exitFade),
          DesperrengueBrandLogoPainter.navyDeep.withValues(alpha: 0.0),
        ],
        const <double>[0.0, 0.48, 1.0],
      );
    canvas.drawCircle(skyCenter, skyRadius, skyPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter old) =>
      old.depth != depth || old.exitFade != exitFade;
}

/// Campo concêntrico ancorado no eixo óptico exato do medalhão (0 px de
/// excentricidade em qualquer viewport/escala): cáustica ambiental Turquesa,
/// anéis arquitetônicos de compasso, onda única de confirmação e 12 motas
/// luminosas determinísticas.
class _ConcentricAuraPainter extends CustomPainter {
  const _ConcentricAuraPainter({
    required this.depth,
    required this.checkBloom,
    required this.rippleProgress,
    required this.motesProgress,
  });

  final double depth;
  final double checkBloom;
  final double rippleProgress;
  final double motesProgress;

  static final List<_LuxuryMote> _motes = () {
    final r = math.Random(239);
    return List<_LuxuryMote>.generate(12, (i) => _LuxuryMote(r, i));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // 1. Cáustica ambiental Turquesa Guardião sincronizada com o Check
    if (checkBloom > 0.005) {
      final causticRadius = 148.0 + 36.0 * checkBloom;
      final causticPaint = Paint()
        ..isAntiAlias = true
        ..shader = ui.Gradient.radial(
          center,
          causticRadius,
          <Color>[
            DesperrengueBrandLogoPainter.brandAccent
                .withValues(alpha: 0.16 * checkBloom),
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: 0.055 * checkBloom),
            DesperrengueBrandLogoPainter.brandAccent.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.52, 1.0],
        );
      canvas.drawCircle(center, causticRadius, causticPaint);
    }

    // 2. Anéis arquitetônicos sutis (preservam o corredor tipográfico inferior
    // sem cruzar a palavra "Desperrengue")
    if (depth > 0.05) {
      final ringAlpha = depth * 0.085;
      final innerR = 90.0 + 5.0 * (1.0 - depth);
      final outerR = 128.0 + 9.0 * (1.0 - depth);

      // Anel interno (r = 90 px): fecha acima do topo do wordmark (96 px)
      final innerPaint = Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..shader = ui.Gradient.linear(
          Offset(center.dx, center.dy - innerR),
          Offset(center.dx, center.dy + innerR),
          <Color>[
            DesperrengueBrandLogoPainter.pureWhite
                .withValues(alpha: ringAlpha * 1.05),
            DesperrengueBrandLogoPainter.pureWhite
                .withValues(alpha: ringAlpha * 0.65),
            DesperrengueBrandLogoPainter.pureWhite.withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.72, 1.0],
        );
      canvas.drawCircle(center, innerR, innerPaint);

      // Anel externo (r = 128 px): dissolve suavemente antes do corredor do título
      final outerPaint = Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..shader = ui.Gradient.linear(
          Offset(center.dx, center.dy - outerR),
          Offset(center.dx, center.dy + 86.0),
          <Color>[
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: ringAlpha * 0.95),
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: ringAlpha * 0.50),
            DesperrengueBrandLogoPainter.brandAccentBright
                .withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.68, 1.0],
        );
      canvas.drawCircle(center, outerR, outerPaint);
    }

    // 3. Onda concêntrica única de confirmação no lock-in do Check Turquesa
    // (suavizada na base para nunca competir com o wordmark)
    if (rippleProgress > 0.005 && rippleProgress < 0.995) {
      final fade = math.pow(1.0 - rippleProgress, 1.65).toDouble();
      final rippleRadius = 74.0 + 114.0 * rippleProgress;
      final ripplePaint = Paint()
        ..isAntiAlias = true
        ..style = PaintingStyle.stroke
        ..strokeWidth = ui.lerpDouble(1.9, 0.45, rippleProgress)!
        ..shader = ui.Gradient.linear(
          Offset(center.dx, center.dy - rippleRadius),
          Offset(center.dx, center.dy + 96.0),
          <Color>[
            DesperrengueBrandLogoPainter.brandAccentLuminous
                .withValues(alpha: 0.46 * fade),
            DesperrengueBrandLogoPainter.brandAccentLuminous
                .withValues(alpha: 0.30 * fade),
            DesperrengueBrandLogoPainter.brandAccentLuminous
                .withValues(alpha: 0.0),
          ],
          const <double>[0.0, 0.76, 1.0],
        );
      canvas.drawCircle(center, rippleRadius, ripplePaint);
    }

    // 4. Constelação discreta de motas luminosas no halo superior/lateral
    if (motesProgress > 0.005 && motesProgress < 0.995) {
      final motePaint = Paint()..isAntiAlias = true;
      for (final m in _motes) {
        final localT =
            ((motesProgress - m.delay) / (1.0 - m.delay)).clamp(0.0, 1.0);
        if (localT <= 0.0 || localT >= 1.0) continue;
        final ease = Curves.easeOutCubic.transform(localT);
        final alpha =
            (localT < 0.22 ? localT / 0.22 : (1.0 - localT) / 0.78)
                .clamp(0.0, 1.0) *
            m.peakAlpha;
        final radius = m.startDist + m.travel * ease;
        final angle = m.angle + m.driftAngle * ease;
        final pos = Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius - 10.0 * ease,
        );
        final dotR = m.radius * (1.0 - 0.30 * localT);
        motePaint.color = m.color.withValues(alpha: alpha);
        canvas.drawCircle(pos, dotR, motePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricAuraPainter old) =>
      old.depth != depth ||
      old.checkBloom != checkBloom ||
      old.rippleProgress != rippleProgress ||
      old.motesProgress != motesProgress;
}

class _LuxuryMote {
  _LuxuryMote(math.Random r, int index)
      // Distribuição no arco superior e lateral (-202° .. +22°): preserva o
      // corredor inferior do wordmark e da assinatura completamente limpo.
      : angle = (-202.0 + (index / 11.0) * 224.0) * (math.pi / 180.0) +
            (r.nextDouble() - 0.5) * 0.16,
        driftAngle = (r.nextDouble() - 0.5) * 0.18,
        startDist = 72.0 + r.nextDouble() * 20.0,
        travel = 34.0 + r.nextDouble() * 40.0,
        delay = r.nextDouble() * 0.26,
        radius = 1.3 + r.nextDouble() * 1.3,
        peakAlpha = 0.34 + r.nextDouble() * 0.32,
        color = index.isEven
            ? DesperrengueBrandLogoPainter.brandAccentLuminous
            : DesperrengueBrandLogoPainter.pureWhite;

  final double angle;
  final double driftAngle;
  final double startDist;
  final double travel;
  final double delay;
  final double radius;
  final double peakAlpha;
  final Color color;
}

/// Anel orbital discreto em Turquesa Guardião exibido ao lado de
/// "Conectando..." apenas quando o boot ultrapassa 3,2 s (zero ticker ocioso).
class _SplashStatusRingPainter extends CustomPainter {
  const _SplashStatusRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1.2);
    final trackPaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = DesperrengueBrandLogoPainter.brandAccent.withValues(alpha: 0.22);
    canvas.drawOval(rect, trackPaint);

    final arcPaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = DesperrengueBrandLogoPainter.brandAccentBright;
    canvas.drawArc(rect, -math.pi * 0.5, math.pi * 1.45, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashStatusRingPainter oldDelegate) => false;
}

/// Confetes sutis: 28 peças determinísticas (mesma "chuva" sempre), que caem,
/// giram e somem. Mantido exportado para telas de celebração (ex.: recarga de
/// saldo concluída). Sem alocação por frame além do Paint.
class ConfettiPainter extends CustomPainter {
  ConfettiPainter({required this.progress});

  final double progress;

  static final List<Color> _colors = [
    DesperrengueBrandLogoPainter.pureWhite,
    DesperrengueBrandLogoPainter.brandAccent,
    AppTokens.dark.providerAccent,
    AppTokens.light.star,
  ];
  static final List<_Piece> _pieces = () {
    final r = math.Random(7);
    return List.generate(28, (i) => _Piece(r, i));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint();
    for (final p in _pieces) {
      final t = ((progress - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final x = size.width * p.x + math.sin(t * math.pi * 2 * p.sway) * 14;
      final y = size.height * (.30 + .55 * t * p.speed) - 40 * (1 - t);
      final alpha = (t < .15 ? t / .15 : (1 - t)).clamp(0.0, 1.0) * .8;
      paint.color = p.color.withValues(alpha: alpha);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(t * p.spin)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * .5,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.progress != progress;
}

class _Piece {
  _Piece(math.Random r, int i)
      : x = .08 + r.nextDouble() * .84,
        delay = r.nextDouble() * .35,
        speed = .7 + r.nextDouble() * .5,
        sway = 1 + r.nextDouble() * 1.5,
        spin = (r.nextDouble() - .5) * 12,
        size = 5 + r.nextDouble() * 5,
        color = ConfettiPainter._colors[i % ConfettiPainter._colors.length];

  final double x, delay, speed, sway, spin, size;
  final Color color;
}
