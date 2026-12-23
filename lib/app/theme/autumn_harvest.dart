import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/autumn_harvest_flagship.dart';
import 'theme.dart';

// ============================================================================
// AUTUMN HARVEST THEME BUILDER — GOLDEN ORCHARD & SPICED MAPLE
// ============================================================================

AppTheme buildAutumnHarvestTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.playfairDisplayTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.nunitoTextTheme);

  // Spiced Maple Rust (~6.25:1 on surface, ~5.21:1 on surfaceVariant)
  // + Deep Harvest Ochre (~6.8:1 on surface, ~5.7:1 on surfaceVariant).
  const primary = Color(0xFFA63B12);
  const primaryVariant = Color(0xFF872E0C);
  const accent = Color(0xFF824C0A);
  const background = Color(0xFFFCF6EC);
  const surface = Color(0xFFFFFBF4);
  const surfaceVariant = Color(0xFFF3E5D0);
  const textPrimary = Color(0xFF362018);
  const textSecondary = Color(0xFF614336);

  return AppTheme(
    type: ThemeType.autumnHarvest,
    isDark: false,

    // Primary: spiced maple rust
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: deep harvest ochre
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: sunlit linen & oat parchment ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: roasted espresso bark & warm chestnut wood
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF9E8677),

    // UI colors
    divider: const Color(0xFFDECAB0),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFB71C1C),
    success: const Color(0xFF2E6B30),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFFE5D4BE),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2EA63B12),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Playfair Display editorial headings + Nunito clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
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
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.autumnHarvest,
    flagship: buildAutumnHarvestFlagshipConfig(),
  );
}

// ============================================================================
// AUTUMN HARVEST BACKGROUND — STATELESS ZERO-BLUR GOLDEN ORCHARD
// ============================================================================

class AutumnHarvestBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const AutumnHarvestBackground({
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
      duration: ThemeType.autumnHarvest.animationDuration,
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

    final scene = useMemoized(_AutumnSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _AutumnHarvestPainter(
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

class _FallingLeafSpec {
  final double x0;
  final double y0;
  final int fallCycles;
  final int windCycles;
  final int swayCycles;
  final double swayAmp;
  final double size;
  final double phase;
  final int colorIndex;
  final bool isMaple;

  const _FallingLeafSpec({
    required this.x0,
    required this.y0,
    required this.fallCycles,
    required this.windCycles,
    required this.swayCycles,
    required this.swayAmp,
    required this.size,
    required this.phase,
    required this.colorIndex,
    required this.isMaple,
  });
}

class _PollenMoteSpec {
  final double x0;
  final double y0;
  final double radius;
  final int driftCycles;
  final int twinkleCycles;
  final double phase;

  const _PollenMoteSpec({
    required this.x0,
    required this.y0,
    required this.radius,
    required this.driftCycles,
    required this.twinkleCycles,
    required this.phase,
  });
}

class _BoughLeafSpec {
  final double u;
  final double offsetAngle;
  final double size;
  final int colorIndex;
  final double phase;

  const _BoughLeafSpec({
    required this.u,
    required this.offsetAngle,
    required this.size,
    required this.colorIndex,
    required this.phase,
  });
}

class _AutumnSceneData {
  final List<_FallingLeafSpec> leaves;
  final List<_PollenMoteSpec> motes;
  final List<_BoughLeafSpec> leftBoughLeaves;
  final List<_BoughLeafSpec> rightBoughLeaves;

  const _AutumnSceneData({
    required this.leaves,
    required this.motes,
    required this.leftBoughLeaves,
    required this.rightBoughLeaves,
  });

  factory _AutumnSceneData.generate() {
    final rng = math.Random(101924);

    final leaves = List<_FallingLeafSpec>.generate(26, (i) {
      return _FallingLeafSpec(
        x0: rng.nextDouble(),
        y0: rng.nextDouble(),
        fallCycles: 1 + rng.nextInt(3),
        windCycles: 1,
        swayCycles: 2 + rng.nextInt(2),
        swayAmp: 0.022 + rng.nextDouble() * 0.032,
        size: 5.5 + rng.nextDouble() * 5.5,
        phase: rng.nextDouble() * math.pi * 2.0,
        colorIndex: i % 4,
        isMaple: i % 3 != 0,
      );
    });

    final motes = List<_PollenMoteSpec>.generate(22, (_) {
      return _PollenMoteSpec(
        x0: rng.nextDouble(),
        y0: 0.06 + rng.nextDouble() * 0.74,
        radius: 1.2 + rng.nextDouble() * 1.6,
        driftCycles: 1 + rng.nextInt(2),
        twinkleCycles: 2 + rng.nextInt(3),
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    List<_BoughLeafSpec> buildBough(int count) => List<_BoughLeafSpec>.generate(count, (i) {
          return _BoughLeafSpec(
            u: 0.16 + (i / count) * 0.80,
            offsetAngle: (i.isEven ? -0.6 : 0.6) + (rng.nextDouble() - 0.5) * 0.4,
            size: 6.0 + rng.nextDouble() * 4.5,
            colorIndex: i % 4,
            phase: rng.nextDouble() * math.pi * 2.0,
          );
        });

    return _AutumnSceneData(
      leaves: leaves,
      motes: motes,
      leftBoughLeaves: buildBough(9),
      rightBoughLeaves: buildBough(8),
    );
  }
}

class _AutumnHarvestPainter extends CustomPainter {
  final Animation<double> progress;
  final _AutumnSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFFFFFBF4);
  static const Color _skyMid = Color(0xFFFCF2DF);
  static const Color _skyLow = Color(0xFFF4DFC0);
  static const Color _sunWarm = Color(0xFFF3B74B);
  static const Color _sunCore = Color(0xFFFFE5A6);
  static const Color _hillFar = Color(0xFFE7C59B);
  static const Color _hillNear = Color(0xFFDBA977);
  static const Color _boughWood = Color(0xFF7B4E35);
  static const Color _vignetteEdge = Color(0xFFD6B48C);

  static const List<Color> _foliagePalette = [
    Color(0xFFB83B1D), // Crimson maple
    Color(0xFFD9681F), // Spiced pumpkin orange
    Color(0xFFDC9320), // Honey harvest gold
    Color(0xFF667D3C), // Orchard olive sage
  ];

  _AutumnHarvestPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.value;
    final alphaScale = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintSkyAndSunbeams(canvas, size, t, alphaScale);
    _paintOrchardHills(canvas, size, alphaScale);
    _paintCornerBoughs(canvas, size, t, alphaScale);
    _paintFallingLeaves(canvas, size, t, alphaScale);
    _paintSunbeamMotes(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintSkyAndSunbeams(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyMid, _skyLow],
          const [0.0, 0.56, 1.0],
        ),
    );

    // Zero-blur warm afternoon harvest sun halo
    final sunCenter = Offset(size.width * 0.80, size.height * 0.18);
    final pulse = 0.96 + 0.04 * math.sin(_twoPi * 2.0 * t);
    final haloRadius = (size.shortestSide * 0.34).clamp(64.0, 260.0) * pulse;

    canvas.drawCircle(
      sunCenter,
      haloRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter,
          haloRadius,
          [
            _sunCore.withValues(alpha: (0.42 * alphaScale).clamp(0.0, 0.62)),
            _sunWarm.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.28)),
            _sunWarm.withValues(alpha: 0.0),
          ],
          const [0.0, 0.44, 1.0],
        ),
    );

    // Three gentle zero-blur diagonal autumn sunbeams
    for (var i = 0; i < 3; i++) {
      final sway = math.sin(_twoPi * t + i * 2.1) * 0.025;
      final topStart = (0.58 + i * 0.14 + sway) * size.width;
      final topEnd = topStart + size.width * (0.09 + i * 0.015);
      final botStart = topStart - size.width * 0.34;
      final botEnd = topEnd - size.width * 0.26;

      final beam = Path()
        ..moveTo(topStart, 0)
        ..lineTo(topEnd, 0)
        ..lineTo(botEnd, size.height * 0.88)
        ..lineTo(botStart, size.height * 0.88)
        ..close();

      canvas.drawPath(
        beam,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset((topStart + topEnd) * 0.5, 0),
            Offset((botStart + botEnd) * 0.5, size.height * 0.88),
            [
              _sunWarm.withValues(alpha: (0.08 * alphaScale).clamp(0.0, 0.14)),
              _sunWarm.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintOrchardHills(Canvas canvas, Size size, double alphaScale) {
    final w = size.width;
    final h = size.height;

    // Far sunlit hill ridge
    final farHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.28, h * 0.71, w * 0.56, h * 0.79)
      ..quadraticBezierTo(w * 0.80, h * 0.85, w, h * 0.75)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      farHill,
      Paint()..color = _hillFar.withValues(alpha: (0.36 * alphaScale).clamp(0.0, 0.52)),
    );

    // Near warm orchard slope
    final nearHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.32, h * 0.82, w * 0.62, h * 0.89)
      ..quadraticBezierTo(w * 0.84, h * 0.94, w, h * 0.85)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      nearHill,
      Paint()..color = _hillNear.withValues(alpha: (0.30 * alphaScale).clamp(0.0, 0.44)),
    );
  }

  void _paintCornerBoughs(Canvas canvas, Size size, double t, double alphaScale) {
    final swayL = math.sin(_twoPi * t) * 4.5;
    final swayR = math.cos(_twoPi * t + 1.1) * 4.0;
    final span = (size.shortestSide * 0.26).clamp(32.0, 175.0);

    final woodPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = _boughWood.withValues(alpha: (0.28 * alphaScale).clamp(0.0, 0.42));

    // Left bough
    final leftStart = Offset(-6, size.height * 0.08);
    final leftCtrl = Offset(span * 0.52, size.height * 0.14 + swayL * 0.5);
    final leftEnd = Offset(span, size.height * 0.06 + swayL);
    final leftPath = Path()
      ..moveTo(leftStart.dx, leftStart.dy)
      ..quadraticBezierTo(leftCtrl.dx, leftCtrl.dy, leftEnd.dx, leftEnd.dy);
    canvas.drawPath(leftPath, woodPaint);

    // Right bough
    final rightStart = Offset(size.width + 6, size.height * 0.11);
    final rightCtrl = Offset(size.width - span * 0.50, size.height * 0.17 + swayR * 0.5);
    final rightEnd = Offset(size.width - span * 0.92, size.height * 0.09 + swayR);
    final rightPath = Path()
      ..moveTo(rightStart.dx, rightStart.dy)
      ..quadraticBezierTo(rightCtrl.dx, rightCtrl.dy, rightEnd.dx, rightEnd.dy);
    canvas.drawPath(rightPath, woodPaint);

    final leafPaint = Paint()..style = PaintingStyle.fill;

    void paintLeavesOnQuad(
      Offset p0,
      Offset p1,
      Offset p2,
      List<_BoughLeafSpec> leaves,
    ) {
      for (final leaf in leaves) {
        final u = leaf.u;
        final inv = 1.0 - u;
        final px = inv * inv * p0.dx + 2 * inv * u * p1.dx + u * u * p2.dx;
        final py = inv * inv * p0.dy + 2 * inv * u * p1.dy + u * u * p2.dy;
        final flutter = math.sin(_twoPi * 2.0 * t + leaf.phase) * 0.16;

        leafPaint.color = _foliagePalette[leaf.colorIndex].withValues(
          alpha: (0.28 * alphaScale).clamp(0.0, 0.44),
        );
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(leaf.offsetAngle + flutter);
        _drawOvalLeaf(canvas, leaf.size, leafPaint);
        canvas.restore();
      }
    }

    paintLeavesOnQuad(leftStart, leftCtrl, leftEnd, scene.leftBoughLeaves);
    paintLeavesOnQuad(rightStart, rightCtrl, rightEnd, scene.rightBoughLeaves);
  }

  void _paintFallingLeaves(Canvas canvas, Size size, double t, double alphaScale) {
    final leafPaint = Paint()..style = PaintingStyle.fill;

    for (final leaf in scene.leaves) {
      final yNorm = (leaf.y0 + t * leaf.fallCycles) % 1.0;
      final xRaw = (leaf.x0 + t * leaf.windCycles) % 1.0;
      final sway = math.sin(_twoPi * leaf.swayCycles * t + leaf.phase) * leaf.swayAmp;

      final x = (-0.05 + ((xRaw + sway) % 1.0 + 1.0) % 1.0 * 1.10) * size.width;
      final y = (-0.06 + yNorm * 1.12) * size.height;

      final edgeFade = math.sin(yNorm * math.pi).clamp(0.0, 1.0);
      final alpha = (0.34 * edgeFade * alphaScale).clamp(0.0, 0.50);
      if (alpha < 0.02) continue;

      leafPaint.color = _foliagePalette[leaf.colorIndex].withValues(alpha: alpha);
      final tumble = _twoPi * leaf.fallCycles * t + leaf.phase;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tumble);
      if (leaf.isMaple) {
        _drawMapleLeaf(canvas, leaf.size, leafPaint);
      } else {
        _drawOvalLeaf(canvas, leaf.size, leafPaint);
      }
      canvas.restore();
    }
  }

  void _drawMapleLeaf(Canvas canvas, double s, Paint paint) {
    final path = Path()
      ..moveTo(0, -s)
      ..lineTo(s * 0.30, -s * 0.38)
      ..lineTo(s * 0.90, -s * 0.44)
      ..lineTo(s * 0.52, s * 0.08)
      ..lineTo(s * 0.74, s * 0.52)
      ..lineTo(s * 0.18, s * 0.40)
      ..lineTo(0, s * 0.72)
      ..lineTo(-s * 0.18, s * 0.40)
      ..lineTo(-s * 0.74, s * 0.52)
      ..lineTo(-s * 0.52, s * 0.08)
      ..lineTo(-s * 0.90, -s * 0.44)
      ..lineTo(-s * 0.30, -s * 0.38)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawOvalLeaf(Canvas canvas, double s, Paint paint) {
    final path = Path()
      ..moveTo(0, -s)
      ..quadraticBezierTo(s * 0.72, -s * 0.25, 0, s)
      ..quadraticBezierTo(-s * 0.72, -s * 0.25, 0, -s)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _paintSunbeamMotes(Canvas canvas, Size size, double t, double alphaScale) {
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in scene.motes) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * m.twinkleCycles * t + m.phase));
      final dx = math.sin(_twoPi * m.driftCycles * t + m.phase) * 14.0;
      final dy = math.cos(_twoPi * m.driftCycles * t + m.phase) * 10.0;
      final pos = Offset(m.x0 * size.width + dx, m.y0 * size.height + dy);

      motePaint.color = _sunWarm.withValues(alpha: (0.28 * twinkle * alphaScale).clamp(0.0, 0.45));
      canvas.drawCircle(pos, m.radius, motePaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.48),
          size.longestSide * 0.88,
          [
            Colors.transparent,
            _vignetteEdge.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.24)),
          ],
          const [0.64, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _AutumnHarvestPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
