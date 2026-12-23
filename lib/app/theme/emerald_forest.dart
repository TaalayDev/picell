import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/emerald_forest_flagship.dart';
import 'theme.dart';

// ============================================================================
// EMERALD FOREST THEME BUILDER — SUNLIT EMERALD GLADE & JADE WATERFALL
// ============================================================================

AppTheme buildEmeraldForestTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spectralTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);

  // Deep Jewel Emerald (~6.2:1 on onPrimary/surface, ~5.4:1 on surfaceVariant)
  // + Burnished Sun-Ochre Amber (~5.8:1 on onAccent/surface, ~5.1:1 on surfaceVariant).
  const primary = Color(0xFF0A6E43);
  const primaryVariant = Color(0xFF065432);
  const accent = Color(0xFF8C5806);
  const background = Color(0xFFEEF8F2);
  const surface = Color(0xFFF9FEFB);
  const surfaceVariant = Color(0xFFDCF0E4);
  const textPrimary = Color(0xFF0C2E1E);
  const textSecondary = Color(0xFF2B5943);

  return AppTheme(
    type: ThemeType.emeraldForest,
    isDark: false,

    // Primary: deep jewel emerald
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: burnished sun-ochre amber
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: sunlit jade-dew glade ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep canopy pine & mossy fern slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF6D9682),

    // UI colors
    divider: const Color(0xFFB5DAC4),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFB52432),
    success: primary,
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFFC8E5D4),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B0A6E43),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Spectral botanical serif headings + Plus Jakarta Sans body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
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
    geometry: AppThemeGeometry.emeraldForest,
    flagship: buildEmeraldForestFlagshipConfig(),
  );
}

// ============================================================================
// EMERALD FOREST BACKGROUND — STATELESS ZERO-BLUR GLADE & JADE WATERFALL
// ============================================================================

class EmeraldForestBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const EmeraldForestBackground({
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
      duration: ThemeType.emeraldForest.animationDuration,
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
        painter: _EmeraldForestPainter(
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

class _LeafDriftSpec {
  final double x;
  final double startY;
  final double size;
  final double swayAmp;
  final double phase;
  final double baseAngle;
  final bool brightJade;

  const _LeafDriftSpec({
    required this.x,
    required this.startY,
    required this.size,
    required this.swayAmp,
    required this.phase,
    required this.baseAngle,
    required this.brightJade,
  });
}

class _SunMoteSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int cycles;

  const _SunMoteSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.cycles,
  });
}

