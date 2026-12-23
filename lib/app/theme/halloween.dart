import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/halloween_flagship.dart';
import 'theme.dart';

// ============================================================================
// HALLOWEEN THEME BUILDER — HARVEST MOON & HAUNTED MANOR (ALL HALLOWS' EVE)
// ============================================================================

AppTheme buildHalloweenTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.almendraTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);

  // Jack-o'-Lantern Pumpkin Amber (~8.5:1 on onPrimary, ~7.7:1 on surface, ~6.7:1 on surfaceVariant)
  // + Spectral Potion Mint (~13.2:1 on onAccent, ~12.6:1 on surface, ~11.1:1 on surfaceVariant).
  const primary = Color(0xFFFF8B3D);
  const primaryVariant = Color(0xFFE0681D);
  const onPrimary = Color(0xFF150904);
  const accent = Color(0xFF68F29D);
  const onAccent = Color(0xFF071910);

  const background = Color(0xFF0E0916);
  const surface = Color(0xFF181024);
  const surfaceVariant = Color(0xFF241935);
  const textPrimary = Color(0xFFF7EFE4);
  const textSecondary = Color(0xFFC5B3D6);

  return AppTheme(
    type: ThemeType.halloween,
    isDark: true,

    // Primary: jack-o'-lantern pumpkin amber
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: spectral potion mint
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: midnight plum-obsidian ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm bone-parchment & moonlit lavender mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF75638A),

    // UI colors
    divider: const Color(0xFF3D2B54),
    toolbarColor: surface,
    error: const Color(0xFFFF6B78),
    success: accent,
    warning: const Color(0xFFFFBF4D),

    // Grid colors
    gridLine: const Color(0xFF312247),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF120B1C),
    selectionOutline: primary,
    selectionFill: const Color(0x33FF8B3D),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Almendra dark-fantasy headings + Plus Jakarta Sans crisp body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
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
    geometry: AppThemeGeometry.halloween,
    flagship: buildHalloweenFlagshipConfig(),
  );
}

// ============================================================================
// HALLOWEEN BACKGROUND — STATELESS ZERO-BLUR HARVEST MOON & HAUNTED MANOR
// ============================================================================

class HalloweenBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const HalloweenBackground({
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
      duration: ThemeType.halloween.animationDuration,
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
        painter: _HalloweenPainter(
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

class _BatSpec {
  final double centerX;
  final double centerY;
  final double orbitX;
  final double orbitY;
  final double size;
  final double phase;
  final int flapCycles;

  const _BatSpec({
    required this.centerX,
    required this.centerY,
    required this.orbitX,
    required this.orbitY,
    required this.size,
    required this.phase,
    required this.flapCycles,
  });
}

class _EmberSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int pulseCycles;
  final bool isAmber;

  const _EmberSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.pulseCycles,
    required this.isAmber,
  });
}

