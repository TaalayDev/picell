import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/crystaline_flagship.dart';
import 'theme.dart';

// ============================================================================
// CRYSTALLINE / GEODE THEME BUILDER
// ============================================================================

AppTheme buildCrystallineTheme() {
  final baseTextTheme = appFontTextTheme(GoogleFonts.quicksandTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.latoTextTheme);

  const primary = Color(0xFFAF7CE8); // Luminous amethyst (>= 5.8:1 with deep obsidian onPrimary)
  const background = Color(0xFF0C0914);
  const surface = Color(0xFF161124);
  const surfaceVariant = Color(0xFF211A34);

  return AppTheme(
    type: ThemeType.crystalline,
    isDark: true,

    // Primary colors - luminous amethyst
    primaryColor: primary,
    primaryVariant: const Color(0xFF8C56C9),
    onPrimary: background,

    // Secondary colors - crystal silver-lilac
    accentColor: const Color(0xFFE8E4F5),
    onAccent: surface,

    // Background colors - deep amethyst geode ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text colors
    textPrimary: const Color(0xFFEDE6F7),
    textSecondary: const Color(0xFFBBAAD4),
    textDisabled: const Color(0xFF68587E),

    // UI colors
    divider: const Color(0xFF2F2644),
    toolbarColor: surface,
    error: const Color(0xFFFF6B7D),
    success: const Color(0xFF6CE0A0),
    warning: const Color(0xFFFFC15E),

    // Grid colors
    gridLine: const Color(0xFF2B233D),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x33AF7CE8),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: const Color(0xFFBBAAD4),

    // Typography (crisp dark-mode legibility)
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: const Color(0xFFEDE6F7),
        fontWeight: FontWeight.w400,
        letterSpacing: 1.4,
      ),
      displayMedium: baseTextTheme.displayMedium!.copyWith(
        color: const Color(0xFFEDE6F7),
        fontWeight: FontWeight.w400,
        letterSpacing: 1.0,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: const Color(0xFFEDE6F7),
        fontWeight: FontWeight.w500,
        letterSpacing: 0.6,
      ),
      titleMedium: baseTextTheme.titleMedium!.copyWith(
        color: const Color(0xFFEDE6F7),
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: const Color(0xFFEDE6F7),
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: const Color(0xFFBBAAD4),
        fontWeight: FontWeight.w400,
      ),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.crystaline,
    flagship: buildCrystalineFlagshipConfig(),
  );
}

// ============================================================================
// CRYSTALLINE ANIMATED BACKGROUND — LUMINOUS 3D AMETHYST GEODE SANCTUARY
// ============================================================================

class CrystallineBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CrystallineBackground({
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
        painter: _CrystallinePainter(
          animation: controller,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _CrystalSpec {
  final double x;
  final double y;
  final double heightRatio; // Relative to responsive unit
  final double widthAspect;
  final double angle; // Direction crystal tip points (radians)
  final int colorIndex;
  final double phaseOffset;
  final bool emitCaustic;

  const _CrystalSpec(
    this.x,
    this.y,
    this.heightRatio,
    this.angle,
    this.colorIndex,
    this.phaseOffset, {
    this.widthAspect = 0.24,
    this.emitCaustic = false,
  });
}

class _FloatingShardSpec {
  final double nx;
  final double ny;
  final double sizeRatio;
  final double baseAngle;
  final double tiltAmp;
  final double bobAmpX;
  final double bobAmpY;
  final int colorIndex;
  final double phaseOffset;

  const _FloatingShardSpec({
    required this.nx,
    required this.ny,
    required this.sizeRatio,
    required this.baseAngle,
    required this.tiltAmp,
    required this.bobAmpX,
    required this.bobAmpY,
    required this.colorIndex,
    required this.phaseOffset,
  });
}

class _WallFacetSpec {
  final double x0, y0;
  final double x1, y1;
  final double x2, y2;
  final int colorIndex;
  final double baseAlpha;
  final double phaseOffset;

  const _WallFacetSpec(
    this.x0,
    this.y0,
    this.x1,
    this.y1,
    this.x2,
    this.y2,
    this.colorIndex,
    this.baseAlpha,
    this.phaseOffset,
  );
}

class _GlintSpec {
  final double x;
  final double y;
  final double phaseOffset;
  final int colorIndex;
  final int cycles; // Exact integer cycles per loop -> seamless wrap

  const _GlintSpec(
    this.x,
    this.y,
    this.phaseOffset,
    this.colorIndex,
    this.cycles,
  );
}

class _CrystallinePainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  // Harmonized luminous amethyst geode palette
  static const Color _obsidian = Color(0xFF080510);
  static const Color _geodeMid = Color(0xFF140E24);
  static const Color _geodeCore = Color(0xFF24193E);
  static const Color _amethyst = Color(0xFFAF7CE8);
  static const Color _amethystDeep = Color(0xFF4B2B73);
  static const Color _amethystRoyal = Color(0xFF7B4AC2);
  static const Color _amethystLight = Color(0xFFD6BAFA);
  static const Color _crystalIce = Color(0xFFF0EAFA);
  static const Color _roseQuartz = Color(0xFFE59BBE);
  static const Color _aquaPrism = Color(0xFF7BE0D6);
  static const Color _champagne = Color(0xFFECD8A2);

  static const List<Color> _crystalColors = [
    _amethyst,
    _amethystLight,
    _crystalIce,
    _roseQuartz,
    _aquaPrism,
    _amethystRoyal,
  ];
  static const List<Color> _sparkleColors = [
    _crystalIce,
    _amethystLight,
    _aquaPrism,
    _roseQuartz,
    _champagne,
  ];

  // Recessed back-row geode spires (sit behind foreground spires for true 3D cluster depth)
  static const List<_CrystalSpec> _backBottomCrystals = [
    _CrystalSpec(0.47, 1.02, 0.27, -1.50, 5, 0.3, widthAspect: 0.25),
    _CrystalSpec(0.54, 1.02, 0.26, -1.64, 5, 1.4, widthAspect: 0.24),
    _CrystalSpec(0.35, 1.02, 0.19, -1.28, 0, 2.1, widthAspect: 0.23),
    _CrystalSpec(0.66, 1.02, 0.20, -1.86, 5, 3.0, widthAspect: 0.23),
    _CrystalSpec(0.14, 1.02, 0.23, -1.36, 5, 0.9, widthAspect: 0.24),
    _CrystalSpec(0.04, 1.00, 0.17, -1.04, 0, 2.4, widthAspect: 0.25),
    _CrystalSpec(0.86, 1.02, 0.22, -1.78, 5, 1.8, widthAspect: 0.24),
    _CrystalSpec(0.96, 1.00, 0.17, -2.08, 0, 3.6, widthAspect: 0.25),
  ];

  // Foreground hero bottom geode clusters
  static const List<_CrystalSpec> _bottomCrystals = [
    _CrystalSpec(0.50, 1.02, 0.25, -1.57, 0, 0.0, widthAspect: 0.26, emitCaustic: true),
    _CrystalSpec(0.43, 1.02, 0.18, -1.42, 1, 0.8, widthAspect: 0.24),
    _CrystalSpec(0.57, 1.02, 0.19, -1.71, 2, 1.6, widthAspect: 0.23),
    _CrystalSpec(0.37, 1.02, 0.13, -1.31, 3, 2.3),
    _CrystalSpec(0.63, 1.02, 0.14, -1.83, 4, 3.1),
    _CrystalSpec(0.10, 1.01, 0.20, -1.24, 0, 0.5, widthAspect: 0.25, emitCaustic: true),
    _CrystalSpec(0.05, 1.01, 0.13, -1.08, 2, 1.4),
    _CrystalSpec(0.17, 1.02, 0.12, -1.46, 4, 2.5),
    _CrystalSpec(0.90, 1.01, 0.19, -1.88, 1, 1.1, widthAspect: 0.25, emitCaustic: true),
    _CrystalSpec(0.95, 1.01, 0.13, -2.04, 3, 2.0),
    _CrystalSpec(0.83, 1.02, 0.13, -1.68, 2, 2.9),
  ];

  // Fine druzy micro-crystals nestled at cluster roots
  static final List<_CrystalSpec> _druzyTeeth = _buildDruzyTeeth();

  static const List<_CrystalSpec> _topCrystals = [
    _CrystalSpec(0.24, -0.02, 0.15, 1.50, 0, 0.4, widthAspect: 0.25, emitCaustic: true),
    _CrystalSpec(0.29, -0.02, 0.10, 1.36, 4, 1.3),
    _CrystalSpec(0.19, -0.02, 0.09, 1.66, 5, 2.6),
    _CrystalSpec(0.75, -0.02, 0.16, 1.64, 1, 2.1, widthAspect: 0.25, emitCaustic: true),
    _CrystalSpec(0.70, -0.02, 0.10, 1.78, 2, 3.0),
    _CrystalSpec(0.80, -0.02, 0.09, 1.48, 3, 4.1),
    _CrystalSpec(0.50, -0.02, 0.09, 1.57, 3, 3.8),
  ];

  static const List<_CrystalSpec> _sideCrystals = [
    _CrystalSpec(-0.02, 0.28, 0.12, 0.22, 5, 0.3),
    _CrystalSpec(-0.02, 0.36, 0.14, 0.30, 0, 0.8),
    _CrystalSpec(-0.02, 0.50, 0.10, 0.40, 4, 1.9),
    _CrystalSpec(-0.02, 0.66, 0.12, 0.16, 2, 3.2),
    _CrystalSpec(1.02, 0.30, 0.11, 2.94, 5, 0.7),
    _CrystalSpec(1.02, 0.40, 0.13, 2.86, 1, 1.3),
    _CrystalSpec(1.02, 0.55, 0.10, 2.74, 3, 2.4),
    _CrystalSpec(1.02, 0.70, 0.12, 2.98, 2, 3.7),
  ];

  // Suspended midground bipyramidal floating crystal shards framing the workspace
  static const List<_FloatingShardSpec> _floatingShards = [
    _FloatingShardSpec(
      nx: 0.16,
      ny: 0.26,
      sizeRatio: 0.044,
      baseAngle: -0.35,
      tiltAmp: 0.14,
      bobAmpX: 8.0,
      bobAmpY: 14.0,
      colorIndex: 4,
      phaseOffset: 0.4,
    ),
    _FloatingShardSpec(
      nx: 0.84,
      ny: 0.24,
      sizeRatio: 0.048,
      baseAngle: 0.32,
      tiltAmp: 0.16,
      bobAmpX: 9.0,
      bobAmpY: 13.0,
      colorIndex: 1,
      phaseOffset: 1.9,
    ),
    _FloatingShardSpec(
      nx: 0.12,
      ny: 0.62,
      sizeRatio: 0.036,
      baseAngle: 0.48,
      tiltAmp: 0.12,
      bobAmpX: 7.0,
      bobAmpY: 11.0,
      colorIndex: 3,
      phaseOffset: 3.1,
    ),
    _FloatingShardSpec(
      nx: 0.88,
      ny: 0.60,
      sizeRatio: 0.040,
      baseAngle: -0.42,
      tiltAmp: 0.15,
      bobAmpX: 8.0,
      bobAmpY: 12.0,
      colorIndex: 2,
      phaseOffset: 4.5,
    ),
    _FloatingShardSpec(
      nx: 0.30,
      ny: 0.78,
      sizeRatio: 0.032,
      baseAngle: -0.22,
      tiltAmp: 0.13,
      bobAmpX: 6.0,
      bobAmpY: 10.0,
      colorIndex: 0,
      phaseOffset: 2.4,
    ),
    _FloatingShardSpec(
      nx: 0.70,
      ny: 0.76,
      sizeRatio: 0.034,
      baseAngle: 0.26,
      tiltAmp: 0.13,
      bobAmpX: 6.0,
      bobAmpY: 10.0,
      colorIndex: 4,
      phaseOffset: 5.2,
    ),
    _FloatingShardSpec(
      nx: 0.50,
      ny: 0.16,
      sizeRatio: 0.030,
      baseAngle: 0.12,
      tiltAmp: 0.10,
      bobAmpX: 10.0,
      bobAmpY: 7.0,
      colorIndex: 2,
      phaseOffset: 1.1,
    ),
  ];

  // Low-poly perimeter mineral wall facets evoking the interior of a cut geode
  static final List<_WallFacetSpec> _wallFacets = _buildWallFacets();

  static final List<_GlintSpec> _sparkles = List.unmodifiable(
    List.generate(42, (i) {
      final rng = math.Random(i * 777 + 19);
      // Concentrate ~35% of glints along the lower & upper crystal beds so druzy shimmers
      final nearRim = i < 15;
      final y = nearRim
          ? (i % 3 == 0 ? rng.nextDouble() * 0.14 : 0.84 + rng.nextDouble() * 0.15)
          : rng.nextDouble();
      return _GlintSpec(
        rng.nextDouble(),
        y,
        rng.nextDouble() * _tau,
        i % _sparkleColors.length,
        (i % 2) + 2, // 2 or 3 serene cycles per 48s loop (16s–24s period)
      );
    }),
  );

  static final List<_GlintSpec> _dust = List.unmodifiable(
    List.generate(24, (i) {
      final rng = math.Random(i * 333 + 7);
      return _GlintSpec(
        rng.nextDouble(),
        rng.nextDouble(),
        rng.nextDouble() * _tau,
        i % _crystalColors.length,
        1, // 1 calm orbital loop per 48s
      );
    }),
  );

  static List<_CrystalSpec> _buildDruzyTeeth() {
    final rng = math.Random(2049);
    final list = <_CrystalSpec>[];
    // Cluster roots along bottom perimeter
    const anchors = [0.08, 0.15, 0.36, 0.44, 0.50, 0.56, 0.64, 0.85, 0.92];
    for (var i = 0; i < anchors.length * 2; i++) {
      final base = anchors[i % anchors.length];
      final jitter = (rng.nextDouble() - 0.5) * 0.08;
      list.add(
        _CrystalSpec(
          (base + jitter).clamp(0.02, 0.98),
          1.01,
          0.045 + rng.nextDouble() * 0.045,
          -math.pi / 2 + (rng.nextDouble() - 0.5) * 0.85,
          i % _crystalColors.length,
          rng.nextDouble() * _tau,
          widthAspect: 0.30 + rng.nextDouble() * 0.08,
        ),
      );
    }
    return List<_CrystalSpec>.unmodifiable(list);
  }

  static List<_WallFacetSpec> _buildWallFacets() {
    final rng = math.Random(913);
    final list = <_WallFacetSpec>[];
    // Build subtle faceted mineral wall triangles framing all 4 corners & edges
    const cornerAnchors = [
      // Top-left cavern wall
      [0.0, 0.0, 0.30, 0.0, 0.16, 0.18],
      [0.0, 0.0, 0.16, 0.18, 0.0, 0.32],
      [0.30, 0.0, 0.46, 0.0, 0.34, 0.10],
      [0.0, 0.32, 0.16, 0.18, 0.10, 0.44],
      // Top-right cavern wall
      [1.0, 0.0, 0.70, 0.0, 0.84, 0.18],
      [1.0, 0.0, 0.84, 0.18, 1.0, 0.32],
      [0.70, 0.0, 0.54, 0.0, 0.66, 0.10],
      [1.0, 0.32, 0.84, 0.18, 0.90, 0.44],
      // Bottom-left cavern wall
      [0.0, 1.0, 0.32, 1.0, 0.16, 0.80],
      [0.0, 1.0, 0.16, 0.80, 0.0, 0.66],
      [0.32, 1.0, 0.50, 1.0, 0.38, 0.88],
      // Bottom-right cavern wall
      [1.0, 1.0, 0.68, 1.0, 0.84, 0.80],
      [1.0, 1.0, 0.84, 0.80, 1.0, 0.66],
      [0.68, 1.0, 0.50, 1.0, 0.62, 0.88],
    ];

    for (var i = 0; i < cornerAnchors.length; i++) {
      final pts = cornerAnchors[i];
      list.add(
        _WallFacetSpec(
          pts[0],
          pts[1],
          pts[2],
          pts[3],
          pts[4],
          pts[5],
          i % _crystalColors.length,
          0.032 + rng.nextDouble() * 0.032,
          rng.nextDouble() * _tau,
        ),
      );
    }
    return List<_WallFacetSpec>.unmodifiable(list);
  }

  // Reusable Paint & Path objects to avoid per-frame churn
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter;
  final Path _facetPath = Path();

  _CrystallinePainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  double _wave(double phase, int cycles, [double offset = 0.0]) =>
      math.sin(phase * cycles + offset);

  double _norm(double phase, int cycles, [double offset = 0.0]) =>
      0.5 * (1.0 + _wave(phase, cycles, offset));

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animationEnabled ? animation.value : 0.25;
    final phase = _tau * t;
    final unit = size.shortestSide.clamp(220.0, 900.0);

    _paintGeodeCavern(canvas, size, phase);
    _paintVolumetricLight(canvas, size, phase);
    _paintAmbientGlow(canvas, size, phase);
    _paintPrismaticCaustics(canvas, size, unit, phase);
    _paintCrystalFormations(canvas, size, unit, phase);
    _paintFloatingShards(canvas, size, unit, phase);
    _paintFloatingDust(canvas, size, phase);
    _paintSparkles(canvas, size, phase);
    _paintVignette(canvas, size);
  }

  void _paintGeodeCavern(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.36),
      size.longestSide * 0.90,
      const [_geodeCore, _geodeMid, _obsidian],
      const [0.0, 0.46, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;

    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    // 1. Low-poly faceted mineral wall planes framing the cavern perimeter
    for (final f in _wallFacets) {
      final shimmer = 0.72 + _norm(phase, 1, f.phaseOffset) * 0.28;
      final col = _crystalColors[f.colorIndex];
      _facetPath
        ..reset()
        ..moveTo(f.x0 * size.width, f.y0 * size.height)
        ..lineTo(f.x1 * size.width, f.y1 * size.height)
        ..lineTo(f.x2 * size.width, f.y2 * size.height)
        ..close();

      _fillPaint.color = col.withValues(alpha: (f.baseAlpha * shimmer * scale).clamp(0.0, 0.09));
      canvas.drawPath(_facetPath, _fillPaint);

      _strokePaint
        ..strokeWidth = 0.7
        ..color = _crystalIce.withValues(alpha: (f.baseAlpha * 0.75 * shimmer * scale).clamp(0.0, 0.07));
      canvas.drawPath(_facetPath, _strokePaint);
    }

    // 2. Concentric faceted agate/geode cavity mineral rings
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final rxBase = size.width * 0.47;
    final ryBase = size.height * 0.47;
    const sides = 10;

    for (var ring = 0; ring < 3; ring++) {
      final ringScale = 0.66 + ring * 0.15;
      final rot = ring * 0.11;
      _facetPath.reset();
      for (var i = 0; i < sides; i++) {
        final a = (i / sides) * _tau + rot;
        final x = center.dx + math.cos(a) * rxBase * ringScale;
        final y = center.dy + math.sin(a) * ryBase * ringScale;
        if (i == 0) {
          _facetPath.moveTo(x, y);
        } else {
          _facetPath.lineTo(x, y);
        }
      }
      _facetPath.close();

      _strokePaint
        ..strokeWidth = ring == 1 ? 0.9 : 0.7
        ..color = (ring == 1
                ? _aquaPrism
                : ring == 2
                    ? _roseQuartz
                    : primaryColor)
            .withValues(alpha: (0.045 + ring * 0.012) * scale);
      canvas.drawPath(_facetPath, _strokePaint);
    }
  }

  /// Soft cathedral-like diagonal prismatic light shafts streaming through the cavern.
  void _paintVolumetricLight(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);
    final drift = _wave(phase, 1) * size.width * 0.035;

    final shafts = <(double, double, Color, double)>[
      (0.18, 0.16, _amethystLight, 0.048),
      (0.46, 0.20, _aquaPrism, 0.036),
      (0.72, 0.14, _roseQuartz, 0.032),
    ];

    for (var i = 0; i < shafts.length; i++) {
      final (topXRatio, widthRatio, col, baseAlpha) = shafts[i];
      final breath = 0.72 + _norm(phase, 1, i * 1.9) * 0.28;
      final xTop = size.width * topXRatio + drift * (i.isEven ? 1.0 : -0.7);
      final halfW = size.width * widthRatio * 0.5;
      final slant = size.width * 0.22;

      _facetPath
        ..reset()
        ..moveTo(xTop - halfW * 0.7, -10)
        ..lineTo(xTop + halfW * 0.7, -10)
        ..lineTo(xTop + slant + halfW * 1.3, size.height + 10)
        ..lineTo(xTop + slant - halfW * 1.1, size.height + 10)
        ..close();

      _fillPaint.shader = ui.Gradient.linear(
        Offset(xTop, 0),
        Offset(xTop + slant, size.height),
        [
          col.withValues(alpha: baseAlpha * breath * scale),
          col.withValues(alpha: baseAlpha * 0.45 * breath * scale),
          Colors.transparent,
        ],
        const [0.0, 0.52, 1.0],
      );
      canvas.drawPath(_facetPath, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintAmbientGlow(Canvas canvas, Size size, double phase) {
    final pulse = 0.78 + _norm(phase, 1) * 0.22;
    final scale = intensity.clamp(0.0, 1.5);

    void radialGlow(Offset center, double radius, Color color, double alpha) {
      if (radius <= 0) return;
      _fillPaint.shader = ui.Gradient.radial(
        center,
        radius,
        [color.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(center, radius, _fillPaint);
    }

    radialGlow(
      Offset(size.width * 0.5, size.height * 0.45),
      size.shortestSide * 0.60,
      primaryColor,
      0.11 * pulse * scale,
    );
    radialGlow(
      Offset(size.width * 0.5, size.height * 0.94),
      size.width * 0.48,
      _amethystLight,
      0.10 * pulse * scale,
    );
    radialGlow(
      Offset(size.width * 0.14, size.height * 0.92),
      size.shortestSide * 0.34,
      _aquaPrism,
      0.065 * pulse * scale,
    );
    radialGlow(
      Offset(size.width * 0.86, size.height * 0.92),
      size.shortestSide * 0.34,
      _roseQuartz,
      0.065 * pulse * scale,
    );
    radialGlow(
      Offset(size.width * 0.5, size.height * 0.04),
      size.width * 0.38,
      _aquaPrism,
      0.06 * pulse * scale,
    );
    _fillPaint.shader = null;
  }

  /// Multi-spectrum prismatic dispersion fans anchored to hero crystal tips.
  void _paintPrismaticCaustics(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.05) return;
    final rayColors = [_aquaPrism, _crystalIce, _amethystLight, _roseQuartz, _champagne];
    final causticSpecs = [
      ..._bottomCrystals.where((c) => c.emitCaustic),
      ..._topCrystals.where((c) => c.emitCaustic),
    ];

    for (var s = 0; s < causticSpecs.length; s++) {
      final c = causticSpecs[s];
      final h = c.heightRatio * unit * intensity.clamp(0.45, 1.35);
      final tip = Offset(
        c.x * size.width + math.cos(c.angle) * h * 0.94,
        c.y * size.height + math.sin(c.angle) * h * 0.94,
      );
      final basePulse = 0.62 + _norm(phase, 1, c.phaseOffset) * 0.38;

      for (var r = 0; r < 4; r++) {
        // Gentle pendulum refraction sweep (1 exact cycle per 48s -> seamless).
        final fanOffset = (r - 1.5) * 0.28;
        final sweep = _wave(phase, 1, c.phaseOffset + r * 0.8) * 0.12;
        final rayAngle = c.angle + fanOffset + sweep;
        final rayLength = unit * (0.22 + (r % 2) * 0.09) * intensity.clamp(0.5, 1.3) * basePulse;
        const halfSpread = 0.048;

        final endCenter = tip +
            Offset(
              math.cos(rayAngle) * rayLength,
              math.sin(rayAngle) * rayLength,
            );
        final col = rayColors[(s + r) % rayColors.length];

        _fillPaint.shader = ui.Gradient.linear(
          tip,
          endCenter,
          [
            col.withValues(alpha: (0.105 * basePulse * intensity).clamp(0.0, 0.16)),
            col.withValues(alpha: 0.0),
          ],
        );

        _facetPath
          ..reset()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(
            tip.dx + math.cos(rayAngle - halfSpread) * rayLength,
            tip.dy + math.sin(rayAngle - halfSpread) * rayLength,
          )
          ..lineTo(
            tip.dx + math.cos(rayAngle + halfSpread) * rayLength,
            tip.dy + math.sin(rayAngle + halfSpread) * rayLength,
          )
          ..close();

        canvas.drawPath(_facetPath, _fillPaint);
      }

      // Soft refractive halo bloom right at the caustic apex
      final haloR = unit * 0.045 * basePulse;
      _fillPaint.shader = ui.Gradient.radial(
        tip,
        haloR,
        [
          _crystalIce.withValues(alpha: (0.24 * basePulse * intensity).clamp(0.0, 0.32)),
          _aquaPrism.withValues(alpha: (0.08 * basePulse * intensity).clamp(0.0, 0.12)),
          Colors.transparent,
        ],
        const [0.0, 0.45, 1.0],
      );
      canvas.drawCircle(tip, haloR, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintCrystalFormations(Canvas canvas, Size size, double unit, double phase) {
    final scaleFactor = intensity.clamp(0.45, 1.35);

    // 1. Recessed back-row bottom spires (deeper shadow depth)
    for (final c in _backBottomCrystals) {
      final shimmer = 0.80 + _norm(phase, 1, c.phaseOffset) * 0.20;
      _drawFacetedCrystal(
        canvas: canvas,
        base: Offset(c.x * size.width, c.y * size.height),
        height: c.heightRatio * unit * scaleFactor,
        widthAspect: c.widthAspect,
        angle: c.angle,
        baseColor: _crystalColors[c.colorIndex],
        alpha: (0.22 * intensity * shimmer).clamp(0.0, 0.34),
        shimmer: shimmer,
        isBackground: true,
      );
    }

    // 2. Side cavern crystals
    for (final c in _sideCrystals) {
      final shimmer = 0.84 + _norm(phase, 1, c.phaseOffset) * 0.16;
      _drawFacetedCrystal(
        canvas: canvas,
        base: Offset(c.x * size.width, c.y * size.height),
        height: c.heightRatio * unit * scaleFactor,
        widthAspect: c.widthAspect,
        angle: c.angle,
        baseColor: _crystalColors[c.colorIndex],
        alpha: (0.24 * intensity * shimmer).clamp(0.0, 0.38),
        shimmer: shimmer,
        isBackground: c.colorIndex == 5,
      );
    }

    // 3. Upper stalactite crystals
    for (final c in _topCrystals) {
      final shimmer = 0.84 + _norm(phase, 1, c.phaseOffset) * 0.16;
      _drawFacetedCrystal(
        canvas: canvas,
        base: Offset(c.x * size.width, c.y * size.height),
        height: c.heightRatio * unit * scaleFactor,
        widthAspect: c.widthAspect,
        angle: c.angle,
        baseColor: _crystalColors[c.colorIndex],
        alpha: (0.31 * intensity * shimmer).clamp(0.0, 0.48),
        shimmer: shimmer,
        isBackground: c.colorIndex == 5,
      );
    }

    // 4. Foreground hero bottom geode spires
    for (final c in _bottomCrystals) {
      final shimmer = 0.85 + _norm(phase, 1, c.phaseOffset) * 0.15;
      _drawFacetedCrystal(
        canvas: canvas,
        base: Offset(c.x * size.width, c.y * size.height),
        height: c.heightRatio * unit * scaleFactor,
        widthAspect: c.widthAspect,
        angle: c.angle,
        baseColor: _crystalColors[c.colorIndex],
        alpha: (0.44 * intensity * shimmer).clamp(0.0, 0.60),
        shimmer: shimmer,
        isBackground: false,
      );
    }

    // 5. Fine druzy micro-crystal teeth nestled along the foreground roots
    for (final c in _druzyTeeth) {
      final shimmer = 0.74 + _norm(phase, 2, c.phaseOffset) * 0.26;
      _drawFacetedCrystal(
        canvas: canvas,
        base: Offset(c.x * size.width, c.y * size.height),
        height: c.heightRatio * unit * scaleFactor,
        widthAspect: c.widthAspect,
        angle: c.angle,
        baseColor: _crystalColors[c.colorIndex],
        alpha: (0.36 * intensity * shimmer).clamp(0.0, 0.52),
        shimmer: shimmer,
        isBackground: true,
      );
    }
  }

  /// Renders a multi-faceted 3D quartz prism with shaded left/center/right planes,
  /// internal growth striations, bevelled pyramid termination facets, prismatic
  /// edge catchlights, and pinpoint apex refraction.
  void _drawFacetedCrystal({
    required Canvas canvas,
    required Offset base,
    required double height,
    required double widthAspect,
    required double angle,
    required Color baseColor,
    required double alpha,
    required double shimmer,
    required bool isBackground,
  }) {
    if (height < 6.0 || alpha <= 0.005) return;

    final halfW = height * widthAspect;
    final innerW = halfW * 0.38;
    final crownY = height * 0.72;
    final shoulderY = height * 0.09;

    final litColor = Color.lerp(baseColor, _crystalIce, 0.46)!;
    final deepColor = Color.lerp(baseColor, _amethystDeep, 0.66)!;

    canvas.save();
    canvas.translate(base.dx, base.dy);
    // Align local +Y along the crystal's pointing angle
    canvas.rotate(angle - math.pi / 2.0);

    // 1. Left illuminated prism plane
    _facetPath
      ..reset()
      ..moveTo(-halfW, shoulderY)
      ..lineTo(-innerW, 0)
      ..lineTo(-innerW * 0.84, crownY)
      ..lineTo(-halfW * 0.78, crownY)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      Offset(-halfW, 0),
      Offset(-innerW, height),
      [
        deepColor.withValues(alpha: alpha * 0.52),
        litColor.withValues(alpha: alpha * 0.94),
      ],
    );
    canvas.drawPath(_facetPath, _fillPaint);

    // 2. Central translucent prism table
    _facetPath
      ..reset()
      ..moveTo(-innerW, 0)
      ..lineTo(innerW, 0)
      ..lineTo(innerW * 0.84, crownY)
      ..lineTo(-innerW * 0.84, crownY)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, height),
      [
        deepColor.withValues(alpha: alpha * 0.70),
        baseColor.withValues(alpha: alpha),
        litColor.withValues(alpha: alpha * 0.90),
      ],
      const [0.0, 0.54, 1.0],
    );
    canvas.drawPath(_facetPath, _fillPaint);

    // 3. Right shaded prism plane
    _facetPath
      ..reset()
      ..moveTo(innerW, 0)
      ..lineTo(halfW, shoulderY)
      ..lineTo(halfW * 0.78, crownY)
      ..lineTo(innerW * 0.84, crownY)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      Offset(innerW, 0),
      Offset(halfW, height),
      [
        deepColor.withValues(alpha: alpha * 0.88),
        baseColor.withValues(alpha: alpha * 0.50),
      ],
    );
    canvas.drawPath(_facetPath, _fillPaint);
    _fillPaint.shader = null;

    // 4. Bevelled 3-facet pyramid termination crown
    // Left bright catchlight apex
    _facetPath
      ..reset()
      ..moveTo(-halfW * 0.78, crownY)
      ..lineTo(-innerW * 0.84, crownY)
      ..lineTo(0, height)
      ..close();
    _fillPaint.color = _crystalIce.withValues(alpha: (alpha * 0.92 * shimmer).clamp(0.0, 0.78));
    canvas.drawPath(_facetPath, _fillPaint);

    // Center specular diamond apex facet
    _facetPath
      ..reset()
      ..moveTo(-innerW * 0.84, crownY)
      ..lineTo(innerW * 0.84, crownY)
      ..lineTo(0, height)
      ..close();
    _fillPaint.color = litColor.withValues(alpha: (alpha * 0.96).clamp(0.0, 0.80));
    canvas.drawPath(_facetPath, _fillPaint);

    // Right shaded apex facet
    _facetPath
      ..reset()
      ..moveTo(innerW * 0.84, crownY)
      ..lineTo(halfW * 0.78, crownY)
      ..lineTo(0, height)
      ..close();
    _fillPaint.color = deepColor.withValues(alpha: (alpha * 0.78).clamp(0.0, 0.68));
    canvas.drawPath(_facetPath, _fillPaint);

    // 5. Crisp specular silhouette, internal ridges & authentic quartz growth striations
    _facetPath
      ..reset()
      ..moveTo(-innerW, 0)
      ..lineTo(-halfW, shoulderY)
      ..lineTo(-halfW * 0.78, crownY)
      ..lineTo(0, height)
      ..lineTo(halfW * 0.78, crownY)
      ..lineTo(halfW, shoulderY)
      ..lineTo(innerW, 0)
      ..close();
    _strokePaint
      ..strokeWidth = isBackground ? 0.75 : 1.1
      ..color = _crystalIce.withValues(alpha: (alpha * 0.58).clamp(0.0, 0.50));
    canvas.drawPath(_facetPath, _strokePaint);

    if (!isBackground) {
      // Subtle chromatic dispersion edge glints (aqua on left edge, rose on right edge)
      _strokePaint
        ..strokeWidth = 1.0
        ..color = _aquaPrism.withValues(alpha: (alpha * 0.45 * shimmer).clamp(0.0, 0.42));
      canvas.drawLine(Offset(-halfW * 0.78, crownY), Offset(0, height), _strokePaint);

      _strokePaint
        ..strokeWidth = 0.85
        ..color = _roseQuartz.withValues(alpha: (alpha * 0.36 * shimmer).clamp(0.0, 0.34));
      canvas.drawLine(Offset(halfW * 0.78, crownY), Offset(0, height), _strokePaint);

      // Internal vertical & crown prism ridges
      _strokePaint
        ..strokeWidth = 0.75
        ..color = _crystalIce.withValues(alpha: (alpha * 0.38).clamp(0.0, 0.34));
      canvas.drawLine(Offset(-innerW, 0), Offset(-innerW * 0.84, crownY), _strokePaint);
      canvas.drawLine(Offset(innerW, 0), Offset(innerW * 0.84, crownY), _strokePaint);
      canvas.drawLine(Offset(-innerW * 0.84, crownY), Offset(0, height), _strokePaint);
      canvas.drawLine(Offset(innerW * 0.84, crownY), Offset(0, height), _strokePaint);
      canvas.drawLine(Offset(-halfW * 0.78, crownY), Offset(halfW * 0.78, crownY), _strokePaint);

      // Faint diagonal internal mineral growth striations
      _strokePaint
        ..strokeWidth = 0.55
        ..color = _crystalIce.withValues(alpha: (alpha * 0.18).clamp(0.0, 0.16));
      canvas.drawLine(
        Offset(-innerW * 0.9, height * 0.30),
        Offset(innerW * 0.88, height * 0.36),
        _strokePaint,
      );
      canvas.drawLine(
        Offset(-innerW * 0.88, height * 0.50),
        Offset(innerW * 0.85, height * 0.55),
        _strokePaint,
      );

      // Pinpoint tip specular glint
      _fillPaint.color = Colors.white.withValues(alpha: (alpha * 0.75 * shimmer).clamp(0.0, 0.65));
      canvas.drawCircle(Offset(0, height * 0.96), 2.2, _fillPaint);
    }

    canvas.restore();
  }

  /// Renders delicate, suspended 4-facet bipyramidal crystal shards gently
  /// floating around the midground perimeter.
  void _paintFloatingShards(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.45, 1.3);

    for (final s in _floatingShards) {
      final cx = s.nx * size.width + math.sin(phase + s.phaseOffset) * s.bobAmpX * scale;
      final cy = s.ny * size.height + math.cos(phase + s.phaseOffset) * s.bobAmpY * scale;
      final rot = s.baseAngle + math.sin(phase + s.phaseOffset * 1.3) * s.tiltAmp;
      final shimmer = 0.72 + _norm(phase, 2, s.phaseOffset) * 0.28;

      final h = s.sizeRatio * unit * scale;
      final w = h * 0.44;
      final baseCol = _crystalColors[s.colorIndex];
      final litCol = Color.lerp(baseCol, _crystalIce, 0.52)!;
      final darkCol = Color.lerp(baseCol, _amethystDeep, 0.58)!;
      final alpha = (0.36 * shimmer * intensity).clamp(0.0, 0.46);

      // Soft micro-aura behind shard
      _fillPaint.shader = ui.Gradient.radial(
        Offset(cx, cy),
        h * 1.15,
        [baseCol.withValues(alpha: alpha * 0.38), Colors.transparent],
      );
      canvas.drawCircle(Offset(cx, cy), h * 1.15, _fillPaint);
      _fillPaint.shader = null;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);

      final ridgeX = w * 0.14;

      // Top-left bright facet
      _facetPath
        ..reset()
        ..moveTo(0, -h)
        ..lineTo(-w, 0)
        ..lineTo(ridgeX, 0)
        ..close();
      _fillPaint.color = litCol.withValues(alpha: alpha * 0.95);
      canvas.drawPath(_facetPath, _fillPaint);

      // Top-right medium facet
      _facetPath
        ..reset()
        ..moveTo(0, -h)
        ..lineTo(ridgeX, 0)
        ..lineTo(w, 0)
        ..close();
      _fillPaint.color = baseCol.withValues(alpha: alpha * 0.78);
      canvas.drawPath(_facetPath, _fillPaint);

      // Bottom-left medium facet
      _facetPath
        ..reset()
        ..moveTo(0, h)
        ..lineTo(-w, 0)
        ..lineTo(ridgeX, 0)
        ..close();
      _fillPaint.color = baseCol.withValues(alpha: alpha * 0.70);
      canvas.drawPath(_facetPath, _fillPaint);

      // Bottom-right deep shadow facet
      _facetPath
        ..reset()
        ..moveTo(0, h)
        ..lineTo(ridgeX, 0)
        ..lineTo(w, 0)
        ..close();
      _fillPaint.color = darkCol.withValues(alpha: alpha * 0.85);
      canvas.drawPath(_facetPath, _fillPaint);

      // Crisp silhouette + center facet ridge
      _facetPath
        ..reset()
        ..moveTo(0, -h)
        ..lineTo(w, 0)
        ..lineTo(0, h)
        ..lineTo(-w, 0)
        ..close();
      _strokePaint
        ..strokeWidth = 0.85
        ..color = _crystalIce.withValues(alpha: (alpha * 0.75).clamp(0.0, 0.55));
      canvas.drawPath(_facetPath, _strokePaint);

      _strokePaint
        ..strokeWidth = 0.65
        ..color = _crystalIce.withValues(alpha: (alpha * 0.45).clamp(0.0, 0.38));
      canvas.drawLine(Offset(0, -h), Offset(ridgeX, 0), _strokePaint);
      canvas.drawLine(Offset(ridgeX, 0), Offset(0, h), _strokePaint);
      canvas.drawLine(Offset(-w, 0), Offset(w, 0), _strokePaint);

      canvas.restore();
    }
  }

  void _paintFloatingDust(Canvas canvas, Size size, double phase) {
    final scale = intensity.clamp(0.0, 1.2);
    if (scale <= 0.02) return;

    for (final p in _dust) {
      final floatX = p.x * size.width + math.sin(phase * p.cycles + p.phaseOffset) * 18.0 * scale;
      final floatY = p.y * size.height + math.cos(phase * p.cycles + p.phaseOffset) * 14.0 * scale;
      final twinkle = 0.55 + _norm(phase, 1, p.phaseOffset) * 0.45;
      final radius = (2.8 + twinkle * 2.4) * intensity.clamp(0.45, 1.4);
      final center = Offset(floatX, floatY);
      final col = _crystalColors[p.colorIndex];

      _fillPaint.shader = ui.Gradient.radial(
        center,
        radius,
        [col.withValues(alpha: (0.36 * twinkle * scale).clamp(0.0, 0.45)), Colors.transparent],
      );
      canvas.drawCircle(center, radius, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintSparkles(Canvas canvas, Size size, double phase) {
    final scale = intensity.clamp(0.0, 1.3);
    if (scale <= 0.02) return;

    for (final s in _sparkles) {
      final twinkle = _norm(phase, s.cycles, s.phaseOffset);
      if (twinkle <= 0.60) continue;

      final x = s.x * size.width;
      final y = s.y * size.height;
      final strength = ((twinkle - 0.60) / 0.40).clamp(0.0, 1.0);
      final sparkleSize = (1.6 + strength * 3.5) * intensity.clamp(0.5, 1.4);
      final opacity = (strength * 0.85 * scale).clamp(0.0, 0.88);
      final col = _sparkleColors[s.colorIndex];

      _strokePaint
        ..strokeWidth = 0.95
        ..color = col.withValues(alpha: opacity);

      canvas.drawLine(Offset(x - sparkleSize, y), Offset(x + sparkleSize, y), _strokePaint);
      canvas.drawLine(Offset(x, y - sparkleSize), Offset(x, y + sparkleSize), _strokePaint);

      if (strength > 0.52) {
        final diag = sparkleSize * 0.58;
        _strokePaint.color = col.withValues(alpha: opacity * 0.50);
        canvas.drawLine(Offset(x - diag, y - diag), Offset(x + diag, y + diag), _strokePaint);
        canvas.drawLine(Offset(x + diag, y - diag), Offset(x - diag, y + diag), _strokePaint);
      }

      _fillPaint.color = Colors.white.withValues(alpha: opacity * 0.78);
      canvas.drawCircle(Offset(x, y), sparkleSize * 0.25, _fillPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = size.longestSide * 0.78;
    _fillPaint.shader = ui.Gradient.radial(
      center,
      radius,
      [
        Colors.transparent,
        _obsidian.withValues(alpha: (0.28 * intensity).clamp(0.0, 0.42)),
        _obsidian.withValues(alpha: (0.64 * intensity).clamp(0.0, 0.78)),
      ],
      const [0.48, 0.78, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _CrystallinePainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
