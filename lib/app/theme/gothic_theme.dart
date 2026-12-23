import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/gothic_flagship.dart';
import 'theme.dart';

// ============================================================================
// GOTHIC THEME BUILDER — MOONLIT CATHEDRAL, VELVET CRIMSON & CANDLELIT GOLD
// ============================================================================

AppTheme buildGothicTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.cinzelTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.crimsonTextTextTheme);

  // Velvet Rose-Crimson (~6.2:1 with ink, ~5.8:1 on surface, ~5.2:1 on surfaceVariant)
  // + Candlelight Antique Gold (~10.8:1 with ink, ~10.5:1 on surface).
  const primary = Color(0xFFE8687B);
  const primaryVariant = Color(0xFFB3394D);
  const accent = Color(0xFFE0C263);
  const background = Color(0xFF0C0B10);
  const surface = Color(0xFF15131B);
  const surfaceVariant = Color(0xFF201D29);
  const textPrimary = Color(0xFFEDE8DF);
  const textSecondary = Color(0xFFBEB7AE);

  return AppTheme(
    type: ThemeType.gothic,
    isDark: true,

    // Primary: velvet rose-crimson
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF14080B),

    // Accent: candlelight antique gold
    accentColor: accent,
    onAccent: const Color(0xFF161108),

    // Backgrounds: obsidian cathedral stone ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: aged parchment ivory & weathered silver stone
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF756E78),

    // UI colors
    divider: const Color(0xFF352F42),
    toolbarColor: surface,
    error: const Color(0xFFF07178),
    success: const Color(0xFF6EC992),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF292434),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30E8687B),

    // Icon colors
    activeIcon: accent,
    inactiveIcon: textSecondary,

    // Typography — Cinzel carved serif headings + Crimson Text editorial body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
        letterSpacing: 3.0,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
        letterSpacing: 2.2,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
        fontSize: 16,
        height: 1.55,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
        fontSize: 14,
        height: 1.48,
      ),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.gothic,
    flagship: buildGothicFlagshipConfig(),
  );
}

// ============================================================================
// GOTHIC ANIMATED BACKGROUND — STATELESS ZERO-BLUR MOONLIT CATHEDRAL
// ============================================================================

class GothicBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const GothicBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = enableAnimation && !disableAnimations;

    final controller = useAnimationController(
      duration: ThemeType.gothic.animationDuration,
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

    final scene = useMemoized(_GothicSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _GothicPainter(
          progress: controller,
          scene: scene,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// A looping particle. Every field is a unit value scaled by the painter.
class _Mote {
  final double x;
  final double y;
  final double size;
  final double phase;
  final int cycles;

  const _Mote(this.x, this.y, this.size, this.phase, this.cycles);
}

/// One limb of a bare tree, in units of the tree's height, y pointing up.
class _Branch {
  final Offset from;
  final Offset to;
  final double width;

  const _Branch(this.from, this.to, this.width);
}

class _GothicSceneData {
  final List<_Mote> stars;
  final List<_Mote> clouds;
  final List<_Mote> ravens;
  final List<_Mote> petals;
  final List<_Mote> mist;
  final List<_Mote> embers;
  final List<_Branch> leftTree;
  final List<_Branch> rightTree;

  const _GothicSceneData({
    required this.stars,
    required this.clouds,
    required this.ravens,
    required this.petals,
    required this.mist,
    required this.embers,
    required this.leftTree,
    required this.rightTree,
  });

  factory _GothicSceneData.generate() {
    final rng = math.Random(134806);

    List<_Mote> motes(int count, int minCycles, int cycleSpread) => List.generate(
          count,
          (i) => _Mote(
            rng.nextDouble(),
            rng.nextDouble(),
            rng.nextDouble(),
            (i + rng.nextDouble() * 0.6) / count,
            minCycles + rng.nextInt(cycleSpread),
          ),
        );

    // [lean] tilts the whole tree toward the middle of the screen.
    List<_Branch> tree(double lean) {
      final limbs = <_Branch>[];
      void grow(Offset from, double angle, double length, double width, int depth) {
        final bend = angle + (rng.nextDouble() - 0.5) * 0.5;
        final mid = from + Offset(math.cos(angle), math.sin(angle)) * (length * 0.5);
        final to = mid + Offset(math.cos(bend), math.sin(bend)) * (length * 0.5);
        limbs
          ..add(_Branch(from, mid, width))
          ..add(_Branch(mid, to, width * 0.82));
        if (depth == 0) return;
        for (final turn in [-0.62, 0.55]) {
          grow(
            to,
            bend + turn + (rng.nextDouble() - 0.5) * 0.45 + (math.pi / 2 - bend) * 0.12,
            length * (0.66 + rng.nextDouble() * 0.14),
            width * 0.62,
            depth - 1,
          );
        }
      }

      grow(Offset.zero, math.pi / 2 - lean, 0.36, 0.072, 5);
      return limbs;
    }

    return _GothicSceneData(
      stars: motes(70, 3, 6),
      clouds: motes(5, 1, 1),
      ravens: motes(6, 1, 1),
      petals: motes(18, 2, 3),
      mist: motes(6, 1, 1),
      embers: motes(28, 2, 3),
      leftTree: tree(0.22),
      rightTree: tree(-0.24),
    );
  }
}

class _GothicPainter extends CustomPainter {
  final Animation<double> progress;
  final _GothicSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFF07060B);
  static const Color _skyMid = Color(0xFF15121F);
  static const Color _skyLow = Color(0xFF2A1F38);
  static const Color _moonIvory = Color(0xFFEDE8DF);
  static const Color _moonShade = Color(0xFF8E889C);
  static const Color _stone = Color(0xFF0D0B13);
  static const Color _stoneRecess = Color(0xFF08070D);
  static const Color _moonEdge = Color(0xFF8D86AC);
  static const Color _ground = Color(0xFF07060A);
  static const Color _stainedViolet = Color(0xFF6B3AA8);
  static const Color _stainedIndigo = Color(0xFF2B4B7C);
  static const Color _velvetCrimson = Color(0xFFB3394D);
  static const Color _candleWax = Color(0xFFD9D0BC);
  static const Color _candleAmber = Color(0xFFFFA53B);
  static const Color _mistSilver = Color(0xFF9C98B4);

  _GothicPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Every motion uses a whole number of cycles of t, so the loop is seamless.
    final t = progress.value;
    final glow = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintSky(canvas, size, t, glow);
    _paintMoon(canvas, size, t, glow);
    _paintClouds(canvas, size, t, glow);
    _paintHills(canvas, size, glow);
    _paintCathedral(canvas, size, t, glow);
    _paintRavens(canvas, size, t, glow);
    _paintMist(canvas, size, t, glow);
    _paintTrees(canvas, size, t, glow);
    _paintGraveyard(canvas, size, glow);
    _paintCandles(canvas, size, t, glow);
    _paintPetals(canvas, size, t, glow);
    _paintEmbers(canvas, size, t, glow);
    _paintVignette(canvas, size, glow);
  }

  Color _fade(Color color, double alpha) => color.withValues(alpha: alpha.clamp(0.0, 1.0));

  Offset _moonCenter(Size size) => Offset(size.width * 0.80, size.height * 0.15);

  double _moonRadius(Size size) => (size.shortestSide * 0.085).clamp(20.0, 72.0);

  void _glowDisc(Canvas canvas, Offset center, double radius, List<Color> colors, [List<double>? stops]) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..shader = ui.Gradient.radial(center, radius, colors, stops),
    );
  }

  /// A soft horizontal ellipse, used for clouds and ground mist.
  void _softEllipse(Canvas canvas, Offset center, double radius, double squash, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1.0, squash);
    _glowDisc(canvas, Offset.zero, radius, [color, _fade(color, color.a * 0.55), _fade(color, 0.0)], const [0, 0.5, 1]);
    canvas.restore();
  }

  Path _pointedArch(double left, double right, double springY, double bottom) {
    final width = right - left;
    final apex = Offset(left + width / 2, springY - width * 0.82);
    return Path()
      ..moveTo(left, bottom)
      ..lineTo(left, springY)
      ..quadraticBezierTo(left, springY - width * 0.52, apex.dx, apex.dy)
      ..quadraticBezierTo(right, springY - width * 0.52, right, springY)
      ..lineTo(right, bottom)
      ..close();
  }

  void _paintSky(Canvas canvas, Size size, double t, double glow) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyMid, _skyLow, _skyMid],
          const [0.0, 0.40, 0.76, 1.0],
        ),
    );

    // Violet afterglow behind the cathedral so its silhouette reads.
    final center = Offset(size.width * 0.5, size.height * 0.58);
    _glowDisc(
      canvas,
      center,
      size.longestSide * 0.40,
      [_fade(_stainedViolet, 0.24 * glow), _fade(_velvetCrimson, 0.08 * glow), Colors.transparent],
      const [0.0, 0.55, 1.0],
    );

    final star = Paint();
    for (final s in scene.stars) {
      final twinkle = 0.55 + 0.45 * math.sin(_twoPi * (s.cycles * t + s.phase));
      star.color = _fade(_moonIvory, (0.10 + 0.40 * s.size) * twinkle * glow);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height * 0.55), 0.5 + 1.1 * s.size * s.size, star);
    }
  }

  void _paintMoon(Canvas canvas, Size size, double t, double glow) {
    final center = _moonCenter(size);
    final radius = _moonRadius(size);
    final breathe = 0.96 + 0.04 * math.sin(_twoPi * 3 * t);

    // Moonbeams fanning down toward the cathedral.
    for (var i = 0; i < 3; i++) {
      final sweep = 0.75 + 0.25 * math.sin(_twoPi * (2 * t + i / 3));
      final foot = Offset(size.width * (0.20 + 0.22 * i), size.height * 0.92);
      final beam = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(foot.dx, foot.dy)
        ..lineTo(foot.dx + size.width * 0.09, foot.dy)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = ui.Gradient.linear(
            center,
            foot,
            [_fade(_moonIvory, 0.075 * sweep * glow), _fade(_moonIvory, 0.0)],
          ),
      );
    }

    _glowDisc(
      canvas,
      center,
      radius * 4.6 * breathe,
      [_fade(_moonIvory, 0.26 * glow), _fade(_mistSilver, 0.09 * glow), _fade(_mistSilver, 0.0)],
      const [0.0, 0.34, 1.0],
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(radius * 0.3, radius * 0.3),
          radius * 1.5,
          [_moonIvory, Color.lerp(_moonIvory, _moonShade, 0.35)!, _moonShade],
          const [0.0, 0.55, 1.0],
        ),
    );

    final crater = Paint()..color = _fade(_moonShade, 0.45);
    const craters = [(0.30, -0.18, 0.22), (-0.32, 0.16, 0.17), (0.06, 0.42, 0.13), (-0.12, -0.44, 0.08)];
    for (final (dx, dy, r) in craters) {
      canvas.drawCircle(center + Offset(dx, dy) * radius, radius * r, crater);
    }
  }

  void _paintClouds(Canvas canvas, Size size, double t, double glow) {
    for (var i = 0; i < scene.clouds.length; i++) {
      final c = scene.clouds[i];
      final radius = size.width * (0.18 + 0.14 * c.size);
      final span = size.width + radius * 2;
      final x = (c.x * span + t * span * c.cycles) % span - radius;
      final y = size.height * (0.08 + 0.07 * i);
      _softEllipse(canvas, Offset(x, y), radius, 0.14, _fade(const Color(0xFF07060C), 0.62 * glow));
      _softEllipse(
        canvas,
        Offset(x + radius * 0.15, y - radius * 0.035),
        radius * 0.7,
        0.07,
        _fade(_mistSilver, 0.10 * glow),
      );
    }
  }

  void _paintHills(Canvas canvas, Size size, double glow) {
    final w = size.width;
    final h = size.height;
    final hill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.77)
      ..cubicTo(w * 0.16, h * 0.69, w * 0.28, h * 0.84, w * 0.50, h * 0.82)
      ..cubicTo(w * 0.72, h * 0.84, w * 0.84, h * 0.68, w, h * 0.75)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF181322));
  }

  void _paintCathedral(Canvas canvas, Size size, double t, double glow) {
    // The cathedral keeps its proportions: [u] is its full height.
    final u = math.min(size.height * 0.76, size.width * 1.08);
    final cx = size.width * 0.5;
    final base = size.height * 0.89;
    Offset p(double x, double y) => Offset(cx + x * u, base - y * u);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _fade(_moonEdge, 0.42 * glow);
    final body = Paint()..color = _stone;

    void block(List<Offset> points) {
      final path = Path()..addPolygon(points, true);
      canvas.drawPath(path, body);
      canvas.drawPath(path, edge);
    }

    void cross(Offset tip, double s) {
      canvas.drawLine(tip, tip - Offset(0, s * 1.8), edge);
      canvas.drawLine(tip + Offset(-s * 0.6, -s * 1.25), tip + Offset(s * 0.6, -s * 1.25), edge);
    }

    for (final side in [-1.0, 1.0]) {
      // Flying buttress and its pier.
      final arc = Path()
        ..moveTo(p(side * 0.40, 0.20).dx, p(side * 0.40, 0.20).dy)
        ..quadraticBezierTo(
            p(side * 0.38, 0.38).dx, p(side * 0.38, 0.38).dy, p(side * 0.27, 0.40).dx, p(side * 0.27, 0.40).dy);
      canvas.drawPath(
        arc,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = u * 0.018
          ..color = _stone,
      );
      canvas.drawPath(arc, edge);
      block([
        p(side * 0.425, 0),
        p(side * 0.425, 0.23),
        p(side * 0.405, 0.31),
        p(side * 0.385, 0.23),
        p(side * 0.385, 0)
      ]);

      // Tower, pinnacles and spire.
      block([p(side * 0.30, 0), p(side * 0.30, 0.62), p(side * 0.16, 0.62), p(side * 0.16, 0)]);
      for (final x in [0.165, 0.295]) {
        block([p(side * x - 0.014, 0.62), p(side * x, 0.73), p(side * x + 0.014, 0.62)]);
      }
      block([p(side * 0.275, 0.62), p(side * 0.23, 0.95), p(side * 0.185, 0.62)]);
      cross(p(side * 0.23, 0.95), u * 0.016);
      canvas.drawLine(p(side * 0.30, 0.44), p(side * 0.16, 0.44), edge);
    }

    // Nave with a steep central gable.
    block([p(-0.16, 0), p(-0.16, 0.50), p(0, 0.72), p(0.16, 0.50), p(0.16, 0)]);
    cross(p(0, 0.72), u * 0.022);
    canvas.drawLine(p(-0.16, 0.50), p(0.16, 0.50), edge);

    // Candle-lit lancet windows.
    final flicker = 0.86 + 0.14 * math.sin(_twoPi * 7 * t);
    void lancet(double x, double y, double width, double height, double phase) {
      final a = p(x - width / 2, y);
      final springY = a.dy - height * u;
      final window = _pointedArch(a.dx, a.dx + width * u, springY, a.dy);
      final light = flicker * (0.9 + 0.1 * math.sin(_twoPi * (5 * t + phase))) * glow;
      _glowDisc(
        canvas,
        Offset(a.dx + width * u / 2, springY),
        height * u * 0.9,
        [_fade(_candleAmber, 0.16 * light), _fade(_candleAmber, 0.0)],
      );
      canvas.drawPath(
        window,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(a.dx, springY - width * u),
            a,
            [_fade(accentColor, 0.78 * light), _fade(_candleAmber, 0.50 * light)],
          ),
      );
      final lead = Paint()
        ..color = _stone
        ..strokeWidth = 1.2;
      canvas.drawLine(
          Offset(a.dx + width * u / 2, springY - width * u * 0.8), Offset(a.dx + width * u / 2, a.dy), lead);
      canvas.drawLine(
          Offset(a.dx, springY + height * u * 0.45), Offset(a.dx + width * u, springY + height * u * 0.45), lead);
    }

    for (final side in [-1.0, 1.0]) {
      final phase = side > 0 ? 0.5 : 0.0;
      lancet(side * 0.23, 0.48, 0.042, 0.07, phase);
      lancet(side * 0.23, 0.27, 0.050, 0.09, phase + 0.2);
      lancet(side * 0.23, 0.07, 0.050, 0.09, phase + 0.4);
      lancet(side * 0.115, 0.09, 0.036, 0.11, phase + 0.6);
    }

    _paintRoseWindow(canvas, p(0, 0.39), u * 0.092, t, glow);

    // Great doorway with light spilling onto the path.
    final left = p(-0.065, 0);
    final right = p(0.065, 0);
    final door = _pointedArch(left.dx, right.dx, base - u * 0.11, base);
    canvas.drawPath(door, Paint()..color = _stoneRecess);
    canvas.drawPath(
      _pointedArch(left.dx + u * 0.022, right.dx - u * 0.022, base - u * 0.095, base),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx, base - u * 0.17),
          Offset(cx, base),
          [_fade(_candleAmber, 0.20 * flicker * glow), _fade(accentColor, 0.72 * flicker * glow)],
        ),
    );
    canvas.drawPath(door, edge);

    final spill = Path()
      ..moveTo(cx - u * 0.04, base)
      ..lineTo(cx + u * 0.04, base)
      ..lineTo(cx + u * 0.16, size.height)
      ..lineTo(cx - u * 0.16, size.height)
      ..close();
    canvas.drawPath(
      spill,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(cx, base),
          Offset(cx, size.height),
          [_fade(_candleAmber, 0.26 * flicker * glow), _fade(_candleAmber, 0.0)],
        ),
    );
  }

  void _paintRoseWindow(Canvas canvas, Offset center, double radius, double t, double glow) {
    final pulse = 0.84 + 0.16 * math.sin(_twoPi * 4 * t);
    final light = pulse * glow;

    _glowDisc(
      canvas,
      center,
      radius * 3.0,
      [_fade(primaryColor, 0.30 * light), _fade(_stainedViolet, 0.14 * light), Colors.transparent],
      const [0.0, 0.45, 1.0],
    );
    canvas.drawCircle(center, radius * 1.14, Paint()..color = _stoneRecess);

    // Twelve glass petals around a golden heart.
    final glass = [primaryColor, _stainedViolet, _velvetCrimson, _stainedIndigo];
    for (var i = 0; i < 12; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * _twoPi / 12);
      final petal = Path()
        ..moveTo(radius * 0.26, 0)
        ..quadraticBezierTo(radius * 0.62, -radius * 0.30, radius * 0.96, 0)
        ..quadraticBezierTo(radius * 0.62, radius * 0.30, radius * 0.26, 0)
        ..close();
      // A slow wave of light travels around the window.
      final wave = 0.72 + 0.28 * math.sin(_twoPi * (6 * t - i / 12));
      canvas.drawPath(petal, Paint()..color = _fade(glass[i % glass.length], 0.92 * wave * glow));
      canvas.drawCircle(
          Offset(radius * 0.90, radius * 0.27), radius * 0.075, Paint()..color = _fade(accentColor, 0.75 * light));
      canvas.restore();
    }
    canvas.drawCircle(center, radius * 0.22, Paint()..color = _fade(accentColor, 0.92 * light));

    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = _fade(_moonEdge, 0.60 * glow);
    canvas.drawCircle(center, radius, frame);
    canvas.drawCircle(center, radius * 1.14, frame);
    canvas.drawCircle(center, radius * 0.22, frame);
  }

  void _paintRavens(Canvas canvas, Size size, double t, double glow) {
    final moon = _moonCenter(size);
    final radius = _moonRadius(size);
    final ink = Paint()..color = _fade(_stoneRecess, 0.95);

    for (var i = 0; i < scene.ravens.length; i++) {
      final r = scene.ravens[i];
      final angle = _twoPi * (t * 3 + r.phase);
      // The first three circle the moon, the rest wheel around the spires.
      final anchor = i < 3 ? moon : Offset(size.width * (0.24 + 0.16 * (i - 3)), size.height * 0.24);
      final reach = radius * (1.1 + 2.0 * r.size);
      final pos = anchor + Offset(math.cos(angle) * reach, math.sin(angle) * reach * 0.42);
      final s = radius * (0.20 + 0.16 * r.y);
      final lift = math.sin(_twoPi * (40 * t + r.phase)) * 0.55 + 0.25;

      canvas.drawPath(
        Path()
          ..moveTo(pos.dx - s * 1.6, pos.dy - s * lift)
          ..quadraticBezierTo(pos.dx - s * 0.7, pos.dy - s * (lift + 0.55), pos.dx, pos.dy - s * 0.12)
          ..quadraticBezierTo(pos.dx + s * 0.7, pos.dy - s * (lift + 0.55), pos.dx + s * 1.6, pos.dy - s * lift)
          ..quadraticBezierTo(pos.dx + s * 0.6, pos.dy - s * lift * 0.3, pos.dx, pos.dy + s * 0.45)
          ..quadraticBezierTo(pos.dx - s * 0.6, pos.dy - s * lift * 0.3, pos.dx - s * 1.6, pos.dy - s * lift)
          ..close(),
        ink,
      );
    }
  }

  void _paintMist(Canvas canvas, Size size, double t, double glow) {
    for (var i = 0; i < scene.mist.length; i++) {
      final m = scene.mist[i];
      final radius = size.width * (0.22 + 0.16 * m.size);
      final span = size.width + radius * 2;
      final direction = i.isEven ? 1.0 : -1.0;
      final x = (m.x * span + direction * t * span * m.cycles) % span - radius;
      final y = size.height * (0.82 + 0.14 * m.y);
      _softEllipse(canvas, Offset(x, y), radius, 0.20, _fade(_mistSilver, 0.13 * glow));
    }
  }

  void _paintTrees(Canvas canvas, Size size, double t, double glow) {
    final height = math.min(size.height * 0.62, size.width * 0.46);
    final trees = [
      (scene.leftTree, Offset(size.width * 0.03, size.height * 0.95), 0.0),
      (scene.rightTree, Offset(size.width * 0.97, size.height * 0.93), 0.5),
    ];
    final bark = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final (limbs, root, phase) in trees) {
      final wind = math.sin(_twoPi * (5 * t + phase)) * 0.008;
      // Higher twigs sway further than the trunk.
      Offset place(Offset v) => root + Offset(v.dx + wind * v.dy * v.dy, -v.dy) * height;
      for (final b in limbs) {
        bark
          ..color = _ground
          ..strokeWidth = math.max(0.9, b.width * height);
        canvas.drawLine(place(b.from), place(b.to), bark);
      }
    }
  }

  void _paintGraveyard(Canvas canvas, Size size, double glow) {
    final w = size.width;
    final h = size.height;
    final unit = size.shortestSide.clamp(240.0, 900.0);
    final fill = Paint()..color = _ground;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = _fade(_moonEdge, 0.32 * glow);

    double groundY(double x) => h * (0.955 - 0.035 * math.pow((x - 0.5).abs() * 2, 2));

    // Wrought-iron railing, open in front of the doorway.
    final iron = Paint()
      ..color = _ground
      ..strokeWidth = 2.0;
    final railHeight = unit * 0.065;
    for (var x = 0.0; x <= w; x += 16) {
      if ((x / w - 0.5).abs() < 0.17) continue;
      final y = groundY(x / w);
      final top = Offset(x, y - railHeight);
      canvas.drawLine(Offset(x, y), top, iron);
      canvas.drawCircle(top, 2.4, fill);
      canvas.drawLine(Offset(x, y - railHeight * 0.72), Offset(x + 16, y - railHeight * 0.72), iron);
    }

    final ground = Path()
      ..moveTo(0, h)
      ..lineTo(0, groundY(0));
    for (var i = 1; i <= 24; i++) {
      ground.lineTo(w * i / 24, groundY(i / 24));
    }
    ground
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(ground, fill);

    // (x, height, lean, isCross)
    const graves = [
      (0.10, 0.100, -0.10, false),
      (0.17, 0.085, 0.07, true),
      (0.27, 0.062, -0.05, false),
      (0.73, 0.070, 0.09, true),
      (0.82, 0.104, -0.06, false),
      (0.91, 0.078, 0.12, true),
    ];
    for (final (x, size_, lean, isCross) in graves) {
      final gh = unit * size_;
      final gw = gh * 0.58;
      canvas.save();
      canvas.translate(w * x, groundY(x) + 4);
      canvas.rotate(lean);
      final Path stone;
      if (isCross) {
        final a = gw * 0.16;
        stone = Path()
          ..addPolygon([
            Offset(-a, 0),
            Offset(-a, -gh * 0.62),
            Offset(-gw * 0.5, -gh * 0.62),
            Offset(-gw * 0.5, -gh * 0.62 - a * 2),
            Offset(-a, -gh * 0.62 - a * 2),
            Offset(-a, -gh),
            Offset(a, -gh),
            Offset(a, -gh * 0.62 - a * 2),
            Offset(gw * 0.5, -gh * 0.62 - a * 2),
            Offset(gw * 0.5, -gh * 0.62),
            Offset(a, -gh * 0.62),
            Offset(a, 0),
          ], true);
      } else {
        stone = _pointedArch(-gw / 2, gw / 2, -gh + gw * 0.82, 0);
      }
      canvas.drawPath(stone, fill);
      canvas.drawPath(stone, edge);
      canvas.restore();
    }
  }

  void _paintCandles(Canvas canvas, Size size, double t, double glow) {
    final unit = size.shortestSide.clamp(240.0, 900.0);
    // (x, y, height) — two clusters standing on the ground.
    const candles = [
      (0.205, 0.962, 0.044),
      (0.225, 0.972, 0.030),
      (0.243, 0.960, 0.056),
      (0.757, 0.962, 0.052),
      (0.777, 0.974, 0.028),
      (0.796, 0.964, 0.040),
    ];

    for (var i = 0; i < candles.length; i++) {
      final (x, y, height) = candles[i];
      final bx = x * size.width;
      final by = y * size.height;
      final ch = unit * height;
      final cw = math.max(3.0, unit * 0.008);
      final flicker = 0.80 + 0.20 * math.sin(_twoPi * ((29 + i * 3) * t + i * 0.37));
      final sway = math.sin(_twoPi * ((17 + i * 2) * t + i * 0.21)) * cw * 0.35;

      canvas.drawRect(Rect.fromLTWH(bx - cw / 2, by - ch, cw, ch), Paint()..color = _fade(_candleWax, 0.55 * glow));

      final top = by - ch;
      _glowDisc(
        canvas,
        Offset(bx, top - cw),
        unit * 0.085 * (0.9 + 0.1 * flicker),
        [_fade(_candleAmber, 0.30 * flicker * glow), _fade(_candleAmber, 0.0)],
      );
      canvas.drawPath(
        Path()
          ..moveTo(bx, top)
          ..quadraticBezierTo(bx - cw * 1.1, top - cw * 0.8, bx + sway, top - cw * 3.0 * flicker)
          ..quadraticBezierTo(bx + cw * 1.1, top - cw * 0.8, bx, top)
          ..close(),
        Paint()..color = _fade(Color.lerp(_candleAmber, accentColor, flicker)!, 0.95 * glow),
      );
    }
  }

  void _paintPetals(Canvas canvas, Size size, double t, double glow) {
    final paint = Paint();
    for (final p in scene.petals) {
      final fall = (p.phase + t * p.cycles) % 1.0;
      final sway = math.sin(_twoPi * (p.cycles * 4 * t + p.x)) * 22.0;
      final alpha = math.sin(fall * math.pi) * 0.72 * glow;
      if (alpha < 0.03) continue;

      final s = 3.0 + 4.0 * p.size;
      canvas.save();
      canvas.translate(p.x * size.width + sway, (fall * 1.12 - 0.06) * size.height);
      canvas.rotate(_twoPi * (p.cycles * 3 * t + p.y));
      // Flattening on one axis reads as a petal tumbling in the air.
      canvas.scale(1.0, 0.45 + 0.55 * math.cos(_twoPi * (p.cycles * 6 * t + p.x)).abs());
      paint.color = _fade(Color.lerp(_velvetCrimson, primaryColor, p.y * 0.6)!, alpha);
      canvas.drawPath(
        Path()
          ..moveTo(0, -s)
          ..cubicTo(s * 1.1, -s * 0.7, s * 0.8, s * 0.7, 0, s)
          ..cubicTo(-s * 0.8, s * 0.7, -s * 1.1, -s * 0.7, 0, -s)
          ..close(),
        paint,
      );
      canvas.restore();
    }
  }

  void _paintEmbers(Canvas canvas, Size size, double t, double glow) {
    final paint = Paint();
    for (final e in scene.embers) {
      final rise = (e.phase + t * e.cycles) % 1.0;
      final alpha = math.sin(rise * math.pi) * glow;
      if (alpha < 0.04) continue;

      final sway = math.sin(_twoPi * (e.cycles * 3 * t + e.y)) * 14.0;
      final pos = Offset(e.x * size.width + sway, size.height * (0.98 - rise * 0.55));
      final radius = 0.7 + 1.4 * e.size;
      paint.color = _fade(_candleAmber, 0.18 * alpha);
      canvas.drawCircle(pos, radius * 2.6, paint);
      paint.color = _fade(accentColor, 0.70 * alpha);
      canvas.drawCircle(pos, radius * 0.8, paint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double glow) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.50),
          size.longestSide * 0.84,
          [
            Colors.transparent,
            _fade(const Color(0xFF07060A), 0.22 * glow),
            _fade(const Color(0xFF040307), 0.55 * glow),
          ],
          const [0.50, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _GothicPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
