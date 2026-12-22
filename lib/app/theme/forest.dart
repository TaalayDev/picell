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

class _ConiferSpec {
  final double nx;
  final double heightRatio;
  final double widthRatio;
  final double phase;
  final int tiers;

  const _ConiferSpec(
    this.nx,
    this.heightRatio,
    this.widthRatio,
    this.phase,
    this.tiers,
  );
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
  static const Color _skyTop = Color(0xFFFAFDF5);
  static const Color _skyMid = Color(0xFFEEF5E8);
  static const Color _skyBottom = Color(0xFFDFECDA);
  static const Color _sunbeamGold = Color(0xFFFFF2BE);
  static const Color _distantMountain = Color(0xFFA7C1AC);
  static const Color _farPine = Color(0xFF8CAE90);
  static const Color _farPineLit = Color(0xFFA9C7A6);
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

  // Far misty conifer silhouettes across the valley
  static const List<_ConiferSpec> _farTrees = [
    _ConiferSpec(0.05, 0.27, 0.09, 0.2, 4),
    _ConiferSpec(0.14, 0.34, 0.11, 1.1, 4),
    _ConiferSpec(0.24, 0.25, 0.09, 2.0, 3),
    _ConiferSpec(0.35, 0.29, 0.10, 2.8, 4),
    _ConiferSpec(0.47, 0.23, 0.08, 3.5, 3),
    _ConiferSpec(0.58, 0.26, 0.09, 4.1, 4),
    _ConiferSpec(0.69, 0.31, 0.10, 4.8, 4),
    _ConiferSpec(0.81, 0.28, 0.09, 5.4, 4),
    _ConiferSpec(0.91, 0.35, 0.11, 0.6, 4),
  ];

