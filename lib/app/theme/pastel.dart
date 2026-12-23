import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/pastel_flagship.dart';
import 'theme.dart';

// ============================================================================
// PASTEL THEME BUILDER — MACARON MEADOW & HOT-AIR BALLOON DAWN
// ============================================================================

AppTheme buildPastelTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.quicksandTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.nunitoTextTheme);

  // Deep Wisteria-Iris (~7.7:1 on onPrimary/surface, ~6.6:1 on surfaceVariant)
  // + Berry-Macaron Rose (~6.6:1 on onAccent/surface, ~5.7:1 on surfaceVariant).
  const primary = Color(0xFF5D4396);
  const primaryVariant = Color(0xFF483178);
  const accent = Color(0xFF9E375C);
  const background = Color(0xFFFAF6F9);
  const surface = Color(0xFFFFFDFF);
  const surfaceVariant = Color(0xFFF2EAF4);
  const textPrimary = Color(0xFF2D223D);
  const textSecondary = Color(0xFF5C4E70);

  return AppTheme(
    type: ThemeType.pastel,
    isDark: false,

    // Primary: deep wisteria-iris
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: berry-macaron rose
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: whipped vanilla-lavender ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep plum-charcoal & muted iris-slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF9B8FA8),

    // UI colors
    divider: const Color(0xFFDDD0E6),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFB52A44),
    success: const Color(0xFF1D6E52),
    warning: const Color(0xFF945608),

    // Grid colors
    gridLine: const Color(0xFFE7DCEB),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B5D4396),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Quicksand pastel storybook headings + Nunito crisp UI body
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
    geometry: AppThemeGeometry.pastel,
    flagship: buildPastelFlagshipConfig(),
  );
}

// ============================================================================
// PASTEL BACKGROUND — STATELESS ZERO-BLUR MACARON MEADOW & BALLOON DAWN
// ============================================================================

class PastelBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const PastelBackground({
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
      duration: ThemeType.pastel.animationDuration,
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
        painter: _PastelPainter(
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

class _PollenSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int cycles;
  final bool isLilac;

  const _PollenSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.cycles,
    required this.isLilac,
  });
}

