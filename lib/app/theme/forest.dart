import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/forest_flagship.dart';
import 'theme.dart';

// ============================================================================
// FOREST THEME BUILDER — SUNLIT BOTANICAL WOODLAND FLAGSHIP
// ============================================================================

AppTheme buildForestTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.loraTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.nunitoTextTheme);

  // Deep botanical pine (>= 6.6:1 with white & on white surface) + warm sunlit amber.
  const primary = Color(0xFF246A35);
  const primaryVariant = Color(0xFF1A5228);
  const accent = Color(0xFFC99728);
  const textPrimary = Color(0xFF1E3725);
  const textSecondary = Color(0xFF425C46);

  return AppTheme(
    type: ThemeType.forest,
    isDark: false,

    // Primary: deep botanical pine
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,

    // Accent: warm sunlit honey-amber with crisp deep pine ink (>= 7.5:1)
    accentColor: accent,
    onAccent: const Color(0xFF1A2E1E),

    // Backgrounds: airy morning mist sage-cream ladder
    background: const Color(0xFFF2F6EE),
    surface: const Color(0xFFFFFFFF),
    surfaceVariant: const Color(0xFFE4EDE0),

    // Text: deep woodland pine ink
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF8EA391),

    // UI colors
    divider: const Color(0xFFCBDCC6),
    toolbarColor: const Color(0xFFE9F1E5),
    error: const Color(0xFFB71C1C),
    success: primary,
    warning: const Color(0xFFA8640A),

    // Grid colors
    gridLine: const Color(0xFFD4E2CD),
    gridBackground: Colors.white,

    // Canvas colors
    canvasBackground: const Color(0xFFFAFDF8),
    selectionOutline: primary,
    selectionFill: const Color(0x30246A35),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Lora organic serif headings + Nunito clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.forest,
    flagship: buildForestFlagshipConfig(),
  );
}

// ============================================================================
// FOREST ANIMATED BACKGROUND — ILLUSTRATED SUNLIT WOODLAND SANCTUARY
// ============================================================================

class ForestBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const ForestBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final animate = enableAnimation && !MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: theme.type.animationDuration,
    );

    useEffect(() {
      if (animate) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [animate]);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _ForestPainter(
          animation: controller,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          backgroundColor: theme.background,
          intensity: intensity.clamp(0.0, 2.0),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

/// One leaf of a framing oak crown, in units of the crown radius.
class _CanopyLeaf {
  final Offset at;
  final double size;
  final double angle;
  final int shade;

  const _CanopyLeaf(this.at, this.size, this.angle, this.shade);
}

class _BirchSpec {
  final double nx;
  final double heightRatio;
  final double lean;
  final double phase;

  const _BirchSpec(this.nx, this.heightRatio, this.lean, this.phase);
}

class _MushroomSpec {
  final double nx;
  final double offsetY;
  final double scale;
  final double tilt;
  final bool terracotta;

  const _MushroomSpec(
    this.nx,
    this.offsetY,
    this.scale,
    this.tilt, {
    this.terracotta = false,
  });
}

class _FlowerSpec {
  final double nx;
  final double height;
  final double lean;
  final double phase;
  final bool golden;

  const _FlowerSpec(
    this.nx,
    this.height,
    this.lean,
    this.phase, {
    required this.golden,
  });
}

class _LeafSpec {
  final double nx;
  final double phase;
  final double size;
  final double swayAmp;
  final double initialRot;
  final int spinDir;
  final int colorIndex;
  final bool lobedOak;

  const _LeafSpec({
    required this.nx,
    required this.phase,
    required this.size,
    required this.swayAmp,
    required this.initialRot,
    required this.spinDir,
    required this.colorIndex,
    required this.lobedOak,
  });
}

class _MoteSpec {
  final double nx;
  final double ny;
  final double radius;
  final double orbitX;
  final double orbitY;
  final double phase;
  final int cycles;

  const _MoteSpec({
    required this.nx,
    required this.ny,
    required this.radius,
    required this.orbitX,
    required this.orbitY,
    required this.phase,
    required this.cycles,
  });
}

class _ForestPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  // Airy sunlit botanical storybook palette (keeps >9:1 legibility for dark pine UI ink).
  static const Color _skyTop = Color(0xFFA2D8D6);
  static const Color _skyMid = Color(0xFFFFF2CB);
  static const Color _skyBottom = Color(0xFFFAE3AA);
  static const Color _sunbeamGold = Color(0xFFFFE09A);
  static const Color _farRange = Color(0xFF91BAB6);
  static const Color _nearRange = Color(0xFF659E93);
  static const Color _deepLeaf = Color(0xFF2F5E3C);
  static const Color _barkShade = Color(0xFF574839);
  static const Color _deerCoat = Color(0xFF8A6342);
  static const Color _deerShade = Color(0xFF67482F);
  static const Color _cream = Color(0xFFF4E9D3);
  static const Color _waterDeep = Color(0xFF7FB2B8);
  static const Color _sand = Color(0xFFD9CBA3);
  static const Color _stone = Color(0xFF9AA39A);
  static const Color _midPine = Color(0xFF5D8864);
  static const Color _birchBark = Color(0xFFEAEDE4);
  static const Color _birchMark = Color(0xFF586E5C);
  static const Color _nearLeaf = Color(0xFF396D46);
  static const Color _oakBark = Color(0xFF6B5B4B);
  static const Color _mossBack = Color(0xFFA9C46B);
  static const Color _mossFront = Color(0xFF598E4D);
  static const Color _brookWater = Color(0xFF459F9C);
  static const Color _leafSage = Color(0xFF689B69);
  static const Color _leafOlive = Color(0xFF93AE58);
  static const Color _leafAmber = Color(0xFFD29E3E);
  static const Color _mushroomCapAmber = Color(0xFFC99046);
  static const Color _mushroomCapRose = Color(0xFFC4796B);
  static const Color _mushroomStem = Color(0xFFF3EFE2);
  static const Color _mistIvory = Color(0xFFFCFDF9);
  static const Color _birdSlate = Color(0xFF4F6F57);

  // Slender illustrated silver birch trees nestled in left & right midground
  static const List<_BirchSpec> _birches = [
    _BirchSpec(0.19, 0.42, 10.0, 0.9),
    _BirchSpec(0.24, 0.32, -6.0, 2.3),
    _BirchSpec(0.77, 0.34, 8.0, 3.6),
    _BirchSpec(0.82, 0.44, -12.0, 4.9),
  ];

  // Charming illustrated woodland mushroom clusters along outer mossy edges
  static const List<_MushroomSpec> _mushrooms = [
    _MushroomSpec(0.08, 0.042, 1.0, -0.10, terracotta: true),
    _MushroomSpec(0.102, 0.032, 0.72, 0.14),
    _MushroomSpec(0.118, 0.025, 0.54, -0.06, terracotta: true),
    _MushroomSpec(0.89, 0.038, 0.92, 0.12),
    _MushroomSpec(0.912, 0.028, 0.68, -0.10, terracotta: true),
  ];

  // Delicate meadow wildflowers swaying along the bottom rim
  static const List<_FlowerSpec> _flowers = [
    _FlowerSpec(0.15, 22, 4, 0.3, golden: true),
    _FlowerSpec(0.175, 17, -3, 1.1, golden: false),
    _FlowerSpec(0.22, 20, 5, 2.0, golden: true),
    _FlowerSpec(0.32, 15, -3, 2.9, golden: false),
    _FlowerSpec(0.68, 16, 4, 3.7, golden: false),
    _FlowerSpec(0.76, 21, -5, 4.4, golden: true),
    _FlowerSpec(0.82, 18, 3, 5.1, golden: false),
    _FlowerSpec(0.85, 23, -4, 0.8, golden: true),
  ];

  static final List<_LeafSpec> _leaves = _buildLeaves();
  static final List<_MoteSpec> _motes = _buildMotes();
  static final List<_CanopyLeaf> _canopy = _buildCanopy();

  /// Leaves bunched into a few overlapping clumps, biased to the corner.
  static List<_CanopyLeaf> _buildCanopy() {
    final rng = math.Random(5150);
    const clumps = [
      (0.10, 0.08, 0.42),
      (0.48, 0.04, 0.34),
      (0.82, 0.06, 0.24),
      (0.16, 0.42, 0.30),
      (0.40, 0.28, 0.24),
      (0.04, 0.68, 0.20),
    ];
    return List<_CanopyLeaf>.unmodifiable([
      for (final (x, y, r) in clumps)
        for (var i = 0; i < (r * 130).round(); i++)
          () {
            final a = rng.nextDouble() * _tau;
            final d = math.sqrt(rng.nextDouble()) * r;
            return _CanopyLeaf(
              Offset(x + math.cos(a) * d, y + math.sin(a) * d * 0.8),
              0.045 + rng.nextDouble() * 0.035,
              rng.nextDouble() * _tau,
              // Upper leaves catch more light.
              math.sin(a) < -0.3 ? 2 : rng.nextInt(2),
            );
          }(),
    ]);
  }

  static List<_LeafSpec> _buildLeaves() {
    final rng = math.Random(4277);
    return List<_LeafSpec>.unmodifiable(
      List.generate(20, (i) {
        return _LeafSpec(
          nx: (i + 0.2 + rng.nextDouble() * 0.6) / 20.0,
          phase: rng.nextDouble(),
          size: 4.8 + rng.nextDouble() * 4.2,
          swayAmp: 14.0 + rng.nextDouble() * 18.0,
          initialRot: rng.nextDouble() * _tau,
          spinDir: i.isEven ? 1 : -1,
          colorIndex: i % 4,
          lobedOak: i % 3 == 0,
        );
      }),
    );
  }

  static List<_MoteSpec> _buildMotes() {
    final rng = math.Random(8831);
    return List<_MoteSpec>.unmodifiable(
      List.generate(24, (i) {
        return _MoteSpec(
          nx: rng.nextDouble(),
          ny: 0.10 + rng.nextDouble() * 0.80,
          radius: 1.6 + rng.nextDouble() * 2.0,
          orbitX: 8.0 + rng.nextDouble() * 14.0,
          orbitY: 6.0 + rng.nextDouble() * 12.0,
          phase: rng.nextDouble() * _tau,
          cycles: (i % 2) + 1,
        );
      }),
    );
  }

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();

  _ForestPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animationEnabled ? animation.value : 0.25;
    final phase = _tau * t;

    _paintSkyAndClouds(canvas, size, t, phase);
    _paintSunbeams(canvas, size, phase);
    _paintForestRidges(canvas, size, t);
    _paintSpruces(canvas, size);
    _paintMeadowIllustrations(canvas, size, phase);
    _paintDeer(canvas, size, phase);
    _paintGroveTrees(canvas, size, phase);
    _paintGlidingBirds(canvas, size, t, phase);
    _paintCanopyBoughs(canvas, size, phase);
    _paintDragonflies(canvas, size, phase);
    _paintButterflies(canvas, size, phase);
    _paintDriftingLeaves(canvas, size, t, phase);
    _paintSunlitMotes(canvas, size, phase);
  }

  Color _fade(Color color, double alpha) => color.withValues(alpha: alpha.clamp(0.0, 1.0));

  void _paintSkyAndClouds(Canvas canvas, Size size, double t, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      const [_skyTop, _skyMid, _skyBottom],
      const [0.0, 0.54, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    // Warm morning sun halo & soft sun disc tucked in upper-left sky
    final sunCenter = Offset(size.width * 0.29, size.height * 0.19);
    final haloR = size.shortestSide * 0.66;
    _fillPaint.shader = ui.Gradient.radial(
      sunCenter,
      haloR,
      [
        _sunbeamGold.withValues(alpha: (0.9 * intensity).clamp(0.0, 0.95)),
        _sunbeamGold.withValues(alpha: (0.36 * intensity).clamp(0.0, 0.38)),
        _sunbeamGold.withAlpha(0),
      ],
      const [0.0, 0.42, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;

    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    final sunR = size.shortestSide * 0.055;
    _fillPaint.color = _fade(_sunbeamGold, 0.32 * scale);
    canvas.drawCircle(sunCenter, sunR * 1.35, _fillPaint);
    _fillPaint.color = _fade(const Color(0xFFFFFBE8), scale);
    canvas.drawCircle(sunCenter, sunR, _fillPaint);

    // Soft illustrated watercolor cumulus clouds drifting lazily across upper sky
    final spanX = size.width + 320.0;
    for (var i = 0; i < 3; i++) {
      final wrapped = (t + i * 0.34) % 1.0;
      final cx = -160.0 + wrapped * spanX;
      final cy = size.height * (0.11 + i * 0.065) + math.sin(phase + i * 1.7) * 4.0;
      final w = (size.width * 0.14).clamp(72.0, 150.0);
      final h = w * 0.34;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(w, h);
      _path
        ..reset()
        ..moveTo(-0.85, 0.12)
        ..quadraticBezierTo(-0.72, 0.05, -0.48, 0.04)
        ..quadraticBezierTo(-0.41, -0.32, -0.27, -0.21)
        ..cubicTo(-0.14, -0.83, 0.11, -0.64, 0.16, -0.25)
        ..quadraticBezierTo(0.37, -0.41, 0.43, -0.02)
        ..quadraticBezierTo(0.65, 0.0, 0.78, 0.1)
        ..quadraticBezierTo(0, 0.25, -0.85, 0.12);
      _fillPaint.color = _fade(_mistIvory, 0.68 * scale);
      canvas.drawPath(_path, _fillPaint);
      canvas.restore();
    }

    _paintRange(canvas, size, _fade(_farRange, 0.62 * scale), const [
      Offset(0.00, 0.66),
      Offset(0.14, 0.52),
      Offset(0.27, 0.63),
      Offset(0.43, 0.56),
      Offset(0.57, 0.66),
      Offset(0.74, 0.47),
      Offset(0.88, 0.60),
      Offset(1.00, 0.53),
    ]);
    _paintRange(canvas, size, _fade(_nearRange, 0.55 * scale), const [
      Offset(0.00, 0.60),
      Offset(0.12, 0.68),
      Offset(0.30, 0.59),
      Offset(0.48, 0.72),
      Offset(0.66, 0.63),
      Offset(0.82, 0.70),
      Offset(1.00, 0.62),
    ]);
  }

  /// Rounded mountain range through [peaks], given as canvas fractions.
  void _paintRange(Canvas canvas, Size size, Color color, List<Offset> peaks) {
    final relief = math.min(size.height, size.width * 1.12);
    Offset at(int i) => Offset(peaks[i].dx * size.width, size.height * 0.62 + (peaks[i].dy - 0.62) * relief);
    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(at(0).dx, at(0).dy);
    for (var i = 1; i < peaks.length; i++) {
      final from = at(i - 1), to = at(i);
      final mid = (from.dx + to.dx) / 2;
      _path.cubicTo(mid, from.dy, mid, to.dy, to.dx, to.dy);
    }
    _path
      ..lineTo(size.width, size.height)
      ..close();
    _fillPaint.color = color;
    canvas.drawPath(_path, _fillPaint);
  }

  void _paintSunbeams(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    for (var i = 0; i < 5; i++) {
      final breath = 0.72 + 0.28 * (0.5 + 0.5 * math.sin(phase + i * 1.3));
      final sway = math.sin(phase + i * 0.9) * size.width * 0.018;
      final topX = size.width * (0.10 + i * 0.19) + sway;
      final topHalf = size.width * 0.032;
      final botHalf = size.width * 0.092;
      final slant = size.width * (0.17 + i * 0.025);
      final beamH = size.height * 0.94;

      _path
        ..reset()
        ..moveTo(topX - topHalf, -10)
        ..lineTo(topX + topHalf, -10)
        ..lineTo(topX + slant + botHalf, beamH)
        ..lineTo(topX + slant - botHalf, beamH)
        ..close();

      _fillPaint.shader = ui.Gradient.linear(
        Offset(topX, 0),
        Offset(topX + slant, beamH),
        [
          _sunbeamGold.withValues(alpha: (0.26 * breath * scale).clamp(0.0, 0.34)),
          _sunbeamGold.withValues(alpha: (0.09 * breath * scale).clamp(0.0, 0.14)),
          _sunbeamGold.withAlpha(0),
        ],
        const [0.0, 0.55, 1.0],
      );
      canvas.drawPath(_path, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  /// Three rolling ridges bristling with pines, with mist pooling between them.
  Size? _ridgeSize;
  final _ridgePaths = <Path>[];

  void _paintForestRidges(Canvas canvas, Size size, double t) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);
    final unit = size.shortestSide.clamp(280.0, 820.0);

    if (_ridgeSize != size) {
      _ridgePaths.clear();
      _ridgeSize = size;
    }

    // (baseline, swell, tree height, colour, seed). Farther ridges are paler.
    const ridges = [
      (0.735, 0.030, 0.060, Color(0xFF629C8A), 11),
      (0.800, 0.040, 0.090, Color(0xFF397E70), 23),
      (0.865, 0.034, 0.120, Color(0xFF225E50), 37),
    ];

    for (var layer = 0; layer < ridges.length; layer++) {
      final (base, swell, tall, color, seed) = ridges[layer];
      if (_ridgePaths.length <= layer) {
        final ridge = Path();
        double ground(double x) =>
            size.height * (base + swell * math.sin(x / size.width * math.pi * (1.6 + layer * 0.5) + layer * 2.1));

        final rng = math.Random(seed);
        ridge
          ..reset()
          ..moveTo(0, size.height)
          ..lineTo(0, ground(0));
        var x = 0.0;
        while (x < size.width) {
          // Taller trees towards the sides leave the middle of the view open.
          final side = ((x / size.width) - 0.5).abs() * 2;
          final h = unit * tall * (0.45 + rng.nextDouble() * 0.55) * (0.45 + 0.75 * side);
          final w = h * (0.42 + rng.nextDouble() * 0.12);
          final y = ground(x + w / 2);
          ridge
            ..lineTo(x, y)
            ..lineTo(x + w * 0.30, y - h * 0.40)
            ..lineTo(x + w * 0.20, y - h * 0.40)
            ..lineTo(x + w * 0.50, y - h)
            ..lineTo(x + w * 0.80, y - h * 0.40)
            ..lineTo(x + w * 0.70, y - h * 0.40)
            ..lineTo(x + w, y);
          x += w * (0.86 + rng.nextDouble() * 0.5);
        }
        ridge
          ..lineTo(size.width, ground(size.width))
          ..lineTo(size.width, size.height)
          ..close();
        _ridgePaths.add(ridge);
      }
      _fillPaint.color = _fade(color, 0.88 * scale);
      canvas.drawPath(_ridgePaths[layer], _fillPaint);

      if (layer < ridges.length - 1) _paintValleyMist(canvas, size, t, layer);
    }
  }

  // Record the irregular branch tips once in tree-local coordinates.
  static final _spruces = List.generate(3, (seed) {
    final rng = math.Random(394 + seed);
    final tree = Path()..addRect(const Rect.fromLTRB(-1.1, -92, 1.1, 0));
    for (var tier = 0; tier < 15; tier++) {
      final y = -100.0 + tier * 5.4;
      for (final side in [-1, 1]) {
        final span = side * (2.2 + tier * 0.92) * (0.78 + rng.nextDouble() * 0.4);
        final points = <Offset>[Offset(0, y)];
        for (var i = 1; i <= 5; i++) {
          final dy = y + i * (1.5 + tier * 0.055);
          points
            ..add(Offset(span * i / 5, dy + rng.nextDouble() * 2))
            ..add(Offset(span * (i - 0.85) / 5, dy + 0.2));
        }
        points.add(Offset(0, y + 10));
        // Match the trunk winding so overlapping boughs stay solid.
        tree.addPolygon(side < 0 ? points.reversed.toList() : points, true);
      }
    }
    return tree;
  });

  void _paintSpruces(Canvas canvas, Size size) {
    if (intensity <= 0.05) return;
    const trees = [
      (0.27, 0.27),
      (0.72, 0.24),
      (0.16, 0.46),
      (0.85, 0.39),
      (0.04, 0.60),
      (0.94, 0.55),
      (0.11, 0.34),
      (0.91, 0.30),
    ];
    for (var i = 0; i < trees.length; i++) {
      final (x, height) = trees[i];
      final unit = math.min(size.height, size.width * 1.6) * height / 100;
      canvas.save();
      canvas.translate(size.width * x, size.height * 0.91);
      canvas.scale(math.min(unit, size.width / 125), unit);
      _fillPaint.color = _fade(i < 4 ? const Color(0xFF327665) : const Color(0xFF164F44), intensity.clamp(0.4, 1.0));
      canvas.drawPath(_spruces[i % _spruces.length], _fillPaint);
      canvas.restore();
    }
  }

  /// Silver birches and two framing oaks standing in front of the ridges.
  void _paintGroveTrees(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);

    for (final b in _birches) {
      final sway = math.sin(phase + b.phase) * 4.5 * scale;
      _drawSilverBirch(
        canvas: canvas,
        baseX: b.nx * size.width,
        baseY: size.height,
        height: b.heightRatio * size.height,
        lean: b.lean + sway,
        alphaScale: scale,
      );
    }

    _drawFramingOak(canvas, size, right: false, scale: scale);
    _drawFramingOak(canvas, size, right: true, scale: scale);
  }

  // Broken edges and overlapping sprays of leaves catch the morning light.
  static const _crownColors = [
    Color(0xFF396C47),
    Color(0xFF588746),
    _leafOlive,
    Color(0xFFB6CE60),
    Color(0xFFE2E985),
  ];
  static final _crown = () {
    final rng = math.Random(274);
    final layers = List.generate(_crownColors.length, (_) => Path());
    for (final (x, y, r) in [
      (-0.62, 0.53, 0.62),
      (0.48, 0.77, 0.55),
      (0.7, 0.03, 0.62),
      (-0.27, -0.26, 0.79),
      (0.14, -0.88, 0.53),
    ]) {
      for (var i = 0; i < layers.length; i++) {
        final radius = r * (1 - i * 0.10);
        final center = Offset(x - i * r * 0.08, y - i * r * 0.13);
        if (i < 2) layers[i].addOval(Rect.fromCircle(center: center, radius: radius * 0.88));
        for (var j = 0; j < 18; j++) {
          if (i >= 2) {
            final point = center + Offset.fromDirection(rng.nextDouble() * _tau, rng.nextDouble() * radius);
            final d = (5 - i) * (0.025 + rng.nextDouble() * 0.05);
            layers[i].addOval(Rect.fromCenter(center: point, width: d * 1.8, height: d));
            continue;
          }
          final point = center + Offset.fromDirection(_tau * j / 18, radius * (0.7 + rng.nextDouble() * 0.4));
          final d = radius * (0.15 + rng.nextDouble() * 0.25);
          layers[i].addOval(Rect.fromCenter(center: point, width: d * 2.2, height: d * 1.6));
        }
      }
    }
    return layers;
  }();

  /// Slender illustrated silver birch tree with pale bark, lenticel ticks & airy foliage clusters.
  void _drawSilverBirch({
    required Canvas canvas,
    required double baseX,
    required double baseY,
    required double height,
    required double lean,
    required double alphaScale,
  }) {
    if (height < 40) return;
    final topX = baseX + lean;
    final topY = baseY - height;
    final ctrlX = baseX + lean * 0.35;
    final ctrlY = baseY - height * 0.52;

    final crownR = (height * 0.17).clamp(18.0, 48.0);
    canvas.save();
    canvas.translate(topX, topY);
    canvas.scale(lean < 0 ? -crownR : crownR, crownR);
    for (var i = 0; i < _crown.length; i++) {
      _fillPaint.color = _fade(_crownColors[i], alphaScale);
      canvas.drawPath(_crown[i], _fillPaint);
    }
    canvas.restore();

    // Pale silver-cream trunk
    final trunkW = (height * 0.022).clamp(3.0, 6.5);
    _path
      ..reset()
      ..moveTo(baseX - trunkW, baseY)
      ..quadraticBezierTo(ctrlX - trunkW * 0.65, ctrlY, topX - trunkW * 0.32, topY)
      ..lineTo(topX + trunkW * 0.32, topY)
      ..quadraticBezierTo(ctrlX + trunkW * 0.65, ctrlY, baseX + trunkW, baseY)
      ..close();
    _fillPaint.color = _birchBark.withValues(alpha: (0.96 * alphaScale).clamp(0.0, 1.0));
    canvas.drawPath(_path, _fillPaint);

    // Subtle dark sage bark lenticel ticks & forked twigs
    _strokePaint
      ..color = _birchMark.withValues(alpha: (0.70 * alphaScale).clamp(0.0, 0.85))
      ..strokeWidth = 1.2;
    for (var k = 1; k <= 6; k++) {
      final u = k / 7.2;
      final m = 1.0 - u;
      final px = m * m * baseX + 2 * m * u * ctrlX + u * u * topX;
      final py = m * m * baseY + 2 * m * u * ctrlY + u * u * topY;
      final tickW = trunkW * (1.0 - u * 0.55) * 0.75;
      canvas.drawLine(Offset(px - tickW, py), Offset(px + tickW * 0.45, py + 0.8), _strokePaint);
    }

    // Delicate forked upper branch
    final branchStartX = baseX * 0.28 + topX * 0.72;
    final branchStartY = baseY * 0.28 + topY * 0.72;
    canvas.drawLine(
      Offset(branchStartX, branchStartY),
      Offset(branchStartX + (lean >= 0 ? -18.0 : 18.0), branchStartY - 22.0),
      _strokePaint,
    );
  }

  /// A mossy oak trunk hugging one edge, forking up into the corner crown.
  void _drawFramingOak(Canvas canvas, Size size, {required bool right, required double scale}) {
    final unit = size.shortestSide.clamp(240.0, 900.0);
    final w = unit * 0.032;

    canvas.save();
    if (right) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    _path
      ..reset()
      ..moveTo(-4, size.height)
      ..lineTo(w * 1.9, size.height)
      ..quadraticBezierTo(w * 0.9, size.height * 0.94, w * 0.85, size.height * 0.80)
      ..cubicTo(w * 0.70, size.height * 0.55, w * 1.15, size.height * 0.36, w * 0.70, size.height * 0.16)
      ..quadraticBezierTo(w * 1.6, size.height * 0.10, w * 2.6, size.height * 0.085)
      ..quadraticBezierTo(w * 1.0, size.height * 0.075, w * 0.4, size.height * 0.09)
      ..lineTo(-4, 0)
      ..close();
    _fillPaint.color = _fade(_oakBark, 0.82 * scale);
    canvas.drawPath(_path, _fillPaint);

    // Bark furrows.
    _strokePaint
      ..color = _fade(_barkShade, 0.65 * scale)
      ..strokeWidth = 1.4;
    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.22 + i * 0.085);
      final x = w * (0.18 + (i % 3) * 0.2);
      _path
        ..reset()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + w * 0.2, y + unit * 0.025, x, y + unit * 0.055);
      canvas.drawPath(_path, _strokePaint);
    }
    canvas.restore();
  }

  /// Zero-blur translucent morning mist bands gliding calmly across the valley.
  void _paintValleyMist(Canvas canvas, Size size, double t, int layer) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);
    final rx = (size.width * 0.32).clamp(150.0, 360.0);
    final spanX = size.width + 2 * rx;

    for (var i = 0; i < 2; i++) {
      final wrapped = (t + i * 0.5 + layer * 0.27) % 1.0;
      final cx = -rx + wrapped * spanX;
      final cy = size.height * (0.76 + layer * 0.07) + math.sin(_tau * t + i * 1.4) * 9.0;
      final ry = (size.height * 0.095).clamp(40.0, 92.0);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(1.0, ry / rx);
      _fillPaint.shader = ui.Gradient.radial(
        Offset.zero,
        rx,
        [
          _mistIvory.withValues(alpha: (0.50 * scale).clamp(0.0, 0.60)),
          _mistIvory.withValues(alpha: (0.16 * scale).clamp(0.0, 0.22)),
          _mistIvory.withAlpha(0),
        ],
        const [0.0, 0.55, 1.0],
      );
      canvas.drawCircle(Offset.zero, rx, _fillPaint);
      canvas.restore();
    }
    _fillPaint.shader = null;
  }

  /// Illustrated woodland meadow floor: rolling moss hills, forest brook glimpse,
  /// swaying ferns, wildflowers, and woodland toadstool clusters.
  void _paintMeadowIllustrations(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);

    final w = size.width, h = size.height;

    // 1. Meadow floor.
    _path
      ..reset()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.90)
      // The centre reaches up to the head of the stream, so the water lies on grass.
      ..quadraticBezierTo(w * 0.26, h * 0.83, w * 0.548, h * (_streamHead - 0.004))
      ..quadraticBezierTo(w * 0.80, h * 0.89, w, h * 0.875)
      ..lineTo(w, h)
      ..close();
    _fillPaint.color = _fade(_mossBack, 0.96 * scale);
    canvas.drawPath(_path, _fillPaint);

    // 2. Stream winding out of the trees and widening toward the viewer.
    _paintStream(canvas, size, phase, scale);

    // 3. Foreground banks framing left and right.
    _fillPaint.color = _fade(_mossFront, 0.96 * scale);
    _path
      ..reset()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.915)
      ..quadraticBezierTo(w * 0.22, h * 0.90, w * 0.40, h)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _path
      ..reset()
      ..moveTo(w, h)
      ..lineTo(w, h * 0.905)
      ..quadraticBezierTo(w * 0.80, h * 0.905, w * 0.66, h)
      ..close();
    canvas.drawPath(_path, _fillPaint);

    _paintWaterLife(canvas, size, phase, scale);

    // Grass tufts along the banks, clear of the water.
    _strokePaint.strokeWidth = 1.3;
    final blades = math.Random(97);
    for (var x = 0.0; x < w; x += 9) {
      final u = x / w;
      final height = 5 + blades.nextDouble() * 9;
      final baseY = h * (0.955 + blades.nextDouble() * 0.045);
      final v = ((baseY / h - _streamHead) / (1 - _streamHead)).clamp(0.0, 1.0);
      if ((x - _streamCentre(size, v)).abs() < _streamHalf(size, v) + 8) continue;
      final lean = math.sin(phase * 3 + u * 14) * 2.5 + (blades.nextDouble() - 0.5) * 6;
      _strokePaint.color = _fade(_nearLeaf, 0.75 * scale);
      canvas.drawLine(Offset(x, baseY), Offset(x + lean, baseY - height), _strokePaint);
    }

    // 4. Delicate arching woodland fern fronds along outer bottom edges
    const frondAnchors = [0.03, 0.075, 0.135, 0.865, 0.925, 0.97];
    final fernColor = _nearLeaf.withValues(alpha: (0.85 * scale).clamp(0.0, 0.95));
    _strokePaint
      ..color = fernColor
      ..strokeWidth = 1.3;
    _fillPaint.color = fernColor;

    final frondH = size.shortestSide.clamp(220.0, 680.0) * 0.135;
    for (var i = 0; i < frondAnchors.length; i++) {
      final bx = frondAnchors[i] * size.width;
      final lean = (i < 3 ? 1.0 : -1.0) * (15.0 + (i % 3) * 8.0);
      final sway = math.sin(phase + i * 1.1) * 4.5 * scale;
      final tipX = bx + lean + sway;
      final tipY = size.height - frondH * (0.76 + (i % 2) * 0.24);
      final ctrlX = bx + lean * 0.35 + sway * 0.5;
      final ctrlY = size.height - frondH * 0.56;

      _path
        ..reset()
        ..moveTo(bx, size.height)
        ..quadraticBezierTo(ctrlX, ctrlY, tipX, tipY);
      canvas.drawPath(_path, _strokePaint);

      for (var k = 1; k <= 6; k++) {
        final u = k / 7.0;
        final m = 1.0 - u;
        final px = m * m * bx + 2 * m * u * ctrlX + u * u * tipX;
        final py = m * m * size.height + 2 * m * u * ctrlY + u * u * tipY;
        final leafLen = (1.0 - u * 0.58) * 10.5;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px - leafLen * 0.55, py), width: leafLen, height: 3.1),
          _fillPaint,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(px + leafLen * 0.55, py), width: leafLen, height: 3.1),
          _fillPaint,
        );
      }
    }

    // 5. Illustrated woodland mushrooms nestled in the mossy banks
    if (size.shortestSide >= 160) {
      for (final m in _mushrooms) {
        final mx = m.nx * size.width;
        final my = size.height - m.offsetY * size.height * 0.8;
        _drawWoodlandMushroom(
          canvas: canvas,
          base: Offset(mx, my),
          scale: m.scale * (size.shortestSide / 620.0).clamp(0.72, 1.18),
          tilt: m.tilt,
          capColor:
              (m.terracotta ? _mushroomCapRose : _mushroomCapAmber).withValues(alpha: (0.96 * scale).clamp(0.0, 1.0)),
          stemColor: _mushroomStem.withValues(alpha: (scale).clamp(0.0, 1.0)),
          spotColor: _mistIvory.withValues(alpha: (0.68 * scale).clamp(0.0, 0.78)),
        );
      }
    }

    // 6. Swaying meadow wildflowers (buttercup-gold & pale woodland daisies)
    for (final f in _flowers) {
      final bx = f.nx * size.width;
      final sway = math.sin(phase + f.phase) * 3.0 * scale;
      final tip = Offset(bx + f.lean + sway, size.height - f.height);

      _strokePaint
        ..color = _nearLeaf.withValues(alpha: (0.80 * scale).clamp(0.0, 0.90))
        ..strokeWidth = 1.2;
      _path
        ..reset()
        ..moveTo(bx, size.height)
        ..quadraticBezierTo(bx + f.lean * 0.4, size.height - f.height * 0.5, tip.dx, tip.dy);
      canvas.drawPath(_path, _strokePaint);

      // Tiny 4-petal wildflower blossom
      final petalCol = (f.golden ? _leafAmber : _mistIvory).withValues(alpha: (0.95 * scale).clamp(0.0, 1.0));
      _fillPaint.color = petalCol;
      for (var p = 0; p < 4; p++) {
        final a = p * (math.pi / 2) + f.phase;
        canvas.drawCircle(tip + Offset(math.cos(a) * 2.4, math.sin(a) * 2.4), 1.9, _fillPaint);
      }
      _fillPaint.color = _mushroomCapAmber.withValues(alpha: (0.95 * scale).clamp(0.0, 1.0));
      canvas.drawCircle(tip, 1.5, _fillPaint);
    }
  }

  static const double _streamHead = 0.862;

  /// Centre line of the stream; [v] runs from 0 at the trees to 1 at the bottom.
  double _streamCentre(Size size, double v) =>
      size.width * (0.548 - 0.030 * v + 0.048 * math.sin(v * math.pi * 2.1) * (1 - v * 0.4));

  double _streamHalf(Size size, double v) => size.width * (0.007 + 0.135 * math.pow(v, 1.35));

  Offset _onStream(Size size, double v, double across) => Offset(
        _streamCentre(size, v) + _streamHalf(size, v) * across,
        size.height * (_streamHead + (1 - _streamHead) * v),
      );

  Path _streamPath(Size size, double grow) {
    const steps = 24;
    Offset edge(int i, double side) {
      final v = i / steps;
      return _onStream(size, v, side) + Offset(side * grow * (0.3 + v), 0);
    }

    final path = Path()..moveTo(edge(0, -1).dx, edge(0, -1).dy);
    for (var i = 1; i <= steps; i++) {
      path.lineTo(edge(i, -1).dx, edge(i, -1).dy);
    }
    for (var i = steps; i >= 0; i--) {
      path.lineTo(edge(i, 1).dx, edge(i, 1).dy);
    }
    return path..close();
  }

  void _paintStream(Canvas canvas, Size size, double phase, double scale) {
    final h = size.height;
    final flow = phase / _tau;
    final water = _streamPath(size, 0);

    _fillPaint.color = _fade(_sand, 0.95 * scale);
    canvas.drawPath(_streamPath(size, 7), _fillPaint);

    _fillPaint.shader = ui.Gradient.linear(
      Offset(0, h * _streamHead),
      Offset(0, h),
      [_fade(const Color(0xFFE9F5EF), scale), _fade(_brookWater, scale), _fade(_waterDeep, scale)],
      const [0.0, 0.45, 1.0],
    );
    canvas.drawPath(water, _fillPaint);
    _fillPaint.shader = null;

    canvas.save();
    canvas.clipPath(water);

    // Wavering reflections of the pines along both banks.
    for (var i = 0; i < 9; i++) {
      final v = 0.12 + i * 0.10;
      for (final side in const [-1.0, 1.0]) {
        final at = _onStream(size, v, side * 0.86);
        final wobble = math.sin(phase * 6 + i * 1.7 + side) * 3;
        _fillPaint.color = _fade(_nearLeaf, 0.20 * scale);
        canvas.drawOval(
          Rect.fromCenter(center: at + Offset(wobble, 0), width: _streamHalf(size, v) * 0.55, height: 3 + v * 6),
          _fillPaint,
        );
      }
    }

    // Current lines and sun glints sliding downstream.
    for (var i = 0; i < 26; i++) {
      final life = (flow * 9 + i * 0.618) % 1.0;
      final across = ((i * 0.377) % 1.0) * 1.6 - 0.8;
      final half = 2.0 + 16.0 * life;
      final at = _onStream(size, life, across);
      final bright = i % 3 == 0;
      _strokePaint
        ..strokeWidth = 0.8 + life * 1.2
        ..color = _fade(bright ? Colors.white : _waterDeep, math.sin(life * math.pi) * (bright ? 1.0 : 0.7) * scale);
      _path
        ..reset()
        ..moveTo(at.dx - half, at.dy)
        ..quadraticBezierTo(at.dx, at.dy + 2.0, at.dx + half, at.dy);
      canvas.drawPath(_path, _strokePaint);
    }

    // A little cascade over a rocky step, with foam boiling below it.
    const step = 0.30;
    final lip = _onStream(size, step, 0);
    final reach = _streamHalf(size, step);
    final drop = h * 0.010 + 3;
    for (var i = 0; i < 11; i++) {
      final across = i / 5 - 1.0;
      final run = (flow * 40 + i * 0.37) % 1.0;
      final x = lip.dx + across * reach;
      _strokePaint
        ..strokeWidth = 2.2
        ..color = _fade(Colors.white, 0.90 * scale);
      canvas.drawLine(Offset(x, lip.dy + run * drop * 0.5), Offset(x, lip.dy + drop * (0.5 + run * 0.5)), _strokePaint);
      final boil = (flow * 30 + i * 0.53) % 1.0;
      _fillPaint.color = _fade(Colors.white, (1 - boil) * 0.85 * scale);
      canvas.drawCircle(Offset(x + math.sin(i * 2.3) * 3, lip.dy + drop + boil * 7), 1.5 + boil * 3, _fillPaint);
    }
    canvas.restore();
  }

  /// Rocks, lily pads, reeds, ducks and a leaping fish.
  void _paintWaterLife(Canvas canvas, Size size, double phase, double scale) {
    final unit = size.shortestSide.clamp(240.0, 900.0);
    final flow = phase / _tau;
    final k = unit / 800;

    // Boulders beside the cascade and along the banks: (v, across, radius).
    const rocks = [
      (0.29, -1.05, 9.0),
      (0.31, 1.08, 11.0),
      (0.34, 0.80, 6.0),
      (0.62, -1.08, 13.0),
      (0.80, 1.05, 17.0),
      (0.86, 0.86, 9.0),
    ];
    for (final (v, across, radius) in rocks) {
      final at = _onStream(size, v, across);
      final r = radius * k;
      _fillPaint.color = _fade(_stone, scale);
      canvas.drawOval(Rect.fromCenter(center: at, width: r * 2.4, height: r * 1.4), _fillPaint);
      _fillPaint.color = _fade(_cream, 0.55 * scale);
      canvas.drawOval(
          Rect.fromCenter(center: at + Offset(-r * 0.25, -r * 0.25), width: r * 1.3, height: r * 0.5), _fillPaint);
    }

    // Lily pads rocking gently, some in bloom.
    const pads = [(0.70, -0.66, 13.0), (0.76, -0.50, 9.0), (0.90, 0.56, 15.0), (0.96, 0.38, 10.0)];
    for (var i = 0; i < pads.length; i++) {
      final (v, across, radius) = pads[i];
      final at = _onStream(size, v, across) + Offset(math.sin(phase * 3 + i * 2) * 2.5, 0);
      final r = radius * k;
      _fillPaint.color = _fade(_mossFront, scale);
      canvas.drawArc(Rect.fromCenter(center: at, width: r * 2, height: r), 0.5, _tau - 1.0, true, _fillPaint);
      if (i.isEven) {
        _fillPaint.color = _fade(const Color(0xFFF2B8BE), scale);
        for (var petal = 0; petal < 5; petal++) {
          final a = math.pi + petal * math.pi / 4;
          canvas.drawCircle(at + Offset(math.cos(a) * r * 0.28, math.sin(a) * r * 0.20 - 1), r * 0.18, _fillPaint);
        }
        _fillPaint.color = _fade(_leafAmber, scale);
        canvas.drawCircle(at + Offset(0, -r * 0.18), r * 0.12, _fillPaint);
      }
    }

    // Cattails swaying at the water's edge.
    const reeds = [(0.56, -1.22), (0.90, -1.12), (0.52, 1.25), (0.94, 1.10)];
    for (var i = 0; i < reeds.length; i++) {
      final (v, across) = reeds[i];
      final root = _onStream(size, v, across);
      for (var j = -2; j <= 2; j++) {
        final sway = math.sin(phase * 3 + i + j * 0.6) * 3;
        final tip = root + Offset(j * 6.0 * k + sway, -(38 + (2 - j.abs()) * 12) * k);
        _strokePaint
          ..strokeWidth = 1.6
          ..color = _fade(_nearLeaf, 0.95 * scale);
        canvas.drawLine(root + Offset(j * 3.0 * k, 4), tip, _strokePaint);
        if (j.isEven) {
          _strokePaint
            ..strokeWidth = 4.5 * k + 1
            ..color = _fade(_oakBark, scale);
          canvas.drawLine(tip, tip + Offset(-sway * 0.1, 10 * k), _strokePaint);
        }
      }
    }

    // A duck leading two ducklings back and forth.
    for (var i = 0; i < 3; i++) {
      final swim = phase * 2 - i * 0.42;
      final at = _onStream(size, 0.56 + math.sin(phase * 4 - i * 0.6) * 0.015, math.sin(swim) * 0.62);
      _drawDuck(canvas, at, (i == 0 ? 1.35 : 0.75) * math.max(k, 0.6), math.cos(swim) >= 0, scale, duckling: i > 0);
    }

    // A fish leaps a few times each loop, leaving rings behind.
    final beat = flow * 5;
    final age = beat % 1.0;
    const spots = [(0.74, 0.30), (0.62, -0.20), (0.84, -0.05), (0.50, 0.35), (0.78, 0.10)];
    final (v, across) = spots[beat.floor() % spots.length];
    final home = _onStream(size, v, across);
    if (age < 0.16) {
      final u = age / 0.16;
      final at = home + Offset((u - 0.5) * 46 * k, -math.sin(u * math.pi) * 42 * k);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate((u - 0.5) * 2.0);
      _fillPaint.color = _fade(const Color(0xFFD9803A), scale);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 19 * k, height: 7 * k), _fillPaint);
      _path
        ..reset()
        ..moveTo(-8 * k, 0)
        ..lineTo(-15 * k, -5 * k)
        ..lineTo(-15 * k, 5 * k)
        ..close();
      canvas.drawPath(_path, _fillPaint);
      canvas.restore();
    }
    for (var ring = 0; ring < 3; ring++) {
      final grow = (age - ring * 0.07) / 0.45;
      if (grow <= 0 || grow >= 1) continue;
      _strokePaint
        ..strokeWidth = 1.4
        ..color = _fade(Colors.white, (1 - grow) * scale);
      canvas.drawOval(
          Rect.fromCenter(center: home, width: (10 + grow * 62) * k, height: (4 + grow * 20) * k), _strokePaint);
    }
  }

  void _drawDuck(Canvas canvas, Offset at, double s, bool facingRight, double scale, {required bool duckling}) {
    final coat = duckling ? const Color(0xFFE9C25A) : const Color(0xFF7D6148);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(facingRight ? s : -s, s);

    _strokePaint
      ..strokeWidth = 1.2
      ..color = _fade(Colors.white, 0.85 * scale);
    canvas.drawLine(const Offset(-14, 3), const Offset(-28, 6), _strokePaint);
    canvas.drawLine(const Offset(-10, 6), const Offset(-22, 10), _strokePaint);

    _fillPaint.color = _fade(coat, scale);
    _path
      ..reset()
      ..moveTo(-16, -6)
      ..quadraticBezierTo(-10, 6, 2, 5)
      ..quadraticBezierTo(14, 3, 11, -5)
      ..quadraticBezierTo(0, -10, -16, -6)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    canvas.drawCircle(const Offset(10, -12), 5.5, _fillPaint);
    if (!duckling) {
      _fillPaint.color = _fade(_deepLeaf, scale);
      canvas.drawCircle(const Offset(10, -13), 5.0, _fillPaint);
      _fillPaint.color = _fade(_cream, scale);
      canvas.drawOval(Rect.fromCenter(center: const Offset(-3, -3), width: 14, height: 6), _fillPaint);
    }
    _fillPaint.color = _fade(const Color(0xFFDD8B2F), scale);
    canvas.drawOval(const Rect.fromLTWH(13, -12, 8, 3.6), _fillPaint);
    _fillPaint.color = _fade(const Color(0xFF2B2118), scale);
    canvas.drawCircle(const Offset(11.5, -13.5), 1.1, _fillPaint);
    canvas.restore();
  }

  void _drawWoodlandMushroom({
    required Canvas canvas,
    required Offset base,
    required double scale,
    required double tilt,
    required Color capColor,
    required Color stemColor,
    required Color spotColor,
  }) {
    final stemH = 14.0 * scale;
    final stemW = 4.2 * scale;
    final capW = 16.0 * scale;
    final capH = 9.5 * scale;

    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(tilt);

    // Tapered cream stem
    _fillPaint.color = stemColor;
    _path
      ..reset()
      ..moveTo(-stemW * 0.65, 2)
      ..quadraticBezierTo(-stemW * 0.45, -stemH * 0.5, -stemW * 0.40, -stemH)
      ..lineTo(stemW * 0.40, -stemH)
      ..quadraticBezierTo(stemW * 0.45, -stemH * 0.5, stemW * 0.65, 2)
      ..close();
    canvas.drawPath(_path, _fillPaint);

    // Dome mushroom cap
    _fillPaint.color = capColor;
    _path
      ..reset()
      ..moveTo(-capW * 0.5, -stemH + 1.5)
      ..quadraticBezierTo(-capW * 0.48, -stemH - capH, 0, -stemH - capH)
      ..quadraticBezierTo(capW * 0.48, -stemH - capH, capW * 0.5, -stemH + 1.5)
      ..quadraticBezierTo(0, -stemH + 3.5, -capW * 0.5, -stemH + 1.5)
      ..close();
    canvas.drawPath(_path, _fillPaint);

    // Tiny storybook ivory spots on cap
    _fillPaint.color = spotColor;
    canvas.drawCircle(Offset(-capW * 0.18, -stemH - capH * 0.45), 1.4 * scale, _fillPaint);
    canvas.drawCircle(Offset(capW * 0.16, -stemH - capH * 0.35), 1.1 * scale, _fillPaint);
    canvas.drawCircle(Offset(0, -stemH - capH * 0.72), 1.0 * scale, _fillPaint);

    canvas.restore();
  }

  /// A stag, a doe with her fawn, a rabbit and a perching owl.
  void _paintDeer(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 240) return;
    final scale = intensity.clamp(0.4, 1.3);
    final s = size.shortestSide.clamp(240.0, 900.0) * 0.00145;
    double graze(double offset) => math.pow(math.max(0.0, math.sin(phase * 2 + offset)), 3).toDouble();
    Offset spot(double x, double y) => Offset(size.width * x, size.height * y);

    _drawDeer(canvas, spot(0.335, 0.928), s, graze(0), scale, antlers: true, faceRight: true);
    _drawDeer(canvas, spot(0.705, 0.915), s * 0.82, graze(2.4), scale, antlers: false, faceRight: false);
    _drawDeer(canvas, spot(0.765, 0.938), s * 0.50, graze(4.1), scale, antlers: false, faceRight: false, spotted: true);
    _paintRabbit(canvas, size, phase, scale);
    _paintOwl(canvas, size, phase, scale);
  }

  void _drawDeer(
    Canvas canvas,
    Offset at,
    double s,
    double dip,
    double scale, {
    required bool antlers,
    required bool faceRight,
    bool spotted = false,
  }) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(faceRight ? s : -s, s);

    _fillPaint.color = _fade(_deepLeaf, 0.20 * scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, 1), width: 80, height: 10), _fillPaint);

    // Jointed legs: the far pair is drawn darker.
    void leg(double hip, double knee, double hoof, Color color) {
      _fillPaint.color = _fade(color, scale);
      _path
        ..reset()
        ..moveTo(hip - 6, -40)
        ..lineTo(knee - 2.6, -19)
        ..lineTo(hoof - 2.0, 0)
        ..lineTo(hoof + 2.6, 0)
        ..lineTo(knee + 2.4, -19)
        ..lineTo(hip + 6, -40)
        ..close();
      canvas.drawPath(_path, _fillPaint);
    }

    leg(-18, -25, -21, _deerShade);
    leg(20, 21, 18, _deerShade);
    leg(-24, -32, -28, _deerCoat);
    leg(25, 27, 26, _deerCoat);

    _fillPaint.color = _fade(_deerCoat, scale);
    _path
      ..reset()
      ..moveTo(-34, -52)
      ..cubicTo(-24, -63, -2, -55, 12, -59)
      ..cubicTo(30, -63, 40, -48, 30, -37)
      ..cubicTo(16, -28, -14, -33, -28, -35)
      ..cubicTo(-38, -38, -40, -46, -34, -52)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.color = _fade(_cream, scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-34, -49), width: 9, height: 15), _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(4, -34), width: 34, height: 5), _fillPaint);
    if (spotted) {
      for (final dot in const [Offset(-20, -51), Offset(-8, -48), Offset(-14, -43), Offset(4, -51), Offset(14, -47)]) {
        canvas.drawCircle(dot, 2.2, _fillPaint);
      }
    }

    // Neck and head pivot at the shoulder.
    canvas.translate(24, -50);
    canvas.rotate(dip * 1.45);
    _fillPaint.color = _fade(_deerCoat, scale);
    _path
      ..reset()
      ..moveTo(-12, -4)
      ..quadraticBezierTo(4, -14, 9, -34)
      ..lineTo(19, -32)
      ..quadraticBezierTo(18, -10, 8, 10)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _path
      ..reset()
      ..moveTo(7, -32)
      ..quadraticBezierTo(10, -46, 22, -40)
      ..lineTo(35, -31)
      ..quadraticBezierTo(33, -25, 22, -27)
      ..quadraticBezierTo(10, -25, 7, -32)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _path
      ..reset()
      ..moveTo(11, -39)
      ..quadraticBezierTo(-4, -52, -6, -44)
      ..quadraticBezierTo(0, -36, 11, -35)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.color = _fade(_cream, scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(29, -29), width: 11, height: 5), _fillPaint);
    _fillPaint.color = _fade(const Color(0xFF2B2118), scale);
    canvas.drawCircle(const Offset(20, -35), 1.8, _fillPaint);
    canvas.drawCircle(const Offset(34.5, -30), 2.2, _fillPaint);

    if (antlers) {
      _strokePaint
        ..strokeWidth = 2.8
        ..color = _fade(_deerShade, scale);
      for (final side in const [0.0, 9.0]) {
        _path
          ..reset()
          ..moveTo(13 + side, -41)
          ..cubicTo(2 + side, -54, 5 + side, -66, 17 + side, -76)
          ..moveTo(7 + side, -53)
          ..quadraticBezierTo(16 + side, -54, 20 + side, -62)
          ..moveTo(8 + side, -64)
          ..quadraticBezierTo(1 + side, -68, 0 + side, -77);
        canvas.drawPath(_path, _strokePaint);
      }
    }
    canvas.restore();
  }

  void _paintRabbit(Canvas canvas, Size size, double phase, double scale) {
    final s = size.shortestSide.clamp(240.0, 900.0) / 760;
    // Sits, then takes a run of hops out and back.
    final wander = math.sin(phase * 2);
    final hop = wander.abs() > 0.94 ? 0.0 : math.sin(phase * 24).abs();
    final facingRight = math.cos(phase * 2) >= 0;

    canvas.save();
    canvas.translate(size.width * (0.185 + 0.045 * wander), size.height * 0.955 - hop * 13 * s);
    canvas.scale(facingRight ? s : -s, s);
    canvas.rotate(-hop * 0.25);

    _fillPaint.color = _fade(const Color(0xFFB9A58A), scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-2, -10), width: 28, height: 19), _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-8, -2), width: 18, height: 6), _fillPaint);
    canvas.drawCircle(const Offset(11, -19), 8, _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(7, -33), width: 5.5, height: 19), _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(13, -32), width: 5.5, height: 18), _fillPaint);
    _fillPaint.color = _fade(_cream, scale);
    canvas.drawCircle(const Offset(-16, -12), 5.5, _fillPaint);
    _fillPaint.color = _fade(const Color(0xFF2B2118), scale);
    canvas.drawCircle(const Offset(14, -20), 1.5, _fillPaint);
    canvas.restore();
  }

  /// An owl on a stub of branch off the left oak, blinking now and then.
  void _paintOwl(Canvas canvas, Size size, double phase, double scale) {
    final unit = size.shortestSide.clamp(240.0, 900.0);
    final s = unit / 700;
    final perch = Offset(unit * 0.032 * 0.9, size.height * 0.46);

    _strokePaint
      ..strokeWidth = 7 * s
      ..color = _fade(_oakBark, 0.95 * scale);
    canvas.drawLine(perch + Offset(-6 * s, 6 * s), perch + Offset(48 * s, 0), _strokePaint);

    canvas.save();
    canvas.translate(perch.dx + 26 * s, perch.dy - 2 * s);
    canvas.scale(s);
    _fillPaint.color = _fade(_deerShade, scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -18), width: 26, height: 34), _fillPaint);
    _path
      ..reset()
      ..moveTo(-13, -28)
      ..lineTo(-11, -44)
      ..lineTo(-2, -34)
      ..lineTo(2, -34)
      ..lineTo(11, -44)
      ..lineTo(13, -28)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.color = _fade(_cream, scale);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -11), width: 16, height: 18), _fillPaint);

    final blink = math.sin(phase * 11) > 0.97;
    for (final side in const [-5.5, 5.5]) {
      _fillPaint.color = _fade(_cream, scale);
      canvas.drawCircle(Offset(side, -28), 5.5, _fillPaint);
      _fillPaint.color = _fade(const Color(0xFF2B2118), scale);
      canvas.drawOval(Rect.fromCenter(center: Offset(side, -28), width: 5, height: blink ? 1 : 5), _fillPaint);
    }
    _fillPaint.color = _fade(_leafAmber, scale);
    _path
      ..reset()
      ..moveTo(-2.5, -24)
      ..lineTo(2.5, -24)
      ..lineTo(0, -19)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    canvas.restore();
  }

  /// Two distant serene woodland birds gliding gently across the high morning sky.
  void _paintGlidingBirds(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 160) return;
    final scale = intensity.clamp(0.3, 1.2);
    final spanX = size.width + 120.0;

    _strokePaint
      ..strokeWidth = 1.2
      ..color = _birdSlate.withValues(alpha: (0.60 * scale).clamp(0.0, 0.75));

    for (var i = 0; i < 2; i++) {
      final wrapped = (t + 0.18 + i * 0.07) % 1.0;
      final bx = -60.0 + wrapped * spanX;
      final by = size.height * (0.17 + i * 0.045) + math.sin(phase * 2 + i * 1.6) * 8.0;
      final wing = (6.5 - i * 1.4);
      final flap = math.sin(phase * 14 + i * 1.8) * 2.6;

      _path
        ..reset()
        ..moveTo(bx - wing, by + flap)
        ..quadraticBezierTo(bx - wing * 0.45, by - 3.0, bx, by)
        ..quadraticBezierTo(bx + wing * 0.45, by - 3.0, bx + wing, by + flap);
      canvas.drawPath(_path, _strokePaint);
    }
  }

  /// Leafy oak crowns framing the upper corners.
  void _paintCanopyBoughs(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.4, 1.3);
    final radius = math.min(size.width * 0.27, size.shortestSide * 0.32);
    final shades = [_deepLeaf, _nearLeaf, _leafSage];

    for (final right in const [false, true]) {
      canvas.save();
      if (right) {
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
      }
      for (final leaf in _canopy) {
        // Each leaf flutters a little out of step with its neighbours.
        final flutter = math.sin(phase * 4 + leaf.angle * 3);
        final at = leaf.at * radius + Offset(flutter * radius * 0.008, math.sin(phase * 3 + leaf.at.dx * 6) * 2.0);
        _fillPaint.color = _fade(shades[leaf.shade], 0.82 * scale);
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(leaf.angle + flutter * 0.12);
        _drawBotanicalLeaf(canvas, leaf.size * radius, drawVein: false, lobedOak: leaf.shade == 1);
        canvas.restore();
      }
      canvas.restore();
    }
  }

  /// Dragonflies that dart between points over the water, hovering at each.
  void _paintDragonflies(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 160) return;
    final scale = intensity.clamp(0.4, 1.3);
    const posts = [Offset(0.47, 0.875), Offset(0.60, 0.905), Offset(0.52, 0.845), Offset(0.43, 0.925)];

    for (var i = 0; i < 2; i++) {
      final beat = phase / _tau * 12 + i * 1.5;
      final from = posts[(beat.floor() + i) % posts.length];
      final to = posts[(beat.floor() + i + 1) % posts.length];
      // Hold still for most of each beat, then dart.
      final u = Curves.easeInOut.transform(((beat % 1.0 - 0.65) / 0.35).clamp(0.0, 1.0));
      final p = Offset.lerp(from, to, u)!;
      final at = Offset(size.width * p.dx, size.height * p.dy + math.sin(phase * 40 + i) * 1.5);
      final dir = to.dx >= from.dx ? 1.0 : -1.0;
      final beatWing = 0.6 + 0.4 * math.sin(phase * 180 + i).abs();

      _fillPaint.color = _fade(Colors.white, 0.80 * scale);
      for (final (dx, tilt) in const [(2.0, -1.0), (2.0, 1.0), (-3.0, -1.0), (-3.0, 1.0)]) {
        canvas.drawOval(
            Rect.fromCenter(center: at + Offset(dx * dir, tilt * 4.5 * beatWing), width: 4, height: 10 * beatWing),
            _fillPaint);
      }
      _strokePaint
        ..strokeWidth = 2.2
        ..color = _fade(const Color(0xFF2F7F8C), scale);
      canvas.drawLine(at + Offset(6 * dir, 0), at - Offset(12 * dir, 0), _strokePaint);
      _fillPaint.color = _strokePaint.color;
      canvas.drawCircle(at + Offset(7 * dir, 0), 2.6, _fillPaint);
    }
  }

  /// Butterflies looping lazily above the flowers.
  void _paintButterflies(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 160) return;
    final scale = intensity.clamp(0.4, 1.3);
    // (x, y, cycles, wing size)
    const flights = [(0.20, 0.80, 2, 8.0), (0.73, 0.76, 3, 6.5), (0.86, 0.58, 2, 7.0)];

    for (var i = 0; i < flights.length; i++) {
      final (x, y, cycles, wing) = flights[i];
      final a = phase * cycles + i * 2.2;
      final at = Offset(
        size.width * x + math.sin(a) * size.width * 0.045,
        size.height * y + math.sin(a * 2) * size.height * 0.035,
      );
      final open = 0.25 + 0.75 * math.sin(phase * 90 + i * 1.7).abs();

      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(math.cos(a) * 0.35);
      _fillPaint.color = _fade(i.isEven ? const Color(0xFFDD8B2F) : const Color(0xFFC4635A), 0.92 * scale);
      for (final side in const [-1.0, 1.0]) {
        canvas.drawOval(Rect.fromLTWH(side < 0 ? -wing * open : 0, -wing * 0.8, wing * open, wing), _fillPaint);
        canvas.drawOval(Rect.fromLTWH(side < 0 ? -wing * 0.7 * open : 0, 0, wing * 0.7 * open, wing * 0.7), _fillPaint);
      }
      _fillPaint.color = _fade(_barkShade, scale);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 2, height: wing * 1.3), _fillPaint);
      canvas.restore();
    }
  }

  void _paintDriftingLeaves(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);
    final leafPalette = [_leafSage, _leafOlive, _leafAmber, _midPine];
    const margin = 24.0;
    final travelY = size.height + margin * 2.0;

    final count = (_leaves.length * intensity.clamp(0.45, 1.0)).round();
    for (var i = 0; i < count; i++) {
      final leaf = _leaves[i];
      // 1 full gentle drift down per 52s loop -> exact seamless wrap.
      final life = (t + leaf.phase) % 1.0;
      final y = -margin + life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.92
                  ? (1.0 - life) / 0.08
                  : 1.0)
          .clamp(0.0, 1.0);
      if (edgeFade <= 0.01) continue;

      final x = leaf.nx * size.width + math.sin(phase + leaf.phase * _tau) * leaf.swayAmp;
      final rot = leaf.initialRot + phase * leaf.spinDir;
      final col = leafPalette[leaf.colorIndex % leafPalette.length];
      final alpha = (0.70 * edgeFade * scale).clamp(0.0, 0.80);

      _fillPaint.color = col.withValues(alpha: alpha);
      _strokePaint
        ..color = _skyTop.withValues(alpha: alpha * 0.60)
        ..strokeWidth = 0.7;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      _drawBotanicalLeaf(canvas, leaf.size, drawVein: true, lobedOak: leaf.lobedOak);
      canvas.restore();
    }
  }

  void _drawBotanicalLeaf(
    Canvas canvas,
    double r, {
    required bool drawVein,
    required bool lobedOak,
  }) {
    _path.reset();
    if (lobedOak) {
      // Softly scalloped 3-lobe woodland oak leaf silhouette
      _path
        ..moveTo(0, -r)
        ..quadraticBezierTo(r * 0.52, -r * 0.65, r * 0.78, -r * 0.25)
        ..quadraticBezierTo(r * 0.45, -r * 0.05, r * 0.70, r * 0.30)
        ..quadraticBezierTo(r * 0.40, r * 0.72, 0, r)
        ..quadraticBezierTo(-r * 0.40, r * 0.72, -r * 0.70, r * 0.30)
        ..quadraticBezierTo(-r * 0.45, -r * 0.05, -r * 0.78, -r * 0.25)
        ..quadraticBezierTo(-r * 0.52, -r * 0.65, 0, -r)
        ..close();
    } else {
      // Classic birch teardrop botanical leaf
      _path
        ..moveTo(0, -r)
        ..quadraticBezierTo(r * 0.78, -r * 0.1, 0, r)
        ..quadraticBezierTo(-r * 0.78, -r * 0.1, 0, -r)
        ..close();
    }
    canvas.drawPath(_path, _fillPaint);

    if (drawVein) {
      canvas.drawLine(Offset(0, -r * 0.76), Offset(0, r * 0.80), _strokePaint);
      canvas.drawLine(Offset(0, -r * 0.15), Offset(r * 0.36, -r * 0.38), _strokePaint);
      canvas.drawLine(Offset(0, 0.12 * r), Offset(-r * 0.34, -r * 0.12), _strokePaint);
    }
  }

  void _paintSunlitMotes(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    for (final m in _motes) {
      final x = m.nx * size.width + math.sin(phase * m.cycles + m.phase) * m.orbitX;
      final y = m.ny * size.height + math.cos(phase * m.cycles + m.phase) * m.orbitY;
      final glow = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(phase * 2 + m.phase));
      final haloR = m.radius * 3.3;

      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y),
        haloR,
        [
          accentColor.withValues(alpha: (0.28 * glow * scale).clamp(0.0, 0.36)),
          _sunbeamGold.withValues(alpha: (0.14 * glow * scale).clamp(0.0, 0.20)),
          _sunbeamGold.withAlpha(0),
        ],
        const [0.0, 0.45, 1.0],
      );
      canvas.drawCircle(Offset(x, y), haloR, _fillPaint);
      _fillPaint.shader = null;

      _fillPaint.color = _mistIvory.withValues(alpha: (0.74 * glow * scale).clamp(0.0, 0.84));
      canvas.drawCircle(Offset(x, y), m.radius * 0.65, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ForestPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
