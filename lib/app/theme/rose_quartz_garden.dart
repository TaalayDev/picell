import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/rose_quartz_garden_flagship.dart';
import 'theme.dart';

// ============================================================================
// ROSE QUARTZ GARDEN THEME BUILDER — CONSERVATORY & BOTANICAL CRYSTAL SANCTUARY
// ============================================================================

AppTheme buildRoseQuartzGardenTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.cormorantGaramondTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.montserratTextTheme);

  // Deep Damask Rose-Garnet (~6.9:1 on onPrimary/surface, ~5.9:1 on surfaceVariant)
  // + Botanical Eucalyptus-Sage (~6.2:1 on onAccent/surface, ~5.3:1 on surfaceVariant).
  const primary = Color(0xFF9E2D56);
  const primaryVariant = Color(0xFF7D2042);
  const accent = Color(0xFF1F6B56);
  const background = Color(0xFFFCF4F6);
  const surface = Color(0xFFFFFBFC);
  const surfaceVariant = Color(0xFFF6E5EA);
  const textPrimary = Color(0xFF361C26);
  const textSecondary = Color(0xFF6B4251);

  return AppTheme(
    type: ThemeType.roseQuartzGarden,
    isDark: false,

    // Primary: deep damask rose-garnet
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: botanical eucalyptus-sage
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: rose-quartz porcelain ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep rosewood plum & dusty rose-taupe
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFFA6828F),

    // UI colors
    divider: const Color(0xFFE4C2CD),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFB5243A),
    success: accent,
    warning: const Color(0xFF945208),

    // Grid colors
    gridLine: const Color(0xFFEED3DC),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B9E2D56),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Cormorant Garamond botanical serif headings + Montserrat crisp body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.45,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.25,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.roseQuartzGarden,
    flagship: buildRoseQuartzGardenFlagshipConfig(),
  );
}

// ============================================================================
// ROSE QUARTZ GARDEN BACKGROUND — STATELESS ZERO-BLUR CRYSTAL SANCTUARY CANVAS
// ============================================================================

class RoseQuartzGardenBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const RoseQuartzGardenBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = enableAnimation && !reducedMotion;

    final controller = useAnimationController(
      duration: ThemeType.roseQuartzGarden.animationDuration,
      initialValue: 0.25,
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

    return RepaintBoundary(
      child: CustomPaint(
        painter: _RoseQuartzGardenPainter(
          animation: controller,
          intensity: intensity.clamp(0.0, 2.0),
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
        ),
        size: Size.infinite,
        isComplex: true,
        willChange: shouldAnimate,
      ),
    );
  }
}

class _PetalSpec {
  final double x;
  final double startY;
  final double size;
  final double swayAmp;
  final double phase;
  final double baseAngle;
  final bool lightTint;

  const _PetalSpec({
    required this.x,
    required this.startY,
    required this.size,
    required this.swayAmp,
    required this.phase,
    required this.baseAngle,
    required this.lightTint,
  });
}

class _QuartzGlintSpec {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final int cycles;

  const _QuartzGlintSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.cycles,
  });
}

