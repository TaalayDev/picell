import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/winter_wonderland_flagship.dart';
import 'theme.dart';

// ============================================================================
// WINTER WONDERLAND THEME BUILDER — ALPINE FROST & FRESH SNOWFALL
// ============================================================================

AppTheme buildWinterWonderlandTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.outfitTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Alpine Glacier Blue (~6.6:1 with snow white & surface) + Winter Berry (~6.6:1).
  const primary = Color(0xFF1B5E91);
  const primaryVariant = Color(0xFF12436B);
  const accent = Color(0xFFA62B43);
  const background = Color(0xFFEEF5FC);
  const surface = Color(0xFFF8FBFF);
  const surfaceVariant = Color(0xFFE0ECF7);
  const textPrimary = Color(0xFF152D42);
  const textSecondary = Color(0xFF3E5A73);

  return AppTheme(
    type: ThemeType.winterWonderland,
    isDark: false,

    // Primary: alpine glacier blue
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFFF8FBFF),

    // Accent: winter holly berry crimson
    accentColor: accent,
    onAccent: const Color(0xFFFFF8FA),

    // Backgrounds: fresh snowfall ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep winter night navy & frosted slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF809AB0),

    // UI colors
    divider: const Color(0xFFC2D7EC),
    toolbarColor: surface,
    error: const Color(0xFFC23030),
    success: const Color(0xFF217A54),
    warning: const Color(0xFFA8640C),

    // Grid colors
    gridLine: const Color(0xFFCDE0F0),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x281B5E91),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Outfit crisp crystalline headings + Inter studio body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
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
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.winterWonderland,
    flagship: buildWinterWonderlandFlagshipConfig(),
  );
}

// ============================================================================
// WINTER WONDERLAND BACKGROUND — STATELESS ZERO-ALLOCATION ALPINE SNOWFALL
// ============================================================================

class WinterWonderlandBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const WinterWonderlandBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final animate = enableAnimation && !MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: theme.type.animationDuration,
    );

    useEffect(() {
      if (animate) {
        controller.repeat();
      } else {
        controller.stop();
      }
      return null;
    }, [animate]);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _WinterWonderlandPainter(
          animation: controller,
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

class _FlakeSpec {
  final double nx;
  final double phase;
  final double depth; // 0.0 (far powder) .. 1.0 (near crystal)
  final double radius;
  final int fallCycles; // Exact integer cycles per 52s -> seamless wrap
  final int rotCycles;
  final double swayAmp;

  const _FlakeSpec({
    required this.nx,
    required this.phase,
    required this.depth,
    required this.radius,
    required this.fallCycles,
    required this.rotCycles,
    required this.swayAmp,
  });
}

class _SpruceSpec {
  final double nx;
  final double heightRatio;
  final double widthRatio;

  const _SpruceSpec({
    required this.nx,
    required this.heightRatio,
    required this.widthRatio,
  });
}

class _WinterWonderlandPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _skyTop = Color(0xFFDCEBF9);
  static const Color _skyMid = Color(0xFFEEF5FC);
  static const Color _snowMist = Color(0xFFF8FBFF);
  static const Color _glacierShadow = Color(0xFF7FA8CC);
  static const Color _glacierLight = Color(0xFFE6F1FB);
  static const Color _spruce = Color(0xFF3E6E78);
  static const Color _iceCrystal = Color(0xFF69AEE0);
  static const Color _white = Color(0xFFFFFFFF);

  static const List<_SpruceSpec> _spruces = [
    _SpruceSpec(nx: 0.04, heightRatio: 0.21, widthRatio: 0.065),
    _SpruceSpec(nx: 0.11, heightRatio: 0.15, widthRatio: 0.050),
    _SpruceSpec(nx: 0.18, heightRatio: 0.11, widthRatio: 0.038),
    _SpruceSpec(nx: 0.83, heightRatio: 0.12, widthRatio: 0.042),
    _SpruceSpec(nx: 0.90, heightRatio: 0.16, widthRatio: 0.052),
    _SpruceSpec(nx: 0.96, heightRatio: 0.22, widthRatio: 0.066),
  ];

  // Precomputed once — zero per-frame Random allocations.
  static final List<_FlakeSpec> _flakes = List.unmodifiable(
    List.generate(48, (i) {
      final rng = math.Random(1225 + i * 53);
      final depth = rng.nextDouble();
      return _FlakeSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        depth: depth,
        radius: 1.6 + depth * 4.4,
        fallCycles: depth > 0.65 ? 2 : 1,
        rotCycles: (i.isEven ? 1 : -1) * (1 + (i % 2)),
        swayAmp: 8.0 + depth * 18.0,
      );
    }),
  );

  // Reused Paint & Path objects — zero allocations during paint().
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final Path _path = Path();

  _WinterWonderlandPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animationEnabled ? animation.value : 0.25;
    final phase = _tau * t;
    final unit = size.shortestSide.clamp(220.0, 900.0);

    _paintWinterSky(canvas, size, phase);
    _paintAlpinePeaks(canvas, size);
    _paintFrostedSpruces(canvas, size, unit);
    _paintSnowdrifts(canvas, size);
    _paintCornerFrost(canvas, size, unit);
    _paintSnowfall(canvas, size, t, phase);
  }

  void _paintWinterSky(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      const [_skyTop, _skyMid, _snowMist],
      const [0.0, 0.45, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Soft pale winter sun halo in upper-right sky
    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(phase));
    final sunCenter = Offset(size.width * 0.78, size.height * 0.16);
    final sunR = size.longestSide * 0.34;
    _fillPaint.shader = ui.Gradient.radial(
      sunCenter,
      sunR,
      [
        _white.withValues(alpha: (0.65 * pulse * scale).clamp(0.0, 0.80)),
        const Color(0xFFF5D89A).withValues(alpha: (0.09 * pulse * scale).clamp(0.0, 0.14)),
        Colors.transparent,
      ],
      const [0.0, 0.38, 1.0],
    );
    canvas.drawCircle(sunCenter, sunR, _fillPaint);
    _fillPaint.shader = null;
  }

  /// Distant snow-capped alpine mountain ridges along the lower horizon.
  void _paintAlpinePeaks(Canvas canvas, Size size) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final baseY = size.height * 0.94;

    void drawPeak(double nx, double peakYRatio, double halfWRatio) {
      final px = size.width * nx;
      final py = size.height * peakYRatio;
      final hw = size.width * halfWRatio;

      // Left sunlit snow slope
      _path
        ..reset()
        ..moveTo(px - hw, baseY)
        ..lineTo(px, py)
        ..lineTo(px + hw * 0.12, baseY)
        ..close();
      _fillPaint.color = _glacierLight.withValues(alpha: (0.72 * scale).clamp(0.0, 0.85));
      canvas.drawPath(_path, _fillPaint);

      // Right shaded glacier slope
      _path
        ..reset()
        ..moveTo(px, py)
        ..lineTo(px + hw, baseY)
        ..lineTo(px + hw * 0.08, baseY)
        ..close();
      _fillPaint.color = _glacierShadow.withValues(alpha: (0.24 * scale).clamp(0.0, 0.34));
      canvas.drawPath(_path, _fillPaint);
    }

    drawPeak(0.18, 0.72, 0.24);
    drawPeak(0.46, 0.77, 0.26);
    drawPeak(0.80, 0.70, 0.25);
  }

  /// Snow-dusted evergreen spruce silhouettes tucked into the left & right snowbanks.
  void _paintFrostedSpruces(Canvas canvas, Size size, double unit) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final groundY = size.height * 0.95;

    for (final s in _spruces) {
      final cx = s.nx * size.width;
      final h = s.heightRatio * unit * scale;
      final w = s.widthRatio * unit * scale;

      for (var tier = 0; tier < 3; tier++) {
        final tFrac = tier / 3.0;
        final topY = groundY - h * (1.0 - tFrac * 0.56);
        final botY = groundY - h * (0.46 - tFrac * 0.22);
        final halfW = w * (0.48 + tFrac * 0.30);

        _path
          ..reset()
          ..moveTo(cx, topY)
          ..lineTo(cx + halfW, botY)
          ..lineTo(cx - halfW, botY)
          ..close();
        _fillPaint.color = _spruce.withValues(alpha: (0.24 * scale).clamp(0.0, 0.34));
        canvas.drawPath(_path, _fillPaint);

        // Fresh snow cap resting on each bough tier
        _path
          ..reset()
          ..moveTo(cx, topY)
          ..lineTo(cx + halfW * 0.58, topY + (botY - topY) * 0.44)
          ..quadraticBezierTo(cx, topY + (botY - topY) * 0.30, cx - halfW * 0.58, topY + (botY - topY) * 0.44)
          ..close();
        _fillPaint.color = _white.withValues(alpha: (0.72 * scale).clamp(0.0, 0.85));
        canvas.drawPath(_path, _fillPaint);
      }
    }
  }

  /// Soft undulating foreground snowdrifts framing the bottom edge.
  void _paintSnowdrifts(Canvas canvas, Size size) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    _path
      ..reset()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.91)
      ..quadraticBezierTo(size.width * 0.26, size.height * 0.86, size.width * 0.54, size.height * 0.92)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.97, size.width, size.height * 0.89)
      ..lineTo(size.width, size.height)
      ..close();

    _fillPaint.shader = ui.Gradient.linear(
      Offset(0, size.height * 0.86),
      Offset(0, size.height),
      [
        _white.withValues(alpha: (0.85 * scale).clamp(0.0, 0.92)),
        const Color(0xFFDDEBF8).withValues(alpha: (0.80 * scale).clamp(0.0, 0.88)),
      ],
    );
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.shader = null;
  }

  /// Delicate crystalline frost tracery tucked in the upper corners.
  void _paintCornerFrost(Canvas canvas, Size size, double unit) {
    if (intensity <= 0.04 || size.shortestSide < 150) return;
    final scale = intensity.clamp(0.35, 1.3);
    final reach = (unit * 0.14).clamp(32.0, 92.0);

    _strokePaint
      ..strokeWidth = 1.15
      ..color = primaryColor.withValues(alpha: (0.16 * scale).clamp(0.0, 0.24));

    void drawFrostFan(Offset origin, double sx) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.scale(sx, 1.0);
      for (final angle in const [0.32, 0.72, 1.12]) {
        final end = Offset(math.cos(angle) * reach, math.sin(angle) * reach);
        canvas.drawLine(Offset.zero, end, _strokePaint);
        final mid = end * 0.56;
        final bLen = reach * 0.26;
        canvas.drawLine(mid, mid + Offset(math.cos(angle + 0.55) * bLen, math.sin(angle + 0.55) * bLen), _strokePaint);
        canvas.drawLine(mid, mid + Offset(math.cos(angle - 0.55) * bLen, math.sin(angle - 0.55) * bLen), _strokePaint);
      }
      canvas.restore();
    }

    drawFrostFan(const Offset(12, 12), 1.0);
    drawFrostFan(Offset(size.width - 12, 12), -1.0);
  }

  /// Multi-depth drifting snowflakes (zero per-frame Paint/Path allocations).
  void _paintSnowfall(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 20.0;
    final travelY = size.height + margin * 2.0;

    for (final f in _flakes) {
      final life = (t * f.fallCycles + f.phase) % 1.0;
      final y = -margin + life * travelY;
      final x = (f.nx * size.width + math.sin(phase * 2 + f.phase * _tau) * f.swayAmp) %
          (size.width + margin * 2.0);
      final drawX = x < -margin ? x + size.width + margin * 2.0 : x;

      final edgeFade = (life < 0.06
              ? life / 0.06
              : life > 0.92
                  ? (1.0 - life) / 0.08
                  : 1.0)
          .clamp(0.0, 1.0);
      final r = f.radius * scale;

      if (f.depth < 0.52) {
        // Far gentle powder dots
        _fillPaint.color = _iceCrystal.withValues(alpha: (0.34 * edgeFade * scale).clamp(0.0, 0.48));
        canvas.drawCircle(Offset(drawX, y), r * 0.65, _fillPaint);
        _fillPaint.color = _white.withValues(alpha: (0.78 * edgeFade * scale).clamp(0.0, 0.88));
        canvas.drawCircle(Offset(drawX, y), r * 0.42, _fillPaint);
      } else {
        // Near 6-point crystal snowflake stars using reused _strokePaint
        final rot = phase * f.rotCycles + f.phase * _tau;
        final alpha = (0.48 * edgeFade * scale).clamp(0.0, 0.62);

        canvas.save();
        canvas.translate(drawX, y);
        canvas.rotate(rot);

        _strokePaint
          ..strokeWidth = (r * 0.20).clamp(0.8, 1.6)
          ..color = _iceCrystal.withValues(alpha: alpha);

        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          final tipX = math.cos(a) * r;
          final tipY = math.sin(a) * r;
          canvas.drawLine(Offset.zero, Offset(tipX, tipY), _strokePaint);

          if (r > 3.6) {
            final midX = tipX * 0.58;
            final midY = tipY * 0.58;
            final bLen = r * 0.34;
            canvas.drawLine(
              Offset(midX, midY),
              Offset(midX + math.cos(a + 0.72) * bLen, midY + math.sin(a + 0.72) * bLen),
              _strokePaint,
            );
            canvas.drawLine(
              Offset(midX, midY),
              Offset(midX + math.cos(a - 0.72) * bLen, midY + math.sin(a - 0.72) * bLen),
              _strokePaint,
            );
          }
        }

        _fillPaint.color = _white.withValues(alpha: (0.85 * edgeFade * scale).clamp(0.0, 0.92));
        canvas.drawCircle(Offset.zero, r * 0.22, _fillPaint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WinterWonderlandPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