class _EmeraldForestPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _EmeraldForestPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 10 calm drifting emerald leaves on exact 1-cycle continuous wrap
  static const _leaves = <_LeafDriftSpec>[
    _LeafDriftSpec(x: 0.12, startY: 0.15, size: 6.2, swayAmp: 14, phase: 0.4, baseAngle: 0.5, brightJade: true),
    _LeafDriftSpec(x: 0.23, startY: 0.61, size: 5.0, swayAmp: 11, phase: 1.6, baseAngle: 1.3, brightJade: false),
    _LeafDriftSpec(x: 0.34, startY: 0.83, size: 6.0, swayAmp: 15, phase: 2.8, baseAngle: 2.1, brightJade: true),
    _LeafDriftSpec(x: 0.45, startY: 0.32, size: 4.8, swayAmp: 10, phase: 4.0, baseAngle: 0.8, brightJade: false),
    _LeafDriftSpec(x: 0.56, startY: 0.72, size: 5.8, swayAmp: 13, phase: 5.2, baseAngle: 1.7, brightJade: true),
    _LeafDriftSpec(x: 0.67, startY: 0.21, size: 5.2, swayAmp: 12, phase: 1.0, baseAngle: 2.4, brightJade: false),
    _LeafDriftSpec(x: 0.77, startY: 0.53, size: 6.0, swayAmp: 14, phase: 2.2, baseAngle: 0.3, brightJade: true),
    _LeafDriftSpec(x: 0.86, startY: 0.88, size: 4.9, swayAmp: 11, phase: 3.5, baseAngle: 1.5, brightJade: false),
    _LeafDriftSpec(x: 0.92, startY: 0.39, size: 5.5, swayAmp: 12, phase: 4.7, baseAngle: 2.0, brightJade: true),
    _LeafDriftSpec(x: 0.29, startY: 0.44, size: 4.6, swayAmp: 10, phase: 5.8, baseAngle: 1.0, brightJade: true),
  ];

  // 14 warm golden sunlight motes pulsing calmly
  static const _motes = <_SunMoteSpec>[
    _SunMoteSpec(x: 0.14, y: 0.26, radius: 1.9, driftX: 5, driftY: 4, phase: 0.3, cycles: 1),
    _SunMoteSpec(x: 0.22, y: 0.48, radius: 1.6, driftX: 4, driftY: 5, phase: 1.4, cycles: 2),
    _SunMoteSpec(x: 0.31, y: 0.21, radius: 2.0, driftX: 5, driftY: 4, phase: 2.5, cycles: 1),
    _SunMoteSpec(x: 0.39, y: 0.58, radius: 1.5, driftX: 4, driftY: 5, phase: 3.7, cycles: 2),
    _SunMoteSpec(x: 0.47, y: 0.33, radius: 1.8, driftX: 6, driftY: 4, phase: 4.8, cycles: 1),
    _SunMoteSpec(x: 0.55, y: 0.64, radius: 1.6, driftX: 4, driftY: 5, phase: 0.9, cycles: 2),
    _SunMoteSpec(x: 0.63, y: 0.28, radius: 2.1, driftX: 5, driftY: 4, phase: 2.0, cycles: 1),
    _SunMoteSpec(x: 0.71, y: 0.52, radius: 1.5, driftX: 4, driftY: 5, phase: 3.2, cycles: 2),
    _SunMoteSpec(x: 0.79, y: 0.36, radius: 1.9, driftX: 5, driftY: 4, phase: 4.4, cycles: 1),
    _SunMoteSpec(x: 0.87, y: 0.61, radius: 1.7, driftX: 4, driftY: 5, phase: 5.5, cycles: 2),
    _SunMoteSpec(x: 0.18, y: 0.72, radius: 1.6, driftX: 5, driftY: 4, phase: 1.2, cycles: 1),
    _SunMoteSpec(x: 0.43, y: 0.75, radius: 1.8, driftX: 4, driftY: 5, phase: 2.9, cycles: 2),
    _SunMoteSpec(x: 0.68, y: 0.78, radius: 1.6, driftX: 5, driftY: 4, phase: 4.1, cycles: 1),
    _SunMoteSpec(x: 0.52, y: 0.45, radius: 1.7, driftX: 5, driftY: 4, phase: 5.1, cycles: 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintGladeSkyAndSunbeams(canvas, size, theta, scale);
    _paintCanopyBoughs(canvas, size, theta, scale, compact);
    _paintValleyAndWaterfall(canvas, size, t, theta, scale, compact);
    _paintMossyBankFernsAndMushrooms(canvas, size, theta, scale, compact);

    if (scale > 0.05) {
      if (!compact) {
        _paintDriftingLeaves(canvas, size, t, theta, scale);
      }
      _paintSunMotes(canvas, size, theta, scale, compact);
    }
  }

  void _paintGladeSkyAndSunbeams(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
  ) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFDDF3E6),
            Color(0xFFEDF8F1),
            Color(0xFFF7FCF9),
            Color(0xFFE3F4EA),
          ],
          stops: [0.0, 0.34, 0.68, 1.0],
        ).createShader(rect),
    );

    // 3 slanting sunlit golden canopy rays swaying gently (1 exact cycle)
    const beams = [
      (0.24, 0.09, 0.78, 0.0),
      (0.50, 0.11, 0.84, 2.1),
      (0.73, 0.08, 0.72, 4.2),
    ];

    for (final (originX, widthFrac, lenFrac, phase) in beams) {
      final sway = math.sin(theta + phase) * 0.028;
      final topX = size.width * (originX + sway * 0.4);
      final bottomX = size.width * (originX + 0.12 + sway);
      final topHalfW = size.width * widthFrac * 0.38;
      final bottomHalfW = size.width * widthFrac * 1.15;
      final bottomY = size.height * lenFrac;
      final pulse = 0.78 + 0.22 * math.sin(theta + phase);
      final alpha = (0.14 * pulse * scale).clamp(0.0, 0.22);

      final path = Path()
        ..moveTo(topX - topHalfW, 0)
        ..lineTo(topX + topHalfW, 0)
        ..lineTo(bottomX + bottomHalfW, bottomY)
        ..lineTo(bottomX - bottomHalfW, bottomY)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFFE599).withValues(alpha: alpha),
              const Color(0xFFFFF4CC).withValues(alpha: alpha * 0.42),
              Colors.transparent,
            ],
            stops: const [0.0, 0.50, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, size.width, bottomY)),
      );
    }
  }

  void _paintCanopyBoughs(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final sway = math.sin(theta) * 5.0;

    // Soft pastel upper canopy boughs framing top corners
    final backCanopy = Paint()
      ..color = const Color(0xFF9FD8B6).withValues(alpha: (0.42 * scale).clamp(0.0, 0.55));
    final frontCanopy = Paint()
      ..color = const Color(0xFF77BF96).withValues(alpha: (0.34 * scale).clamp(0.0, 0.46));

    final r = (size.shortestSide * (compact ? 0.14 : 0.18)).clamp(24.0, 130.0);
    // Left canopy clusters
    canvas.drawCircle(Offset(w * 0.04 + sway * 0.5, h * 0.04), r * 1.1, backCanopy);
    canvas.drawCircle(Offset(w * 0.16 + sway * 0.7, -h * 0.01), r * 0.85, frontCanopy);
    // Right canopy clusters
    canvas.drawCircle(Offset(w * 0.96 - sway * 0.5, h * 0.05), r * 1.05, backCanopy);
    canvas.drawCircle(Offset(w * 0.83 - sway * 0.7, -h * 0.02), r * 0.82, frontCanopy);
  }

  void _paintValleyAndWaterfall(
    Canvas canvas,
    Size size,
    double t,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final poolY = h * 0.84;

    // Distant misty emerald hills
    final farHills = Path()
      ..moveTo(0, poolY)
      ..lineTo(0, h * 0.73)
      ..quadraticBezierTo(w * 0.22, h * 0.64, w * 0.46, h * 0.74)
      ..quadraticBezierTo(w * 0.66, h * 0.66, w, h * 0.69)
      ..lineTo(w, poolY)
      ..close();
    canvas.drawPath(farHills, Paint()..color = const Color(0xFFC4E5D2));

    // Right mossy stone cliff supporting the jade waterfall
    final cliff = Path()
      ..moveTo(w * 0.66, poolY)
      ..lineTo(w * 0.72, h * 0.68)
      ..lineTo(w * 0.88, h * 0.66)
      ..lineTo(w, h * 0.69)
      ..lineTo(w, poolY)
      ..close();
    canvas.drawPath(cliff, Paint()..color = const Color(0xFF9ACFA9));

    // Sunlit cascading jade waterfall ribbon
    final wfLeft = w * 0.77;
    final wfWidth = (w * 0.068).clamp(16.0, 62.0);
    final wfTop = h * 0.672;
    final wfHeight = poolY - wfTop + 2;
    final wfRect = Rect.fromLTWH(wfLeft, wfTop, wfWidth, wfHeight);

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        wfRect,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE9FAF3),
            Color(0xFFB5E8D5),
            Color(0xFFDFF7EE),
          ],
          stops: [0.0, 0.55, 1.0],
        ).createShader(wfRect),
    );

    // Animated falling white-foam water streaks (exact 2-cycle vertical wrap)
    if (!compact) {
      for (var i = 0; i < 4; i++) {
        final sx = wfLeft + wfWidth * (0.20 + i * 0.20);
        final progress = (t * 2.0 + i * 0.25) % 1.0;
        final sy = wfTop + wfHeight * progress;
        final segLen = (wfHeight * 0.24).clamp(8.0, 26.0);
        final alpha = math.sin(progress * math.pi).clamp(0.0, 1.0) * 0.68 * scale;
        canvas.drawLine(
          Offset(sx, sy),
          Offset(sx, (sy + segLen).clamp(wfTop, poolY)),
          Paint()
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 0.80)),
        );
      }

      // Soft mist bloom at waterfall base
      final plunge = Offset(wfLeft + wfWidth * 0.5, poolY);
      canvas.drawCircle(
        plunge,
        wfWidth * 1.15,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: (0.62 * scale).clamp(0.0, 0.78)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: plunge, radius: wfWidth * 1.15)),
      );
    }

    // Calm emerald reflection pool across bottom 16%
    final poolRect = Rect.fromLTWH(0, poolY, w, h - poolY);
    canvas.drawRect(
      poolRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFC6E8D8),
            Color(0xFFAEDCC7),
            Color(0xFFD1EEE0),
          ],
          stops: [0.0, 0.50, 1.0],
        ).createShader(poolRect),
    );

    // Subtle horizontal water ripples radiating from the waterfall
    final rippleCount = compact ? 3 : 6;
    for (var i = 0; i < rippleCount; i++) {
      final frac = (i + 0.5) / rippleCount;
      final ry = poolY + (h - poolY) * frac;
      final sway = math.sin(theta + i * 0.9) * 6.0;
      final cx = w * (0.76 - frac * 0.14);
      final halfW = (w * (0.09 + frac * 0.06)).clamp(14.0, 96.0);
      canvas.drawLine(
        Offset(cx - halfW + sway, ry),
        Offset(cx + halfW + sway, ry),
        Paint()
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: ((0.46 - frac * 0.24) * scale).clamp(0.06, 0.56)),
      );
    }
  }

  void _paintMossyBankFernsAndMushrooms(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;

    // Mossy left foreground bank framing the pool
    final leftBank = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.80)
      ..quadraticBezierTo(w * 0.18, h * 0.78, w * 0.36, h * 0.89)
      ..quadraticBezierTo(w * 0.46, h * 0.94, w * 0.54, h)
      ..close();
    canvas.drawPath(leftBank, Paint()..color = const Color(0xFF8EC9A5));

    if (!compact) {
      // 2 graceful arching fern fronds rising from the mossy left bank
      final fernLen = (size.shortestSide * 0.16).clamp(36.0, 118.0);
      _drawFernFrond(
        canvas,
        Offset(w * 0.05, h * 0.85),
        fernLen,
        0.38 + math.sin(theta) * 0.025,
        scale,
      );
      _drawFernFrond(
        canvas,
        Offset(w * 0.12, h * 0.89),
        fernLen * 0.82,
        0.64 + math.cos(theta) * 0.025,
        scale,
      );

      // 3 properly upright woodland mushrooms perched on the mossy bank
      const mushrooms = [
        (0.20, 0.875, 11.0),
        (0.245, 0.892, 8.0),
        (0.285, 0.908, 9.5),
      ];
      for (final (mx, my, r) in mushrooms) {
        final cx = w * mx;
        final cy = h * my;

        // Cream mushroom stem
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(cx, cy + r * 0.28), width: r * 0.42, height: r * 0.92),
            Radius.circular(r * 0.18),
          ),
          Paint()..color = const Color(0xFFFAF6E8).withValues(alpha: 0.92),
        );

        // Upright upper dome cap (math.pi sweep from math.pi draws the TOP dome!)
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, cy), width: r * 1.7, height: r * 1.15),
          math.pi,
          math.pi,
          true,
          Paint()..color = Color.lerp(accentColor, const Color(0xFFD4882A), 0.35)!.withValues(alpha: 0.82),
        );

        // Subtle pale cap speckles
        final speckPaint = Paint()..color = const Color(0xFFFFF7DC).withValues(alpha: 0.78);
        canvas.drawCircle(Offset(cx - r * 0.28, cy - r * 0.24), r * 0.11, speckPaint);
        canvas.drawCircle(Offset(cx + r * 0.22, cy - r * 0.30), r * 0.09, speckPaint);
      }
    }
  }

  void _drawFernFrond(
    Canvas canvas,
    Offset base,
    double len,
    double angle,
    double scale,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final frondColor = primaryColor.withValues(alpha: (0.42 * scale).clamp(0.0, 0.56));
    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = frondColor;

    final stem = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.18, -len * 0.54, len * 0.08, -len);
    canvas.drawPath(stem, stemPaint);

    final leafletPaint = Paint()..color = frondColor;
    for (var i = 1; i <= 6; i++) {
      final frac = i / 6.8;
      final ly = -len * frac;
      final lx = len * 0.12 * math.sin(frac * math.pi);
      final w = len * (0.14 - frac * 0.07);
      final h = len * 0.042;
      canvas.drawOval(Rect.fromCenter(center: Offset(lx - w * 0.65, ly), width: w, height: h), leafletPaint);
      canvas.drawOval(Rect.fromCenter(center: Offset(lx + w * 0.65, ly - 1.5), width: w, height: h), leafletPaint);
    }

    canvas.restore();
  }

  void _paintDriftingLeaves(
    Canvas canvas,
    Size size,
    double t,
    double theta,
    double scale,
  ) {
    for (final l in _leaves) {
      final yFrac = (l.startY + t) % 1.0;
      final edgeFade = math.sin(yFrac * math.pi).clamp(0.0, 1.0);
      final alpha = (0.50 * edgeFade * scale).clamp(0.0, 0.64);
      if (alpha < 0.01) continue;

      final cx = size.width * l.x + math.sin(theta * 2.0 + l.phase) * l.swayAmp;
      final cy = size.height * yFrac;
      final rot = l.baseAngle + math.sin(theta + l.phase) * 0.6;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);

      final path = Path()
        ..moveTo(0, -l.size)
        ..quadraticBezierTo(l.size * 0.72, -l.size * 0.20, 0, l.size)
        ..quadraticBezierTo(-l.size * 0.72, -l.size * 0.20, 0, -l.size)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = (l.brightJade ? const Color(0xFF45B97C) : const Color(0xFF288E5B))
              .withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  void _paintSunMotes(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _motes.take(6) : _motes;
    for (final m in list) {
      final cx = size.width * m.x + math.sin(theta + m.phase) * m.driftX;
      final cy = size.height * m.y + math.cos(theta + m.phase) * m.driftY;
      final pulse = 0.40 + 0.60 * (0.5 + 0.5 * math.sin(theta * m.cycles + m.phase));
      final alpha = (0.52 * pulse * scale).clamp(0.0, 0.72);

      canvas.drawCircle(
        Offset(cx, cy),
        m.radius * 2.4,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFF2C85B).withValues(alpha: alpha * 0.45),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: m.radius * 2.4)),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        m.radius,
        Paint()..color = const Color(0xFFE5B44C).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmeraldForestPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
