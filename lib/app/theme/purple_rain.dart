import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/purple_rain_flagship.dart';
import 'theme.dart';

// ============================================================================
// PURPLE RAIN THEME BUILDER — VELVET AMETHYST STORM & MOONLIT RAIN-GLASS
// ============================================================================

AppTheme buildPurpleRainTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.ralewayTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Luminous Amethyst Lavender (~8.6:1 with ink, ~8.0:1 on surface, ~7.0:1 on surfaceVariant)
  // + Electric Orchid-Rose (~9.3:1 with ink, ~8.6:1 on surface, ~7.5:1 on surfaceVariant).
  const primary = Color(0xFFC599FF);
  const primaryVariant = Color(0xFF9F6BF2);
  const accent = Color(0xFFF48CEB);
  const background = Color(0xFF10091E);
  const surface = Color(0xFF1A102E);
  const surfaceVariant = Color(0xFF261942);
  const textPrimary = Color(0xFFF3EEFF);
  const textSecondary = Color(0xFFC1B3DE);

  return AppTheme(
    type: ThemeType.purpleRain,
    isDark: true,

    // Primary: luminous amethyst lavender
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF150924),

    // Accent: electric orchid-rose
    accentColor: accent,
    onAccent: const Color(0xFF1C081B),

    // Backgrounds: velvet storm-indigo ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: moonlit rain-mist white & soft storm lavender
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF756594),

    // UI colors
    divider: const Color(0xFF3E2D63),
    toolbarColor: surface,
    error: const Color(0xFFFF7A98),
    success: const Color(0xFF66E2B8),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF332454),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30C599FF),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Raleway poetic atmospheric headings + Inter clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.75,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.purpleRain,
    flagship: buildPurpleRainFlagshipConfig(),
  );
}

// ============================================================================
// PURPLE RAIN BACKGROUND — STATELESS ZERO-BLUR VELVET AMETHYST STORM
// ============================================================================

class PurpleRainBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  /// Optional legacy controls retained for API compatibility.
  final double motion;
  final double density;
  final bool showLightning;
  final bool showSplashes;

  const PurpleRainBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
    this.motion = 0.5,
    this.density = 0.6,
    this.showLightning = false,
    this.showSplashes = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = enableAnimation && !disableAnimations && motion > 0.0;

    final controller = useAnimationController(
      duration: ThemeType.purpleRain.animationDuration,
    );

    useEffect(() {
      if (shouldAnimate) {
        controller.repeat();
      } else {
        controller.stop();
        controller.value = 0.25;
      }
      return null;
    }, [shouldAnimate]);

    final scene = useMemoized(_PurpleRainSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _PurpleRainPainter(
          progress: controller,
          scene: scene,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
          density: density,
          showSplashes: showSplashes,
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// A looping particle. Every field is a unit value scaled by the painter.
class _Drop {
  final double x;
  final double y;
  final double size;
  final double phase;
  final int cycles;

  const _Drop(this.x, this.y, this.size, this.phase, this.cycles);
}

/// One skyline block: [x] and [width] as fractions of the canvas width,
/// [height] in units, plus which of its windows are lit.
class _Block {
  final double x;
  final double width;
  final double height;
  final int roof;
  final int seed;

  const _Block(this.x, this.width, this.height, this.roof, this.seed);
}

class _PurpleRainSceneData {
  final List<_Drop> rain;
  final List<_Drop> ripples;
  final List<_Drop> beads;
  final List<_Drop> clouds;
  final List<_Block> farBlocks;
  final List<_Block> nearBlocks;

  const _PurpleRainSceneData({
    required this.rain,
    required this.ripples,
    required this.beads,
    required this.clouds,
    required this.farBlocks,
    required this.nearBlocks,
  });

  factory _PurpleRainSceneData.generate() {
    final rng = math.Random(198407);

    List<_Drop> drops(int count, int minCycles, int spread) => List.generate(
          count,
          (i) => _Drop(
            rng.nextDouble(),
            rng.nextDouble(),
            rng.nextDouble(),
            rng.nextDouble(),
            minCycles + rng.nextInt(spread),
          ),
        );

    // [sag] lowers the middle so the sky stays open behind the content.
    List<_Block> blocks(double minHeight, double extra, double sag) {
      final result = <_Block>[];
      var x = -0.02;
      while (x < 1.0) {
        final width = 0.045 + rng.nextDouble() * 0.055;
        final side = ((x + width / 2) - 0.5).abs() * 2;
        final height = (minHeight + rng.nextDouble() * extra) * (1 - sag + sag * side);
        result.add(_Block(x, width, height, rng.nextInt(5), rng.nextInt(1 << 20)));
        x += width + 0.003;
      }
      return result;
    }

    return _PurpleRainSceneData(
      rain: drops(300, 40, 30),
      ripples: drops(44, 36, 24),
      beads: drops(26, 1, 3),
      clouds: drops(9, 1, 2),
      farBlocks: blocks(0.17, 0.17, 0.35),
      nearBlocks: blocks(0.07, 0.19, 0.55),
    );
  }
}

class _PurpleRainPainter extends CustomPainter {
  final Animation<double> progress;
  final _PurpleRainSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final double density;
  final bool showSplashes;

  static const double _twoPi = math.pi * 2.0;
  static const double _street = 0.83;
  static const double _slant = 0.16;
  static const Color _skyTop = Color(0xFF090414);
  static const Color _skyUpper = Color(0xFF180C32);
  static const Color _skyMid = Color(0xFF34185C);
  static const Color _skyLow = Color(0xFF6A2C7E);
  static const Color _cloudBody = Color(0xFF160A2C);
  static const Color _farStone = Color(0xFF2A1547);
  static const Color _nearStone = Color(0xFF150A27);
  static const Color _ink = Color(0xFF07030E);
  static const Color _rainSilver = Color(0xFFD9E4FF);
  static const Color _lampWarm = Color(0xFFFFD9A8);

  _PurpleRainPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.density,
    required this.showSplashes,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Every motion uses a whole number of cycles of t, so the loop is seamless.
    final t = progress.value;
    final glow = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);
    final unit = size.shortestSide.clamp(240.0, 900.0);

    _paintSky(canvas, size, t, glow);
    _paintClouds(canvas, size, t, glow);
    _paintCity(canvas, size, t, glow, unit);
    _paintStreet(canvas, size, t, glow, unit);
    _paintRain(canvas, size, t, glow, far: true);
    _paintLamps(canvas, size, t, glow, unit);
    _paintWalker(canvas, size, t, glow, unit);
    if (showSplashes) _paintSplashes(canvas, size, t, glow, unit);
    _paintRain(canvas, size, t, glow, far: false);
    _paintGlassBeads(canvas, size, t, glow, unit);
    _paintVignette(canvas, size, glow);
  }

  Color _fade(Color color, double alpha) => color.withValues(alpha: alpha.clamp(0.0, 1.0));

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width
    ..color = color;

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..shader = ui.Gradient.radial(center, radius, [color, _fade(color, 0)]),
    );
  }

  void _paintSky(Canvas canvas, Size size, double t, double glow) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height * _street),
          const [_skyTop, _skyUpper, _skyMid, _skyLow],
          const [0.0, 0.36, 0.72, 1.0],
        ),
    );

    // City glow rising from behind the rooftops.
    _glow(
        canvas, Offset(size.width * 0.5, size.height * 0.72), size.longestSide * 0.40, _fade(accentColor, 0.20 * glow));

    final moon = Offset(size.width * 0.76, size.height * 0.17);
    final radius = (size.shortestSide * 0.075).clamp(16.0, 62.0);
    final breathe = 0.94 + 0.06 * math.sin(_twoPi * 2 * t);
    _glow(canvas, moon, radius * 5.5 * breathe, _fade(primaryColor, 0.30 * glow));
    canvas.drawCircle(
      moon,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          moon - Offset(radius * 0.3, radius * 0.3),
          radius * 1.5,
          [_fade(_rainSilver, 0.95 * glow), _fade(primaryColor, 0.80 * glow)],
        ),
    );
    for (final (dx, dy, r) in const [(0.28, -0.15, 0.20), (-0.30, 0.20, 0.15), (0.05, 0.45, 0.11)]) {
      canvas.drawCircle(moon + Offset(dx, dy) * radius, radius * r, _fill(_fade(_skyMid, 0.22)));
    }
  }

  void _paintClouds(Canvas canvas, Size size, double t, double glow) {
    for (var i = 0; i < scene.clouds.length; i++) {
      final c = scene.clouds[i];
      final radius = size.width * (0.15 + 0.14 * c.size);
      final span = size.width + radius * 2;
      final center = Offset((c.x * span + t * span * c.cycles) % span - radius, size.height * (0.03 + 0.30 * c.y));

      // A dark belly with a thin lit crest reads as a heavy storm cloud.
      void puff(Offset offset, double scale, Color color) {
        canvas.save();
        canvas.translate(center.dx + offset.dx, center.dy + offset.dy);
        canvas.scale(1.0, 0.24);
        canvas.drawCircle(
          Offset.zero,
          radius * scale,
          Paint()
            ..shader = ui.Gradient.radial(
              Offset.zero,
              radius * scale,
              [color, _fade(color, color.a * 0.7), _fade(color, 0)],
              const [0.0, 0.6, 1.0],
            ),
        );
        canvas.restore();
      }

      puff(Offset(0, -radius * 0.07), 0.8, _fade(primaryColor, 0.13 * glow));
      puff(Offset.zero, 1.0, _fade(_cloudBody, 0.66 * glow));
      puff(Offset(-radius * 0.45, radius * 0.03), 0.6, _fade(_cloudBody, 0.55 * glow));
      puff(Offset(radius * 0.50, radius * 0.01), 0.55, _fade(_cloudBody, 0.55 * glow));
    }
  }

  void _paintCity(Canvas canvas, Size size, double t, double glow, double unit) {
    final base = size.height * _street;

    void skyline(List<_Block> blocks, Color stone, double windowAlpha, {required bool near}) {
      final cell = unit * (near ? 0.026 : 0.019);
      for (final b in blocks) {
        final left = b.x * size.width;
        final width = b.width * size.width;
        final top = base - b.height * unit;
        final body = _fill(stone);
        canvas.drawRect(Rect.fromLTRB(left, top, left + width, base), body);

        switch (b.roof) {
          case 0: // Water tower.
            final tank = Rect.fromLTWH(left + width * 0.28, top - cell * 2.2, width * 0.44, cell * 1.4);
            canvas.drawRect(tank, body);
            canvas.drawPath(
              Path()..addPolygon([tank.topLeft, Offset(tank.center.dx, tank.top - cell * 0.8), tank.topRight], true),
              body,
            );
            canvas.drawLine(tank.bottomLeft, Offset(tank.left, top), _line(stone, 2));
            canvas.drawLine(tank.bottomRight, Offset(tank.right, top), _line(stone, 2));
          case 1: // Antenna with a blinking beacon.
            final tip = Offset(left + width / 2, top - cell * 3);
            canvas.drawLine(Offset(tip.dx, top), tip, _line(stone, 2));
            final blink = math.max(0.0, math.sin(_twoPi * (24 * t + b.x * 3)));
            _glow(canvas, tip, cell * 0.8, _fade(accentColor, blink * glow));
          case 2: // Stepped crown.
            canvas.drawRect(Rect.fromLTWH(left + width * 0.18, top - cell, width * 0.64, cell), body);
            canvas.drawRect(Rect.fromLTWH(left + width * 0.34, top - cell * 2, width * 0.32, cell), body);
        }
        // Wet edge catching the moonlight.
        canvas.drawLine(Offset(left, top), Offset(left + width, top), _line(_fade(primaryColor, 0.40 * glow), 1));

        final rng = math.Random(b.seed);
        for (var y = top + cell * 0.6; y < base - cell; y += cell) {
          for (var x = left + cell * 0.4; x < left + width - cell * 0.6; x += cell * 0.82) {
            final pick = rng.nextDouble();
            if (pick > 0.30) continue;
            final color = pick < 0.16 ? _lampWarm : (pick < 0.24 ? accentColor : primaryColor);
            // A few windows switch off and on again during the loop.
            final off = pick < 0.02 && math.sin(_twoPi * (6 * t + pick * 40)) > 0.4;
            canvas.drawRect(
              Rect.fromLTWH(x, y, cell * 0.40, cell * 0.52),
              _fill(_fade(color, (off ? 0.06 : windowAlpha) * glow)),
            );
          }
        }
      }
    }

    skyline(scene.farBlocks, _farStone, 0.42, near: false);
    // Mist between the two rows.
    final mist = Rect.fromLTRB(0, base - unit * 0.16, size.width, base);
    canvas.drawRect(
      mist,
      Paint()
        ..shader = ui.Gradient.linear(
            mist.topCenter, mist.bottomCenter, [_fade(primaryColor, 0), _fade(primaryColor, 0.22 * glow)]),
    );
    skyline(scene.nearBlocks, _nearStone, 0.74, near: true);
  }

  /// Lamp positions as fractions of the width.
  static const List<double> _lampX = [0.14, 0.86];

  Offset _lampHead(Size size, double unit, double x) => Offset(size.width * x, size.height * 0.925 - unit * 0.30);

  /// A broken, wavering column of light on the wet road.
  void _reflect(Canvas canvas, Size size, double t, double x, Color color, double width, double strength) {
    final top = size.height * _street;
    final depth = size.height - top;
    for (var i = 0; i < 14; i++) {
      final v = i / 14;
      final wobble = math.sin(_twoPi * (20 * t + i * 0.23) + x) * (2 + 7 * v);
      final span = width * (0.55 + 0.45 * math.sin(i * 2.7 + x).abs());
      final y = top + 3 + depth * v;
      canvas.drawLine(
        Offset(x + wobble - span / 2, y),
        Offset(x + wobble + span / 2, y),
        _line(_fade(color, strength * (1 - v * 0.75)), 1.5 + 2.5 * v),
      );
    }
  }

  void _paintStreet(Canvas canvas, Size size, double t, double glow, double unit) {
    final top = size.height * _street;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, size.height),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, top),
          Offset(0, size.height),
          const [Color(0xFF3A1A55), Color(0xFF160A28), _ink],
          const [0.0, 0.45, 1.0],
        ),
    );
    canvas.drawLine(Offset(0, top), Offset(size.width, top), _line(_fade(primaryColor, 0.45 * glow), 1.2));

    for (var i = 0; i < scene.nearBlocks.length; i++) {
      final b = scene.nearBlocks[i];
      final color = [_lampWarm, accentColor, primaryColor][i % 3];
      _reflect(canvas, size, t, (b.x + b.width / 2) * size.width, color, b.width * size.width * 0.45, 0.26 * glow);
    }
    _reflect(canvas, size, t, size.width * 0.76, _rainSilver, unit * 0.10, 0.42 * glow);
    for (final x in _lampX) {
      _reflect(canvas, size, t, size.width * x, _lampWarm, unit * 0.09, 0.70 * glow);
    }
  }

  void _paintLamps(Canvas canvas, Size size, double t, double glow, double unit) {
    for (var i = 0; i < _lampX.length; i++) {
      final head = _lampHead(size, unit, _lampX[i]);
      final foot = Offset(head.dx, size.height * 0.925);
      final hum = 0.92 + 0.08 * math.sin(_twoPi * (9 * t + i * 0.4));

      final cone = Path()
        ..addPolygon([
          head + Offset(-unit * 0.018, 0),
          head + Offset(unit * 0.018, 0),
          foot + Offset(unit * 0.13, 0),
          foot + Offset(-unit * 0.13, 0),
        ], true);
      canvas.drawPath(
        cone,
        Paint()..shader = ui.Gradient.linear(head, foot, [_fade(_lampWarm, 0.34 * hum * glow), _fade(_lampWarm, 0.02)]),
      );

      // Rain lights up where it crosses the beam.
      canvas.save();
      canvas.clipPath(cone);
      for (var k = 0; k < 26; k++) {
        final d = scene.rain[k + i * 26];
        final fall = (d.phase + t * d.cycles) % 1.0;
        final at = Offset(head.dx + (d.x - 0.5) * unit * 0.26, head.dy + fall * (foot.dy - head.dy));
        final len = unit * 0.026;
        canvas.drawLine(at, at + Offset(len * _slant, len), _line(_fade(_lampWarm, 0.75 * glow), 1.3));
      }
      canvas.restore();

      final iron = _line(_ink, unit * 0.010);
      canvas.drawLine(foot, head + Offset(0, unit * 0.02), iron);
      canvas.drawLine(foot + Offset(-unit * 0.018, 0), foot + Offset(unit * 0.018, 0), iron);
      _glow(canvas, head, unit * 0.11 * hum, _fade(_lampWarm, 0.50 * glow));
      final lantern = Path()
        ..addPolygon([
          head + Offset(-unit * 0.020, -unit * 0.012),
          head + Offset(unit * 0.020, -unit * 0.012),
          head + Offset(unit * 0.012, unit * 0.022),
          head + Offset(-unit * 0.012, unit * 0.022),
        ], true);
      canvas.drawPath(lantern, _fill(_fade(_lampWarm, 0.95 * glow)));
      canvas.drawPath(lantern, _line(_ink, 2));
      canvas.drawPath(
        Path()
          ..addPolygon([
            head + Offset(-unit * 0.028, -unit * 0.012),
            head + Offset(0, -unit * 0.034),
            head + Offset(unit * 0.028, -unit * 0.012),
          ], true),
        _fill(_ink),
      );
    }
  }

  /// A lone figure under an umbrella, strolling between the lamps and back.
  void _paintWalker(Canvas canvas, Size size, double t, double glow, double unit) {
    final s = unit * 0.0016;
    final x = size.width * (0.5 + 0.24 * math.sin(_twoPi * t));
    final ground = size.height * 0.93;
    final step = math.sin(_twoPi * 46 * t) * math.cos(_twoPi * t).abs();
    final facingRight = math.cos(_twoPi * t) >= 0;

    _reflect(canvas, size, t, x, accentColor, 46 * s, 0.34 * glow);

    canvas.save();
    canvas.translate(x, ground - step.abs() * 3 * s);
    canvas.scale(facingRight ? s : -s, s);

    final coat = _fill(_ink);
    canvas.drawLine(const Offset(-3, -38), Offset(-3 + step * 14, 0), _line(_ink, 6));
    canvas.drawLine(const Offset(3, -38), Offset(3 - step * 14, 0), _line(_ink, 6));
    canvas.drawPath(
      Path()
        ..moveTo(-9, -78)
        ..quadraticBezierTo(0, -84, 9, -78)
        ..lineTo(16, -30)
        ..quadraticBezierTo(0, -25, -16, -30)
        ..close(),
      coat,
    );
    canvas.drawCircle(const Offset(1, -90), 8.5, coat);
    canvas.drawLine(const Offset(4, -68), const Offset(14, -76), _line(_ink, 5));
    canvas.drawLine(const Offset(14, -74), const Offset(9, -122), _line(_ink, 2.4));

    final umbrella = Path()
      ..moveTo(-36, -108)
      ..cubicTo(-30, -142, 48, -142, 54, -108)
      ..quadraticBezierTo(42, -116, 31, -108)
      ..quadraticBezierTo(20, -116, 9, -108)
      ..quadraticBezierTo(-2, -116, -13, -108)
      ..quadraticBezierTo(-24, -116, -36, -108)
      ..close();
    canvas.drawPath(
      umbrella,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -134), const Offset(0, -106),
            [_fade(accentColor, 0.95 * glow), _fade(const Color(0xFF6B2A86), glow)]),
    );
    canvas.drawPath(umbrella, _line(_fade(_rainSilver, 0.60 * glow), 1.2));
    canvas.drawLine(const Offset(9, -134), const Offset(9, -141), _line(_ink, 2.4));
    canvas.restore();
  }

  void _paintSplashes(Canvas canvas, Size size, double t, double glow, double unit) {
    final top = size.height * _street;
    for (var i = 0; i < scene.ripples.length; i++) {
      final r = scene.ripples[i];
      final beat = r.phase + t * r.cycles;
      final age = beat % 1.0;
      // Each drop lands somewhere new on every cycle.
      final x = ((r.x + (beat.floor() % r.cycles) * 0.618) % 1.0) * size.width;
      final y = top + 8 + r.y * (size.height - top - 12);
      final near = 0.45 + 0.55 * r.y;
      final color = i % 3 == 0 ? accentColor : (i % 3 == 1 ? primaryColor : _rainSilver);
      final alpha = (1 - age) * glow;

      final width = unit * 0.075 * near * (0.15 + 0.85 * age);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: width, height: width * 0.28),
        _line(_fade(color, 0.85 * alpha), 1.3),
      );
      if (age < 0.35) {
        final u = age / 0.35;
        final lift = math.sin(u * math.pi) * unit * 0.018 * near;
        for (final dx in const [-1.0, 0.0, 1.0]) {
          canvas.drawCircle(
            Offset(x + dx * unit * 0.014 * u, y - lift * (dx == 0 ? 1.4 : 1.0)),
            1.2 * near,
            _fill(_fade(_rainSilver, 0.90 * (1 - u) * glow)),
          );
        }
      }
    }
  }

  void _paintRain(Canvas canvas, Size size, double t, double glow, {required bool far}) {
    final count = (scene.rain.length * (0.4 + density.clamp(0.0, 1.0))).round().clamp(0, scene.rain.length);
    for (var i = 0; i < count; i++) {
      final d = scene.rain[i];
      final depth = d.size;
      if ((depth < 0.6) != far) continue;

      final fall = (d.phase + t * d.cycles) % 1.0;
      final len = size.height * (0.018 + 0.045 * depth);
      final y = -len + fall * (size.height + len);
      // The wind carries each streak sideways along its own slant.
      final x = (d.x * size.width * 1.2 - size.width * 0.2 + y * _slant) % (size.width + 20) - 10;
      final color = i % 5 == 0 ? accentColor : (depth > 0.6 ? _rainSilver : primaryColor);

      canvas.drawLine(
        Offset(x, y),
        Offset(x + len * _slant, y + len),
        _line(_fade(color, (0.14 + 0.36 * depth) * glow), 0.6 + 1.2 * depth),
      );
    }
  }

  /// Beads of water on the pane in front of the scene, sliding now and then.
  void _paintGlassBeads(Canvas canvas, Size size, double t, double glow, double unit) {
    for (var i = 0; i < scene.beads.length; i++) {
      final b = scene.beads[i];
      // Keep to the edges so content stays clear.
      final x = (b.x < 0.5 ? b.x * 0.34 : 1 - (1 - b.x) * 0.34) * size.width;
      final life = (b.phase + t * b.cycles) % 1.0;
      final slide = math.pow(((life - 0.55) / 0.45).clamp(0.0, 1.0), 2).toDouble();
      final y = b.y * size.height * 0.85 + slide * size.height * 0.22;
      final r = unit * (0.004 + 0.007 * b.size);
      final show = math.min(1.0, math.min(life * 8, (1 - life) * 8)) * glow;

      if (slide > 0) {
        canvas.drawLine(
            Offset(x, y - slide * size.height * 0.10), Offset(x, y), _line(_fade(_rainSilver, 0.16 * show), r * 0.7));
      }
      final drop = Rect.fromCenter(center: Offset(x, y), width: r * 1.8, height: r * 2.3);
      canvas.drawOval(drop, _fill(_fade(primaryColor, 0.26 * show)));
      canvas.drawArc(drop, 0.3, 2.4, false, _line(_fade(_rainSilver, 0.60 * show), 1));
      canvas.drawCircle(Offset(x - r * 0.3, y - r * 0.45), r * 0.24, _fill(_fade(Colors.white, 0.85 * show)));
    }
  }

  void _paintVignette(Canvas canvas, Size size, double glow) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.46),
          size.longestSide * 0.86,
          [
            Colors.transparent,
            _fade(const Color(0xFF0A0515), 0.22 * glow),
            _fade(const Color(0xFF05020C), 0.55 * glow),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _PurpleRainPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.density != density ||
        oldDelegate.showSplashes != showSplashes ||
        oldDelegate.scene != scene;
  }
}
