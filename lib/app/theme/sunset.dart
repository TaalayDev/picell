import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/sunset_flagship.dart';
import 'theme.dart';

// ============================================================================
// SUNSET THEME BUILDER — PAINTED DESERT MESA & ALPENGLOW DUSK
// ============================================================================

AppTheme buildSunsetTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.bricolageGrotesqueTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.dmSansTextTheme);

  // Alpenglow Vermilion-Crimson (~5.8:1 on onPrimary/surface, ~4.85:1 on surfaceVariant)
  // + Twilight Mulberry-Plum (~9.2:1 on onAccent/surface, ~7.7:1 on surfaceVariant).
  const primary = Color(0xFFB83227);
  const primaryVariant = Color(0xFF96231A);
  const accent = Color(0xFF6F2873);
  const background = Color(0xFFFFF4F0);
  const surface = Color(0xFFFFFBFA);
  const surfaceVariant = Color(0xFFFBE4DC);
  const textPrimary = Color(0xFF361926);
  const textSecondary = Color(0xFF6B3E4E);

  return AppTheme(
    type: ThemeType.sunset,
    isDark: false,

    // Primary: alpenglow vermilion-crimson
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: twilight mulberry-plum
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: alpenglow blush alabaster ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep dusk plum-umber & mauve canyon clay
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFFA67E8B),

    // UI colors
    divider: const Color(0xFFEAC2B8),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFB31B34),
    success: const Color(0xFF1D6A46),
    warning: const Color(0xFF945106),

    // Grid colors
    gridLine: const Color(0xFFF2D2C9),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2BB83227),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Bricolage Grotesque editorial headings + DM Sans crisp body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.25,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.25,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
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
    geometry: AppThemeGeometry.sunset,
    flagship: buildSunsetFlagshipConfig(),
  );
}

// ============================================================================
// SUNSET BACKGROUND — STATELESS ZERO-BLUR PAINTED DESERT MESA & DUSK CANVAS
// ============================================================================

class SunsetBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const SunsetBackground({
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
      duration: ThemeType.sunset.animationDuration,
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
        painter: _SunsetPainter(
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

class _DustMoteSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int cycles;

  const _DustMoteSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.cycles,
  });
}

