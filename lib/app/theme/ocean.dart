import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/ocean_flagship.dart';
import 'theme.dart';

// ============================================================================
// OCEAN THEME BUILDER — SUNLIT COASTAL HORIZON & MARITIME LIGHTHOUSE
// ============================================================================

AppTheme buildOceanTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Deep Cerulean Maritime Blue (~6.2:1 on onPrimary/surface, ~5.5:1 on surfaceVariant)
  // + Lighthouse Vermilion-Coral (~5.4:1 on onAccent/surface, ~4.7:1 on surfaceVariant).
  const primary = Color(0xFF03649E);
  const primaryVariant = Color(0xFF024D7A);
  const accent = Color(0xFFB84214);
  const background = Color(0xFFEFF8FC);
  const surface = Color(0xFFFAFDFF);
  const surfaceVariant = Color(0xFFDFEFF7);
  const textPrimary = Color(0xFF062D42);
  const textSecondary = Color(0xFF2C566E);

  return AppTheme(
    type: ThemeType.ocean,
    isDark: false,

    // Primary: deep cerulean maritime blue
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: lighthouse vermilion-coral
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: sunlit sea-foam ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep oceanic navy & maritime slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF6D93A8),

    // UI colors
    divider: const Color(0xFFBADCEB),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFBA2536),
    success: const Color(0xFF0C6B50),
    warning: const Color(0xFF945608),

    // Grid colors
    gridLine: const Color(0xFFCCE7F4),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B03649E),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Plus Jakarta Sans coastal headings + Inter crisp UI body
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
    geometry: AppThemeGeometry.ocean,
    flagship: buildOceanFlagshipConfig(),
  );
}

// ============================================================================
// OCEAN BACKGROUND — STATELESS ZERO-BLUR COASTAL HORIZON & LIGHTHOUSE CANVAS
// ============================================================================

class OceanBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const OceanBackground({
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
      duration: ThemeType.ocean.animationDuration,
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
        painter: _OceanPainter(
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

class _SparkleSpec {
  final double x;
  final double y;
  final double width;
  final double phase;
  final int cycles;

  const _SparkleSpec({
    required this.x,
    required this.y,
    required this.width,
    required this.phase,
    required this.cycles,
  });
}

class _OceanPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _OceanPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 12 calm sunlit water glints across the rolling swells
  static const _sparkles = <_SparkleSpec>[
    _SparkleSpec(x: 0.12, y: 0.74, width: 10, phase: 0.3, cycles: 1),
    _SparkleSpec(x: 0.21, y: 0.71, width: 14, phase: 1.4, cycles: 2),
    _SparkleSpec(x: 0.28, y: 0.78, width: 12, phase: 2.5, cycles: 1),
    _SparkleSpec(x: 0.36, y: 0.73, width: 9, phase: 3.7, cycles: 2),
    _SparkleSpec(x: 0.45, y: 0.81, width: 13, phase: 4.8, cycles: 1),
    _SparkleSpec(x: 0.53, y: 0.75, width: 11, phase: 0.9, cycles: 2),
    _SparkleSpec(x: 0.62, y: 0.84, width: 14, phase: 2.0, cycles: 1),
    _SparkleSpec(x: 0.71, y: 0.76, width: 10, phase: 3.1, cycles: 2),
    _SparkleSpec(x: 0.80, y: 0.86, width: 12, phase: 4.3, cycles: 1),
    _SparkleSpec(x: 0.88, y: 0.80, width: 9, phase: 5.4, cycles: 2),
    _SparkleSpec(x: 0.18, y: 0.87, width: 11, phase: 1.7, cycles: 1),
    _SparkleSpec(x: 0.40, y: 0.90, width: 13, phase: 3.9, cycles: 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintCoastalSkyAndSun(canvas, size, scale);
    _paintTradeWindClouds(canvas, size, theta, scale, compact);
    _paintHeadlandAndLighthouse(canvas, size, theta, scale, compact);
    _paintHorizonAndSailboats(canvas, size, theta, scale, compact);
    _paintRollingOceanSwells(canvas, size, theta, scale, compact);
    if (!compact && scale > 0.05) {
      _paintGlidingGulls(canvas, size, theta, scale);
    }
  }

  void _paintCoastalSkyAndSun(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFD2EDFA),
          Color(0xFFE7F5FC),
          Color(0xFFF5FCFE),
          Color(0xFFE1F2FA),
        ],
        stops: [0.0, 0.34, 0.66, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Warm morning coastal sun halo in upper left
    final sunCenter = Offset(size.width * 0.21, size.height * 0.19);
    final sunR = (size.shortestSide * 0.062).clamp(11.0, 42.0);
    final coronaR = sunR * 3.4;

    canvas.drawCircle(
      sunCenter,
      coronaR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF7DB).withValues(alpha: (0.72 * scale).clamp(0.0, 0.85)),
            const Color(0xFFFFE5A8).withValues(alpha: (0.24 * scale).clamp(0.0, 0.34)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.42, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: coronaR)),
    );

    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFF3CC),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunR)),
    );
  }

  void _paintTradeWindClouds(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    const clouds = [
      (0.36, 0.17, 0.13, 0.0),
      (0.68, 0.23, 0.15, 2.2),
      (0.14, 0.31, 0.10, 4.4),
    ];
    final list = compact ? clouds.take(2) : clouds;

    for (final (cxFrac, cyFrac, wFrac, phase) in list) {
      final drift = math.sin(theta + phase) * size.width * 0.025;
      final cx = size.width * cxFrac + drift;
      final cy = size.height * cyFrac;
      final cw = (size.width * wFrac).clamp(32.0, 140.0);
      final ch = cw * 0.28;
      final cloudPaint = Paint()..color = Colors.white.withValues(alpha: (0.68 * scale).clamp(0.0, 0.78));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy + ch * 0.12), width: cw, height: ch * 0.75),
          Radius.circular(ch * 0.4),
        ),
        cloudPaint,
      );
      canvas.drawCircle(Offset(cx - cw * 0.20, cy - ch * 0.08), ch * 0.56, cloudPaint);
      canvas.drawCircle(Offset(cx + cw * 0.05, cy - ch * 0.22), ch * 0.68, cloudPaint);
      canvas.drawCircle(Offset(cx + cw * 0.26, cy - ch * 0.04), ch * 0.48, cloudPaint);
    }
  }

  void _paintHeadlandAndLighthouse(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.67;

    // Distant coastal headland promontory on right horizon
    final headland = Path()
      ..moveTo(w * 0.74, horizonY)
      ..quadraticBezierTo(w * 0.81, h * 0.60, w * 0.88, h * 0.605)
      ..quadraticBezierTo(w * 0.94, h * 0.61, w, h * 0.58)
      ..lineTo(w, horizonY + 8)
      ..lineTo(w * 0.74, horizonY + 8)
      ..close();
    canvas.drawPath(headland, Paint()..color = const Color(0xFF9BC6DB));

    if (!compact) {
      // Striped maritime lighthouse perched on headland crest
      final lx = w * 0.86;
      final ly = h * 0.605;
      final unit = (size.shortestSide * 0.011).clamp(3.8, 9.0);

      // Subtle breathing sunlit lighthouse beacon gleam
      final beaconPulse = 0.65 + 0.35 * math.sin(theta + 1.0);
      final lanternPos = Offset(lx, ly - unit * 6.8);
      canvas.drawCircle(
        lanternPos,
        unit * 4.2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFE599).withValues(alpha: (0.45 * beaconPulse * scale).clamp(0.0, 0.58)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: lanternPos, radius: unit * 4.2)),
      );

      // Tapered white tower silhouette
      final tower = Path()
        ..moveTo(lx - unit * 1.15, ly + 2)
        ..lineTo(lx - unit * 0.72, ly - unit * 6.0)
        ..lineTo(lx + unit * 0.72, ly - unit * 6.0)
        ..lineTo(lx + unit * 1.15, ly + 2)
        ..close();
      canvas.drawPath(tower, Paint()..color = const Color(0xFFFAFDFF));

      // Two coral-red maritime stripes on tower
      final stripePaint = Paint()..color = accentColor.withValues(alpha: 0.86);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(lx, ly - unit * 4.2), width: unit * 1.65, height: unit * 1.05),
        stripePaint,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(lx, ly - unit * 1.9), width: unit * 1.95, height: unit * 1.05),
        stripePaint,
      );

      // Gallery deck, lantern glass & coral cupola roof
      canvas.drawRect(
        Rect.fromCenter(center: Offset(lx, ly - unit * 6.0), width: unit * 1.9, height: unit * 0.38),
        Paint()..color = const Color(0xFF2C566E),
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(lx, ly - unit * 6.8), width: unit * 1.15, height: unit * 1.2),
        Paint()..color = const Color(0xFFFFF5CC),
      );
      final dome = Path()
        ..moveTo(lx - unit * 0.85, ly - unit * 7.4)
        ..lineTo(lx, ly - unit * 8.6)
        ..lineTo(lx + unit * 0.85, ly - unit * 7.4)
        ..close();
      canvas.drawPath(dome, stripePaint);
    }
  }

  void _paintHorizonAndSailboats(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.67;

    // Open ocean base water plane
    final seaRect = Rect.fromLTWH(0, horizonY, w, h - horizonY);
    canvas.drawRect(
      seaRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFBDE3F4),
            Color(0xFF9DD4ED),
            Color(0xFF7DC3E4),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(seaRect),
    );

    // 2 distant white-sail sloops bobbing serenely along the horizon
    if (!compact) {
      const boats = [
        (0.37, 0.688, 1.0, 0.5),
        (0.61, 0.676, 0.72, 3.3),
      ];
      for (final (bxFrac, byFrac, sizeMul, phase) in boats) {
        final bob = math.sin(theta * 2.0 + phase) * 1.6;
        final drift = math.sin(theta + phase) * 5.0;
        final bx = w * bxFrac + drift;
        final by = h * byFrac + bob;
        final s = (size.shortestSide * 0.016 * sizeMul).clamp(6.0, 14.0);

        // Hull
        final hull = Path()
          ..moveTo(bx - s * 0.85, by)
          ..lineTo(bx + s * 0.90, by)
          ..lineTo(bx + s * 0.60, by + s * 0.34)
          ..lineTo(bx - s * 0.62, by + s * 0.34)
          ..close();
        canvas.drawPath(hull, Paint()..color = primaryColor.withValues(alpha: 0.72));

        // Main sail & jib
        final mainSail = Path()
          ..moveTo(bx - s * 0.06, by - s * 0.08)
          ..lineTo(bx - s * 0.06, by - s * 1.45)
          ..lineTo(bx + s * 0.72, by - s * 0.08)
          ..close();
        canvas.drawPath(mainSail, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.92));

        final jib = Path()
          ..moveTo(bx - s * 0.14, by - s * 0.08)
          ..lineTo(bx - s * 0.14, by - s * 1.15)
          ..lineTo(bx - s * 0.68, by - s * 0.08)
          ..close();
        canvas.drawPath(jib, Paint()..color = const Color(0xFFE8F6FC).withValues(alpha: 0.88));
      }
    }
  }

  void _paintRollingOceanSwells(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    const swells = [
      (0.73, 0.014, 0.0, Color(0xFF8FD0EB), 0.50),
      (0.79, 0.017, 1.6, Color(0xFF5FB8E0), 0.44),
      (0.86, 0.020, 3.2, Color(0xFF339FD4), 0.38),
      (0.93, 0.022, 4.8, Color(0xFF157CB3), 0.34),
    ];

    const steps = 26;
    for (final (yFrac, ampFrac, phase, color, alpha) in swells) {
      final baseY = h * yFrac;
      final amp = (h * ampFrac).clamp(4.0, 18.0);

      final crestPath = Path();
      final fillPath = Path();

      for (var i = 0; i <= steps; i++) {
        final frac = i / steps;
        final x = w * frac;
        final y = baseY +
            math.sin(frac * _tau * 1.5 + theta + phase) * amp +
            math.cos(frac * _tau * 2.5 - theta + phase) * (amp * 0.28);
        if (i == 0) {
          crestPath.moveTo(x, y);
          fillPath.moveTo(x, y);
        } else {
          crestPath.lineTo(x, y);
          fillPath.lineTo(x, y);
        }
      }

      fillPath
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()..color = color.withValues(alpha: (alpha * scale).clamp(0.0, 0.56)),
      );

      // Delicate white seafoam crest edge
      canvas.drawPath(
        crestPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..color = Colors.white.withValues(alpha: (0.48 * scale).clamp(0.0, 0.65)),
      );
    }

    // Sparkling sunlit water glints
    final list = compact ? _sparkles.take(5) : _sparkles;
    for (final s in list) {
      final pulse = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(theta * s.cycles + s.phase));
      final sx = w * s.x + math.sin(theta + s.phase) * 4.0;
      final sy = h * s.y;
      final halfW = s.width * 0.5;
      canvas.drawLine(
        Offset(sx - halfW, sy),
        Offset(sx + halfW, sy),
        Paint()
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: (0.56 * pulse * scale).clamp(0.0, 0.72)),
      );
    }
  }

  void _paintGlidingGulls(Canvas canvas, Size size, double theta, double scale) {
    const gulls = [
      (0.47, 0.25, 0.045, 0.015, 7.5, 0.4),
      (0.54, 0.29, 0.038, 0.012, 6.0, 2.1),
      (0.72, 0.36, 0.034, 0.010, 5.2, 4.3),
    ];

    final gullPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF2C566E).withValues(alpha: (0.44 * scale).clamp(0.0, 0.58));

    for (final (cxFrac, cyFrac, ox, oy, wing, phase) in gulls) {
      final gx = size.width * (cxFrac + math.cos(theta + phase) * ox);
      final gy = size.height * (cyFrac + math.sin(theta + phase) * oy);
      final lift = math.sin(theta * 4.0 + phase) * 1.4;

      final path = Path()
        ..moveTo(gx - wing, gy + lift)
        ..quadraticBezierTo(gx - wing * 0.45, gy - wing * 0.42, gx, gy + 0.6)
        ..quadraticBezierTo(gx + wing * 0.45, gy - wing * 0.42, gx + wing, gy + lift);
      canvas.drawPath(path, gullPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OceanPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