class _HalloweenPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _HalloweenPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 16 calm twilight stars in upper sky
  static const _stars = [
    (0.08, 0.10, 1.2, 0.4, 1),
    (0.15, 0.18, 1.0, 1.5, 2),
    (0.22, 0.08, 1.4, 2.6, 1),
    (0.29, 0.23, 0.9, 3.8, 2),
    (0.36, 0.12, 1.3, 0.9, 1),
    (0.42, 0.28, 1.0, 2.1, 2),
    (0.49, 0.09, 1.4, 4.3, 1),
    (0.55, 0.20, 1.1, 5.2, 2),
    (0.62, 0.11, 1.2, 1.1, 1),
    (0.86, 0.09, 1.3, 2.9, 1),
    (0.92, 0.19, 1.0, 4.7, 2),
    (0.12, 0.32, 1.0, 3.2, 1),
    (0.31, 0.36, 1.1, 5.6, 2),
    (0.47, 0.34, 0.9, 0.7, 1),
    (0.59, 0.31, 1.1, 2.4, 2),
    (0.90, 0.34, 1.2, 4.0, 1),
  ];

  // 3 unhurried bats gliding serenely across the moonlit sky (1 orbit / 76s)
  static const _bats = <_BatSpec>[
    _BatSpec(centerX: 0.68, centerY: 0.24, orbitX: 0.075, orbitY: 0.028, size: 11.5, phase: 0.4, flapCycles: 8),
    _BatSpec(centerX: 0.56, centerY: 0.18, orbitX: 0.060, orbitY: 0.022, size: 9.0, phase: 2.6, flapCycles: 10),
    _BatSpec(centerX: 0.82, centerY: 0.32, orbitX: 0.050, orbitY: 0.018, size: 7.5, phase: 4.5, flapCycles: 9),
  ];

  // 14 calm pumpkin-amber & spectral-mint ember/firefly motes
  static const _embers = <_EmberSpec>[
    _EmberSpec(x: 0.11, y: 0.64, radius: 1.6, driftX: 6, driftY: 5, phase: 0.3, pulseCycles: 1, isAmber: true),
    _EmberSpec(x: 0.18, y: 0.76, radius: 1.4, driftX: 5, driftY: 6, phase: 1.4, pulseCycles: 2, isAmber: true),
    _EmberSpec(x: 0.26, y: 0.58, radius: 1.3, driftX: 6, driftY: 4, phase: 2.5, pulseCycles: 1, isAmber: false),
    _EmberSpec(x: 0.34, y: 0.72, radius: 1.5, driftX: 5, driftY: 5, phase: 3.7, pulseCycles: 2, isAmber: true),
    _EmberSpec(x: 0.42, y: 0.65, radius: 1.2, driftX: 4, driftY: 6, phase: 4.9, pulseCycles: 1, isAmber: false),
    _EmberSpec(x: 0.51, y: 0.78, radius: 1.6, driftX: 6, driftY: 4, phase: 0.9, pulseCycles: 2, isAmber: true),
    _EmberSpec(x: 0.58, y: 0.62, radius: 1.3, driftX: 5, driftY: 5, phase: 2.0, pulseCycles: 1, isAmber: false),
    _EmberSpec(x: 0.66, y: 0.74, radius: 1.5, driftX: 6, driftY: 4, phase: 3.2, pulseCycles: 2, isAmber: true),
    _EmberSpec(x: 0.75, y: 0.60, radius: 1.2, driftX: 5, driftY: 6, phase: 4.4, pulseCycles: 1, isAmber: true),
    _EmberSpec(x: 0.84, y: 0.72, radius: 1.6, driftX: 4, driftY: 5, phase: 5.5, pulseCycles: 2, isAmber: false),
    _EmberSpec(x: 0.90, y: 0.56, radius: 1.3, driftX: 5, driftY: 4, phase: 1.1, pulseCycles: 1, isAmber: true),
    _EmberSpec(x: 0.23, y: 0.82, radius: 1.5, driftX: 6, driftY: 5, phase: 2.8, pulseCycles: 2, isAmber: true),
    _EmberSpec(x: 0.46, y: 0.52, radius: 1.2, driftX: 5, driftY: 5, phase: 4.1, pulseCycles: 1, isAmber: false),
    _EmberSpec(x: 0.79, y: 0.81, radius: 1.4, driftX: 5, driftY: 4, phase: 0.6, pulseCycles: 2, isAmber: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintTwilightSky(canvas, size, theta, scale, compact);
    _paintHarvestMoonAndClouds(canvas, size, theta, scale, compact);
    _paintDistantHillsAndMist(canvas, size, theta, scale);
    _paintHauntedManor(canvas, size, theta, scale, compact);
    _paintForegroundRidgeTreeAndLantern(canvas, size, theta, scale, compact);

    if (scale > 0.05) {
      _paintGlidingBats(canvas, size, theta, scale, compact);
      if (!compact) {
        _paintSpectralWisps(canvas, size, theta, scale);
      }
      _paintEmbers(canvas, size, theta, scale, compact);
    }

    if (!compact) {
      _paintCornerCobwebs(canvas, size, scale);
    }
    _paintMidnightVignette(canvas, size);
  }

  void _paintTwilightSky(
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
          Color(0xFF0A0612),
          Color(0xFF150D24),
          Color(0xFF231434),
          Color(0xFF2E1629),
        ],
        stops: [0.0, 0.36, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Subtle twilight stars
    final count = compact ? 8 : _stars.length;
    for (var i = 0; i < count; i++) {
      final (sx, sy, r, phase, cycles) = _stars[i];
      final twinkle = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(theta * cycles + phase));
      canvas.drawCircle(
        Offset(size.width * sx, size.height * sy),
        r,
        Paint()..color = const Color(0xFFF7EFE4).withValues(alpha: (0.42 * twinkle * scale).clamp(0.0, 0.70)),
      );
    }
  }

  void _paintHarvestMoonAndClouds(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final moonCenter = Offset(size.width * 0.77, size.height * 0.23);
    final moonR = (size.shortestSide * 0.095).clamp(16.0, 66.0);

    // Warm candle-gold harvest moon corona (zero blur)
    final coronaR = moonR * 3.1;
    final coronaPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD180).withValues(alpha: (0.24 * scale).clamp(0.0, 0.34)),
          primaryColor.withValues(alpha: (0.11 * scale).clamp(0.0, 0.18)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.44, 1.0],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: coronaR));
    canvas.drawCircle(moonCenter, coronaR, coronaPaint);

    // Harvest full moon disc
    final moonPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.25),
        radius: 0.95,
        colors: [
          Color(0xFFFFF3D1),
          Color(0xFFFFD085),
          Color(0xFFE69143),
        ],
        stops: [0.0, 0.62, 1.0],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR));
    canvas.drawCircle(moonCenter, moonR, moonPaint);

    // Subtle organic lunar mare patches
    if (!compact) {
      final marePaint = Paint()..color = const Color(0xFFC97834).withValues(alpha: 0.22);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(moonCenter.dx - moonR * 0.26, moonCenter.dy - moonR * 0.16),
          width: moonR * 0.46,
          height: moonR * 0.34,
        ),
        marePaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(moonCenter.dx + moonR * 0.24, moonCenter.dy + moonR * 0.22),
          width: moonR * 0.38,
          height: moonR * 0.28,
        ),
        marePaint,
      );
      canvas.drawCircle(
        Offset(moonCenter.dx + moonR * 0.14, moonCenter.dy - moonR * 0.34),
        moonR * 0.12,
        marePaint,
      );
    }

    // 2 wispy moonlit twilight cloud bands drifting calmly (1 exact cycle)
    const clouds = [
      (0.70, 0.27, 0.24, 0.022, 0.0),
      (0.32, 0.19, 0.20, 0.018, 3.1),
    ];
    for (final (cxFrac, cyFrac, wFrac, hFrac, phase) in clouds) {
      final drift = math.sin(theta + phase) * size.width * 0.028;
      final cx = size.width * cxFrac + drift;
      final cy = size.height * cyFrac;
      final cw = size.width * wFrac;
      final ch = (size.height * hFrac).clamp(8.0, 24.0);
      final cloudRect = Rect.fromCenter(center: Offset(cx, cy), width: cw, height: ch);
      final cloudPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFF28193B).withValues(alpha: (0.48 * scale).clamp(0.0, 0.65)),
            const Color(0xFF1F1230).withValues(alpha: (0.40 * scale).clamp(0.0, 0.58)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.28, 0.72, 1.0],
        ).createShader(cloudRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(cloudRect, Radius.circular(ch * 0.5)),
        cloudPaint,
      );
    }
  }

  void _paintDistantHillsAndMist(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
  ) {
    final w = size.width;
    final h = size.height;

    // Distant twilight hills
    final farHills = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.20, h * 0.70, w * 0.42, h * 0.76)
      ..quadraticBezierTo(w * 0.68, h * 0.65, w * 0.88, h * 0.74)
      ..quadraticBezierTo(w * 0.95, h * 0.76, w, h * 0.73)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(farHills, Paint()..color = const Color(0xFF160E24));

    // Soft rolling valley mist band between far and foreground ridges
    final mistShift = math.sin(theta) * h * 0.01;
    final mistRect = Rect.fromLTWH(0, h * 0.68 + mistShift, w, h * 0.24);
    final mistPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFF473064).withValues(alpha: (0.16 * scale).clamp(0.0, 0.24)),
          accentColor.withValues(alpha: (0.04 * scale).clamp(0.0, 0.08)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.42, 0.72, 1.0],
      ).createShader(mistRect);
    canvas.drawRect(mistRect, mistPaint);
  }

  void _paintHauntedManor(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    // Right-center hilltop silhouette supporting the manor
    final manorHill = Path()
      ..moveTo(w * 0.42, h)
      ..quadraticBezierTo(w * 0.62, h * 0.75, w * 0.76, h * 0.75)
      ..quadraticBezierTo(w * 0.90, h * 0.75, w, h * 0.83)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(manorHill, Paint()..color = const Color(0xFF0F091A));

    // Victorian haunted manor silhouette
    final mx = w * 0.74;
    final my = h * 0.755;
    final unit = (size.shortestSide * 0.015).clamp(4.0, 12.0);
    final manorPaint = Paint()..color = const Color(0xFF0A0612);

    // Main central wing
    final mainRect = Rect.fromLTWH(mx - unit * 3.8, my - unit * 4.4, unit * 7.6, unit * 5.0);
    canvas.drawRect(mainRect, manorPaint);

    // Steep central gable roof
    final mainRoof = Path()
      ..moveTo(mx - unit * 4.5, my - unit * 4.3)
      ..lineTo(mx - unit * 0.4, my - unit * 7.6)
      ..lineTo(mx + unit * 4.4, my - unit * 4.3)
      ..close();
    canvas.drawPath(mainRoof, manorPaint);

    // Left witch-hat turret tower
    final towerRect = Rect.fromLTWH(mx - unit * 6.0, my - unit * 6.4, unit * 2.5, unit * 7.0);
    canvas.drawRect(towerRect, manorPaint);
    final spire = Path()
      ..moveTo(mx - unit * 6.5, my - unit * 6.3)
      ..lineTo(mx - unit * 4.8, my - unit * 10.6)
      ..lineTo(mx - unit * 3.0, my - unit * 6.3)
      ..close();
    canvas.drawPath(spire, manorPaint);

    // Right crooked attic wing & chimney
    final wingRect = Rect.fromLTWH(mx + unit * 3.4, my - unit * 3.2, unit * 2.8, unit * 3.8);
    canvas.drawRect(wingRect, manorPaint);
    final wingRoof = Path()
      ..moveTo(mx + unit * 3.2, my - unit * 3.1)
      ..lineTo(mx + unit * 4.9, my - unit * 5.5)
      ..lineTo(mx + unit * 6.6, my - unit * 3.1)
      ..close();
    canvas.drawPath(wingRoof, manorPaint);
    canvas.drawRect(
      Rect.fromLTWH(mx + unit * 2.0, my - unit * 7.1, unit * 0.85, unit * 2.4),
      manorPaint,
    );

    // 3 softly breathing candlelit lancet windows
    final flicker1 = 0.78 + 0.22 * math.sin(theta * 2.0 + 0.5);
    final flicker2 = 0.80 + 0.20 * math.cos(theta * 3.0 + 1.9);
    final windows = [
      (mx - unit * 5.1, my - unit * 5.0, unit * 0.7, unit * 1.4, flicker1),
      (mx - unit * 1.6, my - unit * 3.2, unit * 0.9, unit * 1.5, flicker2),
      (mx + unit * 1.0, my - unit * 3.2, unit * 0.9, unit * 1.5, flicker1),
    ];
    for (final (wx, wy, ww, wh, f) in windows) {
      final wRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(wx, wy, ww, wh),
        topLeft: Radius.circular(ww * 0.5),
        topRight: Radius.circular(ww * 0.5),
      );
      if (!compact) {
        final glowCenter = Offset(wx + ww * 0.5, wy + wh * 0.5);
        canvas.drawCircle(
          glowCenter,
          unit * 2.2,
          Paint()
            ..shader = RadialGradient(
              colors: [
                primaryColor.withValues(alpha: (0.22 * f * scale).clamp(0.0, 0.34)),
                Colors.transparent,
              ],
            ).createShader(Rect.fromCircle(center: glowCenter, radius: unit * 2.2)),
        );
      }
      canvas.drawRRect(
        wRect,
        Paint()..color = Color.lerp(primaryColor, const Color(0xFFFFE599), 0.55)!.withValues(alpha: (0.85 * f).clamp(0.4, 0.95)),
      );
    }
  }

  void _paintForegroundRidgeTreeAndLantern(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    const fgColor = Color(0xFF08050E);

    // Foreground rolling cemetery/manor ridge
    final ridge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.83)
      ..quadraticBezierTo(w * 0.24, h * 0.80, w * 0.48, h * 0.89)
      ..quadraticBezierTo(w * 0.75, h * 0.95, w, h * 0.86)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(ridge, Paint()..color = fgColor);

    // Sculpted gnarled ancient oak framing the left foreground
    final tx = w * 0.06;
    final ty = h * 0.86;
    final treeH = (h * 0.34).clamp(50.0, 260.0);
    final trunk = Path()
      ..moveTo(tx - treeH * 0.08, h)
      ..quadraticBezierTo(tx - treeH * 0.04, ty - treeH * 0.35, tx + treeH * 0.02, ty - treeH * 0.65)
      ..quadraticBezierTo(tx + treeH * 0.14, ty - treeH * 0.86, tx + treeH * 0.32, ty - treeH * 0.94)
      ..quadraticBezierTo(tx + treeH * 0.14, ty - treeH * 0.78, tx + treeH * 0.08, ty - treeH * 0.58)
      ..quadraticBezierTo(tx + treeH * 0.22, ty - treeH * 0.62, tx + treeH * 0.36, ty - treeH * 0.55)
      ..quadraticBezierTo(tx + treeH * 0.18, ty - treeH * 0.52, tx + treeH * 0.07, ty - treeH * 0.40)
      ..quadraticBezierTo(tx + treeH * 0.05, ty - treeH * 0.16, tx + treeH * 0.11, h)
      ..close();
    canvas.drawPath(trunk, Paint()..color = fgColor);

    if (!compact) {
      // Twisting upper branches
      final branchPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..color = fgColor;
      final b1 = Path()
        ..moveTo(tx + treeH * 0.06, ty - treeH * 0.64)
        ..quadraticBezierTo(tx - treeH * 0.06, ty - treeH * 0.88, tx - treeH * 0.16, ty - treeH * 0.96);
      canvas.drawPath(b1, branchPaint..strokeWidth = (treeH * 0.024).clamp(2.0, 5.5));

      final b2 = Path()
        ..moveTo(tx + treeH * 0.18, ty - treeH * 0.82)
        ..quadraticBezierTo(tx + treeH * 0.24, ty - treeH * 0.98, tx + treeH * 0.36, ty - treeH * 1.04);
      canvas.drawPath(b2, branchPaint..strokeWidth = (treeH * 0.016).clamp(1.4, 3.8));

      // Subtle wrought-iron picket fence along the mid-left path
      final fencePaint = Paint()
        ..strokeWidth = 1.4
        ..color = const Color(0xFF0C0714);
      final fenceStartX = w * 0.24;
      final fenceEndX = w * 0.46;
      const pickets = 9;
      for (var i = 0; i <= pickets; i++) {
        final frac = i / pickets;
        final px = fenceStartX + (fenceEndX - fenceStartX) * frac;
        final py = h * (0.855 + frac * 0.038);
        canvas.drawLine(Offset(px, py + 12), Offset(px, py - 12), fencePaint);
      }
      canvas.drawLine(
        Offset(fenceStartX, h * 0.852),
        Offset(fenceEndX, h * 0.890),
        fencePaint..strokeWidth = 1.1,
      );

      // Carved glowing Jack-o'-Lantern perched near the oak path
      final jx = w * 0.19;
      final jy = h * 0.852;
      final jr = (size.shortestSide * 0.020).clamp(8.0, 16.0);
      final lanternPulse = 0.82 + 0.18 * math.sin(theta * 3.0 + 1.1);

      // Warm amber ground & halo spill
      final spillR = jr * 4.2;
      canvas.drawCircle(
        Offset(jx, jy),
        spillR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              primaryColor.withValues(alpha: (0.24 * lanternPulse * scale).clamp(0.0, 0.36)),
              primaryColor.withValues(alpha: (0.08 * lanternPulse * scale).clamp(0.0, 0.14)),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: Offset(jx, jy), radius: spillR)),
      );

      // Pumpkin stem + oval shell
      canvas.drawLine(
        Offset(jx, jy - jr * 0.75),
        Offset(jx + jr * 0.18, jy - jr * 1.18),
        Paint()
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF284D36),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(jx, jy), width: jr * 2.1, height: jr * 1.65),
        Paint()..color = const Color(0xFFB84A10),
      );

      // Glowing carved face
      final faceColor = Color.lerp(primaryColor, const Color(0xFFFFF0A8), 0.65)!
          .withValues(alpha: (0.92 * lanternPulse).clamp(0.6, 1.0));
      final facePaint = Paint()..color = faceColor;
      final lEye = Path()
        ..moveTo(jx - jr * 0.52, jy - jr * 0.05)
        ..lineTo(jx - jr * 0.30, jy - jr * 0.38)
        ..lineTo(jx - jr * 0.12, jy - jr * 0.05)
        ..close();
      final rEye = Path()
        ..moveTo(jx + jr * 0.12, jy - jr * 0.05)
        ..lineTo(jx + jr * 0.30, jy - jr * 0.38)
        ..lineTo(jx + jr * 0.52, jy - jr * 0.05)
        ..close();
      canvas.drawPath(lEye, facePaint);
      canvas.drawPath(rEye, facePaint);

      final mouth = Path()
        ..moveTo(jx - jr * 0.52, jy + jr * 0.24)
        ..quadraticBezierTo(jx, jy + jr * 0.62, jx + jr * 0.52, jy + jr * 0.24);
      canvas.drawPath(
        mouth,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = faceColor,
      );
    }
  }

  void _paintGlidingBats(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final batPaint = Paint()
      ..color = const Color(0xFF0A0613).withValues(alpha: (0.85 * scale).clamp(0.0, 0.92));
    final list = compact ? _bats.take(2) : _bats;

    for (final b in list) {
      final bx = size.width * (b.centerX + math.cos(theta + b.phase) * b.orbitX);
      final by = size.height * (b.centerY + math.sin(theta + b.phase) * b.orbitY);
      final flap = math.sin(theta * b.flapCycles + b.phase);
      final wingY = flap * b.size * 0.34;
      final s = compact ? b.size * 0.72 : b.size;

      final bat = Path()
        ..moveTo(bx, by)
        ..quadraticBezierTo(bx - s * 0.55, by - s * 0.42 + wingY, bx - s, by + wingY * 0.8)
        ..quadraticBezierTo(bx - s * 0.55, by + s * 0.18, bx - s * 0.14, by + s * 0.10)
        ..lineTo(bx, by + s * 0.24)
        ..lineTo(bx + s * 0.14, by + s * 0.10)
        ..quadraticBezierTo(bx + s * 0.55, by + s * 0.18, bx + s, by + wingY * 0.8)
        ..quadraticBezierTo(bx + s * 0.55, by - s * 0.42 + wingY, bx, by)
        ..close();
      canvas.drawPath(bat, batPaint);
    }
  }

  void _paintSpectralWisps(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
  ) {
    const wisps = [
      (0.37, 0.74, 0.018, 0.015, 0.6),
      (0.56, 0.79, 0.015, 0.014, 3.7),
    ];

    for (final (wx, wy, dx, dy, phase) in wisps) {
      final cx = size.width * (wx + math.sin(theta + phase) * dx);
      final cy = size.height * (wy + math.cos(theta + phase) * dy);
      final pulse = 0.68 + 0.32 * math.sin(theta * 2.0 + phase);
      final r = (size.shortestSide * 0.036).clamp(14.0, 32.0);

      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              accentColor.withValues(alpha: (0.18 * pulse * scale).clamp(0.0, 0.26)),
              accentColor.withValues(alpha: (0.06 * pulse * scale).clamp(0.0, 0.10)),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        2.2,
        Paint()..color = const Color(0xFFE9FFF2).withValues(alpha: (0.65 * pulse * scale).clamp(0.0, 0.82)),
      );
    }
  }

  void _paintEmbers(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _embers.take(6) : _embers;
    for (final e in list) {
      final cx = size.width * e.x + math.sin(theta + e.phase) * e.driftX;
      final cy = size.height * e.y + math.cos(theta + e.phase) * e.driftY;
      final pulse = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(theta * e.pulseCycles + e.phase));
      final color = e.isAmber ? primaryColor : accentColor;
      final alpha = (0.46 * pulse * scale).clamp(0.0, 0.75);

      canvas.drawCircle(
        Offset(cx, cy),
        e.radius * 3.0,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha * 0.45),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: e.radius * 3.0)),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        e.radius,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  void _paintCornerCobwebs(Canvas canvas, Size size, double scale) {
    final webPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = const Color(0xFFC5B3D6).withValues(alpha: (0.12 * scale).clamp(0.0, 0.16));

    final webR = (size.shortestSide * 0.13).clamp(44.0, 96.0);
    _drawCornerWeb(canvas, Offset.zero, webR, webPaint, flipX: false);
    _drawCornerWeb(canvas, Offset(size.width, 0), webR, webPaint, flipX: true);
  }

  void _drawCornerWeb(
    Canvas canvas,
    Offset corner,
    double radius,
    Paint paint, {
    required bool flipX,
  }) {
    final xDir = flipX ? -1.0 : 1.0;
    for (var i = 0; i < 5; i++) {
      final angle = (i / 4.0) * math.pi * 0.5;
      canvas.drawLine(
        corner,
        Offset(corner.dx + math.cos(angle) * radius * xDir, corner.dy + math.sin(angle) * radius),
        paint,
      );
    }
    final startAngle = flipX ? math.pi * 0.5 : 0.0;
    for (var ring = 1; ring <= 3; ring++) {
      final r = radius * (ring / 3.0);
      canvas.drawArc(
        Rect.fromCircle(center: corner, radius: r),
        startAngle,
        math.pi * 0.5,
        false,
        paint,
      );
    }
  }

  void _paintMidnightVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final vignette = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.05),
        radius: 1.06,
        colors: [
          Colors.transparent,
          const Color(0xFF07040C).withValues(alpha: 0.44),
        ],
        stops: const [0.58, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant _HalloweenPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
