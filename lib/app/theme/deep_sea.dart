import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/deep_sea_flagship.dart';
import 'theme.dart';

// ============================================================================
// DEEP SEA THEME BUILDER — ABYSSAL BIOLUMINESCENT TRENCH & BATHYSPHERE
// ============================================================================

AppTheme buildDeepSeaTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.exo2TextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Bioluminescent Sea-Cyan (~13.0:1 on onPrimary, ~12.9:1 on surface, ~10.9:1 on surfaceVariant)
  // + Electric Abyssal Azure (~8.6:1 on onAccent, ~8.5:1 on surface, ~7.2:1 on surfaceVariant).
  const primary = Color(0xFF2EF2D4);
  const primaryVariant = Color(0xFF12C4AB);
  const onPrimary = Color(0xFF04161A);
  const accent = Color(0xFF58B8FF);
  const onAccent = Color(0xFF061324);

  const background = Color(0xFF050B16);
  const surface = Color(0xFF0B1526);
  const surfaceVariant = Color(0xFF13233B);
  const textPrimary = Color(0xFFE4F8FC);
  const textSecondary = Color(0xFF9BC4D4);

  return AppTheme(
    type: ThemeType.deepSea,
    isDark: true,

    // Primary: bioluminescent sea-cyan
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: electric abyssal azure
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: midnight abyssal navy surface ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: pearl-cyan & oceanic mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF557587),

    // UI colors
    divider: const Color(0xFF253D5E),
    toolbarColor: surface,
    error: const Color(0xFFFF6B7A),
    success: const Color(0xFF3BE8B0),
    warning: const Color(0xFFFFBF47),

    // Grid colors
    gridLine: const Color(0xFF1D3352),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF07101E),
    selectionOutline: primary,
    selectionFill: const Color(0x332EF2D4),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Exo 2 submersible display headings + Inter crisp UI body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.45,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.deepSea,
    flagship: buildDeepSeaFlagshipConfig(),
  );
}

// ============================================================================
// DEEP SEA BACKGROUND — STATELESS ZERO-BLUR ABYSSAL TRENCH & JELLYFISH CANVAS
// ============================================================================

class DeepSeaBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const DeepSeaBackground({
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
      duration: ThemeType.deepSea.animationDuration,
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
        painter: _DeepSeaPainter(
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

class _JellyfishSpec {
  final double x;
  final double y;
  final double radiusFactor;
  final double driftX;
  final double driftY;
  final double phase;
  final double opacity;
  final int tentacles;
  final bool warmCyan;

  const _JellyfishSpec({
    required this.x,
    required this.y,
    required this.radiusFactor,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.opacity,
    required this.tentacles,
    required this.warmCyan,
  });
}

class _BubbleSpec {
  final double x;
  final double startY;
  final double radius;
  final double swayAmp;
  final double phase;
  final double opacity;

  const _BubbleSpec({
    required this.x,
    required this.startY,
    required this.radius,
    required this.swayAmp,
    required this.phase,
    required this.opacity,
  });
}

class _PlanktonSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int pulseCycles;
  final bool isCyan;

  const _PlanktonSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.pulseCycles,
    required this.isCyan,
  });
}

