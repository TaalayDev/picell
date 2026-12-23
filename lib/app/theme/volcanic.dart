import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/volcanic_flagship.dart';
import 'theme.dart';

// ============================================================================
// VOLCANIC THEME BUILDER — OBSIDIAN CALDERA, MOLTEN MAGMA & FORGED GOLD
// ============================================================================

AppTheme buildVolcanicTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.syneTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Molten Magma Coral (~6.83:1 with ink, ~6.31:1 on surface, ~5.55:1 on surfaceVariant)
  // + Molten Forge Gold (~12.2:1 with ink, ~11.5:1 on surface).
  const primary = Color(0xFFFF6A3D);
  const primaryVariant = Color(0xFFD9451E);
  const accent = Color(0xFFF7C948);
  const background = Color(0xFF120B09);
  const surface = Color(0xFF1D120E);
  const surfaceVariant = Color(0xFF2A1A14);
  const textPrimary = Color(0xFFFFF3E2);
  const textSecondary = Color(0xFFD4B8A5);

  return AppTheme(
    type: ThemeType.volcanic,
    isDark: true,

    // Primary: molten magma coral
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF1A0803),

    // Accent: molten forge gold
    accentColor: accent,
    onAccent: const Color(0xFF1A1204),

    // Backgrounds: cooled basalt obsidian stone ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm ash ivory & weathered pumice tan
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF7D6255),

    // UI colors
    divider: const Color(0xFF462C22),
    toolbarColor: surface,
    error: const Color(0xFFFF5C6C),
    success: const Color(0xFF66D19E),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF39231B),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30FF6A3D),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Syne geological display headings + Inter clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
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
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.volcanic,
    flagship: buildVolcanicFlagshipConfig(),
  );
}

// ============================================================================
// VOLCANIC BACKGROUND — STATELESS ZERO-BLUR OBSIDIAN CALDERA ILLUSTRATION
// ============================================================================

class VolcanicBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const VolcanicBackground({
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
      duration: ThemeType.volcanic.animationDuration,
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

    final scene = useMemoized(_VolcanicSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _VolcanicPainter(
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

/// A rising, drifting particle: ash puff, ember or crater spark.
/// Every field is a unit value so the painter can scale it to any canvas.
class _Mote {
  final double x;
  final double phase;
  final double size;
  final double drift;
  final int cycles;

  const _Mote(this.x, this.phase, this.size, this.drift, this.cycles);
}

/// Geometry generated once. Points are fractions of the canvas size.
class _VolcanicSceneData {
  final List<Offset> farRidge;
  final List<Offset> nearRidge;
  final List<Offset> coneLeft;
  final List<Offset> coneRight;
  final List<Offset> leftShore;
  final List<Offset> rightShore;
  final List<_Mote> puffs;
  final List<_Mote> sparks;
  final List<_Mote> embers;
  final List<_Mote> plates;

  const _VolcanicSceneData({
    required this.farRidge,
    required this.nearRidge,
    required this.coneLeft,
    required this.coneRight,
    required this.leftShore,
    required this.rightShore,
    required this.puffs,
    required this.sparks,
    required this.embers,
    required this.plates,
  });

  factory _VolcanicSceneData.generate() {
    final rng = math.Random(790824);

    // Midpoint displacement turns a few anchor points into a craggy skyline.
    List<Offset> crag(List<Offset> anchors, double roughness) {
      var points = anchors;
      var amp = roughness;
      for (var level = 0; level < 3; level++) {
        points = [
          for (var i = 0; i < points.length - 1; i++) ...[
            points[i],
            Offset.lerp(points[i], points[i + 1], 0.5)! + Offset(0, (rng.nextDouble() - 0.5) * amp),
          ],
          points.last,
        ];
        amp *= 0.55;
      }
      return points;
    }

    List<_Mote> motes(int count, int minCycles, int cycleSpread) => List.generate(
          count,
          (i) => _Mote(
            rng.nextDouble(),
            (i + rng.nextDouble() * 0.6) / count,
            rng.nextDouble(),
            rng.nextDouble() * 2.0 - 1.0,
            minCycles + rng.nextInt(cycleSpread),
          ),
        );

    return _VolcanicSceneData(
      farRidge: crag(const [
        Offset(0.00, 0.60),
        Offset(0.11, 0.50),
        Offset(0.23, 0.59),
        Offset(0.35, 0.49),
        Offset(0.50, 0.62),
        Offset(0.69, 0.55),
        Offset(0.81, 0.45),
        Offset(0.91, 0.54),
        Offset(1.00, 0.49),
      ], 0.050),
      nearRidge: crag(const [
        Offset(0.00, 0.66),
        Offset(0.09, 0.71),
        Offset(0.19, 0.64),
        Offset(0.33, 0.76),
        Offset(0.52, 0.74),
        Offset(0.72, 0.77),
        Offset(0.86, 0.63),
        Offset(1.00, 0.70),
      ], 0.042),
      coneLeft: crag(const [
        Offset(0.10, 0.90),
        Offset(0.25, 0.74),
        Offset(0.35, 0.62),
        Offset(0.43, 0.49),
        Offset(0.48, 0.38),
      ], 0.022),
      coneRight: crag(const [
        Offset(0.60, 0.375),
        Offset(0.65, 0.49),
        Offset(0.73, 0.61),
        Offset(0.83, 0.72),
        Offset(0.96, 0.90),
      ], 0.022),
      leftShore: crag(const [
        Offset(0.00, 0.76),
        Offset(0.07, 0.80),
        Offset(0.14, 0.82),
        Offset(0.24, 0.92),
        Offset(0.34, 1.02),
      ], 0.030),
      rightShore: crag(const [
        Offset(0.64, 1.02),
        Offset(0.74, 0.92),
        Offset(0.85, 0.83),
        Offset(0.92, 0.80),
        Offset(1.00, 0.74),
      ], 0.030),
      puffs: motes(26, 2, 1),
      sparks: motes(34, 14, 9),
      embers: motes(36, 2, 3),
      plates: motes(18, 1, 1),
    );
  }
}

class _VolcanicPainter extends CustomPainter {
  final Animation<double> progress;
  final _VolcanicSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const double _lakeTop = 0.84;
  static const Color _skyTop = Color(0xFF070406);
  static const Color _skyMid = Color(0xFF180A0B);
  static const Color _skyGlow = Color(0xFF34130C);
  static const Color _skyHorizon = Color(0xFF52200F);
  static const Color _ashDark = Color(0xFF1F1514);
  static const Color _ashLit = Color(0xFF6B2A18);
  static const Color _foreRock = Color(0xFF0B0605);
  static const Color _magmaDeep = Color(0xFFB8290E);

  _VolcanicPainter({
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
    _paintAshColumn(canvas, size, t, glow);
    _paintRidges(canvas, size, t, glow);
    _paintVolcano(canvas, size, t, glow);
    _paintLavaFlows(canvas, size, t, glow);
    _paintCraterSparks(canvas, size, t, glow);
    _paintMagmaLake(canvas, size, t, glow);
    _paintShores(canvas, size, t, glow);
    _paintEmbers(canvas, size, t, glow);
    _paintVignette(canvas, size, glow);
  }

  Color _fade(Color color, double alpha) => color.withValues(alpha: alpha.clamp(0.0, 1.0));

  Offset _scale(Offset p, Size size) => Offset(p.dx * size.width, p.dy * size.height);

  Path _trace(List<Offset> points, Size size) {
    final first = _scale(points.first, size);
    final path = Path()..moveTo(first.dx, first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx * size.width, p.dy * size.height);
    }
    return path;
  }

  void _glowDisc(Canvas canvas, Offset center, double radius, List<Color> colors, [List<double>? stops]) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..shader = ui.Gradient.radial(center, radius, colors, stops),
    );
  }

  void _paintSky(Canvas canvas, Size size, double t, double glow) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyMid, _skyGlow, _skyHorizon],
          const [0.0, 0.34, 0.66, 1.0],
        ),
    );

    // Breathing molten sky-glow rising behind the caldera.
    final breathe = 0.93 + 0.07 * math.sin(_twoPi * 6 * t);
    _glowDisc(
      canvas,
      Offset(size.width * 0.54, size.height * 0.38),
      (size.longestSide * 0.44).clamp(72.0, 640.0) * breathe,
      [
        _fade(accentColor, 0.28 * glow),
        _fade(primaryColor, 0.22 * glow),
        _fade(_magmaDeep, 0.10 * glow),
        Colors.transparent,
      ],
      const [0.0, 0.24, 0.58, 1.0],
    );
  }

  void _paintAshColumn(Canvas canvas, Size size, double t, double glow) {
    final summit = Offset(size.width * 0.54, size.height * 0.37);
    final unit = size.shortestSide.clamp(240.0, 900.0);

    for (final p in scene.puffs) {
      final rise = (p.phase + t * p.cycles) % 1.0;
      final fade = (math.sin(rise * math.pi) * 1.5).clamp(0.0, 1.0);
      if (fade < 0.02) continue;

      // The column leans with the wind and spreads as it climbs.
      final center = Offset(
        summit.dx + rise * rise * size.width * 0.22 + p.drift * rise * unit * 0.09,
        summit.dy - rise * size.height * 0.42,
      );
      final radius = unit * (0.035 + 0.13 * rise) * (0.75 + 0.5 * p.size);
      final lit = math.pow(1.0 - rise, 2).toDouble();
      final body = Color.lerp(_ashDark, _ashLit, lit)!;

      // Off-centre highlight underneath, as if the crater lights each billow.
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center + Offset(-radius * 0.15, radius * 0.35),
            radius * 1.25,
            [
              _fade(Color.lerp(body, primaryColor, lit * 0.55)!, 0.55 * fade * glow),
              _fade(body, 0.40 * fade * glow),
              _fade(body, 0.0),
            ],
            const [0.0, 0.52, 0.80],
          ),
      );
    }
  }

  void _paintRidges(Canvas canvas, Size size, double t, double glow) {
    final shimmer = 0.80 + 0.20 * math.sin(_twoPi * 4 * t);

    void ridge(List<Offset> points, Color top, Color bottom, double rim) {
      final line = _trace(points, size);
      final body = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        body,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, size.height * 0.45),
            Offset(0, size.height * _lakeTop),
            [top, bottom],
          ),
      );
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = _fade(primaryColor, rim * shimmer * glow),
      );
    }

    // Hazy far range, then a darker near range, for depth.
    ridge(scene.farRidge, const Color(0xFF26110E), const Color(0xFF47190F), 0.22);
    ridge(scene.nearRidge, const Color(0xFF160C0A), const Color(0xFF2A100B), 0.14);
  }

  void _paintVolcano(Canvas canvas, Size size, double t, double glow) {
    final w = size.width;
    final h = size.height;
    final outline = [...scene.coneLeft, const Offset(0.54, 0.398), ...scene.coneRight];
    final cone = _trace(outline, size)..close();
    final crater = Offset(w * 0.54, h * 0.385);

    canvas.drawPath(
      cone,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.38),
          Offset(0, h * 0.90),
          const [Color(0xFF26130E), Color(0xFF130907), Color(0xFF0D0706)],
          const [0.0, 0.45, 1.0],
        ),
    );

    // Gullies and crater light stay inside the silhouette.
    canvas.save();
    canvas.clipPath(cone);

    const gullies = [
      (Offset(0.50, 0.39), Offset(0.40, 0.60), Offset(0.22, 0.86)),
      (Offset(0.51, 0.40), Offset(0.47, 0.66), Offset(0.45, 0.90)),
      (Offset(0.56, 0.40), Offset(0.62, 0.62), Offset(0.64, 0.90)),
      (Offset(0.59, 0.39), Offset(0.68, 0.58), Offset(0.86, 0.84)),
    ];
    for (final (a, b, c) in gullies) {
      final s = _scale(a, size);
      final m = _scale(b, size);
      final e = _scale(c, size);
      canvas.drawPath(
        Path()
          ..moveTo(s.dx, s.dy)
          ..quadraticBezierTo(m.dx, m.dy, e.dx, e.dy)
          ..quadraticBezierTo(m.dx + w * 0.035, m.dy, s.dx, s.dy)
          ..close(),
        Paint()..color = _fade(const Color(0xFF3A1B12), 0.34),
      );
    }

    final pulse = 0.82 + 0.18 * math.sin(_twoPi * 12 * t);
    _glowDisc(
      canvas,
      crater,
      size.shortestSide * 0.20,
      [_fade(primaryColor, 0.46 * pulse * glow), _fade(_magmaDeep, 0.16 * pulse * glow), Colors.transparent],
      const [0.0, 0.45, 1.0],
    );
    canvas.restore();

    for (final flank in [scene.coneLeft, scene.coneRight]) {
      canvas.drawPath(
        _trace(flank, size),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..shader = ui.Gradient.linear(
            Offset(0, h * 0.38),
            Offset(0, h * 0.80),
            [_fade(primaryColor, 0.60 * glow), _fade(primaryColor, 0.06 * glow)],
          ),
      );
    }

    // Molten caldera mouth.
    final mouth = Rect.fromCenter(center: crater, width: w * 0.118, height: math.max(6.0, h * 0.018));
    canvas.drawOval(
      mouth,
      Paint()
        ..shader = ui.Gradient.linear(
          mouth.centerLeft,
          mouth.centerRight,
          [
            _fade(primaryColor, 0.80 * pulse * glow),
            _fade(accentColor, 0.96 * pulse * glow),
            _fade(primaryColor, 0.80 * pulse * glow),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
  }

  void _paintLavaFlows(Canvas canvas, Size size, double t, double glow) {
    final w = size.width;
    final h = size.height;
    final pulse = 0.84 + 0.16 * math.sin(_twoPi * 9 * t);

    final flows = <(Path, double, int)>[
      (
        Path()
          ..moveTo(w * 0.537, h * 0.39)
          ..cubicTo(w * 0.515, h * 0.47, w * 0.515, h * 0.55, w * 0.548, h * 0.62)
          ..cubicTo(w * 0.590, h * 0.71, w * 0.575, h * 0.77, w * 0.520, h * 0.86),
        3.0,
        9,
      ),
      (
        Path()
          ..moveTo(w * 0.522, h * 0.51)
          ..cubicTo(w * 0.470, h * 0.57, w * 0.430, h * 0.66, w * 0.420, h * 0.73)
          ..quadraticBezierTo(w * 0.405, h * 0.80, w * 0.350, h * 0.87),
        2.0,
        11,
      ),
      (
        Path()
          ..moveTo(w * 0.558, h * 0.60)
          ..cubicTo(w * 0.610, h * 0.66, w * 0.625, h * 0.74, w * 0.680, h * 0.86),
        1.8,
        7,
      ),
    ];

    Paint stroke(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    for (final (path, width, cycles) in flows) {
      canvas.drawPath(path, stroke(width * 6.5, _fade(_magmaDeep, 0.12 * pulse * glow)));
      canvas.drawPath(path, stroke(width * 2.6, _fade(primaryColor, 0.36 * pulse * glow)));
      canvas.drawPath(path, stroke(width, _fade(primaryColor, 0.88 * pulse * glow)));

      // Brighter slugs of fresh lava travelling downhill.
      for (final metric in path.computeMetrics()) {
        final length = metric.length;
        for (var i = 0; i < 3; i++) {
          final head = ((t * cycles + i / 3) % 1.0) * length;
          final slug = metric.extractPath(head - length * 0.09, head);
          final fade = math.sin(head / length * math.pi);
          canvas.drawPath(slug, stroke(width * 1.15, _fade(accentColor, 0.95 * fade * glow)));
        }
      }
    }
  }

  void _paintCraterSparks(Canvas canvas, Size size, double t, double glow) {
    final crater = Offset(size.width * 0.54, size.height * 0.38);
    final unit = size.shortestSide.clamp(240.0, 900.0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final s in scene.sparks) {
      final life = (s.phase + t * s.cycles) % 1.0;
      final reach = unit * (0.10 + 0.20 * s.size);

      // Ballistic arc: thrown up from the mouth, pulled back by gravity.
      Offset at(double u) => Offset(
            crater.dx + (s.x - 0.5) * size.width * 0.07 + s.drift * unit * 0.20 * u,
            crater.dy - reach * 4.0 * u * (1.0 - 0.72 * u),
          );

      final alpha = math.sin(life * math.pi) * glow;
      paint
        ..strokeWidth = 1.0 + 1.8 * s.size
        ..color = _fade(Color.lerp(accentColor, primaryColor, life)!, 0.90 * alpha);
      canvas.drawLine(at(math.max(0.0, life - 0.045)), at(life), paint);
    }
  }

  void _paintMagmaLake(Canvas canvas, Size size, double t, double glow) {
    final w = size.width;
    final h = size.height;
    final top = h * _lakeTop;
    final depth = h - top;
    final pulse = 0.86 + 0.14 * math.sin(_twoPi * 5 * t);

    final surface = Path()..moveTo(0, h);
    for (var i = 0; i <= 48; i++) {
      final u = i / 48;
      surface.lineTo(u * w, top + math.sin(_twoPi * (u * 5 + t * 8)) * 2.0);
    }
    surface
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      surface,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, top),
          Offset(0, h),
          [
            Color.lerp(_magmaDeep, primaryColor, 0.28 * pulse)!,
            const Color(0xFF8A1F0B),
            const Color(0xFF260A05),
          ],
          const [0.0, 0.40, 1.0],
        ),
    );

    // Cooling basalt plates drifting on the melt; nearer ones are larger.
    final platePaint = Paint()..color = _fade(const Color(0xFF1A0906), 0.86);
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _fade(accentColor, 0.55 * pulse * glow);

    for (var i = 0; i < scene.plates.length; i++) {
      final p = scene.plates[i];
      final row = (i + 0.5) / scene.plates.length;
      final span = w * 1.3;
      final x = (p.x * span + t * span * p.cycles) % span - w * 0.15;
      final y = top + depth * (0.10 + 0.86 * row);
      final rx = w * (0.025 + 0.045 * p.size) * (0.55 + row);
      final ry = depth * (0.022 + 0.05 * row);

      final plate = Path()
        ..moveTo(x - rx, y)
        ..lineTo(x - rx * 0.45, y - ry)
        ..lineTo(x + rx * 0.55, y - ry * 0.7)
        ..lineTo(x + rx, y + ry * 0.2)
        ..lineTo(x + rx * 0.30, y + ry)
        ..lineTo(x - rx * 0.60, y + ry * 0.7)
        ..close();
      canvas.drawPath(plate, platePaint);
      canvas.drawPath(plate, seam);
    }

    // Heat haze where the lake meets the slopes.
    final haze = Rect.fromLTRB(0, top - h * 0.10, w, top);
    canvas.drawRect(
      haze,
      Paint()
        ..shader = ui.Gradient.linear(
          haze.topCenter,
          haze.bottomCenter,
          [_fade(primaryColor, 0.0), _fade(primaryColor, 0.26 * pulse * glow)],
        ),
    );
  }

  void _paintShores(Canvas canvas, Size size, double t, double glow) {
    final pulse = 0.82 + 0.18 * math.sin(_twoPi * 5 * t);

    for (final points in [scene.leftShore, scene.rightShore]) {
      final edge = _trace(points, size);
      final rock = Path.from(edge);
      final outerX = points == scene.leftShore ? 0.0 : size.width;
      rock
        ..lineTo(outerX, size.height * 1.02)
        ..close();

      canvas.drawPath(rock, Paint()..color = _foreRock);
      canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = _fade(primaryColor, 0.42 * pulse * glow),
      );
    }
  }

  void _paintEmbers(Canvas canvas, Size size, double t, double glow) {
    final haloPaint = Paint();
    final corePaint = Paint();

    for (var i = 0; i < scene.embers.length; i++) {
      final e = scene.embers[i];
      final rise = (e.phase + t * e.cycles) % 1.0;
      final alpha = math.sin(rise * math.pi) * glow;
      if (alpha < 0.04) continue;

      final sway = math.sin(_twoPi * (e.cycles * 3 * t + e.x)) * (6.0 + 12.0 * e.size);
      final pos = Offset(
        e.x * size.width + sway + e.drift * rise * size.width * 0.06,
        size.height * (0.98 - rise * 1.02),
      );
      final radius = 0.8 + 1.8 * e.size * e.size;
      final gold = i % 3 == 0;

      haloPaint.color = _fade(gold ? accentColor : primaryColor, 0.20 * alpha);
      canvas.drawCircle(pos, radius * 2.8, haloPaint);
      corePaint.color = _fade(gold ? const Color(0xFFFFF0C4) : accentColor, 0.82 * alpha);
      canvas.drawCircle(pos, radius * 0.85, corePaint);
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
            _fade(const Color(0xFF0A0504), 0.24 * glow),
            _fade(const Color(0xFF050202), 0.58 * glow),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _VolcanicPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
