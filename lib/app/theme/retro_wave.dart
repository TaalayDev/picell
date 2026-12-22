import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'flagship/retro_wave_flagship.dart';
import 'theme.dart';

/// Calibrated Synthwave / Outrun flagship theme (Picell's default theme).
///
/// Pairs a deep midnight indigo-plum surface ladder and high-contrast
/// pearl-lavender UI typography with luminous laser magenta & electric cyan
/// accents so both the Home studio and Pixel/Rig editors stay legible for
/// long sessions without losing their unmistakable 80s synthwave identity.
AppTheme buildRetroWaveTheme() {
  final baseTextTheme = appBaseTextTheme();

  // Calibrated WCAG AA+ laser magenta (4.62:1 with pure white onPrimary).
  const primary = Color(0xFFE01872);
  const primaryVariant = Color(0xFFB8125E);
  const accent = Color(0xFF2CF6FF);

  // Ascending midnight indigo-plum tonal ladder: background < surface < surfaceVariant.
  const background = Color(0xFF090814);
  const surface = Color(0xFF131026);
  const surfaceVariant = Color(0xFF1E193A);

  // Cool pearl-lavender text: crisp readability without neon halation.
  const textPrimary = Color(0xFFF4EEFF);
  const textSecondary = Color(0xFFB3A6D4);
  const textDisabled = Color(0xFF665C87);

  return AppTheme(
    type: ThemeType.retroWave,
    isDark: true,
    // Primary colors — laser synth magenta
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,
    // Secondary colors — electric Outrun cyan
    accentColor: accent,
    onAccent: background,
    // Background & surface hierarchy
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,
    // Text colors
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: textDisabled,
    // UI colors
    divider: const Color(0xFF2E2654),
    toolbarColor: const Color(0xFF0E0C1D),
    error: const Color(0xFFFF3B6B), // Neon crimson
    success: const Color(0xFF3BFF9C), // Arcade mint
    warning: const Color(0xFFFFB830), // Sunset gold
    // Grid colors
    gridLine: const Color(0xFF262044),
    gridBackground: surface,
    // Canvas colors
    canvasBackground: const Color(0xFF0B0917),
    selectionOutline: const Color(0xFFFF2A85),
    selectionFill: const Color(0x33FF2A85),
    // Icon colors — clear visual hierarchy between active & idle tools
    activeIcon: const Color(0xFFFF2A85),
    inactiveIcon: const Color(0xFFA79BC9),
    // Typography
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: baseTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseTextTheme.titleSmall!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
      ),
      bodySmall: baseTextTheme.bodySmall!.copyWith(
        color: textSecondary,
      ),
      labelLarge: baseTextTheme.labelLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.retroWave,
    flagship: buildRetroWaveFlagshipConfig(),
  );
}

// ── Synthwave Animated Background ─────────────────────────────────────────────

/// Cinematic 80s Outrun background featuring:
/// - Twilight-to-midnight synth sky with precomputed two-tier twinkling stars
/// - Multi-stop Outrun sunset sun with progressively thicker horizon slices
/// - Layered low-poly dusk mountain silhouettes with neon rim highlights
/// - Seamless forward-scrolling quadratic perspective neon grid
/// - Subtle CRT scanline sheen and soft calming edge vignette
class RetroWaveBackground extends HookWidget {
  final AppTheme theme;

  /// Controls the visual intensity and motion amplitude.
  /// Recommended range: 0.0 to 1.0. Clamped between 0.0 and 2.0.
  final double intensity;

  /// Toggles animation on or off (also respects system reduced-motion setting).
  final bool enableAnimation;

