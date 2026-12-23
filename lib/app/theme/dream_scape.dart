import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/dreamscape_flagship.dart';
import 'theme.dart';

// ============================================================================
// DREAMSCAPE THEME BUILDER — CELESTIAL CLOUD-MIST, IRIS VIOLET & DREAM ROSE
// ============================================================================

AppTheme buildDreamscapeTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.quicksandTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);

  // Deep Iris Violet (~7.35:1 on surface, ~6.21:1 on surfaceVariant)
  // + Deep Dream Rose (~6.20:1 on surface, ~5.25:1 on surfaceVariant).
  const primary = Color(0xFF6E3BA8);
  const primaryVariant = Color(0xFF552A87);
  const accent = Color(0xFFB4275E);
  const background = Color(0xFFFAF6FF);
  const surface = Color(0xFFFFFFFF);
  const surfaceVariant = Color(0xFFF2E8FF);
  const textPrimary = Color(0xFF2B1F3D);
  const textSecondary = Color(0xFF58466E);

  return AppTheme(
    type: ThemeType.dreamscape,
    isDark: false,

    // Primary: deep iris violet
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: deep dream rose
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: pearl cloud & lavender mist ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep twilight plum & dusk lavender
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF9B8AAD),

    // UI colors
    divider: const Color(0xFFDFCEF2),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFC62828),
    success: const Color(0xFF217A4B),
    warning: const Color(0xFFB55D08),

    // Grid colors
    gridLine: const Color(0xFFE7DAF6),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B6E3BA8),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Quicksand airy celestial headings + Plus Jakarta Sans body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.35,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.dreamscape,
    flagship: buildDreamscapeFlagshipConfig(),
  );
}

// ============================================================================
// DREAMSCAPE BACKGROUND — STATELESS ZERO-BLUR CELESTIAL CLOUD-MIST
// ============================================================================

class DreamscapeBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const DreamscapeBackground({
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
      duration: ThemeType.dreamscape.animationDuration,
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

    final scene = useMemoized(_DreamSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _DreamscapePainter(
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

class _MistOrbSpec {
  final double xFrac;
  final double yFrac;
  final double radiusFrac;
  final int driftCycles;
  final double phase;
  final bool isRose;

  const _MistOrbSpec({
    required this.xFrac,
    required this.yFrac,
    required this.radiusFrac,
    required this.driftCycles,
    required this.phase,
    required this.isRose,
  });
}

class _CloudClusterSpec {
  final double x0;
  final double yFrac;
  final double sizeFrac;
  final int driftCycles;
  final double alpha;

  const _CloudClusterSpec({
    required this.x0,
    required this.yFrac,
    required this.sizeFrac,
    required this.driftCycles,
    required this.alpha,
  });
}

class _SparkleSpec {
  final double xFrac;
  final double yFrac;
  final double size;
  final int twinkleCycles;
  final double phase;
  final bool isRose;

  const _SparkleSpec({
    required this.xFrac,
    required this.yFrac,
    required this.size,
    required this.twinkleCycles,
    required this.phase,
    required this.isRose,
  });
}

class _DreamBubbleSpec {
  final double x0;
  final double y0;
  final int riseCycles;
  final int wobbleCycles;
  final double wobbleAmp;
  final double radius;
  final double phase;
  final bool isRose;

  const _DreamBubbleSpec({
    required this.x0,
    required this.y0,
    required this.riseCycles,
    required this.wobbleCycles,
    required this.wobbleAmp,
    required this.radius,
    required this.phase,
    required this.isRose,
  });
}

class _DreamSceneData {
  final List<_MistOrbSpec> mistOrbs;
  final List<_CloudClusterSpec> clouds;
  final List<_SparkleSpec> sparkles;
  final List<_DreamBubbleSpec> bubbles;

  const _DreamSceneData({
    required this.mistOrbs,
    required this.clouds,
    required this.sparkles,
    required this.bubbles,
  });

  factory _DreamSceneData.generate() {
    final rng = math.Random(77412);

    const mistOrbs = <_MistOrbSpec>[
      _MistOrbSpec(xFrac: 0.24, yFrac: 0.28, radiusFrac: 0.36, driftCycles: 1, phase: 0.3, isRose: false),
      _MistOrbSpec(xFrac: 0.74, yFrac: 0.64, radiusFrac: 0.38, driftCycles: 1, phase: 2.8, isRose: true),
    ];

    const clouds = <_CloudClusterSpec>[
      _CloudClusterSpec(x0: 0.08, yFrac: 0.16, sizeFrac: 0.056, driftCycles: 1, alpha: 0.34),
      _CloudClusterSpec(x0: 0.36, yFrac: 0.28, sizeFrac: 0.048, driftCycles: 1, alpha: 0.28),
      _CloudClusterSpec(x0: 0.64, yFrac: 0.19, sizeFrac: 0.060, driftCycles: 1, alpha: 0.32),
      _CloudClusterSpec(x0: 0.85, yFrac: 0.42, sizeFrac: 0.044, driftCycles: 1, alpha: 0.24),
      _CloudClusterSpec(x0: 0.22, yFrac: 0.54, sizeFrac: 0.042, driftCycles: 1, alpha: 0.22),
    ];

    final sparkles = List<_SparkleSpec>.generate(14, (i) {
      return _SparkleSpec(
        xFrac: 0.06 + rng.nextDouble() * 0.88,
        yFrac: 0.06 + rng.nextDouble() * 0.74,
        size: 1.2 + rng.nextDouble() * 1.6,
        twinkleCycles: 1 + (i % 2),
        phase: rng.nextDouble() * math.pi * 2.0,
        isRose: i % 3 == 0,
      );
    });

    final bubbles = List<_DreamBubbleSpec>.generate(7, (i) {
      return _DreamBubbleSpec(
        x0: 0.10 + (i / 7.0) * 0.80 + (rng.nextDouble() - 0.5) * 0.06,
        y0: (i / 7.0 + rng.nextDouble() * 0.15) % 1.0,
        riseCycles: 1,
        wobbleCycles: 1,
        wobbleAmp: 3.0 + rng.nextDouble() * 4.0,
        radius: 4.5 + rng.nextDouble() * 6.0,
        phase: rng.nextDouble() * math.pi * 2.0,
        isRose: i.isOdd,
      );
    });

    return _DreamSceneData(
      mistOrbs: mistOrbs,
      clouds: clouds,
      sparkles: sparkles,
      bubbles: bubbles,
    );
  }
}

class _DreamscapePainter extends CustomPainter {
  final Animation<double> progress;
  final _DreamSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFFEEE6FF);
  static const Color _skyMid = Color(0xFFFAF8FF);
  static const Color _skyBottom = Color(0xFFFDEAF2);
  static const Color _irisSoft = Color(0xFF9F7AEA);
  static const Color _roseSoft = Color(0xFFEA7BA4);
  static const Color _periwinkle = Color(0xFF8CB4F0);

  _DreamscapePainter({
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

    _paintSkyAndMist(canvas, size, t, alphaScale);
    _paintCrescentAndSparkles(canvas, size, t, alphaScale);
    _paintClouds(canvas, size, t, alphaScale);
    _paintSilkRibbons(canvas, size, t, alphaScale);
    _paintBubbles(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintSkyAndMist(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyMid, _skyBottom],
          const [0.0, 0.52, 1.0],
        ),
    );

    // Zero-blur radial ethereal mist orbs (ultra-slow breathing drift)
    for (final orb in scene.mistOrbs) {
      final dx = math.sin(_twoPi * orb.driftCycles * t + orb.phase) * size.width * 0.03;
      final dy = math.cos(_twoPi * orb.driftCycles * t + orb.phase) * size.height * 0.025;
      final center = Offset(orb.xFrac * size.width + dx, orb.yFrac * size.height + dy);
      final radius = (size.shortestSide * orb.radiusFrac).clamp(48.0, 320.0);
      final tint = orb.isRose ? _roseSoft : _irisSoft;

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              tint.withValues(alpha: (0.11 * alphaScale).clamp(0.0, 0.20)),
              tint.withValues(alpha: (0.04 * alphaScale).clamp(0.0, 0.08)),
              tint.withValues(alpha: 0.0),
            ],
            const [0.0, 0.50, 1.0],
          ),
      );
    }
  }

  void _paintCrescentAndSparkles(Canvas canvas, Size size, double t, double alphaScale) {
    // Subtle translucent crescent dream moon in upper right
    final moonCenter = Offset(size.width * 0.82, size.height * 0.16);
    final moonR = (size.shortestSide * 0.048).clamp(12.0, 34.0);
    final breathe = 0.97 + 0.03 * math.sin(_twoPi * t);

    canvas.drawCircle(
      moonCenter,
      moonR * 2.8 * breathe,
      Paint()
        ..shader = ui.Gradient.radial(
          moonCenter,
          moonR * 2.8 * breathe,
          [
            Colors.white.withValues(alpha: (0.48 * alphaScale).clamp(0.0, 0.68)),
            _irisSoft.withValues(alpha: (0.12 * alphaScale).clamp(0.0, 0.22)),
            _irisSoft.withValues(alpha: 0.0),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );

    final outer = Path()..addOval(Rect.fromCircle(center: moonCenter, radius: moonR * breathe));
    final cutout = Path()
      ..addOval(Rect.fromCircle(
        center: moonCenter + Offset(moonR * 0.42, -moonR * 0.22),
        radius: moonR * 0.84 * breathe,
      ));
    final crescent = Path.combine(PathOperation.difference, outer, cutout);
    canvas.drawPath(
      crescent,
      Paint()..color = Colors.white.withValues(alpha: (0.76 * alphaScale).clamp(0.0, 0.92)),
    );

    // 14 soft distant starlight sparkles
    final dotPaint = Paint()..style = PaintingStyle.fill;
    final crossPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;

    for (final s in scene.sparkles) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * s.twinkleCycles * t + s.phase));
      final pos = Offset(s.xFrac * size.width, s.yFrac * size.height);
      final col = s.isRose ? accentColor : primaryColor;

      dotPaint.color = col.withValues(alpha: (0.18 * twinkle * alphaScale).clamp(0.0, 0.30));
      canvas.drawCircle(pos, s.size * 0.68, dotPaint);

      if (twinkle > 0.78) {
        final len = s.size * 1.7;
        crossPaint.color = col.withValues(alpha: (0.20 * twinkle * alphaScale).clamp(0.0, 0.32));
        canvas.drawLine(pos + Offset(-len, 0), pos + Offset(len, 0), crossPaint);
        canvas.drawLine(pos + Offset(0, -len), pos + Offset(0, len), crossPaint);
      }
    }
  }

  void _paintClouds(Canvas canvas, Size size, double t, double alphaScale) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final c in scene.clouds) {
      final r = (size.shortestSide * c.sizeFrac).clamp(16.0, 56.0);
      final span = size.width + r * 4.4;
      final x = ((c.x0 + t * c.driftCycles) % 1.0) * span - r * 2.2;
      final y = c.yFrac * size.height;

      paint.color = Colors.white.withValues(alpha: (c.alpha * alphaScale).clamp(0.0, 0.58));
      canvas.drawCircle(Offset(x, y), r, paint);
      canvas.drawCircle(Offset(x - r * 0.62, y + r * 0.22), r * 0.72, paint);
      canvas.drawCircle(Offset(x + r * 0.64, y + r * 0.16), r * 0.80, paint);
    }
  }

  void _paintSilkRibbons(Canvas canvas, Size size, double t, double alphaScale) {
    final steps = (size.width / 24).ceil().clamp(12, 64);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Single serene horizon silk veil drifting lazily on 1 exact cycle
    final baseY = size.height * 0.66;
    final amp = (size.height * 0.016).clamp(5.0, 14.0);
    final path = Path();

    for (var s = 0; s <= steps; s++) {
      final frac = s / steps;
      final x = frac * size.width;
      final y = baseY + math.sin(frac * _twoPi + _twoPi * t) * amp;
      if (s == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final shimmer = 0.75 + 0.25 * math.sin(_twoPi * t);
    paint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width, 0),
      [
        primaryColor.withValues(alpha: 0.0),
        primaryColor.withValues(alpha: (0.10 * shimmer * alphaScale).clamp(0.0, 0.18)),
        accentColor.withValues(alpha: (0.09 * shimmer * alphaScale).clamp(0.0, 0.16)),
        _periwinkle.withValues(alpha: (0.09 * shimmer * alphaScale).clamp(0.0, 0.16)),
        accentColor.withValues(alpha: 0.0),
      ],
      const [0.0, 0.28, 0.52, 0.76, 1.0],
    );
    canvas.drawPath(path, paint);
  }

  void _paintBubbles(Canvas canvas, Size size, double t, double alphaScale) {
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95;
    final specPaint = Paint()..style = PaintingStyle.fill;

    for (final b in scene.bubbles) {
      final prog = (b.y0 + t * b.riseCycles) % 1.0;
      final y = size.height * (1.05 - prog * 1.10);
      final wobble = math.sin(_twoPi * b.wobbleCycles * t + b.phase) * b.wobbleAmp;
      final x = b.x0 * size.width + wobble;

      final edgeFade = math.sin(prog * math.pi).clamp(0.0, 1.0);
      final alpha = (edgeFade * alphaScale).clamp(0.0, 1.2);
      if (alpha < 0.04) continue;

      final r = b.radius * (0.85 + 0.15 * intensity);
      final center = Offset(x, y);
      final col = b.isRose ? _roseSoft : _irisSoft;

      fillPaint.color = col.withValues(alpha: (0.11 * alpha).clamp(0.0, 0.22));
      canvas.drawCircle(center, r, fillPaint);

      rimPaint.color = col.withValues(alpha: (0.28 * alpha).clamp(0.0, 0.44));
      canvas.drawCircle(center, r, rimPaint);

      specPaint.color = Colors.white.withValues(alpha: (0.58 * alpha).clamp(0.0, 0.78));
      canvas.drawCircle(center + Offset(-r * 0.30, -r * 0.30), r * 0.24, specPaint);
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
            _irisSoft.withValues(alpha: (0.09 * alphaScale).clamp(0.0, 0.16)),
          ],
          const [0.64, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _DreamscapePainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