class _DeepSeaPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _DeepSeaPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 3 sculpted bioluminescent jellyfish across staggered depth planes
  static const _jellyfish = <_JellyfishSpec>[
    _JellyfishSpec(
      x: 0.21,
      y: 0.30,
      radiusFactor: 0.044,
      driftX: 0.016,
      driftY: 0.024,
      phase: 0.4,
      opacity: 0.88,
      tentacles: 6,
      warmCyan: true,
    ),
    _JellyfishSpec(
      x: 0.79,
      y: 0.46,
      radiusFactor: 0.036,
      driftX: 0.014,
      driftY: 0.020,
      phase: 2.5,
      opacity: 0.78,
      tentacles: 5,
      warmCyan: false,
    ),
    _JellyfishSpec(
      x: 0.65,
      y: 0.21,
      radiusFactor: 0.023,
      driftX: 0.011,
      driftY: 0.015,
      phase: 4.3,
      opacity: 0.56,
      tentacles: 4,
      warmCyan: true,
    ),
  ];

  // 12 calm rising micro-bubbles on exact 1-cycle vertical wrap
  static const _bubbles = <_BubbleSpec>[
    _BubbleSpec(x: 0.08, startY: 0.14, radius: 1.8, swayAmp: 5.0, phase: 0.3, opacity: 0.30),
    _BubbleSpec(x: 0.16, startY: 0.68, radius: 2.6, swayAmp: 7.0, phase: 1.4, opacity: 0.36),
    _BubbleSpec(x: 0.24, startY: 0.88, radius: 1.5, swayAmp: 4.0, phase: 2.8, opacity: 0.26),
    _BubbleSpec(x: 0.33, startY: 0.42, radius: 2.2, swayAmp: 6.0, phase: 0.9, opacity: 0.32),
    _BubbleSpec(x: 0.41, startY: 0.77, radius: 1.4, swayAmp: 4.5, phase: 3.9, opacity: 0.24),
    _BubbleSpec(x: 0.50, startY: 0.26, radius: 2.0, swayAmp: 5.5, phase: 5.1, opacity: 0.28),
    _BubbleSpec(x: 0.59, startY: 0.61, radius: 2.5, swayAmp: 6.5, phase: 1.9, opacity: 0.34),
    _BubbleSpec(x: 0.68, startY: 0.92, radius: 1.6, swayAmp: 4.2, phase: 4.6, opacity: 0.26),
    _BubbleSpec(x: 0.76, startY: 0.34, radius: 2.3, swayAmp: 6.0, phase: 2.3, opacity: 0.32),
    _BubbleSpec(x: 0.84, startY: 0.74, radius: 1.7, swayAmp: 5.0, phase: 0.7, opacity: 0.28),
    _BubbleSpec(x: 0.90, startY: 0.50, radius: 2.4, swayAmp: 6.2, phase: 3.4, opacity: 0.34),
    _BubbleSpec(x: 0.95, startY: 0.19, radius: 1.4, swayAmp: 4.0, phase: 5.7, opacity: 0.24),
  ];

  // 16 softly pulsing bioluminescent plankton motes
  static const _plankton = <_PlanktonSpec>[
    _PlanktonSpec(x: 0.09, y: 0.24, radius: 1.5, driftX: 6, driftY: 5, phase: 0.2, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.14, y: 0.56, radius: 1.2, driftX: 5, driftY: 6, phase: 1.1, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.21, y: 0.76, radius: 1.6, driftX: 7, driftY: 4, phase: 2.3, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.29, y: 0.19, radius: 1.3, driftX: 6, driftY: 5, phase: 3.5, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.36, y: 0.64, radius: 1.4, driftX: 5, driftY: 6, phase: 4.7, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.43, y: 0.38, radius: 1.1, driftX: 4, driftY: 5, phase: 0.8, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.49, y: 0.81, radius: 1.7, driftX: 6, driftY: 4, phase: 1.9, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.56, y: 0.27, radius: 1.3, driftX: 5, driftY: 5, phase: 2.9, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.62, y: 0.58, radius: 1.5, driftX: 7, driftY: 4, phase: 4.1, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.69, y: 0.74, radius: 1.2, driftX: 5, driftY: 6, phase: 5.2, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.74, y: 0.16, radius: 1.4, driftX: 6, driftY: 4, phase: 0.6, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.81, y: 0.66, radius: 1.6, driftX: 5, driftY: 5, phase: 1.7, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.86, y: 0.32, radius: 1.3, driftX: 6, driftY: 5, phase: 3.1, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.91, y: 0.79, radius: 1.5, driftX: 4, driftY: 6, phase: 4.4, pulseCycles: 2, isCyan: false),
    _PlanktonSpec(x: 0.31, y: 0.85, radius: 1.3, driftX: 5, driftY: 4, phase: 5.5, pulseCycles: 1, isCyan: true),
    _PlanktonSpec(x: 0.53, y: 0.48, radius: 1.2, driftX: 5, driftY: 5, phase: 2.6, pulseCycles: 2, isCyan: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintWaterColumn(canvas, size, scale);
    _paintTwilightRays(canvas, size, theta, scale);
    _paintAbyssalCurrentRibbon(canvas, size, theta, scale);
    _paintOceanFloorAndVents(canvas, size, theta, scale, compact);
    _paintTrenchCanyonWalls(canvas, size, theta, scale, compact);

    if (scale > 0.05) {
      _paintJellyfish(canvas, size, theta, scale, compact);
      if (!compact) {
        _paintBubbles(canvas, size, t, theta, scale);
      }
      _paintPlankton(canvas, size, theta, scale, compact);
    }

    _paintAbyssalVignette(canvas, size);
  }

  void _paintWaterColumn(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    final waterPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0C2240),
          Color(0xFF071529),
          Color(0xFF050D1A),
          Color(0xFF030710),
        ],
        stops: [0.0, 0.36, 0.74, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, waterPaint);

    // Distant sunlit surface shimmer from above
    final surfaceCenter = Offset(size.width * 0.52, -size.height * 0.08);
    final surfaceRadius = size.longestSide * 0.62;
    final surfaceGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: (0.14 * scale).clamp(0.0, 0.24)),
          primaryColor.withValues(alpha: (0.06 * scale).clamp(0.0, 0.14)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.42, 1.0],
      ).createShader(Rect.fromCircle(center: surfaceCenter, radius: surfaceRadius));
    canvas.drawCircle(surfaceCenter, surfaceRadius, surfaceGlow);
  }

  void _paintTwilightRays(Canvas canvas, Size size, double theta, double scale) {
    const rayConfigs = [
      (0.24, 0.08, 0.72, 0.0, true),
      (0.51, 0.11, 0.80, 2.1, false),
      (0.76, 0.08, 0.68, 4.2, true),
    ];

    for (final (originX, widthFrac, lengthFrac, phase, isCyan) in rayConfigs) {
      final sway = math.sin(theta + phase) * 0.032;
      final topX = size.width * (originX + sway * 0.4);
      final bottomX = size.width * (originX + 0.08 + sway);
      final topHalfW = size.width * widthFrac * 0.38;
      final bottomHalfW = size.width * widthFrac * 1.15;
      final bottomY = size.height * lengthFrac;

      final pulse = 0.78 + 0.22 * math.sin(theta + phase);
      final rayColor = isCyan ? primaryColor : accentColor;
      final alpha = (0.065 * pulse * scale).clamp(0.0, 0.12);

      final path = Path()
        ..moveTo(topX - topHalfW, 0)
        ..lineTo(topX + topHalfW, 0)
        ..lineTo(bottomX + bottomHalfW, bottomY)
        ..lineTo(bottomX - bottomHalfW, bottomY)
        ..close();

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            rayColor.withValues(alpha: alpha),
            rayColor.withValues(alpha: alpha * 0.36),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, bottomY));

      canvas.drawPath(path, paint);
    }
  }

  void _paintAbyssalCurrentRibbon(Canvas canvas, Size size, double theta, double scale) {
    final baseY = size.height * 0.62;
    final amp = size.height * 0.035;
    final path = Path();
    const steps = 28;

    for (var i = 0; i <= steps; i++) {
      final frac = i / steps;
      final x = size.width * frac;
      final y = baseY +
          math.sin(frac * _tau * 1.5 - theta) * amp +
          math.cos(frac * _tau * 2.5 + theta) * (amp * 0.32);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          accentColor.withValues(alpha: (0.10 * scale).clamp(0.0, 0.18)),
          primaryColor.withValues(alpha: (0.14 * scale).clamp(0.0, 0.22)),
          accentColor.withValues(alpha: (0.09 * scale).clamp(0.0, 0.16)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.24, 0.52, 0.78, 1.0],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, ribbonPaint);
  }

  void _paintOceanFloorAndVents(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    // Far basalt ridge
    final farRidge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.85)
      ..lineTo(w * 0.16, h * 0.81)
      ..lineTo(w * 0.30, h * 0.86)
      ..lineTo(w * 0.45, h * 0.79)
      ..lineTo(w * 0.60, h * 0.85)
      ..lineTo(w * 0.76, h * 0.80)
      ..lineTo(w * 0.90, h * 0.84)
      ..lineTo(w, h * 0.82)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(farRidge, Paint()..color = const Color(0xFF071324));

    // Hydrothermal vents glowing softly along the distant ridge
    if (!compact) {
      const vents = [
        (0.37, 0.84, 0.8),
        (0.68, 0.83, 3.6),
      ];
      for (final (vx, vy, phase) in vents) {
        final center = Offset(w * vx, h * vy);
        final pulse = 0.75 + 0.25 * math.sin(theta + phase);
        final glowR = (size.shortestSide * 0.11).clamp(24.0, 92.0);

        final ventGlow = Paint()
          ..shader = RadialGradient(
            colors: [
              primaryColor.withValues(alpha: (0.15 * pulse * scale).clamp(0.0, 0.24)),
              accentColor.withValues(alpha: (0.07 * pulse * scale).clamp(0.0, 0.12)),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: center, radius: glowR));
        canvas.drawCircle(center, glowR, ventGlow);

        // Chimney silhouette
        final chimney = Path()
          ..moveTo(center.dx - 11, h)
          ..lineTo(center.dx - 5, center.dy + 2)
          ..lineTo(center.dx - 3, center.dy - 4)
          ..lineTo(center.dx + 3, center.dy - 4)
          ..lineTo(center.dx + 5, center.dy + 2)
          ..lineTo(center.dx + 12, h)
          ..close();
        canvas.drawPath(chimney, Paint()..color = const Color(0xFF040A14));

        // Mineral core gleam at vent mouth
        canvas.drawCircle(
          Offset(center.dx, center.dy - 3.5),
          2.2,
          Paint()..color = primaryColor.withValues(alpha: (0.52 * pulse * scale).clamp(0.0, 0.75)),
        );
      }
    }

    // Foreground seabed slope
    final foreBed = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.90)
      ..quadraticBezierTo(w * 0.22, h * 0.87, w * 0.44, h * 0.92)
      ..quadraticBezierTo(w * 0.72, h * 0.96, w, h * 0.88)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(foreBed, Paint()..color = const Color(0xFF040914));
  }

  void _paintTrenchCanyonWalls(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    // Left abyssal basalt cliff
    final leftWall = Path()
      ..moveTo(0, h * 0.18)
      ..lineTo(w * 0.05, h * 0.28)
      ..lineTo(w * 0.03, h * 0.44)
      ..lineTo(w * 0.09, h * 0.58)
      ..lineTo(w * 0.07, h * 0.73)
      ..lineTo(w * 0.15, h * 0.87)
      ..lineTo(w * 0.19, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFF040A15));

    // Right abyssal basalt cliff
    final rightWall = Path()
      ..moveTo(w, h * 0.22)
      ..lineTo(w * 0.94, h * 0.34)
      ..lineTo(w * 0.97, h * 0.49)
      ..lineTo(w * 0.90, h * 0.63)
      ..lineTo(w * 0.93, h * 0.77)
      ..lineTo(w * 0.84, h * 0.90)
      ..lineTo(w * 0.80, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFF040A15));

    // Subtle bioluminescent ledge rim highlights & tube-anemone polyps
    if (!compact) {
      const polyps = [
        (0.088, 0.585, 0.5, true),
        (0.125, 0.815, 2.2, false),
        (0.902, 0.635, 3.8, true),
        (0.865, 0.855, 5.1, false),
      ];
      for (final (px, py, phase, isCyan) in polyps) {
        final pos = Offset(w * px, h * py);
        final pulse = 0.6 + 0.4 * math.sin(theta + phase);
        final color = isCyan ? primaryColor : accentColor;
        canvas.drawCircle(
          pos,
          6.5,
          Paint()
            ..shader = RadialGradient(
              colors: [
                color.withValues(alpha: (0.24 * pulse * scale).clamp(0.0, 0.38)),
                Colors.transparent,
              ],
            ).createShader(Rect.fromCircle(center: pos, radius: 6.5)),
        );
        canvas.drawCircle(
          pos,
          1.4,
          Paint()..color = color.withValues(alpha: (0.72 * pulse * scale).clamp(0.0, 0.90)),
        );
      }
    }
  }

  void _paintJellyfish(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final minDim = size.shortestSide;
    final list = compact ? _jellyfish.take(2) : _jellyfish;

    for (final spec in list) {
      final cx = size.width * (spec.x + math.sin(theta + spec.phase) * spec.driftX);
      final cy = size.height * (spec.y + math.cos(theta + spec.phase) * spec.driftY);

      // Gentle bell contraction on exact 2 slow cycles over 76s
      final pulse = math.sin(theta * 2.0 + spec.phase);
      final baseR = (minDim * spec.radiusFactor).clamp(11.0, 46.0);
      final rx = baseR * (1.0 + pulse * 0.07);
      final ry = baseR * (0.76 - pulse * 0.05);
      final coreColor = spec.warmCyan ? primaryColor : accentColor;
      final rimColor = spec.warmCyan ? accentColor : primaryColor;
      final alpha = (spec.opacity * scale).clamp(0.0, 1.0);

      // 1. Soft zero-blur radial bioluminescent halo
      final haloR = baseR * 2.5;
      final haloPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            coreColor.withValues(alpha: 0.18 * alpha),
            rimColor.withValues(alpha: 0.06 * alpha),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: haloR));
      canvas.drawCircle(Offset(cx, cy), haloR, haloPaint);

      // 2. Undulating translucent trailing tentacles (drawn behind bell lip)
      final tentacleLen = baseR * (compact ? 2.1 : 2.9);
      for (var i = 0; i < spec.tentacles; i++) {
        final frac = spec.tentacles == 1 ? 0.5 : i / (spec.tentacles - 1);
        final attachX = cx + (frac - 0.5) * rx * 1.48;
        final attachY = cy + ry * 0.14;
        final isCenter = (frac - 0.5).abs() < 0.25;
        final len = tentacleLen * (isCenter ? 1.08 : 0.82);
        final sway1 = math.sin(theta * 2.0 + spec.phase + i * 0.9) * baseR * 0.26;
        final sway2 = math.cos(theta * 2.0 + spec.phase + i * 1.1) * baseR * 0.34;

        final tentaclePath = Path()
          ..moveTo(attachX, attachY)
          ..cubicTo(
            attachX + sway1,
            attachY + len * 0.35,
            attachX - sway2 * 0.7,
            attachY + len * 0.70,
            attachX + sway2,
            attachY + len,
          );

        final tPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isCenter ? 1.35 : 0.95
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              coreColor.withValues(alpha: (isCenter ? 0.46 : 0.34) * alpha),
              rimColor.withValues(alpha: 0.16 * alpha),
              Colors.transparent,
            ],
            stops: const [0.0, 0.6, 1.0],
          ).createShader(Rect.fromLTWH(attachX - baseR, attachY, baseR * 2, len));
        canvas.drawPath(tentaclePath, tPaint);
      }

      // 3. Sculpted scalloped bell dome
      final bellPath = Path()
        ..moveTo(cx - rx, cy + ry * 0.14)
        ..cubicTo(
          cx - rx * 1.02,
          cy - ry * 0.96,
          cx + rx * 1.02,
          cy - ry * 0.96,
          cx + rx,
          cy + ry * 0.14,
        )
        ..quadraticBezierTo(cx + rx * 0.55, cy + ry * 0.34, cx + rx * 0.22, cy + ry * 0.16)
        ..quadraticBezierTo(cx, cy + ry * 0.34, cx - rx * 0.22, cy + ry * 0.16)
        ..quadraticBezierTo(cx - rx * 0.55, cy + ry * 0.34, cx - rx, cy + ry * 0.14)
        ..close();

      final bellRect = Rect.fromCenter(center: Offset(cx, cy - ry * 0.25), width: rx * 2, height: ry * 1.5);
      final bellFill = Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.35),
          radius: 0.95,
          colors: [
            const Color(0xFFE4F8FC).withValues(alpha: 0.46 * alpha),
            coreColor.withValues(alpha: 0.34 * alpha),
            rimColor.withValues(alpha: 0.14 * alpha),
          ],
          stops: const [0.0, 0.46, 1.0],
        ).createShader(bellRect);
      canvas.drawPath(bellPath, bellFill);

      // Luminous outer rim stroke
      final bellStroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = coreColor.withValues(alpha: 0.56 * alpha);
      canvas.drawPath(bellPath, bellStroke);

      // 4. Delicate radial ribs & inner bioluminescent nucleus
      final ribPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..color = const Color(0xFFE4F8FC).withValues(alpha: 0.28 * alpha);
      for (final ribOffset in const [-0.48, -0.16, 0.16, 0.48]) {
        final ribPath = Path()
          ..moveTo(cx, cy - ry * 0.72)
          ..quadraticBezierTo(
            cx + rx * ribOffset * 0.75,
            cy - ry * 0.28,
            cx + rx * ribOffset,
            cy + ry * 0.14,
          );
        canvas.drawPath(ribPath, ribPaint);
      }

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy - ry * 0.22),
          width: rx * 0.52,
          height: ry * 0.36,
        ),
        Paint()..color = const Color(0xFFE4F8FC).withValues(alpha: 0.32 * alpha),
      );
    }
  }

  void _paintBubbles(
    Canvas canvas,
    Size size,
    double t,
    double theta,
    double scale,
  ) {
    for (final b in _bubbles) {
      // Exact 1-cycle continuous upward wrap
      final yFrac = (b.startY - t + 1.0) % 1.0;
      final edgeFade = math.sin(yFrac * math.pi).clamp(0.0, 1.0);
      final alpha = (b.opacity * edgeFade * scale).clamp(0.0, 0.55);
      if (alpha < 0.01) continue;

      final cx = size.width * b.x + math.sin(theta * 2.0 + b.phase) * b.swayAmp;
      final cy = size.height * yFrac;

      canvas.drawCircle(
        Offset(cx, cy),
        b.radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..color = accentColor.withValues(alpha: alpha),
      );
      canvas.drawCircle(
        Offset(cx - b.radius * 0.32, cy - b.radius * 0.32),
        b.radius * 0.28,
        Paint()..color = const Color(0xFFE4F8FC).withValues(alpha: alpha * 1.15),
      );
    }
  }

  void _paintPlankton(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _plankton.take(7) : _plankton;
    for (final p in list) {
      final cx = size.width * p.x + math.sin(theta + p.phase) * p.driftX;
      final cy = size.height * p.y + math.cos(theta + p.phase) * p.driftY;
      final pulse = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(theta * p.pulseCycles + p.phase));
      final color = p.isCyan ? primaryColor : accentColor;
      final alpha = (0.48 * pulse * scale).clamp(0.0, 0.78);

      canvas.drawCircle(
        Offset(cx, cy),
        p.radius * 3.0,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha * 0.45),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: p.radius * 3.0)),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        p.radius,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  void _paintAbyssalVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final vignette = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.05),
        radius: 1.05,
        colors: [
          Colors.transparent,
          const Color(0xFF02060E).withValues(alpha: 0.42),
        ],
        stops: const [0.58, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant _DeepSeaPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