class _RoseQuartzGardenPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _RoseQuartzGardenPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 10 calm drifting rose petals on exact 1-cycle continuous wrap
  static const _petals = <_PetalSpec>[
    _PetalSpec(x: 0.11, startY: 0.14, size: 6.0, swayAmp: 14, phase: 0.3, baseAngle: 0.4, lightTint: true),
    _PetalSpec(x: 0.22, startY: 0.58, size: 5.0, swayAmp: 11, phase: 1.5, baseAngle: 1.1, lightTint: false),
    _PetalSpec(x: 0.33, startY: 0.82, size: 6.4, swayAmp: 15, phase: 2.7, baseAngle: 2.0, lightTint: true),
    _PetalSpec(x: 0.44, startY: 0.30, size: 4.8, swayAmp: 10, phase: 3.9, baseAngle: 0.7, lightTint: false),
    _PetalSpec(x: 0.55, startY: 0.69, size: 5.8, swayAmp: 13, phase: 5.1, baseAngle: 1.6, lightTint: true),
    _PetalSpec(x: 0.66, startY: 0.19, size: 5.2, swayAmp: 12, phase: 0.9, baseAngle: 2.5, lightTint: false),
    _PetalSpec(x: 0.76, startY: 0.50, size: 6.2, swayAmp: 14, phase: 2.1, baseAngle: 0.3, lightTint: true),
    _PetalSpec(x: 0.85, startY: 0.88, size: 5.0, swayAmp: 11, phase: 3.4, baseAngle: 1.4, lightTint: false),
    _PetalSpec(x: 0.92, startY: 0.38, size: 5.6, swayAmp: 12, phase: 4.6, baseAngle: 2.2, lightTint: true),
    _PetalSpec(x: 0.28, startY: 0.42, size: 4.6, swayAmp: 10, phase: 5.7, baseAngle: 0.9, lightTint: true),
  ];

  // 14 subtle 4-point rose-quartz starlight glints
  static const _glints = <_QuartzGlintSpec>[
    _QuartzGlintSpec(x: 0.09, y: 0.24, radius: 2.5, phase: 0.4, cycles: 1),
    _QuartzGlintSpec(x: 0.16, y: 0.68, radius: 3.0, phase: 1.3, cycles: 2),
    _QuartzGlintSpec(x: 0.25, y: 0.18, radius: 2.2, phase: 2.4, cycles: 1),
    _QuartzGlintSpec(x: 0.34, y: 0.46, radius: 2.6, phase: 3.6, cycles: 2),
    _QuartzGlintSpec(x: 0.43, y: 0.22, radius: 2.0, phase: 4.7, cycles: 1),
    _QuartzGlintSpec(x: 0.52, y: 0.36, radius: 2.8, phase: 0.8, cycles: 2),
    _QuartzGlintSpec(x: 0.61, y: 0.16, radius: 2.3, phase: 1.9, cycles: 1),
    _QuartzGlintSpec(x: 0.70, y: 0.54, radius: 2.5, phase: 3.1, cycles: 2),
    _QuartzGlintSpec(x: 0.78, y: 0.28, radius: 3.1, phase: 4.2, cycles: 1),
    _QuartzGlintSpec(x: 0.86, y: 0.64, radius: 2.9, phase: 5.3, cycles: 2),
    _QuartzGlintSpec(x: 0.91, y: 0.22, radius: 2.2, phase: 1.1, cycles: 1),
    _QuartzGlintSpec(x: 0.19, y: 0.80, radius: 2.7, phase: 2.7, cycles: 2),
    _QuartzGlintSpec(x: 0.49, y: 0.74, radius: 2.1, phase: 3.9, cycles: 1),
    _QuartzGlintSpec(x: 0.82, y: 0.79, radius: 2.8, phase: 5.0, cycles: 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintDawnSkyAndArch(canvas, size, scale, compact);
    _paintGardenTerrace(canvas, size, scale);
    _paintCrystalSanctuaryClusters(canvas, size, theta, scale, compact);

    if (scale > 0.05) {
      if (!compact) {
        _paintDriftingPetals(canvas, size, t, theta, scale);
      }
      _paintQuartzGlints(canvas, size, theta, scale, compact);
    }
  }

  void _paintDawnSkyAndArch(
    Canvas canvas,
    Size size,
    double scale,
    bool compact,
  ) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFDF5F7),
            Color(0xFFFAEAEE),
            Color(0xFFF6DFE7),
            Color(0xFFF9EDF1),
          ],
          stops: [0.0, 0.38, 0.74, 1.0],
        ).createShader(rect),
    );

    // Warm sunlit conservatory glow in upper right
    final sunCenter = Offset(size.width * 0.80, size.height * 0.18);
    final haloR = size.longestSide * 0.42;
    canvas.drawCircle(
      sunCenter,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBF2).withValues(alpha: (0.72 * scale).clamp(0.0, 0.84)),
            const Color(0xFFFBDCE6).withValues(alpha: (0.24 * scale).clamp(0.0, 0.34)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.44, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: haloR)),
    );

    // Subtle botanical glasshouse conservatory arch vault
    if (!compact) {
      final archPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = primaryColor.withValues(alpha: (0.11 * scale).clamp(0.0, 0.16));
      final archRect = Rect.fromLTWH(size.width * 0.06, -size.height * 0.18, size.width * 0.88, size.height * 0.64);
      canvas.drawArc(archRect, 0.15, math.pi - 0.30, false, archPaint);
      final innerArch = archRect.deflate(14);
      canvas.drawArc(innerArch, 0.18, math.pi - 0.36, false, archPaint..strokeWidth = 0.75);
    }
  }

  void _paintGardenTerrace(Canvas canvas, Size size, double scale) {
    final w = size.width;
    final h = size.height;

    // Soft distant pastel terrace hill
    final farTerrace = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.28, h * 0.78, w * 0.56, h * 0.85)
      ..quadraticBezierTo(w * 0.82, h * 0.90, w, h * 0.82)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      farTerrace,
      Paint()..color = const Color(0xFFF0D1DC).withValues(alpha: (0.62 * scale).clamp(0.0, 0.76)),
    );

    // Foreground quartz mist bed
    final foreBed = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.35, h * 0.87, w * 0.66, h * 0.92)
      ..quadraticBezierTo(w * 0.86, h * 0.94, w, h * 0.88)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      foreBed,
      Paint()..color = const Color(0xFFE9C2D0).withValues(alpha: (0.56 * scale).clamp(0.0, 0.70)),
    );
  }

  void _paintCrystalSanctuaryClusters(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final baseUnit = (size.shortestSide * (compact ? 0.14 : 0.18)).clamp(22.0, 128.0);
    final shimmer = 0.88 + 0.12 * math.sin(theta);

    // Left crystal cluster + eucalyptus sprigs
    _drawEucalyptusSprig(
      canvas,
      Offset(w * 0.16, h * 0.92),
      baseUnit * 0.95,
      0.42 + math.sin(theta) * 0.025,
      scale,
      flip: false,
    );
    _drawCrystalCluster(
      canvas,
      Offset(w * 0.12, h * 0.93),
      baseUnit,
      shimmer * scale,
      mirror: false,
    );

    // Right crystal cluster + eucalyptus sprigs
    _drawEucalyptusSprig(
      canvas,
      Offset(w * 0.84, h * 0.93),
      baseUnit * 0.92,
      -0.46 + math.cos(theta) * 0.025,
      scale,
      flip: true,
    );
    _drawCrystalCluster(
      canvas,
      Offset(w * 0.88, h * 0.94),
      baseUnit * 0.92,
      shimmer * scale,
      mirror: true,
    );
  }

  void _drawEucalyptusSprig(
    Canvas canvas,
    Offset base,
    double len,
    double angle,
    double scale, {
    required bool flip,
  }) {
    final dir = flip ? -1.0 : 1.0;
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = accentColor.withValues(alpha: (0.28 * scale).clamp(0.0, 0.42));
    final stem = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(dir * len * 0.14, -len * 0.52, dir * len * 0.04, -len);
    canvas.drawPath(stem, stemPaint);

    final leafPaint = Paint()
      ..color = const Color(0xFF7CB8A3).withValues(alpha: (0.42 * scale).clamp(0.0, 0.56));
    for (var i = 1; i <= 4; i++) {
      final frac = i / 4.6;
      final ly = -len * frac;
      final lx = dir * len * 0.08 * math.sin(frac * math.pi);
      final leafR = len * (0.14 - frac * 0.04);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx - leafR * 0.85, ly), width: leafR * 1.4, height: leafR * 0.9),
        leafPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx + leafR * 0.85, ly - leafR * 0.35), width: leafR * 1.4, height: leafR * 0.9),
        leafPaint,
      );
    }

    canvas.restore();
  }

  void _drawCrystalCluster(
    Canvas canvas,
    Offset base,
    double unit,
    double alphaMul, {
    required bool mirror,
  }) {
    final dir = mirror ? -1.0 : 1.0;
    // Back secondary spire, tall central spire, front tilted spire
    _drawQuartzSpire(
      canvas,
      Offset(base.dx - dir * unit * 0.34, base.dy),
      width: unit * 0.30,
      height: unit * 0.92,
      angle: -dir * 0.26,
      alphaMul: alphaMul * 0.82,
    );
    _drawQuartzSpire(
      canvas,
      base,
      width: unit * 0.38,
      height: unit * 1.28,
      angle: dir * 0.08,
      alphaMul: alphaMul,
    );
    _drawQuartzSpire(
      canvas,
      Offset(base.dx + dir * unit * 0.32, base.dy + 4),
      width: unit * 0.28,
      height: unit * 0.78,
      angle: dir * 0.32,
      alphaMul: alphaMul * 0.88,
    );
  }

  void _drawQuartzSpire(
    Canvas canvas,
    Offset base, {
    required double width,
    required double height,
    required double angle,
    required double alphaMul,
  }) {
    final a = alphaMul.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final halfW = width * 0.5;
    final shoulderY = -height * 0.74;

    // Left shaded crystal facet
    final leftFacet = Path()
      ..moveTo(0, -height)
      ..lineTo(-halfW, shoulderY)
      ..lineTo(-halfW * 0.85, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      leftFacet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFDF1F4).withValues(alpha: 0.78 * a),
            const Color(0xFFF0B2C5).withValues(alpha: 0.66 * a),
            const Color(0xFFDF8CA8).withValues(alpha: 0.56 * a),
          ],
        ).createShader(Rect.fromLTWH(-halfW, -height, width, height)),
    );

    // Right luminous sunlit facet
    final rightFacet = Path()
      ..moveTo(0, -height)
      ..lineTo(halfW, shoulderY)
      ..lineTo(halfW * 0.85, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.86 * a),
            const Color(0xFFFAD7E2).withValues(alpha: 0.70 * a),
            const Color(0xFFECA8BE).withValues(alpha: 0.56 * a),
          ],
        ).createShader(Rect.fromLTWH(-halfW, -height, width, height)),
    );

    // Crisp outer rim & central specular ridge
    final outline = Path()
      ..moveTo(0, -height)
      ..lineTo(halfW, shoulderY)
      ..lineTo(halfW * 0.85, 0)
      ..lineTo(-halfW * 0.85, 0)
      ..lineTo(-halfW, shoulderY)
      ..close();
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = Colors.white.withValues(alpha: 0.68 * a),
    );
    canvas.drawLine(
      Offset(0, -height),
      Offset.zero,
      Paint()
        ..strokeWidth = 0.95
        ..color = Colors.white.withValues(alpha: 0.74 * a),
    );

    canvas.restore();
  }

  void _paintDriftingPetals(
    Canvas canvas,
    Size size,
    double t,
    double theta,
    double scale,
  ) {
    for (final p in _petals) {
      // Exact 1-cycle continuous downward drift
      final yFrac = (p.startY + t) % 1.0;
      final edgeFade = math.sin(yFrac * math.pi).clamp(0.0, 1.0);
      final alpha = (0.56 * edgeFade * scale).clamp(0.0, 0.68);
      if (alpha < 0.01) continue;

      final cx = size.width * p.x + math.sin(theta * 2.0 + p.phase) * p.swayAmp;
      final cy = size.height * yFrac;
      final rot = p.baseAngle + math.sin(theta + p.phase) * 0.55;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);

      final path = Path()
        ..moveTo(0, -p.size)
        ..quadraticBezierTo(p.size * 0.82, -p.size * 0.25, 0, p.size)
        ..quadraticBezierTo(-p.size * 0.82, -p.size * 0.25, 0, -p.size)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = (p.lightTint ? const Color(0xFFF6B3C7) : const Color(0xFFE789A8))
              .withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  void _paintQuartzGlints(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _glints.take(6) : _glints;
    for (final g in list) {
      final pulse = 0.38 + 0.62 * (0.5 + 0.5 * math.sin(theta * g.cycles + g.phase));
      final cx = size.width * g.x;
      final cy = size.height * g.y;
      final r = g.radius * (0.85 + 0.25 * pulse);
      final alpha = (0.48 * pulse * scale).clamp(0.0, 0.68);

      final star = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * 0.34, cy - r * 0.34)
        ..lineTo(cx + r, cy)
        ..lineTo(cx + r * 0.34, cy + r * 0.34)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * 0.34, cy + r * 0.34)
        ..lineTo(cx - r, cy)
        ..lineTo(cx - r * 0.34, cy - r * 0.34)
        ..close();
      canvas.drawPath(
        star,
        Paint()..color = Color.lerp(Colors.white, primaryColor, 0.32)!.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoseQuartzGardenPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
