import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/golden_hour_flagship.dart';
import 'theme.dart';

// ============================================================================
// GOLDEN HOUR THEME BUILDER — SUNLIT COVE, BURNISHED AMBER & TERRACOTTA
// ============================================================================

AppTheme buildGoldenHourTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.frauncesTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.dmSansTextTheme);

  // Burnished Amber-Bronze (~5.90:1 on surface, ~5.08:1 on surfaceVariant)
  // + Sunset Rose-Terracotta (~6.23:1 on surface, ~5.36:1 on surfaceVariant).
  const primary = Color(0xFF945308);
  const primaryVariant = Color(0xFF754005);
  const accent = Color(0xFFAC362B);
  const background = Color(0xFFFFF9EE);
  const surface = Color(0xFFFFFDFA);
  const surfaceVariant = Color(0xFFF9EBD4);
  const textPrimary = Color(0xFF342110);
  const textSecondary = Color(0xFF66492F);

  return AppTheme(
    type: ThemeType.goldenHour,
    isDark: false,

    // Primary: burnished amber-bronze
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: sunset rose-terracotta
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: sunlit champagne-ivory & apricot honey ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm espresso umber & sun-baked sienna
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFFA18872),

    // UI colors
    divider: const Color(0xFFE7D0B0),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFC62828),
    success: const Color(0xFF2E6E3E),
    warning: primary,

    // Grid colors
    gridLine: const Color(0xFFEBD9BE),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B945308),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Fraunces sunlit editorial headings + DM Sans clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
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
    geometry: AppThemeGeometry.goldenHour,
    flagship: buildGoldenHourFlagshipConfig(),
  );
}

// ============================================================================
// GOLDEN HOUR BACKGROUND — STATELESS ZERO-BLUR SUNLIT COASTAL COVE
// ============================================================================

class GoldenHourBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const GoldenHourBackground({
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
      duration: ThemeType.goldenHour.animationDuration,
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

    final scene = useMemoized(_GoldenSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _GoldenHourPainter(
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

class _SunlitCloudSpec {
  final double x0;
  final double yFrac;
  final double sizeFrac;
  final double alpha;

  const _SunlitCloudSpec({
    required this.x0,
    required this.yFrac,
    required this.sizeFrac,
    required this.alpha,
  });
}

class _GoldenMoteSpec {
  final double x0;
  final double y0;
  final double radius;
  final int driftCycles;
  final int twinkleCycles;
  final double phase;

  const _GoldenMoteSpec({
    required this.x0,
    required this.y0,
    required this.radius,
    required this.driftCycles,
    required this.twinkleCycles,
    required this.phase,
  });
}

class _GoldenSceneData {
  final List<_SunlitCloudSpec> clouds;
  final List<_GoldenMoteSpec> motes;

  const _GoldenSceneData({
    required this.clouds,
    required this.motes,
  });

  factory _GoldenSceneData.generate() {
    final rng = math.Random(183045);

    const clouds = <_SunlitCloudSpec>[
      _SunlitCloudSpec(x0: 0.08, yFrac: 0.16, sizeFrac: 0.056, alpha: 0.42),
      _SunlitCloudSpec(x0: 0.34, yFrac: 0.24, sizeFrac: 0.048, alpha: 0.36),
      _SunlitCloudSpec(x0: 0.60, yFrac: 0.14, sizeFrac: 0.060, alpha: 0.46),
      _SunlitCloudSpec(x0: 0.84, yFrac: 0.31, sizeFrac: 0.044, alpha: 0.34),
      _SunlitCloudSpec(x0: 0.22, yFrac: 0.38, sizeFrac: 0.040, alpha: 0.28),
    ];

    final motes = List<_GoldenMoteSpec>.generate(14, (i) {
      return _GoldenMoteSpec(
        x0: 0.06 + rng.nextDouble() * 0.88,
        y0: 0.08 + rng.nextDouble() * 0.72,
        radius: 1.1 + rng.nextDouble() * 1.5,
        driftCycles: 1,
        twinkleCycles: 1 + (i % 2),
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    return _GoldenSceneData(clouds: clouds, motes: motes);
  }
}

class _GoldenHourPainter extends CustomPainter {
  final Animation<double> progress;
  final _GoldenSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _skyTop = Color(0xFFFFFDF7);
  static const Color _skyUpper = Color(0xFFFEF1D8);
  static const Color _skyMid = Color(0xFFFCE0B6);
  static const Color _skyHorizon = Color(0xFFF6C696);
  static const Color _sunCore = Color(0xFFFFFBF0);
  static const Color _honeyGold = Color(0xFFEFB23B);
  static const Color _sunsetApricot = Color(0xFFEA8D5B);
  static const Color _headlandFar = Color(0xFFE4B48C);
  static const Color _headlandNear = Color(0xFFD59970);
  static const Color _coveTop = Color(0xFFF3C698);
  static const Color _coveBottom = Color(0xFFE7AD7F);

  _GoldenHourPainter({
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

    _paintSunsetSkyAndSun(canvas, size, t, alphaScale);
    _paintClouds(canvas, size, t, alphaScale);
    _paintCoastalHeadlands(canvas, size, alphaScale);
    _paintCoveWaterAndShimmer(canvas, size, t, alphaScale);
    _paintBokehAndMotes(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintSunsetSkyAndSun(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_skyTop, _skyUpper, _skyMid, _skyHorizon],
          const [0.0, 0.36, 0.68, 1.0],
        ),
    );

    final sunCenter = Offset(size.width * 0.76, size.height * 0.28);
    final sunR = (size.shortestSide * 0.068).clamp(16.0, 46.0);
    final breathe = 0.96 + 0.04 * math.sin(_twoPi * t);

    // Zero-blur multi-stop golden-hour corona
    canvas.drawCircle(
      sunCenter,
      sunR * 4.4 * breathe,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter,
          sunR * 4.4 * breathe,
          [
            _sunCore.withValues(alpha: (0.72 * alphaScale).clamp(0.0, 0.88)),
            _honeyGold.withValues(alpha: (0.30 * alphaScale).clamp(0.0, 0.45)),
            _sunsetApricot.withValues(alpha: (0.12 * alphaScale).clamp(0.0, 0.22)),
            Colors.transparent,
          ],
          const [0.0, 0.26, 0.58, 1.0],
        ),
    );

    // Luminous sun disc
    canvas.drawCircle(
      sunCenter,
      sunR * breathe,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter,
          sunR * breathe,
          [
            Colors.white.withValues(alpha: (0.94 * alphaScale).clamp(0.0, 0.98)),
            _sunCore.withValues(alpha: (0.86 * alphaScale).clamp(0.0, 0.95)),
            _honeyGold.withValues(alpha: (0.55 * alphaScale).clamp(0.0, 0.72)),
          ],
          const [0.0, 0.62, 1.0],
        ),
    );

    // Three wide, gentle diagonal golden sunbeams (replacing spiky starburst)
    for (var i = 0; i < 3; i++) {
      final sway = math.sin(_twoPi * t + i * 2.0) * 0.022;
      final a = math.pi * (0.64 + i * 0.11) + sway;
      const spread = 0.048;
      final len = size.longestSide * 0.72;

      final p1 = sunCenter + Offset(math.cos(a - spread) * len, math.sin(a - spread) * len);
      final p2 = sunCenter + Offset(math.cos(a + spread) * len, math.sin(a + spread) * len);
      final beam = Path()
        ..moveTo(sunCenter.dx, sunCenter.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();

      canvas.drawPath(
        beam,
        Paint()
          ..shader = ui.Gradient.linear(
            sunCenter,
            Offset((p1.dx + p2.dx) * 0.5, (p1.dy + p2.dy) * 0.5),
            [
              _honeyGold.withValues(alpha: (0.09 * alphaScale).clamp(0.0, 0.15)),
              _honeyGold.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintClouds(Canvas canvas, Size size, double t, double alphaScale) {
    final sunCenter = Offset(size.width * 0.76, size.height * 0.28);
    final paint = Paint()..style = PaintingStyle.fill;

    for (final c in scene.clouds) {
      final r = (size.shortestSide * c.sizeFrac).clamp(16.0, 56.0);
      final span = size.width + r * 4.4;
      final x = ((c.x0 + t) % 1.0) * span - r * 2.2;
      final y = c.yFrac * size.height;
      final center = Offset(x, y);

      final proximity = (1.0 - (center - sunCenter).distance / (size.width * 0.7)).clamp(0.0, 1.0);
      final col = Color.lerp(const Color(0xFFFFE5CA), const Color(0xFFFFFBF2), proximity)!;

      paint.color = col.withValues(alpha: (c.alpha * alphaScale).clamp(0.0, 0.60));
      canvas.drawCircle(center, r, paint);
      canvas.drawCircle(center + Offset(-r * 0.64, r * 0.22), r * 0.72, paint);
      canvas.drawCircle(center + Offset(r * 0.66, r * 0.16), r * 0.78, paint);
    }
  }

  void _paintCoastalHeadlands(Canvas canvas, Size size, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final waterLine = h * 0.84;

    // Far soft coastal headland
    final farLand = Path()
      ..moveTo(0, waterLine)
      ..lineTo(0, h * 0.70)
      ..quadraticBezierTo(w * 0.20, h * 0.62, w * 0.42, h * 0.74)
      ..quadraticBezierTo(w * 0.62, h * 0.81, w * 0.82, h * 0.73)
      ..quadraticBezierTo(w * 0.92, h * 0.69, w, h * 0.76)
      ..lineTo(w, waterLine)
      ..close();
    canvas.drawPath(
      farLand,
      Paint()..color = _headlandFar.withValues(alpha: (0.48 * alphaScale).clamp(0.0, 0.64)),
    );

    // Near terraced Mediterranean promontory on left
    final nearLand = Path()
      ..moveTo(0, waterLine)
      ..lineTo(0, h * 0.76)
      ..quadraticBezierTo(w * 0.18, h * 0.73, w * 0.36, waterLine)
      ..close();
    canvas.drawPath(
      nearLand,
      Paint()..color = _headlandNear.withValues(alpha: (0.46 * alphaScale).clamp(0.0, 0.62)),
    );

    // Warm sunlit ridge highlight catching golden hour glow
    canvas.drawPath(
      nearLand,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _sunCore.withValues(alpha: (0.36 * alphaScale).clamp(0.0, 0.52)),
    );
  }

  void _paintCoveWaterAndShimmer(Canvas canvas, Size size, double t, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final waterTop = h * 0.84;

    canvas.drawRect(
      Rect.fromLTWH(0, waterTop, w, h - waterTop),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, waterTop),
          Offset(0, h),
          [
            _coveTop.withValues(alpha: (0.68 * alphaScale).clamp(0.0, 0.82)),
            _coveBottom.withValues(alpha: (0.60 * alphaScale).clamp(0.0, 0.76)),
          ],
        ),
    );

    // Horizon line glow
    canvas.drawLine(
      Offset(0, waterTop),
      Offset(w, waterTop),
      Paint()
        ..strokeWidth = 1.1
        ..color = _sunCore.withValues(alpha: (0.55 * alphaScale).clamp(0.0, 0.72)),
    );

    // Calm golden sun-path shimmer lines reflecting below x = 0.76
    final shimmerPaint = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 6; i++) {
      final frac = (i + 1) / 7.0;
      final y = waterTop + frac * (h - waterTop) * 0.88;
      final halfW = (w * (0.04 + frac * 0.08)).clamp(10.0, 96.0);
      final sway = math.sin(_twoPi * (1 + i % 2) * t + i * 1.3) * 8.0;
      final cx = w * 0.76 + sway;
      final alpha = (0.44 - frac * 0.22) * alphaScale;

      shimmerPaint.color = _sunCore.withValues(alpha: alpha.clamp(0.0, 0.58));
      canvas.drawLine(Offset(cx - halfW, y), Offset(cx + halfW, y), shimmerPaint);
    }
  }

  void _paintBokehAndMotes(Canvas canvas, Size size, double t, double alphaScale) {
    // 3 whisper-faint warm lens bokeh glints along sun-to-center diagonal
    final sun = Offset(size.width * 0.76, size.height * 0.28);
    final dir = Offset(size.width * 0.5, size.height * 0.5) - sun;
    final bokehPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < 3; i++) {
      final pos = sun + dir * (0.55 + i * 0.48);
      final r = (8.0 + i * 5.0);
      final pulse = 0.78 + 0.22 * math.sin(_twoPi * t + i * 1.8);
      bokehPaint.color = (i.isEven ? _honeyGold : _sunsetApricot).withValues(
        alpha: (0.075 * pulse * alphaScale).clamp(0.0, 0.13),
      );
      canvas.drawCircle(pos, r, bokehPaint);
    }

    // 14 slow sunlit dust motes
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in scene.motes) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * m.twinkleCycles * t + m.phase));
      final dx = math.sin(_twoPi * m.driftCycles * t + m.phase) * 12.0;
      final dy = math.cos(_twoPi * m.driftCycles * t + m.phase) * 9.0;
      final pos = Offset(m.x0 * size.width + dx, m.y0 * size.height + dy);

      motePaint.color = _honeyGold.withValues(alpha: (0.28 * twinkle * alphaScale).clamp(0.0, 0.44));
      canvas.drawCircle(pos, m.radius, motePaint);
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
            _sunsetApricot.withValues(alpha: (0.11 * alphaScale).clamp(0.0, 0.19)),
          ],
          const [0.64, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _GoldenHourPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
