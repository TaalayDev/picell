import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/lofi_night_flagship.dart';
import 'theme.dart';

// ============================================================================
// LOFI NIGHT THEME BUILDER — RAINY MIDNIGHT STUDY & CASSETTE DECK
// ============================================================================

AppTheme buildLofiNightTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spaceMonoTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Cassette Lavender (~7.9:1 with ink, ~7.3:1 on surface) + Warm Study-Lamp Amber (~11.7:1).
  const primary = Color(0xFFAE9BFF);
  const primaryVariant = Color(0xFF8872E8);
  const accent = Color(0xFFF7C36A);
  const background = Color(0xFF11101E);
  const surface = Color(0xFF1A182D);
  const surfaceVariant = Color(0xFF24223C);
  const textPrimary = Color(0xFFEEEBF8);
  const textSecondary = Color(0xFFB7B3CE);

  return AppTheme(
    type: ThemeType.lofiNight,
    isDark: true,

    // Primary: cassette lavender
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF120F24),

    // Accent: warm study-lamp amber
    accentColor: accent,
    onAccent: const Color(0xFF16110A),

    // Backgrounds: rainy twilight indigo ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: soft paper mist & cool twilight lavender-slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF6F6B88),

    // UI colors
    divider: const Color(0xFF383559),
    toolbarColor: surface,
    error: const Color(0xFFFF7D87),
    success: const Color(0xFF5CE6B8),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF2D2A48),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x32AE9BFF),

    // Icon colors
    activeIcon: accent,
    inactiveIcon: textSecondary,

    // Typography — Space Mono lo-fi cassette headings + Inter clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.lofiNight,
    flagship: buildLofiNightFlagshipConfig(),
  );
}

// ============================================================================
// LOFI NIGHT BACKGROUND — STATELESS ZERO-BLUR RAINY SKYLINE & MOONLIGHT
// ============================================================================

class LofiNightBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const LofiNightBackground({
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
      duration: ThemeType.lofiNight.animationDuration,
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

    final scene = useMemoized(_LofiSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _LofiNightPainter(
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

class _StarSpec {
  final double x;
  final double y;
  final double radius;
  final int cycles;
  final double phase;

  const _StarSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.cycles,
    required this.phase,
  });
}

class _CloudSpec {
  final double x0;
  final double y;
  final double widthFrac;
  final double heightFrac;
  final int driftCycles;
  final double alpha;

  const _CloudSpec({
    required this.x0,
    required this.y,
    required this.widthFrac,
    required this.heightFrac,
    required this.driftCycles,
    required this.alpha,
  });
}

class _WindowSpec {
  final double u;
  final double v;
  final int cycles;
  final double phase;
  final bool isLavenderMonitor;

  const _WindowSpec({
    required this.u,
    required this.v,
    required this.cycles,
    required this.phase,
    required this.isLavenderMonitor,
  });
}

class _BuildingSpec {
  final double xStart;
  final double width;
  final double heightFrac;
  final List<_WindowSpec> windows;
  final bool hasAntenna;
  final double antennaHeightFrac;
  final int beaconCycles;
  final double beaconPhase;
  final bool hasRooftopStep;

  const _BuildingSpec({
    required this.xStart,
    required this.width,
    required this.heightFrac,
    required this.windows,
    required this.hasAntenna,
    required this.antennaHeightFrac,
    required this.beaconCycles,
    required this.beaconPhase,
    required this.hasRooftopStep,
  });
}

class _RainStreakSpec {
  final double x0;
  final double y0;
  final int fallCycles;
  final int windCycles;
  final double lengthFrac;
  final double alpha;

  const _RainStreakSpec({
    required this.x0,
    required this.y0,
    required this.fallCycles,
    required this.windCycles,
    required this.lengthFrac,
    required this.alpha,
  });
}

class _LofiSceneData {
  final List<_StarSpec> stars;
  final List<_CloudSpec> clouds;
  final List<_BuildingSpec> farSkyline;
  final List<_BuildingSpec> nearSkyline;
  final List<_RainStreakSpec> rain;

  const _LofiSceneData({
    required this.stars,
    required this.clouds,
    required this.farSkyline,
    required this.nearSkyline,
    required this.rain,
  });

  factory _LofiSceneData.generate() {
    final rng = math.Random(199804);

    final stars = List<_StarSpec>.generate(28, (_) {
      return _StarSpec(
        x: rng.nextDouble(),
        y: 0.04 + rng.nextDouble() * 0.42,
        radius: 0.8 + rng.nextDouble() * 1.1,
        cycles: 2 + rng.nextInt(3),
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    const clouds = <_CloudSpec>[
      _CloudSpec(x0: 0.14, y: 0.16, widthFrac: 0.36, heightFrac: 0.09, driftCycles: 1, alpha: 0.11),
      _CloudSpec(x0: 0.62, y: 0.25, widthFrac: 0.42, heightFrac: 0.10, driftCycles: 1, alpha: 0.09),
      _CloudSpec(x0: 0.36, y: 0.35, widthFrac: 0.30, heightFrac: 0.07, driftCycles: 2, alpha: 0.07),
    ];

    List<_BuildingSpec> buildLayer({
      required int count,
      required double minH,
      required double maxH,
      required double windowDensity,
      required double antennaChance,
    }) {
      final rawWidths = List<double>.generate(count, (_) => 0.7 + rng.nextDouble() * 0.9);
      final totalRaw = rawWidths.fold<double>(0.0, (a, b) => a + b);
      final list = <_BuildingSpec>[];
      var cursor = 0.0;

      for (var i = 0; i < count; i++) {
        final w = rawWidths[i] / totalRaw;
        final h = minH + rng.nextDouble() * (maxH - minH);
        final cols = (w * 72).round().clamp(3, 7);
        final rows = (h * 34).round().clamp(4, 14);
        final windows = <_WindowSpec>[];

        for (var r = 1; r < rows; r++) {
          for (var c = 1; c < cols; c++) {
            if (rng.nextDouble() < windowDensity) {
              windows.add(
                _WindowSpec(
                  u: c / cols,
                  v: r / rows,
                  cycles: 1 + rng.nextInt(3),
                  phase: rng.nextDouble() * math.pi * 2.0,
                  isLavenderMonitor: rng.nextDouble() < 0.14,
                ),
              );
            }
          }
        }

        list.add(
          _BuildingSpec(
            xStart: cursor,
            width: w,
            heightFrac: h,
            windows: windows,
            hasAntenna: rng.nextDouble() < antennaChance,
            antennaHeightFrac: 0.025 + rng.nextDouble() * 0.028,
            beaconCycles: 12 + rng.nextInt(7),
            beaconPhase: rng.nextDouble() * math.pi * 2.0,
            hasRooftopStep: rng.nextDouble() < 0.45,
          ),
        );
        cursor += w;
      }
      return list;
    }

    final farSkyline = buildLayer(
      count: 16,
      minH: 0.16,
      maxH: 0.39,
      windowDensity: 0.34,
      antennaChance: 0.30,
    );

    final nearSkyline = buildLayer(
      count: 12,
      minH: 0.22,
      maxH: 0.48,
      windowDensity: 0.38,
      antennaChance: 0.35,
    );

    final rain = List<_RainStreakSpec>.generate(56, (_) {
      return _RainStreakSpec(
        x0: rng.nextDouble(),
        y0: rng.nextDouble(),
        fallCycles: 8 + rng.nextInt(7),
        windCycles: 1 + rng.nextInt(2),
        lengthFrac: 0.018 + rng.nextDouble() * 0.022,
        alpha: 0.12 + rng.nextDouble() * 0.22,
      );
    });

    return _LofiSceneData(
      stars: stars,
      clouds: clouds,
      farSkyline: farSkyline,
      nearSkyline: nearSkyline,
      rain: rain,
    );
  }
}

class _LofiNightPainter extends CustomPainter {
  final Animation<double> progress;
  final _LofiSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFF0E0B22);
  static const Color _skyMid = Color(0xFF1A1636);
  static const Color _skyHorizon = Color(0xFF2B2552);
  static const Color _moonCore = Color(0xFFFEFCD7);
  static const Color _moonCrater = Color(0xFFE7DFB0);
  static const Color _farBuilding = Color(0xFF1D1B35);
  static const Color _nearBuilding = Color(0xFF121122);
  static const Color _windowAmber = Color(0xFFF7C36A);
  static const Color _windowMonitor = Color(0xFFBFAFFF);
  static const Color _beaconRed = Color(0xFFFF6B78);
  static const Color _rainMist = Color(0xFFD8D4F6);

  _LofiNightPainter({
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

    _paintSkyAndMoon(canvas, size, t, alphaScale);
    _paintClouds(canvas, size, t, alphaScale);
    _paintHorizonMist(canvas, size, alphaScale);
    _paintSkylineLayer(
      canvas,
      size,
      buildings: scene.farSkyline,
      t: t,
      scrollCycles: 1,
      bodyColor: _farBuilding,
      rimColor: primaryColor.withValues(alpha: 0.10 * alphaScale),
      windowScale: 0.72,
      windowAlpha: 0.46 * alphaScale,
      alphaScale: alphaScale,
    );
    _paintSkylineLayer(
      canvas,
      size,
      buildings: scene.nearSkyline,
      t: t,
      scrollCycles: 2,
      bodyColor: _nearBuilding,
      rimColor: accentColor.withValues(alpha: 0.14 * alphaScale),
      windowScale: 1.0,
      windowAlpha: 0.68 * alphaScale,
      alphaScale: alphaScale,
    );
    _paintRain(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintSkyAndMoon(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        const [_skyTop, _skyMid, _skyHorizon],
        const [0.0, 0.56, 1.0],
      );
    canvas.drawRect(rect, skyPaint);

    // Subtle twilight starfield
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (final star in scene.stars) {
      final twinkle = 0.42 + 0.58 * (0.5 + 0.5 * math.sin(_twoPi * star.cycles * t + star.phase));
      starPaint.color = const Color(0xFFE6E2FF).withValues(alpha: (0.28 * twinkle * alphaScale).clamp(0.0, 0.6));
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        starPaint,
      );
    }

    // Zero-blur glowing crescent-tinted midnight moon
    final moonCenter = Offset(size.width * 0.80, size.height * 0.19);
    final moonRadius = (size.shortestSide * 0.064).clamp(14.0, 42.0) * (0.88 + 0.12 * intensity);
    final pulse = 0.94 + 0.06 * math.sin(_twoPi * 2.0 * t);
    final haloRadius = moonRadius * 3.6 * pulse;

    final haloPaint = Paint()
      ..shader = ui.Gradient.radial(
        moonCenter,
        haloRadius,
        [
          accentColor.withValues(alpha: (0.20 * alphaScale).clamp(0.0, 0.35)),
          primaryColor.withValues(alpha: (0.10 * alphaScale).clamp(0.0, 0.22)),
          primaryColor.withValues(alpha: 0.0),
        ],
        const [0.0, 0.42, 1.0],
      );
    canvas.drawCircle(moonCenter, haloRadius, haloPaint);

    canvas.drawCircle(moonCenter, moonRadius, Paint()..color = _moonCore);

    // Delicate lunar surface shading (zero blur)
    final craterPaint = Paint()..color = _moonCrater.withValues(alpha: 0.35);
    canvas.drawCircle(
      moonCenter + Offset(-moonRadius * 0.24, -moonRadius * 0.12),
      moonRadius * 0.22,
      craterPaint,
    );
    canvas.drawCircle(
      moonCenter + Offset(moonRadius * 0.22, moonRadius * 0.20),
      moonRadius * 0.14,
      craterPaint,
    );
    canvas.drawCircle(
      moonCenter + Offset(moonRadius * 0.10, -moonRadius * 0.30),
      moonRadius * 0.10,
      craterPaint,
    );
  }

  void _paintClouds(Canvas canvas, Size size, double t, double alphaScale) {
    final cloudPaint = Paint()..style = PaintingStyle.fill;
    for (final cloud in scene.clouds) {
      final w = size.width * cloud.widthFrac;
      final h = size.height * cloud.heightFrac;
      final wrapX = ((cloud.x0 + t * cloud.driftCycles) % 1.0) * (size.width + w * 1.4) - w * 0.7;
      final center = Offset(wrapX, size.height * cloud.y);
      final radius = math.max(w * 0.55, 1.0);

      cloudPaint.shader = ui.Gradient.radial(
        center,
        radius,
        [
          primaryColor.withValues(alpha: (cloud.alpha * alphaScale).clamp(0.0, 0.22)),
          primaryColor.withValues(alpha: 0.0),
        ],
      );
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.scale(1.0, (h / w).clamp(0.18, 0.55));
      canvas.translate(-center.dx, -center.dy);
      canvas.drawCircle(center, radius, cloudPaint);
      canvas.restore();
    }
  }

  void _paintHorizonMist(Canvas canvas, Size size, double alphaScale) {
    final mistRect = Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.55);
    final mistPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.45),
        Offset(0, size.height),
        [
          primaryColor.withValues(alpha: 0.0),
          primaryColor.withValues(alpha: (0.10 * alphaScale).clamp(0.0, 0.18)),
          accentColor.withValues(alpha: (0.06 * alphaScale).clamp(0.0, 0.12)),
        ],
        const [0.0, 0.62, 1.0],
      );
    canvas.drawRect(mistRect, mistPaint);
  }

  void _paintSkylineLayer(
    Canvas canvas,
    Size size, {
    required List<_BuildingSpec> buildings,
    required double t,
    required int scrollCycles,
    required Color bodyColor,
    required Color rimColor,
    required double windowScale,
    required double windowAlpha,
    required double alphaScale,
  }) {
    // Tile width adapts cleanly so buildings remain nicely proportioned from 120px to 1440px+
    final tileWidth = math.max(size.width, 720.0);
    final scrollPx = ((t * scrollCycles) % 1.0) * tileWidth;
    final copies = (size.width / tileWidth).ceil() + 1;

    final bodyPaint = Paint()..color = bodyColor;
    final rimPaint = Paint()
      ..color = rimColor
      ..strokeWidth = 1.0;
    final windowPaint = Paint()..style = PaintingStyle.fill;
    final antennaPaint = Paint()
      ..color = bodyColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final beaconPaint = Paint()..style = PaintingStyle.fill;

    final winW = (3.6 * windowScale).clamp(2.2, 4.5);
    final winH = (5.2 * windowScale).clamp(3.0, 6.5);

    for (var copy = 0; copy <= copies; copy++) {
      final baseOffset = copy * tileWidth - scrollPx;
      if (baseOffset > size.width || baseOffset + tileWidth < 0) continue;

      for (final b in buildings) {
        final bx = baseOffset + b.xStart * tileWidth;
        final bw = b.width * tileWidth + 0.6; // overlap 0.6px to prevent subpixel seam
        if (bx + bw < -12 || bx > size.width + 12) continue;

        final bh = b.heightFrac * size.height;
        final top = size.height - bh;

        canvas.drawRect(Rect.fromLTWH(bx, top, bw, bh), bodyPaint);

        if (b.hasRooftopStep && bw > 28) {
          final stepW = bw * 0.52;
          final stepH = (bh * 0.08).clamp(4.0, 14.0);
          final stepX = bx + (bw - stepW) * 0.5;
          canvas.drawRect(Rect.fromLTWH(stepX, top - stepH, stepW, stepH), bodyPaint);
          canvas.drawLine(Offset(stepX, top - stepH), Offset(stepX + stepW, top - stepH), rimPaint);
        }

        // Subtle rooftop moonlight rim
        canvas.drawLine(Offset(bx, top), Offset(bx + bw, top), rimPaint);

        // Warm amber apartment windows & occasional cool lavender desk monitor glow
        for (final w in b.windows) {
          final flicker = math.sin(_twoPi * w.cycles * t + w.phase);
          if (flicker > 0.78) continue;

          final wx = bx + w.u * bw - winW * 0.5;
          final wy = top + w.v * bh;
          if (wx < bx + 3 || wx + winW > bx + bw - 3 || wy + winH > size.height - 4) continue;

          final warmth = 0.72 + 0.28 * (0.5 + 0.5 * flicker);
          final baseColor = w.isLavenderMonitor ? _windowMonitor : _windowAmber;
          windowPaint.color = baseColor.withValues(alpha: (windowAlpha * warmth).clamp(0.0, 0.92));
          canvas.drawRect(Rect.fromLTWH(wx, wy, winW, winH), windowPaint);
        }

        // Rooftop antenna & pulsing aviation beacon
        if (b.hasAntenna) {
          final ax = bx + bw * 0.5;
          final tipY = top - (b.antennaHeightFrac * size.height).clamp(10.0, 28.0);
          canvas.drawLine(Offset(ax, top), Offset(ax, tipY), antennaPaint);

          final blink = 0.5 + 0.5 * math.sin(_twoPi * b.beaconCycles * t + b.beaconPhase);
          if (blink > 0.15) {
            final tip = Offset(ax, tipY);
            beaconPaint.color = _beaconRed.withValues(alpha: (0.24 * blink * alphaScale).clamp(0.0, 0.4));
            canvas.drawCircle(tip, 4.8 * blink, beaconPaint);
            beaconPaint.color = _beaconRed.withValues(alpha: (0.85 * blink * alphaScale).clamp(0.0, 0.95));
            canvas.drawCircle(tip, 1.7, beaconPaint);
          }
        }
      }
    }
  }

  void _paintRain(Canvas canvas, Size size, double t, double alphaScale) {
    final rainPaint = Paint()
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final drop in scene.rain) {
      final yNorm = (drop.y0 + t * drop.fallCycles) % 1.0;
      final xRaw = (drop.x0 - t * drop.windCycles) % 1.0;
      final xNorm = xRaw < 0 ? xRaw + 1.0 : xRaw;

      final x = (-0.06 + xNorm * 1.12) * size.width;
      final y = (-0.08 + yNorm * 1.16) * size.height;
      final len = (drop.lengthFrac * size.height).clamp(8.0, 26.0);
      final slant = len * 0.18;

      rainPaint.color = _rainMist.withValues(alpha: (drop.alpha * 0.65 * alphaScale).clamp(0.0, 0.42));
      canvas.drawLine(Offset(x, y), Offset(x - slant, y + len), rainPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    final rect = Offset.zero & size;
    final vignettePaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * 0.5, size.height * 0.48),
        size.longestSide * 0.82,
        [
          Colors.transparent,
          const Color(0xFF0A0816).withValues(alpha: (0.22 * alphaScale).clamp(0.0, 0.35)),
          const Color(0xFF070612).withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.72)),
        ],
        const [0.55, 0.84, 1.0],
      );
    canvas.drawRect(rect, vignettePaint);
  }

  @override
  bool shouldRepaint(covariant _LofiNightPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
