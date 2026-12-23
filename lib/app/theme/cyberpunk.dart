import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/cyberpunk_flagship.dart';
import 'theme.dart';

// ============================================================================
// CYBERPUNK THEME BUILDER — NIGHT-CITY CYBERDECK, CYAN & VOLTAGE CRIMSON
// ============================================================================

AppTheme buildCyberpunkTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.orbitronTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.spaceGroteskTextTheme);

  // Cyberdeck Electric Cyan (~13.0:1 with ink, ~12.3:1 on surface, ~11.0:1 on surfaceVariant)
  // + Voltage Crimson (~6.16:1 with ink, ~5.68:1 on surface, ~5.07:1 on surfaceVariant).
  const primary = Color(0xFF2CE8F5);
  const primaryVariant = Color(0xFF00B4D8);
  const accent = Color(0xFFFF4D79);
  const background = Color(0xFF080A12);
  const surface = Color(0xFF101422);
  const surfaceVariant = Color(0xFF181E32);
  const textPrimary = Color(0xFFEAF4FF);
  const textSecondary = Color(0xFF9BB4D4);

  return AppTheme(
    type: ThemeType.cyberpunk,
    isDark: true,

    // Primary: cyberdeck electric cyan
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF06131A),

    // Accent: voltage crimson
    accentColor: accent,
    onAccent: const Color(0xFF16050B),

    // Backgrounds: night-city obsidian-indigo HUD ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: hologram ice-white & telemetry steel-blue
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF596A85),

    // UI colors
    divider: const Color(0xFF2A3554),
    toolbarColor: surface,
    error: accent,
    success: const Color(0xFF4AF2A1),
    warning: const Color(0xFFF7D547),

    // Grid colors
    gridLine: const Color(0xFF222C47),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x302CE8F5),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Orbitron cyberdeck headings + Space Grotesk technical body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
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
        letterSpacing: 1.0,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.cyberpunk,
    flagship: buildCyberpunkFlagshipConfig(),
  );
}

// ============================================================================
// CYBERPUNK BACKGROUND — NEO-TOKYO METROPOLIS & HOLOGRAPHIC SKYLINE
// ============================================================================

class CyberpunkBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CyberpunkBackground({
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
      duration: ThemeType.cyberpunk.animationDuration,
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

    final scene = useMemoized(_CyberSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _CyberpunkPainter(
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

enum _RoofStyle { flat, slantedLeft, slantedRight, stepped, pyramid }

class _TowerWindowSpec {
  final double u;
  final double v;
  final int colorKind; // 0 = cyan, 1 = crimson, 2 = cyber-yellow
  final double phase;

  const _TowerWindowSpec({
    required this.u,
    required this.v,
    required this.colorKind,
    required this.phase,
  });
}

class _TowerSpec {
  final double xFrac;
  final double widthFrac;
  final double heightFrac;
  final _RoofStyle roof;
  final bool hasSpire;
  final bool hasBillboard;
  final int trimKind; // 0 = cyan, 1 = crimson, 2 = yellow
  final double phase;
  final List<_TowerWindowSpec> windows;

  const _TowerSpec({
    required this.xFrac,
    required this.widthFrac,
    required this.heightFrac,
    required this.roof,
    required this.hasSpire,
    required this.hasBillboard,
    required this.trimKind,
    required this.phase,
    required this.windows,
  });
}

class _SkyStarSpec {
  final double xFrac;
  final double yFrac;
  final double radius;
  final double phase;

  const _SkyStarSpec({
    required this.xFrac,
    required this.yFrac,
    required this.radius,
    required this.phase,
  });
}

class _SpinnerTrafficSpec {
  final double yFrac;
  final double x0;
  final double direction;
  final int cycles;
  final bool isAccent;

  const _SpinnerTrafficSpec({
    required this.yFrac,
    required this.x0,
    required this.direction,
    required this.cycles,
    required this.isAccent,
  });
}

class _RainGlintSpec {
  final double x0;
  final double y0;
  final double lengthFrac;
  final int cycles;
  final double alpha;

  const _RainGlintSpec({
    required this.x0,
    required this.y0,
    required this.lengthFrac,
    required this.cycles,
    required this.alpha,
  });
}

class _CyberSceneData {
  final List<_SkyStarSpec> stars;
  final List<_TowerSpec> farArcologies;
  final List<_TowerSpec> midTowers;
  final List<_TowerSpec> foreTowers;
  final List<_SpinnerTrafficSpec> traffic;
  final List<_RainGlintSpec> rain;

  const _CyberSceneData({
    required this.stars,
    required this.farArcologies,
    required this.midTowers,
    required this.foreTowers,
    required this.traffic,
    required this.rain,
  });

  factory _CyberSceneData.generate() {
    final rng = math.Random(207709);

    final stars = List<_SkyStarSpec>.generate(22, (_) {
      return _SkyStarSpec(
        xFrac: rng.nextDouble(),
        yFrac: 0.03 + rng.nextDouble() * 0.34,
        radius: 0.7 + rng.nextDouble() * 1.0,
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    List<_TowerWindowSpec> makeWindows(int cols, int rows, double density) {
      final list = <_TowerWindowSpec>[];
      for (var r = 1; r < rows; r++) {
        for (var c = 1; c < cols; c++) {
          if (rng.nextDouble() < density) {
            final roll = rng.nextDouble();
            list.add(
              _TowerWindowSpec(
                u: c / cols,
                v: r / rows,
                colorKind: roll < 0.52 ? 0 : (roll < 0.80 ? 2 : 1),
                phase: rng.nextDouble() * math.pi * 2.0,
              ),
            );
          }
        }
      }
      return list;
    }

    // Far mega-arcologies (stepped & pyramidal silhouettes)
    final farArcologies = <_TowerSpec>[
      _TowerSpec(
        xFrac: 0.08,
        widthFrac: 0.17,
        heightFrac: 0.44,
        roof: _RoofStyle.pyramid,
        hasSpire: true,
        hasBillboard: false,
        trimKind: 0,
        phase: 0.4,
        windows: makeWindows(5, 8, 0.22),
      ),
      _TowerSpec(
        xFrac: 0.34,
        widthFrac: 0.22,
        heightFrac: 0.50,
        roof: _RoofStyle.stepped,
        hasSpire: true,
        hasBillboard: false,
        trimKind: 1,
        phase: 2.1,
        windows: makeWindows(6, 10, 0.24),
      ),
      _TowerSpec(
        xFrac: 0.66,
        widthFrac: 0.20,
        heightFrac: 0.46,
        roof: _RoofStyle.pyramid,
        hasSpire: true,
        hasBillboard: false,
        trimKind: 0,
        phase: 4.0,
        windows: makeWindows(5, 9, 0.22),
      ),
    ];

    // Midground Neo-Tokyo skyline towers with angled roofs, spires, and billboards
    final midSpecs = <({
      double x,
      double w,
      double h,
      _RoofStyle roof,
      bool spire,
      bool billboard,
      int trim,
    })>[
      (x: 0.00, w: 0.10, h: 0.34, roof: _RoofStyle.slantedRight, spire: false, billboard: true, trim: 1),
      (x: 0.11, w: 0.09, h: 0.28, roof: _RoofStyle.flat, spire: true, billboard: false, trim: 0),
      (x: 0.21, w: 0.11, h: 0.38, roof: _RoofStyle.stepped, spire: true, billboard: true, trim: 0),
      (x: 0.33, w: 0.08, h: 0.24, roof: _RoofStyle.flat, spire: false, billboard: false, trim: 2),
      (x: 0.43, w: 0.12, h: 0.35, roof: _RoofStyle.slantedLeft, spire: true, billboard: true, trim: 1),
      (x: 0.57, w: 0.09, h: 0.27, roof: _RoofStyle.flat, spire: false, billboard: false, trim: 0),
      (x: 0.67, w: 0.11, h: 0.39, roof: _RoofStyle.stepped, spire: true, billboard: true, trim: 1),
      (x: 0.79, w: 0.10, h: 0.31, roof: _RoofStyle.slantedLeft, spire: true, billboard: false, trim: 2),
      (x: 0.89, w: 0.12, h: 0.36, roof: _RoofStyle.flat, spire: false, billboard: true, trim: 0),
    ];

    final midTowers = List<_TowerSpec>.generate(midSpecs.length, (i) {
      final s = midSpecs[i];
      return _TowerSpec(
        xFrac: s.x,
        widthFrac: s.w,
        heightFrac: s.h,
        roof: s.roof,
        hasSpire: s.spire,
        hasBillboard: s.billboard,
        trimKind: s.trim,
        phase: i * 0.72,
        windows: makeWindows(5, 9, 0.34),
      );
    });

    // Foreground flanking megatowers framing left & right edges with bold holo-signs
    final foreTowers = <_TowerSpec>[
      _TowerSpec(
        xFrac: -0.02,
        widthFrac: 0.11,
        heightFrac: 0.48,
        roof: _RoofStyle.slantedRight,
        hasSpire: true,
        hasBillboard: true,
        trimKind: 0,
        phase: 0.8,
        windows: makeWindows(4, 11, 0.32),
      ),
      _TowerSpec(
        xFrac: 0.91,
        widthFrac: 0.11,
        heightFrac: 0.52,
        roof: _RoofStyle.slantedLeft,
        hasSpire: true,
        hasBillboard: true,
        trimKind: 1,
        phase: 3.4,
        windows: makeWindows(4, 12, 0.32),
      ),
    ];

    // Calm distant flying spinner light-trails gliding across skyways
    const traffic = <_SpinnerTrafficSpec>[
      _SpinnerTrafficSpec(yFrac: 0.66, x0: 0.15, direction: 1.0, cycles: 1, isAccent: false),
      _SpinnerTrafficSpec(yFrac: 0.71, x0: 0.72, direction: -1.0, cycles: 1, isAccent: true),
      _SpinnerTrafficSpec(yFrac: 0.77, x0: 0.42, direction: 1.0, cycles: 2, isAccent: false),
    ];

    // Delicate ambient midnight rain glints (calm & uncluttered)
    final rain = List<_RainGlintSpec>.generate(16, (_) {
      return _RainGlintSpec(
        x0: rng.nextDouble(),
        y0: rng.nextDouble(),
        lengthFrac: 0.020 + rng.nextDouble() * 0.024,
        cycles: 2 + rng.nextInt(2),
        alpha: 0.10 + rng.nextDouble() * 0.14,
      );
    });

    return _CyberSceneData(
      stars: stars,
      farArcologies: farArcologies,
      midTowers: midTowers,
      foreTowers: foreTowers,
      traffic: traffic,
      rain: rain,
    );
  }
}

class _CyberpunkPainter extends CustomPainter {
  final Animation<double> progress;
  final _CyberSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFF05060E);
  static const Color _skyUpper = Color(0xFF0C0F24);
  static const Color _skyMid = Color(0xFF181234);
  static const Color _skyHorizon = Color(0xFF28163E);
  static const Color _cyberYellow = Color(0xFFF7D547);
  static const Color _violetHaze = Color(0xFF7B4DFF);
  static const Color _farBody = Color(0xFF12122A);
  static const Color _midBody = Color(0xFF0A0D1E);
  static const Color _foreBody = Color(0xFF060812);
  static const Color _moonIvory = Color(0xFFDFF8FF);

  _CyberpunkPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: progress);

  Color _accentFor(int kind) {
    switch (kind) {
      case 1:
        return accentColor;
      case 2:
        return _cyberYellow;
      default:
        return primaryColor;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.value;
    final alphaScale = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintNightCitySky(canvas, size, t, alphaScale);
    _paintCyberMoonAndHudRings(canvas, size, t, alphaScale);
    _paintSearchlights(canvas, size, t, alphaScale);
    _paintTowerLayer(
      canvas,
      size,
      towers: scene.farArcologies,
      bodyColor: _farBody,
      t: t,
      alphaScale: alphaScale,
      windowAlpha: 0.26,
      trimAlpha: 0.24,
      drawBillboards: false,
    );
    _paintSkybridgesAndTraffic(canvas, size, t, alphaScale);
    _paintTowerLayer(
      canvas,
      size,
      towers: scene.midTowers,
      bodyColor: _midBody,
      t: t,
      alphaScale: alphaScale,
      windowAlpha: 0.48,
      trimAlpha: 0.40,
      drawBillboards: true,
    );
    _paintTowerLayer(
      canvas,
      size,
      towers: scene.foreTowers,
      bodyColor: _foreBody,
      t: t,
      alphaScale: alphaScale,
      windowAlpha: 0.56,
      trimAlpha: 0.55,
      drawBillboards: true,
    );
    _paintWetHorizonReflection(canvas, size, t, alphaScale);
    _paintMidnightRainAndScan(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintNightCitySky(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyUpper, _skyMid, _skyHorizon],
          const [0.0, 0.36, 0.70, 1.0],
        ),
    );

    // Subtle upper-sky starlight dust
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (final s in scene.stars) {
      final twinkle = 0.45 + 0.55 * math.sin(_twoPi * t + s.phase);
      starPaint.color = _moonIvory.withValues(alpha: (0.26 * twinkle * alphaScale).clamp(0.0, 0.42));
      canvas.drawCircle(Offset(s.xFrac * size.width, s.yFrac * size.height), s.radius, starPaint);
    }

    // Neon light-pollution domes glowing softly behind the metropolis
    final breathe = 0.92 + 0.08 * math.sin(_twoPi * t);
    final domeRadius = (size.longestSide * 0.52).clamp(72.0, 560.0);

    final leftDome = Offset(size.width * 0.24, size.height * 0.78);
    canvas.drawCircle(
      leftDome,
      domeRadius * breathe,
      Paint()
        ..shader = ui.Gradient.radial(
          leftDome,
          domeRadius * breathe,
          [
            primaryColor.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.28)),
            _violetHaze.withValues(alpha: (0.07 * alphaScale).clamp(0.0, 0.14)),
            Colors.transparent,
          ],
          const [0.0, 0.48, 1.0],
        ),
    );

    final rightDome = Offset(size.width * 0.74, size.height * 0.74);
    canvas.drawCircle(
      rightDome,
      domeRadius * (1.88 - breathe),
      Paint()
        ..shader = ui.Gradient.radial(
          rightDome,
          domeRadius * (1.88 - breathe),
          [
            accentColor.withValues(alpha: (0.18 * alphaScale).clamp(0.0, 0.30)),
            _violetHaze.withValues(alpha: (0.08 * alphaScale).clamp(0.0, 0.15)),
            Colors.transparent,
          ],
          const [0.0, 0.45, 1.0],
        ),
    );
  }

  void _paintCyberMoonAndHudRings(Canvas canvas, Size size, double t, double alphaScale) {
    final center = Offset(size.width * 0.22, size.height * 0.21);
    final r = (size.shortestSide * 0.068).clamp(14.0, 46.0);
    final pulse = 0.96 + 0.04 * math.sin(_twoPi * t);

    // Zero-blur atmospheric cyber-moon halo
    canvas.drawCircle(
      center,
      r * 3.4 * pulse,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          r * 3.4 * pulse,
          [
            primaryColor.withValues(alpha: (0.20 * alphaScale).clamp(0.0, 0.34)),
            accentColor.withValues(alpha: (0.08 * alphaScale).clamp(0.0, 0.16)),
            Colors.transparent,
          ],
          const [0.0, 0.44, 1.0],
        ),
    );

    // Striped synth-cyber moon disc
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: r)));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          center + Offset(0, -r),
          center + Offset(0, r),
          [
            _moonIvory.withValues(alpha: (0.86 * alphaScale).clamp(0.0, 0.95)),
            primaryColor.withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.75)),
            accentColor.withValues(alpha: (0.48 * alphaScale).clamp(0.0, 0.68)),
          ],
          const [0.0, 0.55, 1.0],
        ),
    );
    // Subtle dark horizon slices across lower third of the moon
    final slicePaint = Paint()..color = _skyUpper.withValues(alpha: 0.65);
    for (var i = 0; i < 4; i++) {
      final sy = center.dy + r * (0.25 + i * 0.18);
      canvas.drawRect(Rect.fromLTWH(center.dx - r, sy, r * 2.0, 1.2 + i * 0.6), slicePaint);
    }
    canvas.restore();

    // Delicate orbital HUD target arcs slowly rotating around the moon
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..color = primaryColor.withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.38));
    final rot = _twoPi * t;
    final outerRect = Rect.fromCircle(center: center, radius: r * 1.42);
    canvas.drawArc(outerRect, rot, math.pi * 0.42, false, arcPaint);
    canvas.drawArc(outerRect, rot + math.pi, math.pi * 0.38, false, arcPaint);

    arcPaint.color = accentColor.withValues(alpha: (0.20 * alphaScale).clamp(0.0, 0.34));
    final innerRect = Rect.fromCircle(center: center, radius: r * 1.68);
    canvas.drawArc(innerRect, -rot + 0.8, math.pi * 0.28, false, arcPaint);
  }

  void _paintSearchlights(Canvas canvas, Size size, double t, double alphaScale) {
    final origins = [
      (x: 0.28, angle: -0.22, color: primaryColor, phase: 0.0),
      (x: 0.54, angle: 0.16, color: accentColor, phase: 2.1),
      (x: 0.78, angle: -0.18, color: _violetHaze, phase: 4.2),
    ];

    for (final s in origins) {
      final sway = math.sin(_twoPi * t + s.phase) * 0.09;
      final base = Offset(size.width * s.x, size.height * 0.80);
      final beamLen = size.height * 0.88;
      final a = -math.pi * 0.5 + s.angle + sway;
      const spread = 0.055;

      final tipL = base + Offset(math.cos(a - spread) * beamLen, math.sin(a - spread) * beamLen);
      final tipR = base + Offset(math.cos(a + spread) * beamLen, math.sin(a + spread) * beamLen);

      final path = Path()
        ..moveTo(base.dx - 4, base.dy)
        ..lineTo(tipL.dx, tipL.dy)
        ..lineTo(tipR.dx, tipR.dy)
        ..lineTo(base.dx + 4, base.dy)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            base,
            Offset((tipL.dx + tipR.dx) * 0.5, (tipL.dy + tipR.dy) * 0.5),
            [
              s.color.withValues(alpha: (0.09 * alphaScale).clamp(0.0, 0.16)),
              s.color.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintSkybridgesAndTraffic(Canvas canvas, Size size, double t, double alphaScale) {
    // Architectural skybridges spanning between towers
    final bridgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = _midBody.withValues(alpha: 0.85);
    final railPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.38));

    final bridges = [
      (y: 0.69, x1: 0.10, x2: 0.45),
      (y: 0.74, x1: 0.48, x2: 0.90),
    ];
    for (final b in bridges) {
      final y = size.height * b.y;
      canvas.drawLine(Offset(size.width * b.x1, y), Offset(size.width * b.x2, y), bridgePaint);
      canvas.drawLine(Offset(size.width * b.x1, y - 1.5), Offset(size.width * b.x2, y - 1.5), railPaint);
    }

    // Slow glowing flying spinner light-trails
    for (final tr in scene.traffic) {
      final raw = (tr.x0 + t * tr.cycles * tr.direction) % 1.0;
      final norm = raw < 0 ? raw + 1.0 : raw;
      final x = (-0.08 + norm * 1.16) * size.width;
      final y = tr.yFrac * size.height;
      final tailLen = (size.width * 0.06).clamp(18.0, 64.0) * tr.direction;
      final col = tr.isAccent ? accentColor : primaryColor;

      canvas.drawLine(
        Offset(x - tailLen, y),
        Offset(x, y),
        Paint()
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            Offset(x - tailLen, y),
            Offset(x, y),
            [
              col.withValues(alpha: 0.0),
              col.withValues(alpha: (0.48 * alphaScale).clamp(0.0, 0.68)),
            ],
          ),
      );
      canvas.drawCircle(
        Offset(x, y),
        1.9,
        Paint()..color = _moonIvory.withValues(alpha: (0.75 * alphaScale).clamp(0.0, 0.90)),
      );
    }
  }

  void _paintTowerLayer(
    Canvas canvas,
    Size size, {
    required List<_TowerSpec> towers,
    required Color bodyColor,
    required double t,
    required double alphaScale,
    required double windowAlpha,
    required double trimAlpha,
    required bool drawBillboards,
  }) {
    final bodyPaint = Paint()..color = bodyColor;
    final trimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    final winPaint = Paint()..style = PaintingStyle.fill;
    final baseLine = size.height * 0.92;

    for (final tower in towers) {
      final x = tower.xFrac * size.width;
      final w = tower.widthFrac * size.width + 1.0;
      final h = tower.heightFrac * size.height;
      final top = baseLine - h;
      final trimColor = _accentFor(tower.trimKind);
      final pulse = 0.74 + 0.26 * math.sin(_twoPi * t + tower.phase);

      // Build architectural silhouette according to roof style
      final silhouette = Path();
      switch (tower.roof) {
        case _RoofStyle.flat:
          silhouette.addRect(Rect.fromLTWH(x, top, w, h + size.height * 0.10));
        case _RoofStyle.slantedRight:
          silhouette
            ..moveTo(x, size.height)
            ..lineTo(x, top)
            ..lineTo(x + w, top + h * 0.12)
            ..lineTo(x + w, size.height)
            ..close();
        case _RoofStyle.slantedLeft:
          silhouette
            ..moveTo(x, size.height)
            ..lineTo(x, top + h * 0.12)
            ..lineTo(x + w, top)
            ..lineTo(x + w, size.height)
            ..close();
        case _RoofStyle.stepped:
          final stepH = h * 0.14;
          final inset = w * 0.18;
          silhouette
            ..moveTo(x, size.height)
            ..lineTo(x, top + stepH)
            ..lineTo(x + inset, top + stepH)
            ..lineTo(x + inset, top)
            ..lineTo(x + w - inset, top)
            ..lineTo(x + w - inset, top + stepH)
            ..lineTo(x + w, top + stepH)
            ..lineTo(x + w, size.height)
            ..close();
        case _RoofStyle.pyramid:
          final inset = w * 0.24;
          silhouette
            ..moveTo(x, size.height)
            ..lineTo(x + inset, top)
            ..lineTo(x + w - inset, top)
            ..lineTo(x + w, size.height)
            ..close();
      }

      canvas.drawPath(silhouette, bodyPaint);

      // Crisp neon edge outline along roofline & vertical rib
      trimPaint.color = trimColor.withValues(alpha: (trimAlpha * pulse * alphaScale).clamp(0.0, 0.65));
      canvas.drawPath(silhouette, trimPaint);

      if (w > 22) {
        final ribX = x + w * 0.5;
        canvas.drawLine(
          Offset(ribX, top + h * 0.14),
          Offset(ribX, baseLine),
          Paint()
            ..strokeWidth = 0.75
            ..color = trimColor.withValues(alpha: (0.14 * pulse * alphaScale).clamp(0.0, 0.24)),
        );
      }

      // Rooftop comms spire + pulsing aviation beacon
      if (tower.hasSpire) {
        final sx = x + w * 0.5;
        final spireTop = top - (size.height * 0.055).clamp(8.0, 38.0);
        canvas.drawLine(Offset(sx, top), Offset(sx, spireTop), trimPaint);
        final beaconAlpha = (0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * 6.0 * t + tower.phase))) * alphaScale;
        winPaint.color = accentColor.withValues(alpha: (0.24 * beaconAlpha).clamp(0.0, 0.36));
        canvas.drawCircle(Offset(sx, spireTop), 4.2, winPaint);
        winPaint.color = accentColor.withValues(alpha: (0.82 * beaconAlpha).clamp(0.0, 0.94));
        canvas.drawCircle(Offset(sx, spireTop), 1.5, winPaint);
      }

      // Glowing cybernetic window matrix
      final winW = (w * 0.09).clamp(2.0, 5.2);
      final winH = (h * 0.018).clamp(1.8, 3.6);
      for (final win in tower.windows) {
        final wx = x + win.u * w - winW * 0.5;
        final wy = top + h * 0.18 + win.v * (h * 0.76);
        if (wx < x + 4 || wx + winW > x + w - 4 || wy > baseLine - 4) continue;

        final flicker = 0.62 + 0.38 * math.sin(_twoPi * 2.0 * t + win.phase);
        winPaint.color = _accentFor(win.colorKind).withValues(
          alpha: (windowAlpha * flicker * alphaScale).clamp(0.0, 0.72),
        );
        canvas.drawRect(Rect.fromLTWH(wx, wy, winW, winH), winPaint);
      }

      // Holographic rooftop / facade cyber-billboards (abstract geometric glyphs)
      if (drawBillboards && tower.hasBillboard && w > 24 && h > 42) {
        final bw = (w * 0.64).clamp(16.0, 54.0);
        final bh = (bw * 0.56).clamp(10.0, 30.0);
        final bx = x + (w - bw) * 0.5;
        final by = top + h * 0.24;
        final bRect = Rect.fromLTWH(bx, by, bw, bh);
        final signCol = _accentFor((tower.trimKind + 1) % 3);

        // Soft zero-blur holographic sign glow
        canvas.drawCircle(
          bRect.center,
          bw * 0.95,
          Paint()
            ..shader = ui.Gradient.radial(
              bRect.center,
              bw * 0.95,
              [
                signCol.withValues(alpha: (0.14 * pulse * alphaScale).clamp(0.0, 0.24)),
                Colors.transparent,
              ],
            ),
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(bRect, const Radius.circular(2.0)),
          Paint()..color = signCol.withValues(alpha: (0.14 * pulse * alphaScale).clamp(0.0, 0.25)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(bRect, const Radius.circular(2.0)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = signCol.withValues(alpha: (0.58 * pulse * alphaScale).clamp(0.0, 0.78)),
        );

        // Stylized geometric holo-glyph bars inside the sign
        final glyphPaint = Paint()
          ..strokeWidth = 1.15
          ..strokeCap = StrokeCap.round
          ..color = signCol.withValues(alpha: (0.68 * pulse * alphaScale).clamp(0.0, 0.85));
        canvas.drawLine(Offset(bx + bw * 0.18, by + bh * 0.36), Offset(bx + bw * 0.82, by + bh * 0.36), glyphPaint);
        canvas.drawLine(Offset(bx + bw * 0.18, by + bh * 0.64), Offset(bx + bw * 0.58, by + bh * 0.64), glyphPaint);
        canvas.drawCircle(Offset(bx + bw * 0.76, by + bh * 0.64), 1.4, Paint()..color = glyphPaint.color);
      }
    }
  }

  void _paintWetHorizonReflection(Canvas canvas, Size size, double t, double alphaScale) {
    final horizonY = size.height * 0.90;
    final streetRect = Rect.fromLTWH(0, horizonY, size.width, size.height - horizonY);

    canvas.drawRect(
      streetRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(0, size.height),
          [
            const Color(0xFF0A0D1E),
            const Color(0xFF05060E),
          ],
        ),
    );

    // Subtle perspective cyber-horizon grid & wet neon reflection sheen
    final gridPaint = Paint()
      ..strokeWidth = 0.75
      ..color = primaryColor.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.26));

    canvas.drawLine(Offset(0, horizonY), Offset(size.width, horizonY), gridPaint);

    final vanish = Offset(size.width * 0.5, horizonY - size.height * 0.08);
    for (var i = -5; i <= 5; i++) {
      final bx = size.width * 0.5 + i * (size.width * 0.14);
      final dir = Offset(bx - vanish.dx, size.height - vanish.dy);
      final tStart = (horizonY - vanish.dy) / dir.dy;
      final start = vanish + dir * tStart;
      canvas.drawLine(start, Offset(bx, size.height), gridPaint);
    }

    // Soft vertical neon reflection streaks on wet street
    final shimmer = 0.80 + 0.20 * math.sin(_twoPi * t);
    final streaks = [
      (x: 0.16, col: primaryColor),
      (x: 0.38, col: accentColor),
      (x: 0.64, col: primaryColor),
      (x: 0.82, col: _cyberYellow),
    ];
    for (final s in streaks) {
      final rx = size.width * s.x;
      canvas.drawRect(
        Rect.fromLTWH(rx - 14, horizonY, 28, size.height - horizonY),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(rx, horizonY),
            Offset(rx, size.height),
            [
              s.col.withValues(alpha: (0.16 * shimmer * alphaScale).clamp(0.0, 0.26)),
              s.col.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintMidnightRainAndScan(Canvas canvas, Size size, double t, double alphaScale) {
    // 1 whisper-faint HUD horizon scan hairline per 72s
    final scanY = t * size.height;
    final edgeFade = math.sin(t * math.pi).clamp(0.0, 1.0);
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..strokeWidth = 0.9
        ..shader = ui.Gradient.linear(
          Offset(0, scanY),
          Offset(size.width, scanY),
          [
            primaryColor.withValues(alpha: 0.0),
            primaryColor.withValues(alpha: (0.09 * edgeFade * alphaScale).clamp(0.0, 0.15)),
            primaryColor.withValues(alpha: 0.0),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );

    // 16 calm diagonal neon rain glints
    final rainPaint = Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;

    for (final r in scene.rain) {
      final yNorm = (r.y0 + t * r.cycles) % 1.0;
      final xRaw = (r.x0 - t) % 1.0;
      final xNorm = xRaw < 0 ? xRaw + 1.0 : xRaw;

      final x = (-0.04 + xNorm * 1.08) * size.width;
      final y = (-0.06 + yNorm * 1.12) * size.height;
      final len = (r.lengthFrac * size.height).clamp(8.0, 22.0);
      final slant = len * 0.14;

      rainPaint.color = _moonIvory.withValues(alpha: (r.alpha * alphaScale).clamp(0.0, 0.24));
      canvas.drawLine(Offset(x, y), Offset(x - slant, y + len), rainPaint);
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
            const Color(0xFF04060E).withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.36)),
            const Color(0xFF020308).withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.72)),
          ],
          const [0.50, 0.82, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CyberpunkPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
