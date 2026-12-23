import 'atelier.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/steampunk_flagship.dart';
import 'theme.dart';

// ============================================================================
// STEAMPUNK THEME BUILDER
// ============================================================================

AppTheme buildSteampunkTheme() {
  final bodyTextTheme = appBaseTextTheme();
  final baseTextTheme = appFontTextTheme(GoogleFonts.cinzelDecorativeTextTheme);

  return AppTheme(
    type: ThemeType.steampunk,
    isDark: true,

    // Primary colors - aged brass and gold
    primaryColor: const Color(0xFFD6A84B), // Old gold
    primaryVariant: const Color(0xFFAA8C2C), // Antique brass
    onPrimary: const Color(0xFF1A1410),

    // Verdigris indicators
    accentColor: Atelier.teal,
    onAccent: Atelier.iron,

    // Background colors - dark mahogany and iron
    background: const Color(0xFF100E0D), // Deep dark brown-black
    surface: const Color(0xFF291A14), // Dark wood tone
    surfaceVariant: const Color(0xFF372720), // Lighter wood

    // Text colors - parchment and brass
    textPrimary: const Color(0xFFF5E6C8), // Parchment
    textSecondary: const Color(0xFFCDB891), // Aged paper
    textDisabled: const Color(0xFF998372), // Faded ink

    // UI colors
    divider: const Color(0xFF61452F),
    toolbarColor: const Color(0xFF291A14),
    error: const Color(0xFFFF8571), // Firebrick
    success: const Color(0xFF65D6AA), // Olive brass
    warning: const Color(0xFFFFB547), // Peru (warm warning)

    // Grid colors
    gridLine: const Color(0xFF2A241D),
    gridBackground: const Color(0xFF291A14),

    // Canvas colors
    canvasBackground: const Color(0xFF121212),
    selectionOutline: Atelier.teal,
    selectionFill: const Color(0x30D6A84B),

    // Icon colors
    activeIcon: Atelier.teal,
    inactiveIcon: const Color(0xFFCDB891),

    // Typography
    textTheme: bodyTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: const Color(0xFFF5E6C8),
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
      displayMedium: baseTextTheme.displayMedium!.copyWith(
        color: const Color(0xFFF5E6C8),
        fontWeight: FontWeight.w600,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: const Color(0xFFF5E6C8),
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
      titleMedium: bodyTextTheme.titleMedium!.copyWith(
        color: const Color(0xFFF5E6C8),
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: const Color(0xFFF5E6C8),
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: const Color(0xFFCDB891),
      ),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: const Color(0xFFD6A84B),
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.steampunk,
    flagship: buildSteampunkFlagshipConfig(),
  );
}

// ============================================================================
// STEAMPUNK ANIMATED BACKGROUND — BRASSWORKS AT DUSK
// ============================================================================

class SteampunkBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const SteampunkBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final mode = useValueListenable(Atelier.motion);
    final full = mode == WorkshopMotion.full;
    final running = enableAnimation && context.workshopMoves && TickerMode.valuesOf(context).enabled;
    final controller = useAnimationController(duration: Duration(seconds: full ? 120 : 240));
    useEffect(() {
      if (running) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [running, full]);
    final amount = intensity.clamp(0.0, 1.0);
    return ClipRect(
        child: Stack(fit: StackFit.expand, children: [
      for (final fixed in [true, false])
        RepaintBoundary(
            child: CustomPaint(
                isComplex: fixed,
                willChange: !fixed && running,
                painter: _SteampunkPainter(controller, amount, fixed, full))),
      if (amount > 0)
        AnimatedBuilder(
            animation: controller,
            child: Opacity(opacity: amount * .8, child: Atelier.sprite('brass_airship', 120)),
            builder: (_, child) => Align(
                alignment: Alignment(.12 + .2 * math.sin(controller.value * math.pi * 2),
                    -.72 + .025 * math.sin(controller.value * math.pi * 12)),
                child: child)),
    ]));
  }
}

/// Positions shared by the cached and the moving layer.
class _Works {
  final Size size;

  /// Base length every fixture is scaled from.
  final double unit;

  _Works(this.size) : unit = size.shortestSide.clamp(240.0, 900.0);

