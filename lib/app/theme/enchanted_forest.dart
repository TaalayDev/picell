import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/enchanted_forest_flagship.dart';
import 'theme.dart';

// ============================================================================
// ENCHANTED FOREST THEME BUILDER — MOONLIT FAIRY GROVE & FIREFLY GLADE
// ============================================================================

AppTheme buildEnchantedForestTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.cormorantGaramondTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.latoTextTheme);

  // Firefly Gold (~9.2:1 with forest ink, ~8.8:1 on surface) + Bioluminescent Fairy Mint (~10.8:1).
  const primary = Color(0xFFE2B95F);
  const primaryVariant = Color(0xFFB8923D);
  const accent = Color(0xFF6BD9A6);
  const background = Color(0xFF0B170E);
  const surface = Color(0xFF132218);
  const surfaceVariant = Color(0xFF1C3022);
  const textPrimary = Color(0xFFF3EEDB);
  const textSecondary = Color(0xFFBCC9B0);

  return AppTheme(
    type: ThemeType.enchantedForest,
    isDark: true,

    // Primary: firefly gold
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF101D13),

    // Accent: bioluminescent fairy mint
    accentColor: accent,
    onAccent: const Color(0xFF0A1710),

    // Backgrounds: deep moonlit mossy woodland ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: moonlit parchment & misty fern sage
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF64755E),

    // UI colors
    divider: const Color(0xFF2D4534),
    toolbarColor: surface,
    error: const Color(0xFFE87A72),
    success: accent,
    warning: primary,

    // Grid colors
    gridLine: const Color(0xFF283E2F),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30E2B95F),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Cormorant Garamond storybook headings + Lato clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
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
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.enchantedForest,
    flagship: buildEnchantedForestFlagshipConfig(),
  );
}

// ============================================================================
// ENCHANTED FOREST BACKGROUND — STATELESS ZERO-BLUR MOONLIT FAIRY GLADE
// ============================================================================

class EnchantedForestBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const EnchantedForestBackground({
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
        painter: _EnchantedForestPainter(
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

class _FireflySpec {
  final double nx;
  final double ny;
  final double size;
  final double phaseOffset;
  final int wanderCyclesX;
  final int wanderCyclesY;
  final int pulseCycles;
  final double wanderRadius;

  const _FireflySpec({
    required this.nx,
    required this.ny,
    required this.size,
    required this.phaseOffset,
    required this.wanderCyclesX,
    required this.wanderCyclesY,
    required this.pulseCycles,
    required this.wanderRadius,
  });
}

class _TreeSpec {
  final double nx;
  final double scale;
  final double darkness;

  const _TreeSpec(this.nx, this.scale, this.darkness);
}

class _LeafSpec {
  final double nx;
  final double phase;
  final double size;
  final int fallCycles;
  final int rotCycles;
  final int colorIndex;

  const _LeafSpec({
    required this.nx,
    required this.phase,
    required this.size,
    required this.fallCycles,
    required this.rotCycles,
    required this.colorIndex,
  });
}

class _MushroomSpec {
  final double nx;
  final double ny;
  final double size;
  final double glowPhase;
  final int colorIndex;

  const _MushroomSpec(this.nx, this.ny, this.size, this.glowPhase, this.colorIndex);
}

class _GrassTuftSpec {
  final double nx;
  final double ny;
  final double height;
  final double phase;
  final int colorIndex;

  const _GrassTuftSpec(this.nx, this.ny, this.height, this.phase, this.colorIndex);
}

class _FairySparkSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;

  const _FairySparkSpec(this.nx, this.phase, this.radius, this.swayAmp);
}

class _EnchantedForestPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _gold = Color(0xFFE2B95F);
  static const Color _goldBright = Color(0xFFFFE6A3);
  static const Color _forestDeep = Color(0xFF0B170E);
  static const Color _forestLight = Color(0xFF28462F);
  static const Color _mist = Color(0xFF8AA88E);
  static const Color _moonlight = Color(0xFFEAF2E4);
  static const Color _bark = Color(0xFF261D16);
  static const Color _stemCream = Color(0xFFE8E0D0);

  static const List<Color> _leafColors = [
    Color(0xFF3A5A32),
    Color(0xFF4A6C38),
    Color(0xFF5A7C42),
    Color(0xFF4A7354),
  ];

  static const List<Color> _mushroomColors = [
    Color(0xFF6BD9A6),
    Color(0xFFA2DF88),
    Color(0xFF56C9B0),
  ];

  static const List<_TreeSpec> _farTrees = [
    _TreeSpec(0.05, 0.60, 0.85),
    _TreeSpec(0.15, 0.74, 0.80),
    _TreeSpec(0.25, 0.56, 0.88),
    _TreeSpec(0.35, 0.70, 0.82),
    _TreeSpec(0.45, 0.52, 0.88),
    _TreeSpec(0.55, 0.64, 0.84),
    _TreeSpec(0.65, 0.72, 0.86),
    _TreeSpec(0.75, 0.58, 0.90),
    _TreeSpec(0.85, 0.68, 0.83),
    _TreeSpec(0.95, 0.62, 0.87),
  ];

  static const List<_TreeSpec> _midTrees = [
    _TreeSpec(0.00, 0.90, 0.60),
    _TreeSpec(0.12, 1.08, 0.55),
    _TreeSpec(0.30, 0.85, 0.65),
    _TreeSpec(0.50, 0.96, 0.58),
    _TreeSpec(0.70, 0.94, 0.62),
    _TreeSpec(0.88, 1.04, 0.57),
    _TreeSpec(1.00, 0.90, 0.63),
  ];

  static const List<_TreeSpec> _nearTrees = [
    _TreeSpec(-0.04, 1.38, 0.30),
    _TreeSpec(0.08, 1.24, 0.35),
    _TreeSpec(0.92, 1.28, 0.32),
    _TreeSpec(1.04, 1.34, 0.28),
  ];

  static final List<_FireflySpec> _fireflies = List.unmodifiable(
    List.generate(24, (i) {
      final rng = math.Random(101 + i * 123);
      return _FireflySpec(
        nx: rng.nextDouble(),
        ny: 0.18 + rng.nextDouble() * 0.66,
        size: 1.6 + rng.nextDouble() * 2.2,
        phaseOffset: rng.nextDouble() * _tau,
        wanderCyclesX: 1 + (i % 2),
        wanderCyclesY: 1 + ((i + 1) % 2),
        pulseCycles: 2 + (i % 3),
        wanderRadius: 14.0 + rng.nextDouble() * 22.0,
      );
    }),
  );

  static final List<_LeafSpec> _leaves = List.unmodifiable(
    List.generate(12, (i) {
      final rng = math.Random(202 + i * 456);
      return _LeafSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        size: 3.2 + rng.nextDouble() * 4.4,
        fallCycles: 1,
        rotCycles: (i.isEven ? 1 : -1) * (1 + (i % 2)),
        colorIndex: i % _leafColors.length,
      );
    }),
  );

  static final List<_MushroomSpec> _mushrooms = List.unmodifiable(
    List.generate(8, (i) {
      final rng = math.Random(303 + i * 789);
      return _MushroomSpec(
        0.08 + rng.nextDouble() * 0.84,
        0.87 + rng.nextDouble() * 0.09,
        8.0 + rng.nextDouble() * 10.0,
        rng.nextDouble() * _tau,
        i % _mushroomColors.length,
      );
    }),
  );

  static final List<_GrassTuftSpec> _grassTufts = List.unmodifiable(
    List.generate(28, (i) {
      final rng = math.Random(42 + i * 31);
      return _GrassTuftSpec(
        rng.nextDouble(),
        0.89 + rng.nextDouble() * 0.09,
        8.0 + rng.nextDouble() * 14.0,
        rng.nextDouble() * _tau,
        i % _leafColors.length,
      );
    }),
  );

  static final List<_FairySparkSpec> _sparks = List.unmodifiable(
    List.generate(16, (i) {
      final rng = math.Random(999 + i * 53);
      return _FairySparkSpec(
        rng.nextDouble(),
        rng.nextDouble(),
        1.2 + rng.nextDouble() * 1.6,
        8.0 + rng.nextDouble() * 12.0,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();

  _EnchantedForestPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animationEnabled ? animation.value : 0.25;
    final phase = _tau * t;

    _paintSkyAndMoon(canvas, size, phase);
    _paintMistBand(canvas, size, 0.34, 0.065, phase, 0.0);
    _paintTreeLayer(canvas, size, _farTrees, 0.42, phase);
    _paintMistBand(canvas, size, 0.56, 0.055, phase, 1.8);
    _paintTreeLayer(canvas, size, _midTrees, 0.65, phase);
    _paintMushrooms(canvas, size, phase);
    _paintGroundFoliage(canvas, size, phase);
    _paintTreeLayer(canvas, size, _nearTrees, 1.0, phase);
    _paintMistBand(canvas, size, 0.78, 0.045, phase, 3.6);
    _paintFireflies(canvas, size, phase);
    _paintFloatingLeaves(canvas, size, t, phase);
    _paintFairySparks(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintSkyAndMoon(Canvas canvas, Size size, double phase) {
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      const [
        Color(0xFF09140E),
        Color(0xFF0C1A10),
        Color(0xFF0F2014),
        Color(0xFF112216),
      ],
      const [0.0, 0.32, 0.70, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Zero-blur multi-stop radial moonlight glow + soft moon disc
    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(phase));
    final moonCenter = Offset(size.width * 0.76, size.height * 0.13);
    final haloR = (size.shortestSide * 0.32).clamp(90.0, 220.0) * scale;

    _fillPaint.shader = ui.Gradient.radial(
      moonCenter,
      haloR,
      [
        _moonlight.withValues(alpha: (0.16 * pulse * scale).clamp(0.0, 0.24)),
        _moonlight.withValues(alpha: (0.06 * pulse * scale).clamp(0.0, 0.10)),
        Colors.transparent,
      ],
      const [0.0, 0.35, 1.0],
    );
    canvas.drawCircle(moonCenter, haloR, _fillPaint);
    _fillPaint.shader = null;

    _fillPaint.color = _moonlight.withValues(alpha: (0.18 * pulse * scale).clamp(0.0, 0.26));
    canvas.drawCircle(moonCenter, 17.0 * scale, _fillPaint);
  }

  /// Zero-blur radial mist ribbons drifting gently on integer harmonics.
  void _paintMistBand(
    Canvas canvas,
    Size size,
    double yRatio,
    double baseAlpha,
    double phase,
    double offset,
  ) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    final drift = math.sin(phase + offset) * 24.0 * scale;
    final pulse = 0.78 + 0.22 * (0.5 + 0.5 * math.sin(phase + offset * 0.7));
    final alpha = (baseAlpha * pulse * scale).clamp(0.0, 0.11);
    final y = size.height * yRatio;

    void mistCloud(double cx, double cy, double r) {
      _fillPaint.shader = ui.Gradient.radial(
        Offset(cx, cy),
        r,
        [_mist.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(Offset(cx, cy), r, _fillPaint);
    }

    mistCloud(size.width * 0.28 + drift, y, size.width * 0.36);
    mistCloud(size.width * 0.72 - drift * 0.7, y + 18.0, size.width * 0.34);
    _fillPaint.shader = null;
  }

  void _paintTreeLayer(
    Canvas canvas,
    Size size,
    List<_TreeSpec> trees,
    double layerScale,
    double phase,
  ) {
    final scale = intensity.clamp(0.35, 1.3);
    for (final tree in trees) {
      final sway = math.sin(phase + tree.nx * 10.0) * 2.5 * scale * (1.0 - tree.darkness);
      _drawTree(
        canvas,
        Offset(tree.nx * size.width + sway, size.height),
        size.height * 0.48 * tree.scale * layerScale,
        tree.darkness,
      );
    }
  }

  void _drawTree(Canvas canvas, Offset base, double height, double darkness) {
    final trunkW = height * 0.08;
    final trunkH = height * 0.40;
    final trunkColor = Color.lerp(_bark, _forestDeep, darkness)!;

    _path
      ..reset()
      ..moveTo(base.dx - trunkW, base.dy)
      ..lineTo(base.dx - trunkW * 0.6, base.dy - trunkH)
      ..lineTo(base.dx + trunkW * 0.6, base.dy - trunkH)
      ..lineTo(base.dx + trunkW, base.dy)
      ..close();
    _fillPaint.color = trunkColor.withValues(alpha: (0.90 - darkness * 0.30).clamp(0.0, 1.0));
    canvas.drawPath(_path, _fillPaint);

    final canopyBase = base.dy - trunkH * 0.80;
    final canopyH = height * 0.70;

    for (var layer = 0; layer < 3; layer++) {
      final layerY = canopyBase - layer * canopyH * 0.25;
      final layerW = height * (0.40 - layer * 0.08);
      final layerH = canopyH * (0.40 - layer * 0.05);
      final canopyCol = Color.lerp(_forestLight, _forestDeep, (darkness + layer * 0.1).clamp(0.0, 1.0))!;

      _path
        ..reset()
        ..moveTo(base.dx, layerY - layerH)
        ..quadraticBezierTo(base.dx - layerW * 1.2, layerY - layerH * 0.3, base.dx - layerW, layerY)
        ..quadraticBezierTo(base.dx - layerW * 0.5, layerY + layerH * 0.1, base.dx, layerY)
        ..quadraticBezierTo(base.dx + layerW * 0.5, layerY + layerH * 0.1, base.dx + layerW, layerY)
        ..quadraticBezierTo(base.dx + layerW * 1.2, layerY - layerH * 0.3, base.dx, layerY - layerH)
        ..close();
      _fillPaint.color = canopyCol.withValues(alpha: (0.94 - darkness * 0.38).clamp(0.0, 1.0));
      canvas.drawPath(_path, _fillPaint);
    }
  }

  /// Bioluminescent spotted mushrooms with zero-blur radial ground halos.
  void _paintMushrooms(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    for (final m in _mushrooms) {
      final glow = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(phase * 2 + m.glowPhase));
      final x = m.nx * size.width;
      final y = m.ny * size.height;
      final ms = m.size * scale;
      final col = _mushroomColors[m.colorIndex];

      // Zero-blur bioluminescent radial halo
      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y - ms * 0.55),
        ms * 2.4,
        [
          col.withValues(alpha: (0.24 * glow * scale).clamp(0.0, 0.36)),
          Colors.transparent,
        ],
      );
      canvas.drawCircle(Offset(x, y - ms * 0.55), ms * 2.4, _fillPaint);
      _fillPaint.shader = null;

      // Stem
      _fillPaint.color = _stemCream.withValues(alpha: 0.58);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y - ms * 0.3), width: ms * 0.3, height: ms * 0.6),
          Radius.circular(ms * 0.1),
        ),
        _fillPaint,
      );

      // Glowing cap
      _path
        ..reset()
        ..moveTo(x - ms * 0.6, y - ms * 0.5)
        ..quadraticBezierTo(x - ms * 0.7, y - ms * 1.1, x, y - ms * 1.2)
        ..quadraticBezierTo(x + ms * 0.7, y - ms * 1.1, x + ms * 0.6, y - ms * 0.5)
        ..close();
      _fillPaint.color = col.withValues(alpha: (0.65 + glow * 0.25).clamp(0.0, 0.92));
      canvas.drawPath(_path, _fillPaint);

      // Cap spots
      _fillPaint.color = Colors.white.withValues(alpha: (0.45 * glow).clamp(0.0, 0.65));
      canvas.drawCircle(Offset(x - ms * 0.2, y - ms * 0.9), ms * 0.1, _fillPaint);
      canvas.drawCircle(Offset(x + ms * 0.15, y - ms * 0.85), ms * 0.08, _fillPaint);
    }
  }

  void _paintGroundFoliage(Canvas canvas, Size size, double phase) {
    final scale = intensity.clamp(0.35, 1.3);
    _fillPaint.shader = ui.Gradient.linear(
      Offset(0, size.height * 0.85),
      Offset(0, size.height),
      [
        Colors.transparent,
        _forestDeep.withValues(alpha: 0.55),
        _forestDeep.withValues(alpha: 0.85),
      ],
      const [0.0, 0.5, 1.0],
    );
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.85, size.width, size.height * 0.15), _fillPaint);
    _fillPaint.shader = null;

    _strokePaint.strokeWidth = 1.4 * scale;
    for (final g in _grassTufts) {
      final x = g.nx * size.width;
      final y = g.ny * size.height;
      final h = g.height * scale;
      final sway = math.sin(phase * 2 + g.phase) * 2.2 * scale;
      _strokePaint.color = _leafColors[g.colorIndex].withValues(alpha: 0.48);

      for (var blade = 0; blade < 3; blade++) {
        final bx = x + (blade - 1) * 3.0 * scale;
        final lean = (blade - 1) * 0.22 + sway * 0.08;
        _path
          ..reset()
          ..moveTo(bx, y)
          ..quadraticBezierTo(bx + lean * h, y - h * 0.6, bx + sway + lean * h * 1.4, y - h);
        canvas.drawPath(_path, _strokePaint);
      }
    }
  }

  /// Wandering golden fireflies using zero-blur multi-stop radial halos.
  void _paintFireflies(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);

    for (final f in _fireflies) {
      final wx = math.sin(phase * f.wanderCyclesX + f.phaseOffset) * f.wanderRadius * scale;
      final wy = math.cos(phase * f.wanderCyclesY + f.phaseOffset * 1.3) * f.wanderRadius * 0.6 * scale;
      final x = f.nx * size.width + wx;
      final y = f.ny * size.height + wy;

      final pulse = 0.5 + 0.5 * math.sin(phase * f.pulseCycles + f.phaseOffset);
      final glowInt = pulse * pulse;
      if (glowInt <= 0.20) continue;

      final adj = (glowInt - 0.20) / 0.80;
      final r = f.size * scale * (0.85 + adj * 0.45);
      final center = Offset(x, y);

      _fillPaint.shader = ui.Gradient.radial(
        center,
        r * 4.5,
        [
          _goldBright.withValues(alpha: (0.85 * adj * scale).clamp(0.0, 0.92)),
          _gold.withValues(alpha: (0.34 * adj * scale).clamp(0.0, 0.48)),
          Colors.transparent,
        ],
        const [0.0, 0.35, 1.0],
      );
      canvas.drawCircle(center, r * 4.5, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintFloatingLeaves(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 16.0;
    final travelY = size.height + margin * 2.0;

    for (final leaf in _leaves) {
      final life = (t * leaf.fallCycles + leaf.phase) % 1.0;
      final y = -margin + life * travelY;
      final x = leaf.nx * size.width + math.sin(phase * 2 + leaf.phase * _tau) * 26.0 * scale;
      final edgeFade = (life < 0.06
              ? life / 0.06
              : life > 0.92
                  ? (1.0 - life) / 0.08
                  : 1.0)
          .clamp(0.0, 1.0);
      final rot = phase * leaf.rotCycles + leaf.phase * _tau;
      final flutter = math.sin(phase * 3 + leaf.phase * _tau) * 0.28;
      final ls = leaf.size * scale;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      canvas.scale(1.0, 0.65 + flutter * 0.35);

      _path
        ..reset()
        ..moveTo(0, -ls)
        ..quadraticBezierTo(ls * 0.8, -ls * 0.3, 0, ls)
        ..quadraticBezierTo(-ls * 0.8, -ls * 0.3, 0, -ls)
        ..close();

      final col = _leafColors[leaf.colorIndex];
      _fillPaint.color = col.withValues(alpha: (0.58 * edgeFade * scale).clamp(0.0, 0.70));
      canvas.drawPath(_path, _fillPaint);
      canvas.restore();
    }
  }

  void _paintFairySparks(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 14.0;
    final travelY = size.height + margin * 2.0;

    for (final s in _sparks) {
      final life = (t + s.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final x = s.nx * size.width + math.sin(phase + s.phase * _tau) * s.swayAmp;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final twinkle = 0.5 + 0.5 * math.sin(phase * 3 + s.phase * _tau);
      if (twinkle < 0.45) continue;

      final alpha = ((twinkle - 0.45) / 0.55 * 0.45 * edgeFade * scale).clamp(0.0, 0.55);
      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y),
        s.radius * 2.6,
        [_goldBright.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(Offset(x, y), s.radius * 2.6, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.80,
      [
        Colors.transparent,
        _forestDeep.withValues(alpha: (0.38 * intensity).clamp(0.0, 0.52)),
        _forestDeep.withValues(alpha: (0.82 * intensity).clamp(0.0, 0.92)),
      ],
      const [0.40, 0.75, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _EnchantedForestPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