class _SunsetPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _SunsetPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 12 subtle early-evening stars emerging in the upper lilac zenith
  static const _zenithStars = [
    (0.09, 0.08, 1.3, 0.3, 1),
    (0.18, 0.14, 1.0, 1.5, 2),
    (0.27, 0.07, 1.4, 2.7, 1),
    (0.38, 0.12, 1.1, 3.9, 2),
    (0.49, 0.06, 1.3, 0.8, 1),
    (0.60, 0.13, 1.0, 2.0, 2),
    (0.71, 0.08, 1.5, 3.3, 1),
    (0.82, 0.15, 1.1, 4.5, 2),
    (0.91, 0.09, 1.3, 5.4, 1),
    (0.14, 0.22, 0.9, 1.9, 2),
    (0.65, 0.21, 1.0, 4.1, 1),
    (0.86, 0.24, 1.1, 2.4, 2),
  ];

  // 10 warm drifting sunset dust sparkles
  static const _dustMotes = <_DustMoteSpec>[
    _DustMoteSpec(x: 0.14, y: 0.56, radius: 1.8, driftX: 5, driftY: 4, phase: 0.4, cycles: 1),
    _DustMoteSpec(x: 0.24, y: 0.48, radius: 1.5, driftX: 4, driftY: 5, phase: 1.5, cycles: 2),
    _DustMoteSpec(x: 0.35, y: 0.61, radius: 1.7, driftX: 5, driftY: 4, phase: 2.6, cycles: 1),
    _DustMoteSpec(x: 0.44, y: 0.44, radius: 1.4, driftX: 4, driftY: 5, phase: 3.8, cycles: 2),
    _DustMoteSpec(x: 0.57, y: 0.52, radius: 1.9, driftX: 6, driftY: 4, phase: 4.9, cycles: 1),
    _DustMoteSpec(x: 0.66, y: 0.46, radius: 1.5, driftX: 4, driftY: 5, phase: 1.0, cycles: 2),
    _DustMoteSpec(x: 0.75, y: 0.59, radius: 1.6, driftX: 5, driftY: 4, phase: 2.2, cycles: 1),
    _DustMoteSpec(x: 0.84, y: 0.50, radius: 1.7, driftX: 4, driftY: 5, phase: 3.4, cycles: 2),
    _DustMoteSpec(x: 0.29, y: 0.67, radius: 1.5, driftX: 5, driftY: 4, phase: 4.5, cycles: 1),
    _DustMoteSpec(x: 0.70, y: 0.68, radius: 1.6, driftX: 4, driftY: 5, phase: 5.6, cycles: 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintAlpenglowSky(canvas, size, theta, scale, compact);
    _paintSettingSunAndClouds(canvas, size, theta, scale, compact);
    _paintPaintedMesasAndSaguaros(canvas, size, compact);

    if (scale > 0.05) {
      if (!compact) {
        _paintHomingSwifts(canvas, size, theta, scale);
      }
      _paintDustMotes(canvas, size, theta, scale, compact);
    }
  }

  void _paintAlpenglowSky(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEED3E0),
          Color(0xFFFBE1D9),
          Color(0xFFFFF2EB),
          Color(0xFFFCE2D7),
        ],
        stops: [0.0, 0.34, 0.68, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Subtle early-evening zenith stars
    final count = compact ? 6 : _zenithStars.length;
    for (var i = 0; i < count; i++) {
      final (sx, sy, r, phase, cycles) = _zenithStars[i];
      final twinkle = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(theta * cycles + phase));
      canvas.drawCircle(
        Offset(size.width * sx, size.height * sy),
        r,
        Paint()..color = accentColor.withValues(alpha: (0.28 * twinkle * scale).clamp(0.0, 0.44)),
      );
    }
  }

  void _paintSettingSunAndClouds(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final sunCenter = Offset(size.width * 0.54, size.height * 0.62);
    final sunR = (size.shortestSide * 0.115).clamp(18.0, 78.0);
    final breathe = 1.0 + 0.03 * math.sin(theta);

    // Outer apricot-rose alpenglow corona (zero blur)
    final coronaR = sunR * 3.1 * breathe;
    canvas.drawCircle(
      sunCenter,
      coronaR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFC98A).withValues(alpha: (0.42 * scale).clamp(0.0, 0.54)),
            const Color(0xFFF28B5B).withValues(alpha: (0.16 * scale).clamp(0.0, 0.24)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.46, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: coronaR)),
    );

    // Setting coral-gold sun disc
    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.25),
          colors: [
            Color(0xFFFFF4D2),
            Color(0xFFFFC884),
            Color(0xFFF28B5B),
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR)),
    );

    // 3 wide rosy-violet dusk cloud bands drifting calmly (1 exact cycle)
    const clouds = [
      (0.28, 0.30, 0.28, 0.022, 0.0),
      (0.74, 0.25, 0.24, 0.020, 2.2),
      (0.50, 0.42, 0.30, 0.018, 4.4),
    ];
    final list = compact ? clouds.take(2) : clouds;
    for (final (cxFrac, cyFrac, wFrac, hFrac, phase) in list) {
      final drift = math.sin(theta + phase) * size.width * 0.026;
      final cx = size.width * cxFrac + drift;
      final cy = size.height * cyFrac;
      final cw = size.width * wFrac;
      final ch = (size.height * hFrac).clamp(8.0, 22.0);
      final cloudRect = Rect.fromCenter(center: Offset(cx, cy), width: cw, height: ch);

      final cloudPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFFE7B6C8).withValues(alpha: (0.44 * scale).clamp(0.0, 0.56)),
            const Color(0xFFF6B79E).withValues(alpha: (0.48 * scale).clamp(0.0, 0.60)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.30, 0.72, 1.0],
        ).createShader(cloudRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(cloudRect, Radius.circular(ch * 0.5)),
        cloudPaint,
      );
    }
  }

  void _paintPaintedMesasAndSaguaros(Canvas canvas, Size size, bool compact) {
    final w = size.width;
    final h = size.height;

    // 1. Far lavender-rose desert buttes
    final farMesas = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.72)
      ..lineTo(w * 0.09, h * 0.72)
      ..lineTo(w * 0.14, h * 0.64)
      ..lineTo(w * 0.26, h * 0.64)
      ..lineTo(w * 0.31, h * 0.71)
      ..lineTo(w * 0.65, h * 0.71)
      ..lineTo(w * 0.71, h * 0.63)
      ..lineTo(w * 0.85, h * 0.63)
      ..lineTo(w * 0.90, h * 0.70)
      ..lineTo(w, h * 0.70)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(farMesas, Paint()..color = const Color(0xFFDDB8C8));

    // 2. Mid terracotta-mauve flat-topped canyon mesas
    final midMesas = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.76)
      ..lineTo(w * 0.05, h * 0.70)
      ..lineTo(w * 0.19, h * 0.70)
      ..lineTo(w * 0.25, h * 0.79)
      ..lineTo(w * 0.44, h * 0.81)
      ..lineTo(w * 0.52, h * 0.76)
      ..lineTo(w * 0.62, h * 0.76)
      ..lineTo(w * 0.68, h * 0.81)
      ..lineTo(w * 0.80, h * 0.72)
      ..lineTo(w * 0.94, h * 0.72)
      ..lineTo(w, h * 0.77)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(midMesas, Paint()..color = const Color(0xFFC68DA1));

    // Sunlit coral rim accent along mid mesa flat tops
    if (!compact) {
      final rimPaint = Paint()
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFF7B99B).withValues(alpha: 0.72);
      canvas.drawLine(Offset(w * 0.05, h * 0.70), Offset(w * 0.19, h * 0.70), rimPaint);
      canvas.drawLine(Offset(w * 0.52, h * 0.76), Offset(w * 0.62, h * 0.76), rimPaint);
      canvas.drawLine(Offset(w * 0.80, h * 0.72), Offset(w * 0.94, h * 0.72), rimPaint);
    }

    // 3. Foreground dusky plum-clay desert floor
    const fgColor = Color(0xFFA66B81);
    final fgRidge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.86)
      ..quadraticBezierTo(w * 0.26, h * 0.82, w * 0.52, h * 0.89)
      ..quadraticBezierTo(w * 0.78, h * 0.94, w, h * 0.85)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(fgRidge, Paint()..color = fgColor);

    // 2 sculpted Saguaro cactus silhouettes framing left & right edges
    if (!compact) {
      final cactusH = (h * 0.15).clamp(28.0, 96.0);
      _drawSaguaro(canvas, Offset(w * 0.11, h * 0.86), cactusH, fgColor, mirror: false);
      _drawSaguaro(canvas, Offset(w * 0.90, h * 0.88), cactusH * 0.84, fgColor, mirror: true);
    }
  }

  void _drawSaguaro(
    Canvas canvas,
    Offset base,
    double height,
    Color color, {
    required bool mirror,
  }) {
    final dir = mirror ? -1.0 : 1.0;
    final stemW = (height * 0.14).clamp(4.0, 11.0);
    final paint = Paint()
      ..color = color
      ..strokeWidth = stemW
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Main trunk
    canvas.drawLine(base, Offset(base.dx, base.dy - height), paint);

    // Higher curved arm
    final arm1 = Path()
      ..moveTo(base.dx, base.dy - height * 0.56)
      ..lineTo(base.dx + dir * height * 0.22, base.dy - height * 0.56)
      ..lineTo(base.dx + dir * height * 0.22, base.dy - height * 0.82);
    canvas.drawPath(arm1, paint..strokeWidth = stemW * 0.78);

    // Lower opposite curved arm
    final arm2 = Path()
      ..moveTo(base.dx, base.dy - height * 0.38)
      ..lineTo(base.dx - dir * height * 0.20, base.dy - height * 0.38)
      ..lineTo(base.dx - dir * height * 0.20, base.dy - height * 0.62);
    canvas.drawPath(arm2, paint..strokeWidth = stemW * 0.74);
  }

  void _paintHomingSwifts(Canvas canvas, Size size, double theta, double scale) {
    const swifts = [
      (0.38, 0.36, 0.045, 0.015, 7.0, 0.3),
      (0.44, 0.40, 0.036, 0.012, 5.6, 2.2),
      (0.65, 0.38, 0.038, 0.013, 5.2, 4.4),
    ];

    final swiftPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF6B3E4E).withValues(alpha: (0.46 * scale).clamp(0.0, 0.60));

    for (final (cxFrac, cyFrac, ox, oy, wing, phase) in swifts) {
      final bx = size.width * (cxFrac + math.cos(theta + phase) * ox);
      final by = size.height * (cyFrac + math.sin(theta + phase) * oy);
      final flap = math.sin(theta * 4.0 + phase) * 1.3;

      final path = Path()
        ..moveTo(bx - wing, by + flap)
        ..quadraticBezierTo(bx - wing * 0.45, by - wing * 0.40, bx, by + 0.5)
        ..quadraticBezierTo(bx + wing * 0.45, by - wing * 0.40, bx + wing, by + flap);
      canvas.drawPath(path, swiftPaint);
    }
  }

  void _paintDustMotes(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _dustMotes.take(5) : _dustMotes;
    for (final m in list) {
      final cx = size.width * m.x + math.sin(theta + m.phase) * m.driftX;
      final cy = size.height * m.y + math.cos(theta + m.phase) * m.driftY;
      final pulse = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(theta * m.cycles + m.phase));
      final alpha = (0.42 * pulse * scale).clamp(0.0, 0.62);

      canvas.drawCircle(
        Offset(cx, cy),
        m.radius,
        Paint()..color = const Color(0xFFFFD89E).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunsetPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