  const RetroWaveBackground({
    super.key,
    required this.theme,
    this.intensity = 0.8,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final animate = enableAnimation && !reducedMotion;

    final controller = useAnimationController(
      duration: theme.type.animationDuration,
    );

    useEffect(() {
      if (animate) {
        controller.repeat();
      } else {
        controller.stop();
        controller.value = 0;
      }
      return null;
    }, [animate]);

    final t = useAnimation(controller);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _RetroWavePainter(
          t: t,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _StarSpec {
  final double x;
  final double y;
  final double phase;
  final double radius;
  final bool glint;

  const _StarSpec(this.x, this.y, this.phase, this.radius, this.glint);
}

class _RetroWavePainter extends CustomPainter {
  final double t; // Master animation loop progress in [0.0, 1.0).
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  const _RetroWavePainter({
    required this.t,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    this.animationEnabled = true,
  });

  // ── Precomputed static geometry (zero per-frame allocations) ─────────────
  static final List<_StarSpec> _stars = List.unmodifiable(
    List.generate(62, (i) {
      final rng = math.Random(1984 + i * 37);
      final isGlint = i < 14;
      return _StarSpec(
        rng.nextDouble(),
        rng.nextDouble() * 0.86,
        rng.nextDouble(),
        isGlint ? (1.1 + rng.nextDouble() * 0.8) : (0.55 + rng.nextDouble() * 0.65),
        isGlint,
      );
    }),
  );

  // Normalized (x, heightFraction) mountain ridges flanking the central sun.
  static const List<(double, double)> _farRidge = [
    (0.00, 0.07),
    (0.08, 0.14),
    (0.16, 0.09),
    (0.24, 0.19),
    (0.32, 0.11),
    (0.39, 0.06),
    (0.46, 0.025),
    (0.54, 0.025),
    (0.61, 0.07),
    (0.69, 0.15),
    (0.77, 0.21),
    (0.86, 0.11),
    (0.93, 0.16),
    (1.00, 0.08),
  ];

  static const List<(double, double)> _nearRidge = [
    (0.00, 0.05),
    (0.06, 0.09),
    (0.14, 0.045),
    (0.21, 0.11),
    (0.29, 0.06),
    (0.37, 0.03),
    (0.45, 0.01),
    (0.55, 0.01),
    (0.64, 0.04),
    (0.73, 0.12),
    (0.82, 0.065),
    (0.90, 0.10),
    (1.00, 0.04),
  ];

  // ── Synthwave palette constants ──────────────────────────────────────────
  static const _skyTop = Color(0xFF070612);
  static const _skyMid = Color(0xFF130B29);
  static const _skyHorizon = Color(0xFF2B1045);
  static const _floorDeep = Color(0xFF0A0718);

  static const _sunGold = Color(0xFFFFE26A);
  static const _sunCoral = Color(0xFFFF6A5B);
  static const _sunMagenta = Color(0xFFFF2A85);
  static const _violet = Color(0xFF9D5CFF);

  static const _mountainFar = Color(0xFF150D2D);
  static const _mountainNear = Color(0xFF0E091E);

  // Integer cycles ensure mathematically seamless loops at t = 0.0 / 1.0.
  static const double _sunPulseCycles = 2.0;
  static const int _gridScrollCycles = 4;

  double get _phase => 2 * math.pi * t;

  double _wave(double cycles, [double offset = 0]) => math.sin(cycles * _phase + offset);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final horizonY = size.height * 0.68;
    final vanishingX = size.width * 0.5;

    _paintSkyAndFloor(canvas, size, horizonY);
    _paintStars(canvas, size, horizonY);
    _paintHorizonBloom(canvas, size, horizonY, vanishingX);
    _paintSun(canvas, size, horizonY, vanishingX);
    _paintMountains(canvas, size, horizonY);
    _paintGrid(canvas, size, horizonY, vanishingX);
    _paintHorizonLine(canvas, size, horizonY);
    _paintScanLines(canvas, size);
    _paintVignette(canvas, size);
  }

  void _paintSkyAndFloor(Canvas canvas, Size size, double horizonY) {
    final skyRect = Rect.fromLTWH(0, 0, size.width, horizonY + 1);
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_skyTop, _skyMid, _skyHorizon],
        stops: [0.0, 0.62, 1.0],
      ).createShader(skyRect);
    canvas.drawRect(skyRect, skyPaint);

    final floorRect = Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY);
    final floorPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(_skyHorizon, _floorDeep, 0.55)!,
          _floorDeep,
        ],
      ).createShader(floorRect);
    canvas.drawRect(floorRect, floorPaint);
  }

  void _paintStars(Canvas canvas, Size size, double horizonY) {
    final starPaint = Paint()..style = PaintingStyle.fill;
    final glintPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;

    final scale = intensity.clamp(0.25, 1.5);
    for (final star in _stars) {
      final twinkle = 0.5 + 0.5 * math.sin((t * 2 + star.phase) * 2 * math.pi);
      final alpha = (0.18 + 0.62 * twinkle) * intensity.clamp(0.0, 1.0);
      if (alpha <= 0.04) continue;

      final pos = Offset(star.x * size.width, star.y * horizonY);
      // Tint a subtle fraction of stars cyan or rose for synthwave depth.
      final color = star.glint
          ? Color.lerp(Colors.white, accentColor, 0.28)!
          : Color.lerp(Colors.white, _violet, 0.18)!;

      starPaint.color = color.withValues(alpha: alpha);
      final r = star.radius * (0.75 + 0.3 * twinkle) * scale.clamp(0.7, 1.2);
      canvas.drawCircle(pos, r, starPaint);

      if (star.glint && twinkle > 0.55) {
        final arm = (2.8 + 2.4 * twinkle) * scale.clamp(0.7, 1.2);
        glintPaint.color = color.withValues(alpha: alpha * 0.7);
        canvas.drawLine(pos.translate(-arm, 0), pos.translate(arm, 0), glintPaint);
        canvas.drawLine(pos.translate(0, -arm), pos.translate(0, arm), glintPaint);
      }
    }
  }

  void _paintHorizonBloom(Canvas canvas, Size size, double horizonY, double vanishingX) {
    final bloomAlpha = (0.28 * intensity).clamp(0.0, 0.36);
    if (bloomAlpha <= 0.005) return;

    // GPU-friendly multi-stop radial bloom (no MaskFilter blur pass).
    final bloomW = size.width * 0.85;
    final bloomH = math.max(90.0, size.height * 0.28);
    final rect = Rect.fromCenter(center: Offset(vanishingX, horizonY), width: bloomW, height: bloomH);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          _sunMagenta.withValues(alpha: bloomAlpha),
          _violet.withValues(alpha: bloomAlpha * 0.45),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(rect);
    canvas.drawOval(rect, paint);
  }

  void _paintSun(Canvas canvas, Size size, double horizonY, double vanishingX) {
    final minDim = math.min(size.width, size.height);
    final baseR = (minDim * 0.165).clamp(42.0, 124.0) * (0.85 + 0.15 * intensity.clamp(0.0, 1.5));
    final radius = baseR * (0.98 + 0.02 * _wave(_sunPulseCycles));
    final center = Offset(vanishingX, horizonY - radius * 0.14);

    // Smooth radial solar halo (zero blur shader overhead).
    final haloRadius = radius * 1.9;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _sunCoral.withValues(alpha: (0.26 * intensity).clamp(0.0, 0.32)),
          _sunMagenta.withValues(alpha: (0.14 * intensity).clamp(0.0, 0.18)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, haloPaint);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, horizonY));

    // Classic 3-stop Outrun sunset disc.
    final sunRect = Rect.fromCircle(center: center, radius: radius);
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_sunGold, _sunCoral, _sunMagenta],
        stops: [0.0, 0.52, 1.0],
      ).createShader(sunRect);
    canvas.drawCircle(center, radius, bodyPaint);

    // Progressively thicker sky-colored slices across the lower 60% of the sun.
    final slicePaint = Paint()..style = PaintingStyle.fill;
    final sliceShift = animationEnabled ? 0.012 * _wave(1.0) : 0.0;
    const sliceCount = 6;
    for (var i = 0; i < sliceCount; i++) {
      final frac = i / (sliceCount - 1); // 0.0 (upper-mid) → 1.0 (bottom)
      final relY = 0.04 + frac * 0.84 + sliceShift;
      final y = center.dy + radius * relY;
      final thickness = radius * (0.024 + frac * 0.062);
      final dy = y - center.dy;
      if (dy.abs() >= radius) continue;
      final halfW = math.sqrt(math.max(0.0, radius * radius - dy * dy)) + 2;

      slicePaint.color = Color.lerp(_skyMid, _skyHorizon, (0.55 + frac * 0.45).clamp(0.0, 1.0))!;
      canvas.drawRect(Rect.fromLTWH(center.dx - halfW, y - thickness / 2, halfW * 2, thickness), slicePaint);
    }

    // Crisp luminous rim around the upper sun edge.
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _sunGold.withValues(alpha: (0.45 * intensity).clamp(0.15, 0.5));
    canvas.drawCircle(center, radius, rimPaint);

    canvas.restore();
  }

  void _paintMountains(Canvas canvas, Size size, double horizonY) {
    final maxH = math.min(size.height * 0.24, 150.0);

    void drawLayer(List<(double, double)> ridge, Color fill, Color rim, double rimAlpha) {
      final fillPath = Path()..moveTo(0, horizonY);
      final rimPath = Path();
      for (var i = 0; i < ridge.length; i++) {
        final (nx, nh) = ridge[i];
        final p = Offset(nx * size.width, horizonY - nh * maxH);
        fillPath.lineTo(p.dx, p.dy);
        if (i == 0) {
          rimPath.moveTo(p.dx, p.dy);
        } else {
          rimPath.lineTo(p.dx, p.dy);
        }
      }
      fillPath
        ..lineTo(size.width, horizonY)
        ..close();

      canvas.drawPath(fillPath, Paint()..color = fill);
      canvas.drawPath(
        rimPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeJoin = StrokeJoin.miter
          ..color = rim.withValues(alpha: (rimAlpha * intensity).clamp(0.08, 0.42)),
      );
    }

    drawLayer(_farRidge, _mountainFar, _violet, 0.34);
    drawLayer(_nearRidge, _mountainNear, accentColor, 0.24);
  }

  /// Seamless forward-scrolling quadratic perspective Outrun grid.
  void _paintGrid(Canvas canvas, Size size, double horizonY, double vanishingX) {
    final floorHeight = size.height - horizonY;
    if (floorHeight <= 1) return;

    final baseAlpha = (0.30 * intensity).clamp(0.08, 0.36);
    final strokeW = (1.15 * intensity).clamp(0.7, 1.5);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, horizonY, size.width, floorHeight));

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;

    // ── Horizontal lines scrolling continuously toward the bottom edge ────
    const rows = 11;
    final scrollFrac = (t * _gridScrollCycles) % 1.0;
    for (var i = 0; i < rows; i++) {
      final u = (i + scrollFrac) / rows;
      // Quadratic depth spacing bunches lines tightly near the horizon.
      final depth = u * u;
      final y = horizonY + floorHeight * depth;
      // Fade in smoothly from the horizon so lines never pop into existence.
      final alpha = baseAlpha * (0.18 + 0.82 * u);

      paint
        ..strokeWidth = strokeW * (0.65 + 0.55 * depth)
        ..color = Color.lerp(primaryColor, accentColor, depth * 0.65)!.withValues(alpha: alpha);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // ── Perspective vertical rays radiating from the vanishing point ──────
    const colsEachSide = 10;
    final topSpacing = size.width * 0.055;
    const spread = 3.1;

    for (var i = -colsEachSide; i <= colsEachSide; i++) {
      final xTop = vanishingX + i * topSpacing;
      final xBottom = vanishingX + (xTop - vanishingX) * spread;
      final side = (i.abs() / colsEachSide).clamp(0.0, 1.0);
      final lineColor = Color.lerp(accentColor, primaryColor, 0.45 + 0.35 * side)!;

      paint
        ..strokeWidth = strokeW * (1.0 - 0.25 * side)
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: baseAlpha * 0.16),
            lineColor.withValues(alpha: baseAlpha * (0.88 - 0.32 * side)),
          ],
        ).createShader(Rect.fromLTWH(0, horizonY, size.width, floorHeight));
      canvas.drawLine(Offset(xTop, horizonY), Offset(xBottom, size.height), paint);
    }

    canvas.restore();
  }

  void _paintHorizonLine(Canvas canvas, Size size, double horizonY) {
    final rect = Rect.fromLTWH(0, horizonY - 1, size.width, 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (1.4 * intensity).clamp(0.9, 1.8)
      ..shader = LinearGradient(
        colors: [
          accentColor.withValues(alpha: 0.18),
          _sunMagenta.withValues(alpha: (0.65 * intensity).clamp(0.2, 0.72)),
          accentColor.withValues(alpha: (0.55 * intensity).clamp(0.2, 0.65)),
          _sunMagenta.withValues(alpha: (0.65 * intensity).clamp(0.2, 0.72)),
          accentColor.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.28, 0.5, 0.72, 1.0],
      ).createShader(rect);
    canvas.drawLine(Offset(0, horizonY), Offset(size.width, horizonY), paint);
  }

  /// Subtle dual CRT scanline sweep that loops cleanly.
  void _paintScanLines(Canvas canvas, Size size) {
    final alpha = (0.08 * intensity).clamp(0.02, 0.10);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final y1 = (t % 1.0) * size.height;
    final y2 = ((t + 0.5) % 1.0) * size.height;

    paint.color = _sunMagenta.withValues(alpha: alpha);
    canvas.drawLine(Offset(0, y1), Offset(size.width, y1), paint);

    paint.color = accentColor.withValues(alpha: alpha * 0.85);
    canvas.drawLine(Offset(0, y2), Offset(size.width, y2), paint);
  }

  void _paintVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0.1),
        radius: 0.95,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: (0.34 * intensity).clamp(0.14, 0.40)),
        ],
        stops: const [0.55, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _RetroWavePainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