class _PastelPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _PastelPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 12 soft floating buttercream & lilac pollen motes
  static const _pollen = <_PollenSpec>[
    _PollenSpec(x: 0.11, y: 0.46, radius: 1.8, driftX: 5, driftY: 4, phase: 0.3, cycles: 1, isLilac: true),
    _PollenSpec(x: 0.19, y: 0.62, radius: 1.5, driftX: 4, driftY: 5, phase: 1.4, cycles: 2, isLilac: false),
    _PollenSpec(x: 0.28, y: 0.52, radius: 1.9, driftX: 5, driftY: 4, phase: 2.5, cycles: 1, isLilac: true),
    _PollenSpec(x: 0.36, y: 0.66, radius: 1.5, driftX: 4, driftY: 5, phase: 3.7, cycles: 2, isLilac: false),
    _PollenSpec(x: 0.45, y: 0.44, radius: 1.7, driftX: 6, driftY: 4, phase: 4.8, cycles: 1, isLilac: true),
    _PollenSpec(x: 0.53, y: 0.58, radius: 1.6, driftX: 4, driftY: 5, phase: 0.9, cycles: 2, isLilac: false),
    _PollenSpec(x: 0.62, y: 0.49, radius: 1.8, driftX: 5, driftY: 4, phase: 2.0, cycles: 1, isLilac: true),
    _PollenSpec(x: 0.71, y: 0.64, radius: 1.5, driftX: 4, driftY: 5, phase: 3.1, cycles: 2, isLilac: false),
    _PollenSpec(x: 0.79, y: 0.54, radius: 1.9, driftX: 5, driftY: 4, phase: 4.3, cycles: 1, isLilac: true),
    _PollenSpec(x: 0.88, y: 0.61, radius: 1.6, driftX: 4, driftY: 5, phase: 5.4, cycles: 2, isLilac: false),
    _PollenSpec(x: 0.32, y: 0.35, radius: 1.5, driftX: 5, driftY: 4, phase: 1.7, cycles: 1, isLilac: false),
    _PollenSpec(x: 0.58, y: 0.37, radius: 1.7, driftX: 4, driftY: 5, phase: 3.9, cycles: 2, isLilac: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintSherbetSkyAndSun(canvas, size, scale);
    _paintMarshmallowClouds(canvas, size, theta, scale, compact);
    if (scale > 0.05) {
      _paintHotAirBalloons(canvas, size, theta, scale, compact);
    }
    _paintMacaronHillsTreesAndWildflowers(canvas, size, theta, scale, compact);
    if (scale > 0.05) {
      _paintPollen(canvas, size, theta, scale, compact);
    }
  }

  void _paintSherbetSkyAndSun(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE3F1FF),
            Color(0xFFF1E8FA),
            Color(0xFFFDEEE8),
            Color(0xFFFAF6F9),
          ],
          stops: [0.0, 0.34, 0.68, 1.0],
        ).createShader(rect),
    );

    // Warm buttercream morning sun in upper right
    final sunCenter = Offset(size.width * 0.79, size.height * 0.19);
    final sunR = (size.shortestSide * 0.062).clamp(11.0, 42.0);
    final haloR = sunR * 3.4;

    canvas.drawCircle(
      sunCenter,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF7D1).withValues(alpha: (0.76 * scale).clamp(0.0, 0.88)),
            const Color(0xFFFDE5D0).withValues(alpha: (0.28 * scale).clamp(0.0, 0.38)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.44, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: haloR)),
    );

    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFF4C7),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR)),
    );
  }

  void _paintMarshmallowClouds(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    const clouds = [
      (0.38, 0.16, 0.13, 0.0),
      (0.71, 0.25, 0.14, 2.2),
      (0.14, 0.23, 0.11, 4.4),
    ];
    final list = compact ? clouds.take(2) : clouds;

    for (final (cxFrac, cyFrac, wFrac, phase) in list) {
      final drift = math.sin(theta + phase) * size.width * 0.025;
      final cx = size.width * cxFrac + drift;
      final cy = size.height * cyFrac;
      final cw = (size.width * wFrac).clamp(32.0, 136.0);
      final ch = cw * 0.30;
      final paint = Paint()..color = Colors.white.withValues(alpha: (0.76 * scale).clamp(0.0, 0.84));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy + ch * 0.12), width: cw, height: ch * 0.76),
          Radius.circular(ch * 0.42),
        ),
        paint,
      );
      canvas.drawCircle(Offset(cx - cw * 0.22, cy - ch * 0.06), ch * 0.56, paint);
      canvas.drawCircle(Offset(cx + cw * 0.04, cy - ch * 0.22), ch * 0.68, paint);
      canvas.drawCircle(Offset(cx + cw * 0.26, cy - ch * 0.04), ch * 0.48, paint);
    }
  }

  void _paintHotAirBalloons(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    // Hero lilac-and-peach balloon on left + smaller mint-and-blush balloon on right
    final heroR = (size.shortestSide * (compact ? 0.052 : 0.046)).clamp(10.0, 36.0);
    _drawHotAirBalloon(
      canvas,
      Offset(
        size.width * (0.20 + math.sin(theta + 0.5) * 0.016),
        size.height * (0.31 + math.cos(theta + 0.5) * 0.022),
      ),
      heroR,
      outerColor: const Color(0xFFC8B2EE),
      stripeColor: const Color(0xFFF8C2D0),
      basketColor: const Color(0xFFC8A58B),
      alpha: (0.88 * scale).clamp(0.0, 0.94),
    );

    if (!compact) {
      _drawHotAirBalloon(
        canvas,
        Offset(
          size.width * (0.64 + math.cos(theta + 2.8) * 0.014),
          size.height * (0.26 + math.sin(theta + 2.8) * 0.018),
        ),
        heroR * 0.66,
        outerColor: const Color(0xFFAEE2C6),
        stripeColor: const Color(0xFFBEDEFB),
        basketColor: const Color(0xFFC8A58B),
        alpha: (0.82 * scale).clamp(0.0, 0.90),
      );
    }
  }

  void _drawHotAirBalloon(
    Canvas canvas,
    Offset center,
    double r, {
    required Color outerColor,
    required Color stripeColor,
    required Color basketColor,
    required double alpha,
  }) {
    final cx = center.dx;
    final cy = center.dy;

    // Balloon envelope silhouette
    final envelope = Path()
      ..moveTo(cx, cy - r * 1.05)
      ..cubicTo(cx + r * 1.18, cy - r * 1.0, cx + r * 1.12, cy + r * 0.42, cx + r * 0.36, cy + r * 1.04)
      ..lineTo(cx - r * 0.36, cy + r * 1.04)
      ..cubicTo(cx - r * 1.12, cy + r * 0.42, cx - r * 1.18, cy - r * 1.0, cx, cy - r * 1.05)
      ..close();

    canvas.drawPath(envelope, Paint()..color = outerColor.withValues(alpha: alpha));

    // Inner striped gore panels
    final midGore = Path()
      ..moveTo(cx, cy - r * 1.05)
      ..cubicTo(cx + r * 0.56, cy - r * 0.90, cx + r * 0.52, cy + r * 0.42, cx + r * 0.18, cy + r * 1.04)
      ..lineTo(cx - r * 0.18, cy + r * 1.04)
      ..cubicTo(cx - r * 0.52, cy + r * 0.42, cx - r * 0.56, cy - r * 0.90, cx, cy - r * 1.05)
      ..close();
    canvas.drawPath(midGore, Paint()..color = stripeColor.withValues(alpha: alpha));

    // Center cream highlight rib
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy - r * 0.04), width: r * 0.34, height: r * 1.85),
      Paint()..color = const Color(0xFFFFFBF4).withValues(alpha: alpha * 0.72),
    );

    // Subtle rim outline
    canvas.drawPath(
      envelope,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..color = Colors.white.withValues(alpha: alpha * 0.75),
    );

    // Rigging cables & wicker basket
    final ropePaint = Paint()
      ..strokeWidth = 0.8
      ..color = primaryColor.withValues(alpha: alpha * 0.42);
    canvas.drawLine(Offset(cx - r * 0.24, cy + r * 1.04), Offset(cx - r * 0.18, cy + r * 1.44), ropePaint);
    canvas.drawLine(Offset(cx + r * 0.24, cy + r * 1.04), Offset(cx + r * 0.18, cy + r * 1.44), ropePaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + r * 1.58), width: r * 0.52, height: r * 0.34),
        Radius.circular(r * 0.08),
      ),
      Paint()..color = basketColor.withValues(alpha: alpha),
    );
  }

  void _paintMacaronHillsTreesAndWildflowers(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    // 1. Far lavender-blue hill
    final farHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.77)
      ..quadraticBezierTo(w * 0.24, h * 0.68, w * 0.52, h * 0.76)
      ..quadraticBezierTo(w * 0.78, h * 0.82, w, h * 0.72)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFFDFD7F5));

    // 2. Mid pistachio-mint meadow hill
    final midHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.83)
      ..quadraticBezierTo(w * 0.30, h * 0.76, w * 0.60, h * 0.84)
      ..quadraticBezierTo(w * 0.84, h * 0.89, w, h * 0.80)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(midHill, Paint()..color = const Color(0xFFCBEBD8));

    // 5 charming storybook pastel tree puffs perched along the mid hill
    if (!compact) {
      const trees = [
        (0.10, 0.815, 16.0, Color(0xFFAEE0C4), 0.2),
        (0.16, 0.805, 12.5, Color(0xFFBBE6CE), 1.4),
        (0.84, 0.840, 15.0, Color(0xFFAEE0C4), 2.7),
        (0.90, 0.825, 18.0, Color(0xFFC9BBE9), 4.0),
        (0.95, 0.815, 13.0, Color(0xFFF6C2D0), 5.1),
      ];
      for (final (tx, ty, r, color, phase) in trees) {
        final cx = w * tx;
        final cy = h * ty;
        final sway = math.sin(theta + phase) * 1.4;

        // Warm slender trunk
        canvas.drawLine(
          Offset(cx, cy + r * 0.2),
          Offset(cx + sway * 0.3, cy - r * 0.8),
          Paint()
            ..strokeWidth = (r * 0.16).clamp(2.0, 3.6)
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFFC4A796).withValues(alpha: 0.75),
        );

        // Soft double-puff canopy
        final crownPaint = Paint()..color = color.withValues(alpha: (0.86 * scale).clamp(0.0, 0.94));
        canvas.drawCircle(Offset(cx + sway, cy - r * 1.05), r * 0.72, crownPaint);
        canvas.drawCircle(Offset(cx + sway - r * 0.35, cy - r * 0.82), r * 0.48, crownPaint);
        canvas.drawCircle(Offset(cx + sway + r * 0.36, cy - r * 0.86), r * 0.45, crownPaint);
      }
    }

    // 3. Foreground sage-cream meadow slope
    final foreMeadow = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.89)
      ..quadraticBezierTo(w * 0.34, h * 0.85, w * 0.66, h * 0.91)
      ..quadraticBezierTo(w * 0.86, h * 0.94, w, h * 0.88)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(foreMeadow, Paint()..color = const Color(0xFFD9EFDE));

    // 12 upright meadow wildflowers swaying serenely
    if (!compact) {
      const flowers = [
        (0.08, 0.92, 4.2, Color(0xFFF4B3C4), 0.3),
        (0.15, 0.94, 3.6, Color(0xFFC7B2ED), 1.1),
        (0.23, 0.90, 4.4, Color(0xFFFFE599), 2.0),
        (0.31, 0.93, 3.8, Color(0xFFF4B3C4), 2.9),
        (0.39, 0.91, 4.0, Color(0xFFC7B2ED), 3.8),
        (0.47, 0.95, 3.5, Color(0xFFBCE0FB), 4.6),
        (0.55, 0.92, 4.3, Color(0xFFF4B3C4), 5.4),
        (0.63, 0.94, 3.8, Color(0xFFFFE599), 0.8),
        (0.71, 0.92, 4.1, Color(0xFFC7B2ED), 1.9),
        (0.79, 0.95, 3.6, Color(0xFFF4B3C4), 3.1),
        (0.87, 0.93, 4.2, Color(0xFFBCE0FB), 4.2),
        (0.93, 0.91, 3.7, Color(0xFFFFE599), 5.2),
      ];
      final stemPaint = Paint()
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF7CB697).withValues(alpha: 0.65);

      for (final (fx, fy, r, color, phase) in flowers) {
        final bx = w * fx;
        final by = h * fy;
        final sway = math.sin(theta + phase) * 2.0;
        final head = Offset(bx + sway, by - r * 2.3);

        canvas.drawLine(Offset(bx, by), head, stemPaint);
        canvas.drawCircle(head, r, Paint()..color = color.withValues(alpha: (0.84 * scale).clamp(0.0, 0.92)));
        canvas.drawCircle(head, r * 0.42, Paint()..color = const Color(0xFFFFF5CC));
      }
    }
  }

  void _paintPollen(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _pollen.take(5) : _pollen;
    for (final p in list) {
      final cx = size.width * p.x + math.sin(theta + p.phase) * p.driftX;
      final cy = size.height * p.y + math.cos(theta + p.phase) * p.driftY;
      final pulse = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(theta * p.cycles + p.phase));
      final color = p.isLilac ? const Color(0xFFCBB6EE) : const Color(0xFFFFE6A3);
      final alpha = (0.55 * pulse * scale).clamp(0.0, 0.72);

      canvas.drawCircle(Offset(cx, cy), p.radius, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _PastelPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
