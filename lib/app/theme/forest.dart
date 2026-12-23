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
  static const Color _skyTop = Color(0xFFE3F1F0);
  static const Color _skyMid = Color(0xFFF4F8E9);
  static const Color _skyBottom = Color(0xFFDFECDA);
  static const Color _sunbeamGold = Color(0xFFFFF2BE);
  static const Color _farRange = Color(0xFFBCD3CF);
  static const Color _nearRange = Color(0xFFA6C4B6);
  static const Color _deepLeaf = Color(0xFF2F5E3C);
  static const Color _barkShade = Color(0xFF574839);
  static const Color _deerCoat = Color(0xFF6E5540);
  static const Color _midPine = Color(0xFF5D8864);
  static const Color _midPineLit = Color(0xFF83AB80);
  static const Color _birchBark = Color(0xFFEAEDE4);
  static const Color _birchMark = Color(0xFF586E5C);
  static const Color _nearLeaf = Color(0xFF396D46);
  static const Color _oakBark = Color(0xFF6B5B4B);
  static const Color _mossBack = Color(0xFF8AB08B);
  static const Color _mossFront = Color(0xFF69946C);
  static const Color _brookWater = Color(0xFFC5DFDF);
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
    _paintMeadowIllustrations(canvas, size, phase);
    _paintDeer(canvas, size, phase);
    _paintGroveTrees(canvas, size, phase);
    _paintGlidingBirds(canvas, size, t, phase);
    _paintCanopyBoughs(canvas, size, phase);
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
    final sunCenter = Offset(size.width * 0.17, size.height * 0.09);
    final haloR = size.longestSide * 0.56;
    _fillPaint.shader = ui.Gradient.radial(
      sunCenter,
      haloR,
      [
        _sunbeamGold.withValues(alpha: (0.48 * intensity).clamp(0.0, 0.55)),
        _sunbeamGold.withValues(alpha: (0.14 * intensity).clamp(0.0, 0.20)),
        Colors.transparent,
      ],
      const [0.0, 0.42, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;

    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    final sunR = size.shortestSide * 0.055;
    _fillPaint.color = _fade(_sunbeamGold, 0.85 * scale);
    canvas.drawCircle(sunCenter, sunR * 1.5, _fillPaint);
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

      _fillPaint.color = _mistIvory.withValues(alpha: (0.58 * scale).clamp(0.0, 0.68));
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h), _fillPaint);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - w * 0.28, cy + h * 0.12), width: w * 0.62, height: h * 0.78),
        _fillPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + w * 0.26, cy + h * 0.10), width: w * 0.58, height: h * 0.75),
        _fillPaint,
      );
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
    Offset at(int i) => Offset(peaks[i].dx * size.width, peaks[i].dy * size.height);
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
          Colors.transparent,
        ],
        const [0.0, 0.55, 1.0],
      );
      canvas.drawPath(_path, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  /// Three rolling ridges bristling with pines, with mist pooling between them.
  void _paintForestRidges(Canvas canvas, Size size, double t) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);
    final unit = size.shortestSide.clamp(280.0, 820.0);

    // (baseline, swell, tree height, colour, seed). Farther ridges are paler.
    const ridges = [
      (0.735, 0.030, 0.060, Color(0xFF9DBEA6), 11),
      (0.800, 0.040, 0.090, Color(0xFF7FA886), 23),
      (0.865, 0.034, 0.120, Color(0xFF66956E), 37),
    ];

    for (var layer = 0; layer < ridges.length; layer++) {
      final (base, swell, tall, color, seed) = ridges[layer];
      double ground(double x) =>
          size.height * (base + swell * math.sin(x / size.width * math.pi * (1.6 + layer * 0.5) + layer * 2.1));

      final rng = math.Random(seed);
      _path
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
        _path
          ..lineTo(x, y)
          ..lineTo(x + w * 0.30, y - h * 0.40)
          ..lineTo(x + w * 0.20, y - h * 0.40)
          ..lineTo(x + w * 0.50, y - h)
          ..lineTo(x + w * 0.80, y - h * 0.40)
          ..lineTo(x + w * 0.70, y - h * 0.40)
          ..lineTo(x + w, y);
        x += w * (0.86 + rng.nextDouble() * 0.5);
      }
      _path
        ..lineTo(size.width, ground(size.width))
        ..lineTo(size.width, size.height)
        ..close();
      _fillPaint.color = _fade(color, 0.88 * scale);
      canvas.drawPath(_path, _fillPaint);

      if (layer < ridges.length - 1) _paintValleyMist(canvas, size, t, layer);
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

    // Airy layered foliage puffs behind upper trunk
    final crownR = (height * 0.17).clamp(18.0, 48.0);
    _fillPaint.color = _midPineLit.withValues(alpha: (0.55 * alphaScale).clamp(0.0, 0.70));
    canvas.drawCircle(Offset(topX - crownR * 0.55, topY + crownR * 0.35), crownR * 0.85, _fillPaint);
    canvas.drawCircle(Offset(topX + crownR * 0.50, topY + crownR * 0.25), crownR * 0.80, _fillPaint);
    _fillPaint.color = _leafOlive.withValues(alpha: (0.50 * alphaScale).clamp(0.0, 0.65));
    canvas.drawCircle(Offset(topX, topY - crownR * 0.10), crownR * 0.92, _fillPaint);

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
    final spanX = size.width + 420.0;

    for (var i = 0; i < 2; i++) {
      final wrapped = (t + i * 0.5 + layer * 0.27) % 1.0;
      final cx = -210.0 + wrapped * spanX;
      final cy = size.height * (0.76 + layer * 0.07) + math.sin(_tau * t + i * 1.4) * 9.0;
      final rx = (size.width * 0.32).clamp(150.0, 360.0);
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
          Colors.transparent,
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
      ..quadraticBezierTo(w * 0.26, h * 0.85, w * 0.52, h * 0.895)
      ..quadraticBezierTo(w * 0.78, h * 0.935, w, h * 0.875)
      ..lineTo(w, h)
      ..close();
    _fillPaint.color = _fade(_mossBack, 0.96 * scale);
    canvas.drawPath(_path, _fillPaint);

    // 2. Stream winding out of the trees and widening toward the viewer.
    final stream = Path()
      ..moveTo(w * 0.545, h * 0.876)
      ..cubicTo(w * 0.470, h * 0.905, w * 0.610, h * 0.930, w * 0.420, h)
      ..lineTo(w * 0.640, h)
      ..cubicTo(w * 0.680, h * 0.935, w * 0.520, h * 0.908, w * 0.560, h * 0.876)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      Offset(0, h * 0.876),
      Offset(0, h),
      [_fade(const Color(0xFFE6F3EF), scale), _fade(_brookWater, scale)],
    );
    canvas.drawPath(stream, _fillPaint);
    _fillPaint.shader = null;

    // Glints that drift downstream.
    _strokePaint.strokeWidth = 1.4;
    final flow = phase / _tau;
    for (var i = 0; i < 7; i++) {
      final life = (flow * 14 + i / 7) % 1.0;
      final y = h * (0.89 + 0.11 * life);
      final x = w * (0.545 - 0.02 * life + 0.025 * math.sin(life * math.pi * 2)) + (i % 3 - 1) * w * 0.022 * life;
      final half = 3.0 + 14.0 * life;
      _strokePaint.color = _fade(Colors.white, math.sin(life * math.pi) * 0.95 * scale);
      canvas.drawLine(Offset(x - half, y), Offset(x + half, y), _strokePaint);
    }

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

    // Grass tufts along the banks, clear of the water.
    _strokePaint.strokeWidth = 1.3;
    final blades = math.Random(97);
    for (var x = 0.0; x < w; x += 9) {
      final u = x / w;
      final height = 5 + blades.nextDouble() * 9;
      final baseY = h * (0.955 + blades.nextDouble() * 0.045);
      if (u > 0.38 && u < 0.67) continue;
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

  /// A stag drinking in the meadow, now and then lifting its head to look around.
  void _paintDeer(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 240) return;
    final scale = intensity.clamp(0.4, 1.3);
    final s = size.shortestSide.clamp(240.0, 900.0) * 0.0011;
    // Head stays up most of the loop and dips twice to graze.
    final dip = math.pow(math.max(0.0, math.sin(phase * 2)), 3).toDouble();

    canvas.save();
    canvas.translate(size.width * 0.35, size.height * 0.925);
    canvas.scale(s);
    _fillPaint.color = _fade(_deerCoat, 0.92 * scale);
    _strokePaint
      ..color = _fade(_deerCoat, 0.92 * scale)
      ..strokeWidth = 4.5;

    for (final (hip, hoof) in const [(-22.0, -26.0), (-14.0, -12.0), (14.0, 14.0), (22.0, 26.0)]) {
      canvas.drawLine(Offset(hip, -34), Offset(hoof, 0), _strokePaint);
    }
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -42), width: 62, height: 28), _fillPaint);
    canvas.drawCircle(const Offset(-31, -47), 5, _fillPaint);

    canvas.translate(22, -46);
    canvas.rotate(dip * 1.35);
    _path
      ..reset()
      ..moveTo(-8, -2)
      ..lineTo(12, -30)
      ..lineTo(22, -27)
      ..lineTo(9, 8)
      ..close();
    canvas.drawPath(_path, _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(22, -31), width: 23, height: 13), _fillPaint);
    canvas.drawOval(Rect.fromCenter(center: const Offset(11, -39), width: 5, height: 13), _fillPaint);

    _strokePaint.strokeWidth = 2.4;
    for (final side in const [0.0, 9.0]) {
      _path
        ..reset()
        ..moveTo(16 + side, -37)
        ..quadraticBezierTo(8 + side, -54, 17 + side, -68)
        ..moveTo(12 + side, -49)
        ..lineTo(23 + side, -58)
        ..moveTo(12 + side, -59)
        ..lineTo(4 + side, -69);
      canvas.drawPath(_path, _strokePaint);
    }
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
          Colors.transparent,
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
