import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/monochrome_flagship.dart';
import 'theme.dart';

// ============================================================================
// MONOCHROME THEME BUILDER — SILVER-GELATIN NOIR & CHIAROSCURO GALLERY
// ============================================================================

AppTheme buildMonochromeTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spaceGroteskTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.ibmPlexMonoTextTheme);

  // Pure achromatic WCAG AAA silver-gelatin ladder:
  // Archival Platinum (~15.2:1 with ink, ~14.2:1 on surface, ~12.6:1 on surfaceVariant)
  // + Gallery White (~19.8:1 with ink, ~18.4:1 on surface).
  const primary = Color(0xFFE2E2E6);
  const primaryVariant = Color(0xFFB6B6BE);
  const accent = Color(0xFFFFFFFF);
  const background = Color(0xFF0A0A0B);
  const surface = Color(0xFF141416);
  const surfaceVariant = Color(0xFF1F1F22);
  const textPrimary = Color(0xFFF7F7F9);
  const textSecondary = Color(0xFFB2B2BA);

  return AppTheme(
    type: ThemeType.monochrome,
    isDark: true,

    // Primary: archival platinum silver
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: background,

    // Accent: pure gallery white
    accentColor: accent,
    onAccent: background,

    // Backgrounds: silver-halide obsidian & darkroom charcoal ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: archival fiber white & silver-tone midgray
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF686870),

    // UI colors (100% pure monochrome)
    divider: const Color(0xFF35353A),
    toolbarColor: surface,
    error: const Color(0xFFEBEBF0),
    success: primary,
    warning: primaryVariant,

    // Grid colors
    gridLine: const Color(0xFF2B2B30),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: accent,
    selectionFill: const Color(0x28FFFFFF),

    // Icon colors
    activeIcon: accent,
    inactiveIcon: textSecondary,

    // Typography — Space Grotesk Swiss gallery headings + IBM Plex Mono darkroom body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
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
        letterSpacing: 0.9,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.monochrome,
    flagship: buildMonochromeFlagshipConfig(),
  );
}

// ============================================================================
// MONOCHROME BACKGROUND — STATELESS ZERO-BLUR CHIAROSCURO GALLERY
// ============================================================================

class MonochromeBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const MonochromeBackground({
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
      duration: ThemeType.monochrome.animationDuration,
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

    final scene = useMemoized(_MonoSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _MonochromePainter(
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

class _HalideMoteSpec {
  final double x0;
  final double y0;
  final double radius;
  final int driftCycles;
  final int twinkleCycles;
  final double phase;

  const _HalideMoteSpec({
    required this.x0,
    required this.y0,
    required this.radius,
    required this.driftCycles,
    required this.twinkleCycles,
    required this.phase,
  });
}

class _MonoSceneData {
  final List<_HalideMoteSpec> motes;

  const _MonoSceneData({required this.motes});

  factory _MonoSceneData.generate() {
    final rng = math.Random(193501);
    final motes = List<_HalideMoteSpec>.generate(14, (_) {
      return _HalideMoteSpec(
        x0: 0.08 + rng.nextDouble() * 0.84,
        y0: 0.08 + rng.nextDouble() * 0.78,
        radius: 0.9 + rng.nextDouble() * 1.3,
        driftCycles: 1,
        twinkleCycles: 1 + rng.nextInt(2),
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });
    return _MonoSceneData(motes: motes);
  }
}

class _MonochromePainter extends CustomPainter {
  final Animation<double> progress;
  final _MonoSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _voidBlack = Color(0xFF080809);
  static const Color _darkCharcoal = Color(0xFF111114);
  static const Color _studioSlate = Color(0xFF1B1B1F);
  static const Color _monolithDark = Color(0xFF0C0C0E);
  static const Color _monolithMid = Color(0xFF161619);

  _MonochromePainter({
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

    _paintChiaroscuroSkylight(canvas, size, t, alphaScale);
    _paintPrecisionAstrolabe(canvas, size, t, alphaScale);
    _paintBrutalistColonnade(canvas, size, t, alphaScale);
    _paintRegistrationAndMotes(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintChiaroscuroSkylight(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          const [_studioSlate, _darkCharcoal, _voidBlack],
          const [0.0, 0.48, 1.0],
        ),
    );

    // Zero-blur gallery skylight radial key-light from upper-left
    final keyCenter = Offset(size.width * 0.16, size.height * 0.12);
    final breathe = 0.94 + 0.06 * math.sin(_twoPi * t);
    final keyRadius = (size.longestSide * 0.62).clamp(72.0, 620.0) * breathe;

    canvas.drawCircle(
      keyCenter,
      keyRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          keyCenter,
          keyRadius,
          [
            accentColor.withValues(alpha: (0.12 * alphaScale).clamp(0.0, 0.20)),
            primaryColor.withValues(alpha: (0.05 * alphaScale).clamp(0.0, 0.10)),
            Colors.transparent,
          ],
          const [0.0, 0.44, 1.0],
        ),
    );

    // 3 diagonal noir louver skylight shafts breathing lazily
    for (var i = 0; i < 3; i++) {
      final sway = math.sin(_twoPi * t + i * 1.9) * 0.018;
      final topStart = (0.04 + i * 0.17 + sway) * size.width;
      final topEnd = topStart + size.width * (0.09 + i * 0.01);
      final botStart = topStart + size.width * 0.34;
      final botEnd = topEnd + size.width * 0.38;

      final shaft = Path()
        ..moveTo(topStart, 0)
        ..lineTo(topEnd, 0)
        ..lineTo(botEnd, size.height * 0.92)
        ..lineTo(botStart, size.height * 0.92)
        ..close();

      canvas.drawPath(
        shaft,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset((topStart + topEnd) * 0.5, 0),
            Offset((botStart + botEnd) * 0.5, size.height * 0.92),
            [
              accentColor.withValues(alpha: (0.065 * alphaScale).clamp(0.0, 0.11)),
              accentColor.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintPrecisionAstrolabe(Canvas canvas, Size size, double t, double alphaScale) {
    final center = Offset(size.width * 0.52, size.height * 0.46);
    final baseR = (size.shortestSide * 0.30).clamp(24.0, 240.0);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = primaryColor.withValues(alpha: (0.11 * alphaScale).clamp(0.0, 0.18));

    // Concentric compass circles
    canvas.drawCircle(center, baseR, ringPaint);
    canvas.drawCircle(center, baseR * 0.68, ringPaint);
    ringPaint.color = primaryColor.withValues(alpha: (0.07 * alphaScale).clamp(0.0, 0.12));
    canvas.drawCircle(center, baseR * 1.18, ringPaint);

    // 24 precision dial ticks around outer ring
    const tickCount = 24;
    const tickStep = _twoPi / tickCount;
    final tickPaint = Paint()
      ..strokeWidth = 0.8
      ..color = primaryColor.withValues(alpha: (0.12 * alphaScale).clamp(0.0, 0.20));
    for (var i = 0; i < tickCount; i++) {
      final a = i * tickStep;
      final inner = i % 6 == 0 ? baseR * 0.93 : baseR * 0.97;
      canvas.drawLine(
        center + Offset(math.cos(a) * inner, math.sin(a) * inner),
        center + Offset(math.cos(a) * baseR, math.sin(a) * baseR),
        tickPaint,
      );
    }

    // Minimalist hairline axis crosshairs
    final axisPaint = Paint()
      ..strokeWidth = 0.6
      ..color = primaryColor.withValues(alpha: (0.06 * alphaScale).clamp(0.0, 0.10));
    canvas.drawLine(Offset(center.dx - baseR * 1.26, center.dy), Offset(center.dx + baseR * 1.26, center.dy), axisPaint);
    canvas.drawLine(Offset(center.dx, center.dy - baseR * 1.26), Offset(center.dx, center.dy + baseR * 1.26), axisPaint);

    // Glacial counter-rotating inscribed hexagon & diamond (1 slow revolution per 76s)
    void drawPoly(int sides, double r, double rot, double alpha) {
      final path = Path();
      for (var i = 0; i < sides; i++) {
        final a = rot + i * (_twoPi / sides);
        final pt = center + Offset(math.cos(a) * r, math.sin(a) * r);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..color = accentColor.withValues(alpha: (alpha * alphaScale).clamp(0.0, 0.20)),
      );
    }

    drawPoly(6, baseR * 0.98, _twoPi * t, 0.11);
    drawPoly(4, baseR * 0.68, -_twoPi * t + math.pi * 0.25, 0.13);
  }

  void _paintBrutalistColonnade(Canvas canvas, Size size, double t, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final shimmer = 0.85 + 0.15 * math.sin(_twoPi * t);

    final monoliths = [
      (rect: Rect.fromLTWH(0, h * 0.56, w * 0.08, h * 0.44), dark: true),
      (rect: Rect.fromLTWH(w * 0.08, h * 0.72, w * 0.10, h * 0.28), dark: false),
      (rect: Rect.fromLTWH(w * 0.18, h * 0.84, w * 0.14, h * 0.16), dark: true),
      (rect: Rect.fromLTWH(w * 0.74, h * 0.82, w * 0.12, h * 0.18), dark: false),
      (rect: Rect.fromLTWH(w * 0.86, h * 0.64, w * 0.07, h * 0.36), dark: true),
      (rect: Rect.fromLTWH(w * 0.93, h * 0.48, w * 0.07, h * 0.52), dark: false),
    ];

    final rimPaint = Paint()
      ..strokeWidth = 1.0
      ..color = accentColor.withValues(alpha: (0.20 * shimmer * alphaScale).clamp(0.0, 0.32));

    for (final m in monoliths) {
      canvas.drawRect(m.rect, Paint()..color = m.dark ? _monolithDark : _monolithMid);
      // Key-light highlights on top & left architectural edges
      canvas.drawLine(m.rect.topLeft, m.rect.topRight, rimPaint);
      canvas.drawLine(m.rect.topLeft, m.rect.bottomLeft, rimPaint);
    }
  }

  void _paintRegistrationAndMotes(Canvas canvas, Size size, double t, double alphaScale) {
    // Contact-sheet corner registration ticks
    if (size.shortestSide >= 140) {
      final tickPaint = Paint()
        ..strokeWidth = 0.85
        ..color = primaryColor.withValues(alpha: (0.18 * alphaScale).clamp(0.0, 0.28));
      const m = 18.0;
      const l = 10.0;

      // Top-left
      canvas.drawLine(const Offset(m, m), const Offset(m + l, m), tickPaint);
      canvas.drawLine(const Offset(m, m), const Offset(m, m + l), tickPaint);
      // Top-right
      canvas.drawLine(Offset(size.width - m - l, m), Offset(size.width - m, m), tickPaint);
      canvas.drawLine(Offset(size.width - m, m), Offset(size.width - m, m + l), tickPaint);
      // Bottom-left
      canvas.drawLine(Offset(m, size.height - m - l), Offset(m, size.height - m), tickPaint);
      canvas.drawLine(Offset(m, size.height - m), Offset(m + l, size.height - m), tickPaint);
      // Bottom-right
      canvas.drawLine(Offset(size.width - m - l, size.height - m), Offset(size.width - m, size.height - m), tickPaint);
      canvas.drawLine(Offset(size.width - m, size.height - m - l), Offset(size.width - m, size.height - m), tickPaint);
    }

    // 14 subtle silver-halide dust motes drifting lazily
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in scene.motes) {
      final twinkle = 0.38 + 0.62 * (0.5 + 0.5 * math.sin(_twoPi * m.twinkleCycles * t + m.phase));
      final dx = math.sin(_twoPi * m.driftCycles * t + m.phase) * 12.0;
      final dy = math.cos(_twoPi * m.driftCycles * t + m.phase) * 10.0;
      final pos = Offset(m.x0 * size.width + dx, m.y0 * size.height + dy);

      motePaint.color = accentColor.withValues(alpha: (0.20 * twinkle * alphaScale).clamp(0.0, 0.34));
      canvas.drawCircle(pos, m.radius, motePaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.48),
          size.longestSide * 0.86,
          [
            Colors.transparent,
            const Color(0xFF050506).withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.36)),
            const Color(0xFF020203).withValues(alpha: (0.60 * alphaScale).clamp(0.0, 0.74)),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _MonochromePainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
