import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/purple_rain_flagship.dart';
import 'theme.dart';

// ============================================================================
// PURPLE RAIN THEME BUILDER — VELVET AMETHYST STORM & MOONLIT RAIN-GLASS
// ============================================================================

AppTheme buildPurpleRainTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.ralewayTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Luminous Amethyst Lavender (~8.6:1 with ink, ~8.0:1 on surface, ~7.0:1 on surfaceVariant)
  // + Electric Orchid-Rose (~9.3:1 with ink, ~8.6:1 on surface, ~7.5:1 on surfaceVariant).
  const primary = Color(0xFFC599FF);
  const primaryVariant = Color(0xFF9F6BF2);
  const accent = Color(0xFFF48CEB);
  const background = Color(0xFF10091E);
  const surface = Color(0xFF1A102E);
  const surfaceVariant = Color(0xFF261942);
  const textPrimary = Color(0xFFF3EEFF);
  const textSecondary = Color(0xFFC1B3DE);

  return AppTheme(
    type: ThemeType.purpleRain,
    isDark: true,

    // Primary: luminous amethyst lavender
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF150924),

    // Accent: electric orchid-rose
    accentColor: accent,
    onAccent: const Color(0xFF1C081B),

    // Backgrounds: velvet storm-indigo ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: moonlit rain-mist white & soft storm lavender
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF756594),

    // UI colors
    divider: const Color(0xFF3E2D63),
    toolbarColor: surface,
    error: const Color(0xFFFF7A98),
    success: const Color(0xFF66E2B8),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF332454),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30C599FF),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Raleway poetic atmospheric headings + Inter clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.9,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.75,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.purpleRain,
    flagship: buildPurpleRainFlagshipConfig(),
  );
}

// ============================================================================
// PURPLE RAIN BACKGROUND — STATELESS ZERO-BLUR VELVET AMETHYST STORM
// ============================================================================

class PurpleRainBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  /// Optional legacy controls retained for API compatibility.
  final double motion;
  final double density;
  final bool showLightning;
  final bool showSplashes;

  const PurpleRainBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
    this.motion = 0.5,
    this.density = 0.6,
    this.showLightning = false,
    this.showSplashes = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = enableAnimation && !disableAnimations && motion > 0.0;

    final controller = useAnimationController(
      duration: ThemeType.purpleRain.animationDuration,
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

    final scene = useMemoized(_PurpleRainSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _PurpleRainPainter(
          progress: controller,
          scene: scene,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
          showSplashes: showSplashes,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _StormCloudSpec {
  final double x0;
  final double yFrac;
  final double widthFrac;
  final double heightFrac;
  final double alpha;

  const _StormCloudSpec({
    required this.x0,
    required this.yFrac,
    required this.widthFrac,
    required this.heightFrac,
    required this.alpha,
  });
}

class _RainStreakSpec {
  final double x0;
  final double y0;
  final double depth; // 0 = far, 1 = near
  final int fallCycles;
  final int windCycles;
  final double lengthFrac;
  final bool isOrchid;

  const _RainStreakSpec({
    required this.x0,
    required this.y0,
    required this.depth,
    required this.fallCycles,
    required this.windCycles,
    required this.lengthFrac,
    required this.isOrchid,
  });
}

class _PuddleRippleSpec {
  final double xFrac;
  final double yFrac;
  final double maxRadius;
  final int cycles;
  final double phase;
  final bool isOrchid;

  const _PuddleRippleSpec({
    required this.xFrac,
    required this.yFrac,
    required this.maxRadius,
    required this.cycles,
    required this.phase,
    required this.isOrchid,
  });
}

class _PurpleRainSceneData {
  final List<_StormCloudSpec> clouds;
  final List<_RainStreakSpec> rain;
  final List<_PuddleRippleSpec> ripples;

  const _PurpleRainSceneData({
    required this.clouds,
    required this.rain,
    required this.ripples,
  });

  factory _PurpleRainSceneData.generate() {
    final rng = math.Random(198407);

    const clouds = <_StormCloudSpec>[
      _StormCloudSpec(x0: 0.12, yFrac: 0.11, widthFrac: 0.56, heightFrac: 0.16, alpha: 0.30),
      _StormCloudSpec(x0: 0.54, yFrac: 0.08, widthFrac: 0.62, heightFrac: 0.18, alpha: 0.28),
      _StormCloudSpec(x0: 0.84, yFrac: 0.16, widthFrac: 0.48, heightFrac: 0.14, alpha: 0.24),
      _StormCloudSpec(x0: 0.34, yFrac: 0.21, widthFrac: 0.46, heightFrac: 0.13, alpha: 0.20),
    ];

    final rain = List<_RainStreakSpec>.generate(38, (i) {
      final depth = rng.nextDouble();
      return _RainStreakSpec(
        x0: rng.nextDouble(),
        y0: rng.nextDouble(),
        depth: depth,
        fallCycles: 4 + (depth * 4).round(),
        windCycles: 1,
        lengthFrac: 0.022 + depth * 0.028,
        isOrchid: i % 4 == 0,
      );
    });

    const ripples = <_PuddleRippleSpec>[
      _PuddleRippleSpec(xFrac: 0.16, yFrac: 0.91, maxRadius: 26, cycles: 5, phase: 0.00, isOrchid: false),
      _PuddleRippleSpec(xFrac: 0.34, yFrac: 0.94, maxRadius: 32, cycles: 4, phase: 0.22, isOrchid: true),
      _PuddleRippleSpec(xFrac: 0.52, yFrac: 0.92, maxRadius: 28, cycles: 6, phase: 0.45, isOrchid: false),
      _PuddleRippleSpec(xFrac: 0.68, yFrac: 0.95, maxRadius: 34, cycles: 4, phase: 0.63, isOrchid: true),
      _PuddleRippleSpec(xFrac: 0.82, yFrac: 0.91, maxRadius: 24, cycles: 5, phase: 0.81, isOrchid: false),
      _PuddleRippleSpec(xFrac: 0.43, yFrac: 0.96, maxRadius: 30, cycles: 5, phase: 0.33, isOrchid: false),
    ];

    return _PurpleRainSceneData(
      clouds: clouds,
      rain: rain,
      ripples: ripples,
    );
  }
}

class _PurpleRainPainter extends CustomPainter {
  final Animation<double> progress;
  final _PurpleRainSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool showSplashes;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFF0A0515);
  static const Color _skyUpper = Color(0xFF150B2B);
  static const Color _skyMid = Color(0xFF241242);
  static const Color _skyLow = Color(0xFF311854);
  static const Color _cloudBody = Color(0xFF1A0E33);
  static const Color _horizonDark = Color(0xFF0C0618);
  static const Color _rainSilver = Color(0xFFD9E4FF);

  _PurpleRainPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.showSplashes,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.value;
    final alphaScale = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintStormSkyAndMoonbreak(canvas, size, t, alphaScale);
    _paintStormClouds(canvas, size, t, alphaScale);
    _paintHorizonAndLamps(canvas, size, t, alphaScale);
    _paintReflectivePavementAndRipples(canvas, size, t, alphaScale);
    _paintAmethystRain(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintStormSkyAndMoonbreak(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyUpper, _skyMid, _skyLow],
          const [0.0, 0.34, 0.68, 1.0],
        ),
    );

    // Zero-blur silver-lavender moonbreak glowing behind the storm cloud deck
    final moonCenter = Offset(size.width * 0.76, size.height * 0.20);
    final breathe = 0.94 + 0.06 * math.sin(_twoPi * t);
    final haloR = (size.longestSide * 0.42).clamp(64.0, 460.0) * breathe;

    canvas.drawCircle(
      moonCenter,
      haloR,
      Paint()
        ..shader = ui.Gradient.radial(
          moonCenter,
          haloR,
          [
            _rainSilver.withValues(alpha: (0.20 * alphaScale).clamp(0.0, 0.32)),
            primaryColor.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.24)),
            accentColor.withValues(alpha: (0.06 * alphaScale).clamp(0.0, 0.12)),
            Colors.transparent,
          ],
          const [0.0, 0.28, 0.58, 1.0],
        ),
    );

    // Soft moon disc veiled in cloud mist
    final discR = (size.shortestSide * 0.048).clamp(12.0, 34.0);
    canvas.drawCircle(
      moonCenter,
      discR,
      Paint()..color = _rainSilver.withValues(alpha: (0.42 * alphaScale).clamp(0.0, 0.62)),
    );
  }

  void _paintStormClouds(Canvas canvas, Size size, double t, double alphaScale) {
    final cloudPaint = Paint()..style = PaintingStyle.fill;
    for (final c in scene.clouds) {
      final w = size.width * c.widthFrac;
      final h = size.height * c.heightFrac;
      final span = size.width + w * 1.2;
      final cx = ((c.x0 + t) % 1.0) * span - w * 0.6;
      final cy = c.yFrac * size.height;
      final radius = math.max(w * 0.55, 1.0);

      cloudPaint.shader = ui.Gradient.radial(
        Offset(cx, cy),
        radius,
        [
          _cloudBody.withValues(alpha: (c.alpha * alphaScale).clamp(0.0, 0.46)),
          primaryColor.withValues(alpha: (0.07 * alphaScale).clamp(0.0, 0.14)),
          Colors.transparent,
        ],
        const [0.0, 0.62, 1.0],
      );

      canvas.save();
      canvas.translate(cx, cy);
      canvas.scale(1.0, (h / w).clamp(0.18, 0.45));
      canvas.translate(-cx, -cy);
      canvas.drawCircle(Offset(cx, cy), radius, cloudPaint);
      canvas.restore();
    }
  }

  void _paintHorizonAndLamps(Canvas canvas, Size size, double t, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final horizonY = h * 0.87;

    // Soft distant rain-misted hills / rooftops silhouette
    final horizon = Path()
      ..moveTo(0, horizonY)
      ..lineTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.16, h * 0.74, w * 0.34, h * 0.80)
      ..quadraticBezierTo(w * 0.54, h * 0.85, w * 0.72, h * 0.77)
      ..quadraticBezierTo(w * 0.88, h * 0.73, w, h * 0.81)
      ..lineTo(w, horizonY)
      ..close();
    canvas.drawPath(horizon, Paint()..color = _horizonDark.withValues(alpha: 0.90));

    // Three distant glowing streetlamp rain halos along the wet horizon
    final lamps = [
      (x: 0.20, y: 0.83, col: primaryColor, phase: 0.4),
      (x: 0.56, y: 0.84, col: accentColor, phase: 2.1),
      (x: 0.84, y: 0.82, col: _rainSilver, phase: 4.3),
    ];

    for (final l in lamps) {
      final center = Offset(w * l.x, h * l.y);
      final hum = 0.88 + 0.12 * math.sin(_twoPi * 2.0 * t + l.phase);
      final haloR = (size.shortestSide * 0.085).clamp(18.0, 68.0) * hum;

      canvas.drawCircle(
        center,
        haloR,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            haloR,
            [
              l.col.withValues(alpha: (0.28 * alphaScale).clamp(0.0, 0.42)),
              l.col.withValues(alpha: 0.0),
            ],
          ),
      );
      canvas.drawCircle(
        center,
        2.0,
        Paint()..color = Colors.white.withValues(alpha: (0.72 * hum * alphaScale).clamp(0.0, 0.88)),
      );
    }
  }

  void _paintReflectivePavementAndRipples(Canvas canvas, Size size, double t, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final topY = h * 0.87;

    canvas.drawRect(
      Rect.fromLTWH(0, topY, w, h - topY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, topY),
          Offset(0, h),
          const [Color(0xFF140B26), Color(0xFF090412)],
        ),
    );

    // Subtle specular reflection columns beneath the distant lamps
    final reflections = [
      (x: 0.20, col: primaryColor),
      (x: 0.56, col: accentColor),
      (x: 0.84, col: _rainSilver),
    ];
    for (final r in reflections) {
      final cx = w * r.x;
      canvas.drawRect(
        Rect.fromLTWH(cx - 16, topY, 32, h - topY),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, topY),
            Offset(cx, h),
            [
              r.col.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.26)),
              r.col.withValues(alpha: 0.0),
            ],
          ),
      );
    }

    // Concentric expanding oval raindrop ripples on the wet pavement
    if (!showSplashes) return;
    final ripplePaint = Paint()..style = PaintingStyle.stroke;

    for (final rp in scene.ripples) {
      final prog = (rp.phase + t * rp.cycles) % 1.0;
      final fade = (1.0 - prog) * math.sin(prog * math.pi).clamp(0.0, 1.0);
      if (fade < 0.03) continue;

      final rx = rp.xFrac * w;
      final ry = rp.yFrac * h;
      final rad = rp.maxRadius * (0.20 + 0.80 * prog);
      final col = rp.isOrchid ? accentColor : primaryColor;

      ripplePaint
        ..strokeWidth = (1.2 - prog * 0.6).clamp(0.5, 1.2)
        ..color = col.withValues(alpha: (0.42 * fade * alphaScale).clamp(0.0, 0.58));
      canvas.drawOval(Rect.fromCenter(center: Offset(rx, ry), width: rad * 2.4, height: rad * 0.65), ripplePaint);
    }
  }

  void _paintAmethystRain(Canvas canvas, Size size, double t, double alphaScale) {
    final rainPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final drop in scene.rain) {
      final yNorm = (drop.y0 + t * drop.fallCycles) % 1.0;
      final xNorm = (drop.x0 + t * drop.windCycles) % 1.0;

      final x = (-0.06 + xNorm * 1.12) * size.width;
      final y = (-0.06 + yNorm * 1.02) * size.height;
      final len = (drop.lengthFrac * size.height).clamp(10.0, 34.0);
      final slant = len * 0.16;

      final col = drop.isOrchid ? accentColor : (drop.depth > 0.55 ? primaryColor : _rainSilver);
      final alpha = (0.10 + drop.depth * 0.20) * alphaScale;

      rainPaint
        ..strokeWidth = 0.75 + drop.depth * 0.75
        ..color = col.withValues(alpha: alpha.clamp(0.0, 0.36));
      canvas.drawLine(Offset(x, y), Offset(x + slant, y + len), rainPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.46),
          size.longestSide * 0.86,
          [
            Colors.transparent,
            const Color(0xFF0A0515).withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.36)),
            const Color(0xFF05020C).withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.72)),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _PurpleRainPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.showSplashes != showSplashes ||
        oldDelegate.scene != scene;
  }
}