  double get towerX => size.width * .72;
  double get towerWidth => unit * .15;
  double get clockRadius => unit * .058;
  Offset get clock => Offset(towerX, size.height * .40);
  double get mainPipeY => size.height - unit * .045;
  Rect get boiler => Rect.fromLTWH(unit * .045, mainPipeY - unit * .17, unit * .25, unit * .14);
  Offset get furnace => Offset(boiler.left + boiler.width * .30, boiler.center.dy + boiler.height * .08);
  List<Offset> get gauges => [
        Offset(boiler.left + boiler.width * .66, boiler.center.dy),
        Offset(boiler.left + boiler.width * .88, boiler.center.dy),
      ];

  /// Chimney mouths: x as a fraction of width, y as a fraction of height.
  List<Offset> get chimneys => [
        Offset(size.width * .085, size.height * .50),
        Offset(size.width * .345, size.height * .57),
        Offset(size.width * .90, size.height * .47),
      ];
}

class _SteampunkPainter extends CustomPainter {
  final Animation<double> clock;
  final double intensity;
  final bool fixed, full;
  _SteampunkPainter(this.clock, this.intensity, this.fixed, this.full) : super(repaint: fixed ? null : clock);

  static const double _twoPi = math.pi * 2;
  static const Color _brass = Atelier.brass;
  static const Color _copper = Atelier.copper;
  static const Color _paper = Atelier.paper;
  static const Color _soot = Color(0xFF0B0807);
  static const Color _iron = Color(0xFF221B17);
  static const Color _steam = Color(0xFFB8A894);
  static const Color _fire = Color(0xFFFF7A2E);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (fixed) _paintSky(canvas, size);
    if (intensity == 0) return;

