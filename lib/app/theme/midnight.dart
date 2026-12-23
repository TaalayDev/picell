import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/midnight_flagship.dart';
import 'theme.dart';

// ============================================================================
// MIDNIGHT THEME BUILDER — STARLIT OBSERVATORY & CRESCENT MOON ALPINE LAKE
// ============================================================================

AppTheme buildMidnightTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.outfitTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Moonlit Periwinkle-Indigo (~8.7:1 on onPrimary, ~8.0:1 on surface, ~6.9:1 on surfaceVariant)
  // + Moonstone Aquamarine (~12.6:1 on onAccent, ~12.1:1 on surface, ~10.4:1 on surfaceVariant).
  const primary = Color(0xFF95A8FF);
  const primaryVariant = Color(0xFF748BFF);
  const onPrimary = Color(0xFF070C1E);
  const accent = Color(0xFF4CEAD6);
  const onAccent = Color(0xFF041819);

  const background = Color(0xFF060A17);
  const surface = Color(0xFF0D152B);
  const surfaceVariant = Color(0xFF162242);
  const textPrimary = Color(0xFFEEF3FF);
  const textSecondary = Color(0xFFB2C3E6);

  return AppTheme(
    type: ThemeType.midnight,
    isDark: true,

    // Primary: moonlit periwinkle-indigo
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: moonstone aquamarine
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: deep midnight indigo surface ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: starlight silver-white & moonbeam slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF5E739E),

    // UI colors
    divider: const Color(0xFF2A3D6B),
    toolbarColor: surface,
    error: const Color(0xFFFF7597),
    success: accent,
    warning: const Color(0xFFFFCC66),

    // Grid colors
    gridLine: const Color(0xFF22335C),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF080E20),
    selectionOutline: accent,
    selectionFill: const Color(0x334CEAD6),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Outfit celestial headings + Inter crisp UI body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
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
        letterSpacing: 0.55,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.midnight,
    flagship: buildMidnightFlagshipConfig(),
  );
}

// ============================================================================
// MIDNIGHT BACKGROUND — STATELESS ZERO-BLUR STARLIT OBSERVATORY & ALPINE LAKE
// ============================================================================

class MidnightBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const MidnightBackground({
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
      duration: ThemeType.midnight.animationDuration,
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
        painter: _MidnightPainter(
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

class _StarSpec {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final int cycles;
  final int tint; // 0 = white, 1 = periwinkle, 2 = moonstone
  final bool glare;

  const _StarSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.cycles,
    this.tint = 0,
    this.glare = false,
  });
}

class _MidnightPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _MidnightPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // Constellation vertices in upper-left observatory sky
  static const _constellation = [
    Offset(0.11, 0.19),
    Offset(0.17, 0.13),
    Offset(0.24, 0.17),
    Offset(0.30, 0.11),
    Offset(0.36, 0.16),
    Offset(0.27, 0.24),
  ];

  // 30 normalized stars across the nocturnal vault
  static const _stars = <_StarSpec>[
    _StarSpec(x: 0.11, y: 0.19, radius: 1.7, phase: 0.3, cycles: 1, tint: 0, glare: true),
    _StarSpec(x: 0.17, y: 0.13, radius: 1.4, phase: 1.2, cycles: 2, tint: 1),
    _StarSpec(x: 0.24, y: 0.17, radius: 1.6, phase: 2.1, cycles: 1, tint: 0),
    _StarSpec(x: 0.30, y: 0.11, radius: 1.9, phase: 3.4, cycles: 1, tint: 2, glare: true),
    _StarSpec(x: 0.36, y: 0.16, radius: 1.3, phase: 4.5, cycles: 2, tint: 0),
    _StarSpec(x: 0.27, y: 0.24, radius: 1.4, phase: 5.2, cycles: 1, tint: 1),
    _StarSpec(x: 0.06, y: 0.09, radius: 1.1, phase: 0.7, cycles: 2, tint: 0),
    _StarSpec(x: 0.08, y: 0.32, radius: 1.2, phase: 1.8, cycles: 1, tint: 1),
    _StarSpec(x: 0.15, y: 0.29, radius: 0.9, phase: 2.9, cycles: 2, tint: 0),
    _StarSpec(x: 0.21, y: 0.07, radius: 1.1, phase: 3.8, cycles: 1, tint: 0),
    _StarSpec(x: 0.34, y: 0.31, radius: 1.2, phase: 4.9, cycles: 2, tint: 2),
    _StarSpec(x: 0.41, y: 0.08, radius: 1.3, phase: 0.4, cycles: 1, tint: 0),
    _StarSpec(x: 0.45, y: 0.22, radius: 1.7, phase: 1.6, cycles: 1, tint: 1, glare: true),
    _StarSpec(x: 0.49, y: 0.13, radius: 1.0, phase: 2.7, cycles: 2, tint: 0),
    _StarSpec(x: 0.53, y: 0.29, radius: 1.2, phase: 3.9, cycles: 1, tint: 0),
    _StarSpec(x: 0.57, y: 0.07, radius: 1.4, phase: 5.0, cycles: 2, tint: 2),
    _StarSpec(x: 0.61, y: 0.19, radius: 1.1, phase: 0.9, cycles: 1, tint: 0),
    _StarSpec(x: 0.65, y: 0.10, radius: 1.3, phase: 2.2, cycles: 2, tint: 1),
    _StarSpec(x: 0.68, y: 0.33, radius: 1.0, phase: 3.3, cycles: 1, tint: 0),
    _StarSpec(x: 0.72, y: 0.08, radius: 1.2, phase: 4.4, cycles: 2, tint: 0),
    _StarSpec(x: 0.87, y: 0.11, radius: 1.6, phase: 5.5, cycles: 1, tint: 0, glare: true),
    _StarSpec(x: 0.92, y: 0.22, radius: 1.1, phase: 1.0, cycles: 2, tint: 1),
    _StarSpec(x: 0.94, y: 0.35, radius: 1.2, phase: 2.5, cycles: 1, tint: 2),
    _StarSpec(x: 0.84, y: 0.36, radius: 1.0, phase: 3.6, cycles: 2, tint: 0),
    _StarSpec(x: 0.74, y: 0.42, radius: 1.1, phase: 4.7, cycles: 1, tint: 1),
    _StarSpec(x: 0.60, y: 0.41, radius: 0.9, phase: 0.5, cycles: 2, tint: 0),
    _StarSpec(x: 0.48, y: 0.39, radius: 1.2, phase: 1.9, cycles: 1, tint: 2),
    _StarSpec(x: 0.37, y: 0.43, radius: 1.0, phase: 3.1, cycles: 2, tint: 0),
    _StarSpec(x: 0.19, y: 0.41, radius: 1.1, phase: 4.2, cycles: 1, tint: 0),
    _StarSpec(x: 0.07, y: 0.45, radius: 1.0, phase: 5.4, cycles: 2, tint: 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintNightSkyAndMilkyWay(canvas, size, scale);
    _paintConstellationAndStars(canvas, size, theta, scale, compact);
    if (!compact && scale > 0.05) {
      _paintDeterministicShootingStars(canvas, size, t, scale);
    }
    _paintCrescentMoon(canvas, size, scale);
    _paintAlpineRidgesAndObservatory(canvas, size, theta, scale, compact);
    _paintMirrorLakeAndShore(canvas, size, theta, scale, compact);
    _paintNocturnalVignette(canvas, size);
  }

  void _paintNightSkyAndMilkyWay(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF040712),
          Color(0xFF081024),
          Color(0xFF0F1B3A),
          Color(0xFF15254A),
        ],
        stops: [0.0, 0.36, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Subtle diagonal Milky Way starlight band (zero blur)
    final bandCenter = Offset(size.width * 0.42, size.height * 0.28);
    final bandRadius = size.longestSide * 0.56;
    final milkyWay = Paint()
      ..shader = RadialGradient(
        colors: [
          primaryColor.withValues(alpha: (0.09 * scale).clamp(0.0, 0.16)),
          accentColor.withValues(alpha: (0.04 * scale).clamp(0.0, 0.08)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: bandCenter, radius: bandRadius));
    canvas.drawCircle(bandCenter, bandRadius, milkyWay);
  }

  void _paintConstellationAndStars(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    // Whisper-subtle constellation lines in upper-left observatory vault
    if (!compact) {
      final linePulse = 0.65 + 0.35 * math.sin(theta + 0.5);
      final linePaint = Paint()
        ..strokeWidth = 0.75
        ..color = primaryColor.withValues(alpha: (0.16 * linePulse * scale).clamp(0.0, 0.24));
      const edges = [
        (0, 1),
        (1, 2),
        (2, 3),
        (3, 4),
        (2, 5),
      ];
      for (final (a, b) in edges) {
        final p1 = Offset(_constellation[a].dx * size.width, _constellation[a].dy * size.height);
        final p2 = Offset(_constellation[b].dx * size.width, _constellation[b].dy * size.height);
        canvas.drawLine(p1, p2, linePaint);
      }
    }

    final list = compact ? _stars.take(14) : _stars;
    for (final s in list) {
      final pos = Offset(size.width * s.x, size.height * s.y);
      final twinkle = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(theta * s.cycles + s.phase));
      final color = switch (s.tint) {
        1 => primaryColor,
        2 => accentColor,
        _ => const Color(0xFFEEF3FF),
      };
      final alpha = (0.78 * twinkle * scale).clamp(0.0, 0.92);

      canvas.drawCircle(pos, s.radius, Paint()..color = color.withValues(alpha: alpha));

      if (s.glare && !compact) {
        final rayLen = s.radius * 3.2;
        final glarePaint = Paint()
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: alpha * 0.52);
        canvas.drawLine(Offset(pos.dx - rayLen, pos.dy), Offset(pos.dx + rayLen, pos.dy), glarePaint);
        canvas.drawLine(Offset(pos.dx, pos.dy - rayLen), Offset(pos.dx, pos.dy + rayLen), glarePaint);
      }
    }
  }

  void _paintDeterministicShootingStars(
    Canvas canvas,
    Size size,
    double t,
    double scale,
  ) {
    // 2 calm, deterministic shooting-star windows over the 76s cycle
    const meteors = [
      (0.12, 0.18, 0.34, 0.10, 0.54, 0.24),
      (0.62, 0.68, 0.64, 0.08, 0.82, 0.20),
    ];

    for (final (startT, endT, x0, y0, x1, y1) in meteors) {
      if (t < startT || t > endT) continue;
      final progress = ((t - startT) / (endT - startT)).clamp(0.0, 1.0);
      final alpha = math.sin(progress * math.pi) * 0.72 * scale;
      if (alpha < 0.01) continue;

      final head = Offset(
        size.width * (x0 + (x1 - x0) * progress),
        size.height * (y0 + (y1 - y0) * progress),
      );
      final tailFrac = (progress - 0.26).clamp(0.0, 1.0);
      final tail = Offset(
        size.width * (x0 + (x1 - x0) * tailFrac),
        size.height * (y0 + (y1 - y0) * tailFrac),
      );

      final trailPaint = Paint()
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: alpha * 0.55),
            const Color(0xFFEEF3FF).withValues(alpha: alpha),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromPoints(tail, head));
      canvas.drawLine(tail, head, trailPaint);
      canvas.drawCircle(
        head,
        1.7,
        Paint()..color = const Color(0xFFEEF3FF).withValues(alpha: alpha),
      );
    }
  }

  void _paintCrescentMoon(Canvas canvas, Size size, double scale) {
    final center = Offset(size.width * 0.79, size.height * 0.20);
    final moonR = (size.shortestSide * 0.068).clamp(12.0, 44.0);

    // Zero-blur radial starlight halo
    final haloR = moonR * 3.2;
    canvas.drawCircle(
      center,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: (0.20 * scale).clamp(0.0, 0.30)),
            accentColor.withValues(alpha: (0.06 * scale).clamp(0.0, 0.12)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloR)),
    );

    // Faint earthshine inner disc
    canvas.drawCircle(
      center,
      moonR * 0.96,
      Paint()..color = const Color(0xFF1A2952).withValues(alpha: 0.45),
    );

    // Sculpted silver crescent moon
    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: moonR));
    final cutout = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx - moonR * 0.38, center.dy - moonR * 0.18),
          radius: moonR * 0.88,
        ),
      );
    final crescent = Path.combine(PathOperation.difference, outer, cutout);
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.35, 0.15),
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFDCE6FF),
            Color(0xFFAABCF5),
          ],
          stops: [0.0, 0.65, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: moonR)),
    );
  }

  void _paintAlpineRidgesAndObservatory(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final lakeY = h * 0.80;

    // Distant moonlit alpine range
    final farPeaks = Path()
      ..moveTo(0, lakeY)
      ..lineTo(0, h * 0.68)
      ..lineTo(w * 0.12, h * 0.59)
      ..lineTo(w * 0.26, h * 0.66)
      ..lineTo(w * 0.42, h * 0.56)
      ..lineTo(w * 0.57, h * 0.67)
      ..lineTo(w * 0.72, h * 0.58)
      ..lineTo(w * 0.86, h * 0.65)
      ..lineTo(w, h * 0.60)
      ..lineTo(w, lakeY)
      ..close();
    canvas.drawPath(farPeaks, Paint()..color = const Color(0xFF0D1834));

    // Mid-plane observatory ridge
    final midRidge = Path()
      ..moveTo(0, lakeY)
      ..lineTo(0, h * 0.72)
      ..lineTo(w * 0.14, h * 0.67)
      ..lineTo(w * 0.24, h * 0.655)
      ..lineTo(w * 0.35, h * 0.72)
      ..lineTo(w * 0.51, h * 0.75)
      ..lineTo(w * 0.66, h * 0.69)
      ..lineTo(w * 0.82, h * 0.74)
      ..lineTo(w, h * 0.69)
      ..lineTo(w, lakeY)
      ..close();
    canvas.drawPath(midRidge, Paint()..color = const Color(0xFF081024));

    // Silhouette astronomical observatory dome on the left-mid summit
    if (!compact) {
      final ox = w * 0.23;
      final oy = h * 0.66;
      final unit = (size.shortestSide * 0.015).clamp(4.5, 12.0);
      final domePaint = Paint()..color = const Color(0xFF060C1C);

      // Base cylinder & side wing
      canvas.drawRect(
        Rect.fromLTWH(ox - unit * 2.2, oy - unit * 1.4, unit * 4.4, unit * 2.2),
        domePaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(ox + unit * 1.8, oy - unit * 0.8, unit * 2.4, unit * 1.6),
        domePaint,
      );

      // Observatory hemisphere dome
      canvas.drawArc(
        Rect.fromCircle(center: Offset(ox, oy - unit * 1.3), radius: unit * 2.0),
        math.pi,
        math.pi,
        true,
        domePaint,
      );

      // Subtle moonstone observatory slit gleam
      final slitPulse = 0.65 + 0.35 * math.sin(theta + 1.2);
      canvas.drawLine(
        Offset(ox + unit * 0.3, oy - unit * 3.1),
        Offset(ox + unit * 0.85, oy - unit * 1.5),
        Paint()
          ..strokeWidth = 1.15
          ..strokeCap = StrokeCap.round
          ..color = accentColor.withValues(alpha: (0.55 * slitPulse * scale).clamp(0.0, 0.78)),
      );
      canvas.drawCircle(
        Offset(ox + unit * 2.8, oy - unit * 0.2),
        1.2,
        Paint()..color = primaryColor.withValues(alpha: (0.65 * slitPulse * scale).clamp(0.0, 0.85)),
      );
    }
  }

  void _paintMirrorLakeAndShore(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final lakeY = h * 0.80;
    final lakeRect = Rect.fromLTWH(0, lakeY, w, h - lakeY);

    // Still alpine mirror lake gradient
    final lakePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0A1530),
          Color(0xFF060D20),
          Color(0xFF040814),
        ],
        stops: [0.0, 0.50, 1.0],
      ).createShader(lakeRect);
    canvas.drawRect(lakeRect, lakePaint);

    // Delicate moonlit waterline edge
    canvas.drawLine(
      Offset(0, lakeY),
      Offset(w, lakeY),
      Paint()
        ..strokeWidth = 0.9
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.20 * scale).clamp(0.0, 0.30)),
            const Color(0xFFEEF3FF).withValues(alpha: (0.34 * scale).clamp(0.0, 0.45)),
            primaryColor.withValues(alpha: (0.18 * scale).clamp(0.0, 0.28)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 0.79, 0.92, 1.0],
        ).createShader(Rect.fromLTWH(0, lakeY - 1, w, 2)),
    );

    // Shimmering vertical moonbeam reflection column across gentle water ripples
    final beamX = w * 0.79;
    final rippleCount = compact ? 5 : 9;
    for (var i = 0; i < rippleCount; i++) {
      final frac = (i + 0.5) / rippleCount;
      final ry = lakeY + (h - lakeY) * frac;
      final sway = math.sin(theta + i * 0.85) * 6.0;
      final halfW = (w * 0.055 * (1.0 - frac * 0.55)).clamp(8.0, 48.0);
      final rippleAlpha = ((0.30 - frac * 0.20) * scale).clamp(0.02, 0.40);

      canvas.drawLine(
        Offset(beamX - halfW + sway, ry),
        Offset(beamX + halfW + sway, ry),
        Paint()
          ..strokeWidth = (1.5 - frac * 0.6).clamp(0.8, 1.5)
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(const Color(0xFFEEF3FF), primaryColor, frac * 0.55)!
              .withValues(alpha: rippleAlpha),
      );
    }

    // Flanking dark pine shoreline banks
    final shorePaint = Paint()..color = const Color(0xFF03060F);
    final leftBank = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.84)
      ..quadraticBezierTo(w * 0.14, h * 0.88, w * 0.30, h)
      ..close();
    canvas.drawPath(leftBank, shorePaint);

    final rightBank = Path()
      ..moveTo(w, h)
      ..lineTo(w, h * 0.86)
      ..quadraticBezierTo(w * 0.88, h * 0.91, w * 0.74, h)
      ..close();
    canvas.drawPath(rightBank, shorePaint);
  }

  void _paintNocturnalVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final vignette = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.05),
        radius: 1.06,
        colors: [
          Colors.transparent,
          const Color(0xFF02040C).withValues(alpha: 0.42),
        ],
        stops: const [0.58, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant _MidnightPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
