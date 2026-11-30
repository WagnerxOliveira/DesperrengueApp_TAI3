import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:desperrengue_app/core/boot/app_initialization_service.dart';
import 'package:desperrengue_app/core/state/theme_controller.dart';
import 'package:desperrengue_app/core/ui/app_theme.dart';
import 'package:desperrengue_app/core/ui/desperrengue_brand_logo.dart';
import 'package:desperrengue_app/features/boot/animated_splash_screen.dart';
import 'package:desperrengue_app/features/boot/boot_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SplashChoreographyFrame — matemática dos 4 Atos', () {
    test('t = 0.0 garante continuidade nativa sem piscada', () {
      final f = SplashChoreographyFrame.evaluate(0.0);
      expect(f.blueprintGhost, greaterThan(0.70));
      expect(f.medallionReveal, greaterThan(0.20));
      expect(f.houseDraw, equals(0.0));
      expect(f.checkDraw, equals(0.0));
      expect(f.wordmarkOpacity, equals(0.0));
      expect(f.taglineReveal, equals(0.0));
      expect(f.sheenProgress, lessThan(0.0));
    });

    test('Ato I (t = 0.25): Casa-D traçando com centelha óptica ativa antes do Check', () {
      final f = SplashChoreographyFrame.evaluate(0.25);
      expect(f.houseDraw, greaterThan(0.40));
      expect(f.houseDraw, lessThan(1.0));
      expect(f.bezelSweep, greaterThan(0.30));
      expect(f.traceSpark, equals(1.0));
      expect(f.checkDraw, equals(0.0));
    });

    test('Ato II (t = 0.54): Check travando com micro-mola física e onda de confirmação', () {
      final f = SplashChoreographyFrame.evaluate(0.54);
      expect(f.houseDraw, equals(1.0));
      expect(f.checkDraw, greaterThan(0.95));
      expect(f.checkSpringScale, greaterThan(1.0));
      expect(f.checkSpringScale, lessThan(1.06));
      expect(f.emblemSpringScale, greaterThan(1.0));
      expect(f.emblemSpringScale, lessThan(1.03));
      expect(f.rippleProgress, greaterThan(0.0));
      expect(f.wordmarkOpacity, greaterThan(0.50));
      expect(f.taglineReveal, equals(0.0));
    });

    test('Ato III (t = 0.68): varredura especular diagonal ativa e tipografia subindo', () {
      final f = SplashChoreographyFrame.evaluate(0.68);
      expect(f.sheenProgress, inInclusiveRange(0.0, 1.0));
      expect(f.wordmarkOpacity, equals(1.0));
      expect(f.dividerReveal, greaterThan(0.50));
      expect(f.taglineReveal, greaterThan(0.30));
    });

    test('Ato IV (t = 1.0): repouso sereno perfeito e clamp para fora de faixa', () {
      final end = SplashChoreographyFrame.evaluate(1.0);
      expect(end.blueprintGhost, equals(0.0));
      expect(end.houseDraw, equals(1.0));
      expect(end.checkDraw, equals(1.0));
      expect(end.checkSpringScale, equals(1.0));
      expect(end.emblemSpringScale, equals(1.0));
      expect(end.traceSpark, equals(0.0));
      expect(end.sheenProgress, equals(-1.0));
      expect(end.wordmarkOpacity, equals(1.0));
      expect(end.wordmarkSlide, equals(1.0));
      expect(end.dividerReveal, equals(1.0));
      expect(end.taglineReveal, equals(1.0));
      expect(end.checkBloom, closeTo(0.44, 0.02));

      final clampedLo = SplashChoreographyFrame.evaluate(-2.0);
      final clampedHi = SplashChoreographyFrame.evaluate(5.0);
      expect(clampedLo.t, equals(0.0));
      expect(clampedHi.t, equals(1.0));
    });
  });

  group('SplashSymbolPainter & DesperrengueBrandLogoPainter — contratos de pintura', () {
    test('shouldRepaint detecta qualquer canal de animação isoladamente', () {
      final base = SplashSymbolPainter(
        draw: 0.8,
        checkDraw: 0.5,
        glow: 0.2,
        checkBloom: 0.4,
        blueprintGhost: 0.1,
        traceSpark: 0.6,
        sheen: 0.3,
        checkScale: 1.02,
        adaptiveSafeZoneScale: 0.66,
      );
      expect(
        base.shouldRepaint(
          SplashSymbolPainter(
            draw: 0.8,
            checkDraw: 0.5,
            glow: 0.2,
            checkBloom: 0.4,
            blueprintGhost: 0.1,
            traceSpark: 0.6,
            sheen: 0.3,
            checkScale: 1.02,
            adaptiveSafeZoneScale: 0.66,
          ),
        ),
        isFalse,
      );
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.6, glow: 0.2)), isTrue);
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.5, glow: 0.2, sheen: 0.4)), isTrue);
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.5, glow: 0.2, checkScale: 1.0)), isTrue);
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.5, glow: 0.2, traceSpark: 0.0)), isTrue);
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.5, glow: 0.2, checkBloom: 0.0)), isTrue);
      expect(base.shouldRepaint(SplashSymbolPainter(draw: 0.8, checkDraw: 0.5, glow: 0.2, blueprintGhost: 0.0)), isTrue);
    });

    test('DesperrengueBrandLogoPainter pinta sem exceção em todos os estágios', () {
      for (final t in const <double>[0.0, 0.15, 0.45, 0.55, 0.70, 1.0]) {
        final f = SplashChoreographyFrame.evaluate(t);
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 144, 144));
        DesperrengueBrandLogoPainter(
          variant: DesperrengueLogoVariant.quietLuxuryNavy,
          includeBackground: false,
          adaptiveSafeZoneScale: 0.66,
          drawProgress: f.houseDraw,
          checkDrawProgress: f.checkDraw,
          glowIntensity: f.glow,
          checkBloomIntensity: f.checkBloom,
          blueprintGhostOpacity: f.blueprintGhost,
          traceSparkIntensity: f.traceSpark,
          sheenProgress: f.sheenProgress,
          checkScale: f.checkSpringScale,
        ).paint(canvas, const Size(144, 144));
        recorder.endRecording().dispose();
      }
    });
  });

  group('AnimatedSplashScreen — ciclo de vida, acessibilidade e responsividade', () {
    testWidgets('exibe medalhão, marca, assinatura e semântica correta', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: AnimatedSplashScreen(
            init: Completer<BootResult>().future,
            onFinished: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1800));

      expect(find.byKey(const ValueKey<String>('splash-brand-medallion')), findsOneWidget);
      expect(find.text('Desperrengue'), findsOneWidget);
      expect(find.text('Sua casa resolvida com segurança'), findsOneWidget);
      expect(find.bySemanticsLabel('Logotipo Desperrengue'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('init lento exibe "Conectando..." mesmo sob salto único de relógio', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: AnimatedSplashScreen(
            init: Completer<BootResult>().future,
            onFinished: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pump(const Duration(milliseconds: 220));

      final animOpacity = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
      expect(animOpacity.opacity, equals(1.0));
      expect(find.text('Conectando...'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('disableAnimations (MediaQuery) renderiza estado final imediato e conclui rápido', (tester) async {
      BootResult? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: AnimatedSplashScreen(
            init: Future<BootResult>.value(
              const BootResult(theme: AppThemeMode.light, backendReady: true),
            ),
            onFinished: (r) => result = r,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Desperrengue'), findsOneWidget);
      expect(find.text('Sua casa resolvida com segurança'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 450));
      expect(result, isNotNull);
      expect(result!.backendReady, isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('dispose precoce cancela timers sem vazamento nem exceção', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AnimatedSplashScreen(
            init: Completer<BootResult>().future,
            onFinished: (_) {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('fadeRoute executa transição espacial da splash para destino sem erros', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.resolve(null, Brightness.light),
          home: Builder(
            builder: (context) => AnimatedSplashScreen(
              init: Future<BootResult>.value(
                const BootResult(theme: AppThemeMode.system, backendReady: true),
              ),
              onFinished: (_) {
                Navigator.of(context).pushReplacement(
                  fadeRoute(const Scaffold(body: Center(child: Text('Destino Pronto')))),
                );
              },
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 1900));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Destino Pronto'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final cfg in const <(String, Size, double)>[
      ('compacto SE 320x568 @ 1.5x', Size(320, 568), 1.5),
      ('mobile 390x844 @ 1.0x', Size(390, 844), 1.0),
      ('paisagem 800x600 @ 1.25x', Size(800, 600), 1.25),
      ('desktop Web 1280x800 @ 1.0x', Size(1280, 800), 1.0),
    ]) {
      testWidgets('zero overflow em ${cfg.$1}', (tester) async {
        tester.view.physicalSize = cfg.$2;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.resolve(null, Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(cfg.$3),
              ),
              child: child!,
            ),
            home: AnimatedSplashScreen(
              init: Completer<BootResult>().future,
              onFinished: (_) {},
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 950));
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(milliseconds: 900));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 4));
      });
    }
  });

  group('Paridade cromática Fase 1 (OS) ↔ Fase 2 (Flutter)', () {
    Future<({int turquoise, int staleOrange})> scanSplashAsset(String relPath) async {
      final bytes = File(relPath).readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final bd = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      frame.image.dispose();
      codec.dispose();
      final data = bd!.buffer.asUint8List();
      var turquoise = 0;
      var staleOrange = 0;
      for (var i = 0; i < data.length; i += 4) {
        final r = data[i];
        final g = data[i + 1];
        final b = data[i + 2];
        final a = data[i + 3];
        if (a < 180) continue;
        if (g > r + 60 && b > r + 40) turquoise++;
        if (r > 210 && g > 70 && g < 150 && b < 40) staleOrange++;
      }
      return (turquoise: turquoise, staleOrange: staleOrange);
    }

    test('assets/splash/logo.png e android12splash.png usam Turquesa Guardião e zero laranja legado', () async {
      for (final path in const <String>[
        'assets/splash/logo.png',
        'android/app/src/main/res/drawable-xxxhdpi/android12splash.png',
        'web/splash/img/light-1x.png',
      ]) {
        final stats = await scanSplashAsset(path);
        expect(
          stats.turquoise,
          greaterThan(100),
          reason: '$path deve conter o Check em Turquesa Guardião (#14B8A6→#2DD4BF)',
        );
        expect(
          stats.staleOrange,
          equals(0),
          reason: '$path não pode conter pixels do laranja legado (#FF6D00)',
        );
      }
    });
  });
}