    if (intensity < 1) {
      canvas.saveLayer(Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: intensity));
    }
    final works = _Works(size);
    fixed ? _paintFixed(canvas, works) : _paintMoving(canvas, works, clock.value);
    if (intensity < 1) canvas.restore();
  }

  void _paintFixed(Canvas canvas, _Works works) {
    _paintFarSkyline(canvas, works);
    _paintNearWorks(canvas, works);
    _paintClockTower(canvas, works);
    // Without full motion the chimneys keep a still plume.
    if (!full) _paintSmoke(canvas, works, 0);
    _paintPipes(canvas, works);
    _paintBoiler(canvas, works);
    _paintVignette(canvas, works.size);
  }

  /// [t] runs 0..1. Every motion completes whole cycles so the loop is seamless.
  void _paintMoving(Canvas canvas, _Works works, double t) {
    if (full) _paintSmoke(canvas, works, t);
    _paintGearTrains(canvas, works, t);
    _paintClockHands(canvas, works, t);
    _paintFurnace(canvas, works, t);
    _paintGauges(canvas, works, t);
    if (full) {
      _paintVentSteam(canvas, works, t);
      _paintSparks(canvas, works, t);
    }
    // Keep the reading area calm.
    final size = works.size;
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(
              size.center(Offset.zero), size.longestSide * .46, const [Color(0x70100e0d), Color(0x00100e0d)]));
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = color;

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
        center, radius, Paint()..shader = ui.Gradient.radial(center, radius, [color, color.withValues(alpha: 0)]));
  }

  void _paintSky(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [
            Color(0xFF0B0E10),
            Color(0xFF17201F),
            Color(0xFF3A271B),
            Color(0xFF6A3A1C),
          ], const [
            0,
            .34,
            .66,
            .88
          ]));
    if (intensity == 0) return;

    // A hazy low sun behind the clock tower, plus a verdigris cast up high.
    final sun = Offset(size.width * .66, size.height * .62);
    _glow(canvas, sun, size.longestSide * .36, const Color(0xFFD98B3A).withValues(alpha: .34 * intensity));
    _glow(canvas, Offset(size.width * .12, size.height * .16), size.longestSide * .42,
        Atelier.teal.withValues(alpha: .10 * intensity));

    // Faint blueprint rulings in the sky.
    final rule = _line(_brass.withValues(alpha: .035 * intensity), 1);
    for (var x = 0.0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * .6), rule);
    }
    for (var y = 24.0; y < size.height * .6; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
  }

  void _paintFarSkyline(Canvas canvas, _Works works) {
    final w = works.size.width, h = works.size.height;
    final rng = math.Random(1888);
    final haze = _fill(const Color(0xFF2A1D19));
    var x = -10.0;
    while (x < w) {
      final bw = works.unit * (.05 + rng.nextDouble() * .07);
      final top = h * (.60 + rng.nextDouble() * .14);
      canvas.drawRect(Rect.fromLTRB(x, top, x + bw, h), haze);
      switch (rng.nextInt(4)) {
        case 0: // Dome with a finial.
          canvas.drawArc(Rect.fromLTWH(x, top - bw * .5, bw, bw), math.pi, math.pi, true, haze);
          canvas.drawRect(Rect.fromLTWH(x + bw / 2 - 1, top - bw * .72, 2, bw * .25), haze);
        case 1: // Gable roof.
          canvas.drawPath(
              Path()..addPolygon([Offset(x, top), Offset(x + bw / 2, top - bw * .45), Offset(x + bw, top)], true),
              haze);
        case 2: // Thin stack.
          canvas.drawRect(Rect.fromLTWH(x + bw * .6, top - bw * 1.1, bw * .16, bw * 1.1), haze);
      }
      x += bw + 2;
    }
  }

  void _paintNearWorks(Canvas canvas, _Works works) {
    final w = works.size.width, h = works.size.height, unit = works.unit;
    final brick = _fill(const Color(0xFF150F0D));
    final roof = _line(_copper.withValues(alpha: .35), 1.2);

    // (left, width, top) as fractions of the canvas: sawtooth factory sheds.
    for (final (left, width, top) in [(.0, .17, .73), (.25, .20, .76), (.47, .16, .80), (.82, .18, .71)]) {
      final l = w * left, r = w * (left + width), y = h * top;
      final teeth = math.max(2, (width * w / (unit * .09)).round());
      final shed = Path()..moveTo(l, h);
      for (var i = 0; i < teeth; i++) {
        final a = l + (r - l) * i / teeth;
        final b = l + (r - l) * (i + 1) / teeth;
        shed
          ..lineTo(a, y)
          ..lineTo(b, y - unit * .035);
      }
      shed
        ..lineTo(r, h)
        ..close();
      canvas.drawPath(shed, brick);
      canvas.drawPath(shed, roof);

      final pane = _fill(Atelier.amber.withValues(alpha: .50));
      final step = unit * .032;
      var column = 0;
      for (var x = l + step * .6; x < r - step * .5; x += step, column++) {
        for (var row = 0; row < 3; row++) {
          if ((column * 7 + row * 3) % 5 < 2) continue;
          canvas.drawRect(Rect.fromLTWH(x, y + unit * .02 + row * step * 1.3, step * .42, step * .7), pane);
        }
      }
    }

    // Banded brick chimneys.
    for (final mouth in works.chimneys) {
      final half = unit * .022;
      canvas.drawPath(
          Path()
            ..addPolygon([
              Offset(mouth.dx - half, mouth.dy),
              Offset(mouth.dx + half, mouth.dy),
              Offset(mouth.dx + half * 1.6, h),
              Offset(mouth.dx - half * 1.6, h),
            ], true),
          brick);
      final band = _fill(_copper.withValues(alpha: .60));
      for (final drop in [.0, .03, .11]) {
        final y = mouth.dy + unit * drop;
        canvas.drawRect(Rect.fromCenter(center: Offset(mouth.dx, y), width: half * 2.7, height: unit * .009), band);
      }
    }
  }

  void _paintClockTower(Canvas canvas, _Works works) {
    final h = works.size.height, unit = works.unit;
    final x = works.towerX, half = works.towerWidth / 2;
    final face = works.clock;
    final r = works.clockRadius;
    final head = Rect.fromLTRB(x - half, face.dy - r * 1.45, x + half, face.dy + r * 1.45);
    final stone = _fill(const Color(0xFF1B1310));
    final trim = _line(_brass.withValues(alpha: .55), 1.3);

    final shaft = Rect.fromLTRB(x - half * .82, head.bottom, x + half * .82, h);
    canvas.drawRect(shaft, stone);
    canvas.drawRect(shaft, trim);
    for (var y = head.bottom + unit * .05; y < h - unit * .1; y += unit * .075) {
      for (final dx in [-.34, .34]) {
        final window = Rect.fromCenter(center: Offset(x + half * dx, y), width: half * .26, height: unit * .038);
        canvas.drawRRect(
            RRect.fromRectAndCorners(window, topLeft: const Radius.circular(9), topRight: const Radius.circular(9)),
            _fill(Atelier.amber.withValues(alpha: .62)));
      }
    }

    canvas.drawRect(head, stone);
    canvas.drawRect(head, trim);

    // Copper roof and spire.
    final roof = Path()
      ..moveTo(head.left - half * .18, head.top)
      ..quadraticBezierTo(x - half * .25, head.top - unit * .045, x, head.top - unit * .15)
      ..quadraticBezierTo(x + half * .25, head.top - unit * .045, head.right + half * .18, head.top)
      ..close();
    canvas.drawPath(roof, _fill(const Color(0xFF1F3A36)));
    canvas.drawPath(roof, trim);
    canvas.drawLine(Offset(x, head.top - unit * .15), Offset(x, head.top - unit * .19), trim);
    canvas.drawCircle(Offset(x, head.top - unit * .192), 3, _fill(_brass));

    // Lit dial. The hands belong to the moving layer.
    _glow(canvas, face, r * 2.8, Atelier.amber.withValues(alpha: .34));
    canvas.drawCircle(face, r * 1.18, _fill(_soot));
    canvas.drawCircle(face, r * 1.18, _line(_brass, 2));
    canvas.drawCircle(
        face, r, Paint()..shader = ui.Gradient.radial(face, r, [const Color(0xFFFFE9B5), const Color(0xFFD9A75A)]));
    for (var i = 0; i < 12; i++) {
      final a = i * _twoPi / 12;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
          face + dir * r * (i % 3 == 0 ? .68 : .80), face + dir * r * .90, _line(_soot, i % 3 == 0 ? 2 : 1));
    }
  }

  void _paintClockHands(Canvas canvas, _Works works, double t) {
    final face = works.clock;
    final r = works.clockRadius;
    void hand(double turns, double length, double width) {
      final a = turns * _twoPi - math.pi / 2;
      canvas.drawLine(face, face + Offset(math.cos(a), math.sin(a)) * r * length, _line(_soot, width));
    }

    hand(10 / 12 + t, .48, 3);
    hand(10 / 60 + t * 12, .76, 2);
    canvas.drawCircle(face, r * .09, _fill(_copper));
  }

  void _paintSmoke(Canvas canvas, _Works works, double t) {
    final unit = works.unit;
    final mouths = works.chimneys;
    for (var c = 0; c < mouths.length; c++) {
      for (var i = 0; i < 9; i++) {
        final rise = (i / 9 + c * .13 + t * 8) % 1.0;
        final fade = (math.sin(rise * math.pi) * 1.4).clamp(0.0, 1.0);
        final center =
            mouths[c] + Offset(rise * rise * unit * .24 + math.sin(i * 2.4) * rise * unit * .03, -rise * unit * .36);
        final radius = unit * (.022 + .07 * rise);
        final warm = Color.lerp(_copper, _steam, rise)!;
        canvas.drawCircle(
            center,
            radius,
            Paint()
              ..shader = ui.Gradient.radial(center + Offset(-radius * .2, radius * .3), radius * 1.2, [
                warm.withValues(alpha: .34 * fade),
                warm.withValues(alpha: .20 * fade),
                warm.withValues(alpha: 0),
              ], const [
                0,
                .55,
                .82
              ]));
      }
    }
  }

  void _paintPipes(Canvas canvas, _Works works) {
    final w = works.size.width, h = works.size.height, unit = works.unit;
    final girth = unit * .03;

    // A pipe is three strokes of the same path: shell, body and highlight.
    void pipe(Path path, Color metal, double width) {
      canvas.drawPath(path, _line(_soot, width + 3)..strokeCap = StrokeCap.butt);
      canvas.drawPath(path, _line(Color.lerp(metal, _soot, .55)!, width)..strokeCap = StrokeCap.butt);
      canvas.drawPath(path.shift(Offset(-width * .16, -width * .16)), _line(metal.withValues(alpha: .65), width * .18));
    }

    void flange(Offset at, bool upright) {
      final collar = Rect.fromCenter(
          center: at, width: upright ? girth * 1.6 : girth * .5, height: upright ? girth * .5 : girth * 1.6);
      canvas.drawRect(collar, _fill(Color.lerp(_brass, _soot, .42)!));
      canvas.drawRect(collar, _line(_soot, 1.2));
      for (final s in [-.55, .55]) {
        canvas.drawCircle(
            at + (upright ? Offset(girth * s, 0) : Offset(0, girth * s)), 1.6, _fill(_paper.withValues(alpha: .6)));
      }
    }

    final mainY = works.mainPipeY;
    pipe(
        Path()
          ..moveTo(-20, mainY)
          ..lineTo(w + 20, mainY),
        _copper,
        girth);
    for (var x = unit * .12; x < w; x += unit * .28) {
      flange(Offset(x, mainY), false);
    }

    // Riser up the right edge with an elbow leading off screen.
    final riserX = w - unit * .05;
    final bend = unit * .06;
    pipe(
        Path()
          ..moveTo(riserX, mainY)
          ..lineTo(riserX, h * .46 + bend)
          ..quadraticBezierTo(riserX, h * .46, riserX + bend, h * .46)
          ..lineTo(w + 20, h * .46),
        _brass,
        girth * .8);
    for (var y = h * .56; y < mainY - girth; y += unit * .16) {
      flange(Offset(riserX, y), true);
    }

    // Valve wheel on the main line.
    final wheel = Offset(w * .56, mainY - girth * 1.5);
    canvas.drawLine(wheel, Offset(wheel.dx, mainY), _line(_iron, 4));
    canvas.drawCircle(wheel, girth * .9, _line(const Color(0xFF9A3B26), 3));
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      final d = Offset(math.cos(a), math.sin(a)) * girth * .9;
      canvas.drawLine(wheel - d, wheel + d, _line(const Color(0xFF9A3B26), 2));
    }
  }

  void _paintBoiler(Canvas canvas, _Works works) {
    final unit = works.unit, boiler = works.boiler;
    final shell = RRect.fromRectAndRadius(boiler, Radius.circular(boiler.height * .42));

    // Legs down to the main line, and a flue rising off the drum.
    for (final x in [.18, .82]) {
      final leg = boiler.left + boiler.width * x;
      canvas.drawLine(Offset(leg, boiler.bottom - 4), Offset(leg, works.mainPipeY), _line(_iron, unit * .016));
    }
    final flue = Rect.fromLTWH(boiler.left + boiler.width * .55, boiler.top - unit * .07, unit * .026, unit * .08);
    canvas.drawRect(flue, _fill(_iron));
    canvas.drawRect(flue.inflate(2).topLeft & Size(flue.width + 4, unit * .012), _fill(_brass));

    canvas.drawRRect(
        shell,
        Paint()
          ..shader = ui.Gradient.linear(boiler.topCenter, boiler.bottomCenter,
              const [Color(0xFF8A5A30), Color(0xFF3A2417), Color(0xFF160E0A)], const [0, .45, 1]));
    canvas.drawRRect(shell, _line(_brass.withValues(alpha: .75), 1.6));
    for (final band in [.52, .77]) {
      final x = boiler.left + boiler.width * band;
      canvas.drawLine(Offset(x, boiler.top + 1), Offset(x, boiler.bottom - 1), _line(_brass.withValues(alpha: .55), 3));
      for (var i = 1; i < 6; i++) {
        canvas.drawCircle(Offset(x, boiler.top + boiler.height * i / 6), 1.5, _fill(_paper.withValues(alpha: .7)));
      }
    }

    // Furnace door frame; its fire belongs to the moving layer.
    canvas.drawCircle(works.furnace, boiler.height * .30, _fill(_soot));
    canvas.drawCircle(works.furnace, boiler.height * .30, _line(_brass, 3));

    for (final gauge in works.gauges) {
      final r = boiler.height * .17;
      canvas.drawCircle(gauge, r, _fill(_paper.withValues(alpha: .88)));
      canvas.drawCircle(gauge, r, _line(_brass, 2.5));
      for (var i = 0; i <= 8; i++) {
        final a = -math.pi * 1.25 + i * math.pi * 1.5 / 8;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(gauge + d * r * .66, gauge + d * r * .84, _line(i > 6 ? const Color(0xFFB5321E) : _soot, 1.2));
      }
    }
  }

  void _paintFurnace(Canvas canvas, _Works works, double t) {
    final at = works.furnace;
    final r = works.boiler.height * .24;
    final flicker = .82 + .18 * math.sin(_twoPi * 97 * t) * math.sin(_twoPi * 41 * t);
    _glow(canvas, at, r * 4.5, _fire.withValues(alpha: .34 * flicker));
    canvas.drawCircle(
        at,
        r,
        Paint()
          ..shader = ui.Gradient.radial(at + Offset(0, r * .4), r * 1.4,
              [const Color(0xFFFFE08A), _fire.withValues(alpha: flicker), const Color(0xFF5A1A0A)], const [0, .5, 1]));
    for (var i = -1; i <= 1; i++) {
      final x = at.dx + i * r * .46;
      canvas.drawLine(Offset(x, at.dy - r * .92), Offset(x, at.dy + r * .92), _line(_soot, 2.5));
    }
  }

  void _paintGauges(Canvas canvas, _Works works, double t) {
    final r = works.boiler.height * .17;
    final gauges = works.gauges;
    for (var i = 0; i < gauges.length; i++) {
      final pressure = .55 + .22 * math.sin(_twoPi * (23 * t + i * .3)) + .08 * math.sin(_twoPi * (71 * t + i * .6));
      final a = -math.pi * 1.25 + pressure * math.pi * 1.5;
      canvas.drawLine(gauges[i], gauges[i] + Offset(math.cos(a), math.sin(a)) * r * .70, _line(_soot, 1.8));
      canvas.drawCircle(gauges[i], r * .14, _fill(_copper));
    }
  }

  void _paintGearTrains(Canvas canvas, _Works works, double t) {
    final w = works.size.width, h = works.size.height;
    final tooth = works.unit * .0085; // Half the pitch radius gained per tooth.

    // Each train: centre of the driver, its teeth and turns, then the driven
    // gears as (teeth, direction from the previous gear).
    void train(Offset center, int teeth, double turns, Color metal, List<(int, double)> driven) {
      var at = center;
      var count = teeth;
      var angle = t * turns * _twoPi;
      _drawGear(canvas, at, count * tooth, count, angle, metal);
      for (final (next, direction) in driven) {
        final nextAt = at + Offset(math.cos(direction), math.sin(direction)) * ((count + next) * tooth);
        // Opposite spin, matched tooth speed, a tooth of one in a gap of the other.
        angle = -(angle - direction) * count / next + direction + math.pi + math.pi / next;
        at = nextAt;
        count = next;
        _drawGear(canvas, at, count * tooth, count, angle, metal == _brass ? _copper : _brass);
        metal = metal == _brass ? _copper : _brass;
      }
    }

    train(Offset(0, h * .09), 24, 2, _brass, const [(12, .42), (16, 1.45)]);
    train(Offset(w, h * .90), 20, -3, _copper, const [(10, -2.45), (15, -1.62)]);
  }

  void _drawGear(Canvas canvas, Offset center, double radius, int teeth, double angle, Color metal) {
    final addendum = radius / teeth * 1.9;
    final step = _twoPi / teeth;
    final rim = Path();
    for (var i = 0; i < teeth; i++) {
      // Tooth centred on i * step: root, two tip corners, root.
      for (final (offset, reach) in [(-.32, -addendum), (-.17, addendum), (.17, addendum), (.32, -addendum)]) {
        final a = (i + offset) * step;
        final p = Offset(math.cos(a), math.sin(a)) * (radius + reach * .5);
        i == 0 && offset == -.32 ? rim.moveTo(p.dx, p.dy) : rim.lineTo(p.dx, p.dy);
      }
    }
    rim.close();

    // Cut the windows between five spokes out of the disc.
    final body = Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(rim, Offset.zero);
    for (var i = 0; i < 5; i++) {
      final start = i * _twoPi / 5 + .16;
      const sweep = _twoPi / 5 - .32;
      body.addPath(
          Path()
            ..arcTo(Rect.fromCircle(center: Offset.zero, radius: radius * .72), start, sweep, true)
            ..arcTo(Rect.fromCircle(center: Offset.zero, radius: radius * .30), start + sweep, -sweep, false)
            ..close(),
          Offset.zero);
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    // Drop shadow stays put while the gear turns above it.
    canvas.save();
    canvas.translate(4, 6);
    canvas.rotate(angle);
    canvas.drawPath(body, _fill(Colors.black.withValues(alpha: .35)));
    canvas.restore();

    // Light stays fixed in screen space, so undo the rotation for the shader.
    canvas.rotate(angle);
    final light = Offset(math.cos(-angle - 2.2), math.sin(-angle - 2.2)) * radius;
    canvas.drawPath(
        body,
        Paint()
          ..shader = ui.Gradient.linear(light, -light, [
            Color.lerp(metal, _paper, .12)!,
            Color.lerp(metal, _soot, .48)!,
            Color.lerp(metal, _soot, .74)!,
          ], const [
            0,
            .5,
            1
          ]));
    canvas.drawPath(body, _line(Color.lerp(metal, _paper, .25)!.withValues(alpha: .55), 1.1));
    canvas.drawCircle(Offset.zero, radius * .80, _line(_soot.withValues(alpha: .55), 1.4));
    canvas.drawCircle(Offset.zero, radius * .20, _fill(Color.lerp(metal, _soot, .30)!));
    canvas.drawCircle(Offset.zero, radius * .09, _fill(_soot));
    for (var i = 0; i < 5; i++) {
      final a = i * _twoPi / 5;
      canvas.drawCircle(
          Offset(math.cos(a), math.sin(a)) * radius * .145, radius * .022, _fill(_paper.withValues(alpha: .6)));
    }
    canvas.restore();
  }

  void _paintVentSteam(Canvas canvas, _Works works, double t) {
    final unit = works.unit;
    final vents = [
      Offset(works.boiler.left + works.boiler.width * .55 + unit * .013, works.boiler.top - unit * .07),
      Offset(works.size.width * .56, works.mainPipeY - unit * .07),
    ];
    for (var v = 0; v < vents.length; v++) {
      for (var i = 0; i < 6; i++) {
        final rise = (i / 6 + v * .4 + t * 30) % 1.0;
        final center = vents[v] + Offset(math.sin(rise * 4 + v) * unit * .018 * rise, -rise * unit * .15);
        _glow(canvas, center, unit * (.012 + .045 * rise), _paper.withValues(alpha: .26 * (1 - rise)));
      }
    }
  }

  void _paintSparks(Canvas canvas, _Works works, double t) {
    final rng = math.Random(451);
    final size = works.size;
    for (var i = 0; i < 26; i++) {
      final x = rng.nextDouble(), phase = rng.nextDouble(), grain = rng.nextDouble();
      final rise = (phase + t * (6 + i % 5)) % 1.0;
      final at = Offset(x * size.width + math.sin(_twoPi * (rise * 2 + phase)) * 16, size.height * (1 - rise * .6));
      final alpha = math.sin(rise * math.pi);
      canvas.drawCircle(at, 2.5 + 2 * grain, _fill(_fire.withValues(alpha: .16 * alpha)));
      canvas.drawCircle(at, .8 + grain, _fill(Atelier.amber.withValues(alpha: .80 * alpha)));
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = ui.Gradient.radial(
              size.center(Offset.zero),
              size.longestSide * .78,
              [Colors.transparent, Colors.black.withValues(alpha: .22), Colors.black.withValues(alpha: .52)],
              const [.45, .76, 1]));
  }

  @override
  bool shouldRepaint(covariant _SteampunkPainter oldDelegate) {
    return oldDelegate.fixed != fixed ||
        oldDelegate.full != full ||
        oldDelegate.intensity != intensity ||
        oldDelegate.clock != clock;
  }
}