  // Midground framing woodland pines
  static const List<_ConiferSpec> _midTrees = [
    _ConiferSpec(0.04, 0.44, 0.14, 0.5, 5),
    _ConiferSpec(0.14, 0.35, 0.12, 1.8, 4),
    _ConiferSpec(0.86, 0.37, 0.12, 4.0, 4),
    _ConiferSpec(0.96, 0.45, 0.14, 5.2, 5),
  ];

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
    _paintWoodlandGrove(canvas, size, phase);
    _paintValleyMist(canvas, size, t);
    _paintMeadowIllustrations(canvas, size, phase);
    _paintGlidingBirds(canvas, size, t, phase);
    _paintCanopyBoughs(canvas, size, phase);
    _paintDriftingLeaves(canvas, size, t, phase);
    _paintSunlitMotes(canvas, size, phase);
  }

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

    // Distant misty blue-sage mountain ridges for valley depth
    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.71)
      ..quadraticBezierTo(size.width * 0.18, size.height * 0.58, size.width * 0.38, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.60, size.height * 0.76, size.width * 0.80, size.height * 0.61)
      ..quadraticBezierTo(size.width * 0.92, size.height * 0.55, size.width, size.height * 0.65)
      ..lineTo(size.width, size.height)
      ..close();
    _fillPaint.color = _distantMountain.withValues(alpha: (0.16 * scale).clamp(0.0, 0.24));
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

  void _paintWoodlandGrove(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.4, 1.3);
    final unit = size.shortestSide.clamp(280.0, 820.0);

    // 1. Far misty rolling woodland ridge
    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.71, size.width * 0.52, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.84, size.width, size.height * 0.74)
      ..lineTo(size.width, size.height)
      ..close();
    _fillPaint.color = _farPine.withValues(alpha: (0.15 * scale).clamp(0.0, 0.22));
    canvas.drawPath(_path, _fillPaint);

    // 2. Two-tone shaded far conifers
    for (final tree in _farTrees) {
      final sway = math.sin(phase + tree.phase) * 3.0 * scale;
      _drawShadedConifer(
        canvas: canvas,
        baseX: tree.nx * size.width,
        baseY: size.height,
        height: tree.heightRatio * size.height,
        width: tree.widthRatio * unit,
        sway: sway,
        tiers: tree.tiers,
        litColor: _farPineLit.withValues(alpha: (0.18 * scale).clamp(0.0, 0.26)),
        shadowColor: _farPine.withValues(alpha: (0.20 * scale).clamp(0.0, 0.28)),
      );
    }

    // 3. Illustrated silver birch trees (pale bark, horizontal lenticels, airy crowns)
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

    // 4. Midground framing shaded conifers
    for (final tree in _midTrees) {
      final sway = math.sin(phase + tree.phase) * 5.0 * scale;
      _drawShadedConifer(
        canvas: canvas,
        baseX: tree.nx * size.width,
        baseY: size.height,
        height: tree.heightRatio * size.height,
        width: tree.widthRatio * unit,
        sway: sway,
        tiers: tree.tiers,
        litColor: _midPineLit.withValues(alpha: (0.22 * scale).clamp(0.0, 0.30)),
        shadowColor: _midPine.withValues(alpha: (0.24 * scale).clamp(0.0, 0.32)),
      );
    }

    // 5. Storybook mossy oak framing trunks at the far left/right viewport edges
    if (size.width >= 360) {
      _drawEdgeOakTrunk(canvas, size, right: false, scale: scale);
      _drawEdgeOakTrunk(canvas, size, right: true, scale: scale);
    }
  }

  /// Two-tone botanical conifer with sunlit left boughs and shaded right boughs.
  void _drawShadedConifer({
    required Canvas canvas,
    required double baseX,
    required double baseY,
    required double height,
    required double width,
    required double sway,
    required int tiers,
    required Color litColor,
    required Color shadowColor,
  }) {
    if (height < 14) return;

    // Slender tapered trunk
    final trunkW = width * 0.085;
    _fillPaint.color = shadowColor;
    _path
      ..reset()
      ..moveTo(baseX - trunkW, baseY)
      ..lineTo(baseX + sway * 0.35 - trunkW * 0.35, baseY - height * 0.70)
      ..lineTo(baseX + sway * 0.35 + trunkW * 0.35, baseY - height * 0.70)
      ..lineTo(baseX + trunkW, baseY)
      ..close();
    canvas.drawPath(_path, _fillPaint);

    // Sweeping two-tone foliage tiers
    for (var i = 0; i < tiers; i++) {
      final frac = i / tiers;
      final tierBotY = baseY - height * (0.14 + frac * 0.62);
      final tierTopY = baseY - height * (0.43 + frac * 0.57).clamp(0.0, 1.0);
      final tierHalfW = width * (0.60 - frac * 0.34);
      final cx = baseX + sway * (0.3 + frac * 0.7);
      final droop = (tierBotY - tierTopY) * 0.14;

      // Sunlit left bough half
      _fillPaint.color = litColor;
      _path
        ..reset()
        ..moveTo(cx, tierTopY)
        ..quadraticBezierTo(cx - tierHalfW * 0.45, (tierTopY + tierBotY) * 0.56, cx - tierHalfW, tierBotY)
        ..quadraticBezierTo(cx - tierHalfW * 0.35, tierBotY + droop, cx, tierBotY + droop * 0.6)
        ..close();
      canvas.drawPath(_path, _fillPaint);

      // Shaded right bough half
      _fillPaint.color = shadowColor;
      _path
        ..reset()
        ..moveTo(cx, tierTopY)
        ..quadraticBezierTo(cx + tierHalfW * 0.45, (tierTopY + tierBotY) * 0.56, cx + tierHalfW, tierBotY)
        ..quadraticBezierTo(cx + tierHalfW * 0.35, tierBotY + droop, cx, tierBotY + droop * 0.6)
        ..close();
      canvas.drawPath(_path, _fillPaint);
    }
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
    _fillPaint.color = _midPineLit.withValues(alpha: (0.17 * alphaScale).clamp(0.0, 0.25));
    canvas.drawCircle(Offset(topX - crownR * 0.55, topY + crownR * 0.35), crownR * 0.85, _fillPaint);
    canvas.drawCircle(Offset(topX + crownR * 0.50, topY + crownR * 0.25), crownR * 0.80, _fillPaint);
    _fillPaint.color = _leafOlive.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.22));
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
    _fillPaint.color = _birchBark.withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.70));
    canvas.drawPath(_path, _fillPaint);

    // Subtle dark sage bark lenticel ticks & forked twigs
    _strokePaint
      ..color = _birchMark.withValues(alpha: (0.26 * alphaScale).clamp(0.0, 0.34))
      ..strokeWidth = 0.9;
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

  /// Subtle framing mossy oak trunks tucked along the very outer viewport edges.
  void _drawEdgeOakTrunk(Canvas canvas, Size size, {required bool right, required double scale}) {
    final edgeX = right ? size.width : 0.0;
    final dir = right ? -1.0 : 1.0;
    final baseW = (size.width * 0.022).clamp(10.0, 22.0);

    _path
      ..reset()
      ..moveTo(edgeX, size.height)
      ..lineTo(edgeX + dir * baseW, size.height)
      ..quadraticBezierTo(edgeX + dir * baseW * 0.55, size.height * 0.55, edgeX + dir * baseW * 0.75, 0)
      ..lineTo(edgeX, 0)
      ..close();
    _fillPaint.color = _oakBark.withValues(alpha: (0.11 * scale).clamp(0.0, 0.18));
    canvas.drawPath(_path, _fillPaint);
  }

  /// Zero-blur translucent morning mist bands gliding calmly across the valley.
  void _paintValleyMist(Canvas canvas, Size size, double t) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);
    final spanX = size.width + 420.0;

    for (var i = 0; i < 4; i++) {
      final wrapped = (t + i * 0.25) % 1.0;
      final cx = -210.0 + wrapped * spanX;
      final cy = size.height * (0.74 + (i % 2) * 0.08) + math.sin(_tau * t + i * 1.4) * 9.0;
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

    // 1. Back rolling moss meadow hill
    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.90)
      ..quadraticBezierTo(size.width * 0.26, size.height * 0.84, size.width * 0.52, size.height * 0.90)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.95, size.width, size.height * 0.87)
      ..lineTo(size.width, size.height)
      ..close();
    _fillPaint.color = _mossBack.withValues(alpha: (0.20 * scale).clamp(0.0, 0.28));
    canvas.drawPath(_path, _fillPaint);

    // 2. Winding sunlit woodland brook ribbon in lower-center valley
    _path
      ..reset()
      ..moveTo(size.width * 0.44, size.height)
      ..quadraticBezierTo(size.width * 0.50, size.height * 0.94, size.width * 0.55, size.height * 0.905)
      ..quadraticBezierTo(size.width * 0.58, size.height * 0.94, size.width * 0.63, size.height)
      ..close();
    _fillPaint.color = _brookWater.withValues(alpha: (0.48 * scale).clamp(0.0, 0.58));
    canvas.drawPath(_path, _fillPaint);

    // Subtle sunlit water shimmer lines on the brook
    _strokePaint
      ..color = _mistIvory.withValues(alpha: (0.55 * scale).clamp(0.0, 0.68))
      ..strokeWidth = 1.1;
    for (var i = 0; i < 3; i++) {
      final ripple = math.sin(phase * 2 + i * 1.9) * 5.0;
      final ry = size.height * (0.935 + i * 0.022);
      final rx = size.width * (0.525 + i * 0.008) + ripple;
      final rLen = 10.0 + i * 5.0;
      canvas.drawLine(Offset(rx - rLen, ry), Offset(rx + rLen, ry), _strokePaint);
    }

    // 3. Foreground mossy banks framing left and right
    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.93)
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.89, size.width * 0.45, size.height)
      ..close();
    _fillPaint.color = _mossFront.withValues(alpha: (0.22 * scale).clamp(0.0, 0.30));
    canvas.drawPath(_path, _fillPaint);

    _path
      ..reset()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width, size.height * 0.92)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.89, size.width * 0.60, size.height)
      ..close();
    canvas.drawPath(_path, _fillPaint);

    // 4. Delicate arching woodland fern fronds along outer bottom edges
    const frondAnchors = [0.03, 0.075, 0.135, 0.865, 0.925, 0.97];
    final fernColor = _nearLeaf.withValues(alpha: (0.24 * scale).clamp(0.0, 0.32));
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
          capColor: (m.terracotta ? _mushroomCapRose : _mushroomCapAmber)
              .withValues(alpha: (0.48 * scale).clamp(0.0, 0.58)),
          stemColor: _mushroomStem.withValues(alpha: (0.72 * scale).clamp(0.0, 0.82)),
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
        ..color = _nearLeaf.withValues(alpha: (0.28 * scale).clamp(0.0, 0.36))
        ..strokeWidth = 1.0;
      _path
        ..reset()
        ..moveTo(bx, size.height)
        ..quadraticBezierTo(bx + f.lean * 0.4, size.height - f.height * 0.5, tip.dx, tip.dy);
      canvas.drawPath(_path, _strokePaint);

      // Tiny 4-petal wildflower blossom
      final petalCol = (f.golden ? _leafAmber : _mistIvory)
          .withValues(alpha: (0.62 * scale).clamp(0.0, 0.75));
      _fillPaint.color = petalCol;
      for (var p = 0; p < 4; p++) {
        final a = p * (math.pi / 2) + f.phase;
        canvas.drawCircle(tip + Offset(math.cos(a) * 2.4, math.sin(a) * 2.4), 1.9, _fillPaint);
      }
      _fillPaint.color = _mushroomCapAmber.withValues(alpha: (0.58 * scale).clamp(0.0, 0.70));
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

  /// Two distant serene woodland birds gliding gently across the high morning sky.
  void _paintGlidingBirds(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 160) return;
    final scale = intensity.clamp(0.3, 1.2);
    final spanX = size.width + 120.0;

    _strokePaint
      ..strokeWidth = 1.2
      ..color = _birdSlate.withValues(alpha: (0.26 * scale).clamp(0.0, 0.34));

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

  /// Soft overhanging botanical leaf boughs framing the upper corners cleanly.
  void _paintCanopyBoughs(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.4, 1.3);
    final sway = math.sin(phase) * 4.0 * scale;
    final boughColor = _nearLeaf.withValues(alpha: (0.16 * scale).clamp(0.0, 0.24));
    _fillPaint.color = boughColor;
    _strokePaint
      ..color = boughColor
      ..strokeWidth = 1.3;

    void drawCornerBough({required bool right}) {
      final startX = right ? size.width + 6 : -6.0;
      final dir = right ? -1.0 : 1.0;
      final span = math.min(size.width * 0.24, 195.0);
      final drop = math.min(size.height * 0.15, 98.0);
      final endX = startX + dir * span + sway * dir;
      final endY = drop + sway * 0.4;
      final ctrlX = startX + dir * span * 0.45;
      final ctrlY = drop * 0.22;

      _path
        ..reset()
        ..moveTo(startX, -4)
        ..quadraticBezierTo(ctrlX, ctrlY, endX, endY);
      canvas.drawPath(_path, _strokePaint);

      for (var k = 1; k <= 6; k++) {
        final u = k / 6.5;
        final m = 1.0 - u;
        final lx = m * m * startX + 2 * m * u * ctrlX + u * u * endX;
        final ly = m * m * -4 + 2 * m * u * ctrlY + u * u * endY;
        final leafR = 8.0 + (6 - k) * 1.6;

        canvas.save();
        canvas.translate(lx, ly);
        canvas.rotate(dir * (0.45 + k * 0.13));
        _drawBotanicalLeaf(canvas, leafR, drawVein: false, lobedOak: k.isEven);
        canvas.restore();
      }
    }

    drawCornerBough(right: false);
    drawCornerBough(right: true);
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
      final alpha = (0.48 * edgeFade * scale).clamp(0.0, 0.60);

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
