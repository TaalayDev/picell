import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/arctic_aurora_flagship.dart';
import 'theme.dart';

// ============================================================================
// ARCTIC AURORA THEME BUILDER — NORDIC GLACIER FJORD & BOREALIS RIBBONS
// ============================================================================

AppTheme buildArcticAuroraTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.soraTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Deep Borealis Spruce-Emerald (~6.1:1 on onPrimary/surface, ~5.5:1 on surfaceVariant)
  // + Polar Fjord Sapphire (~6.9:1 on onAccent/surface, ~6.2:1 on surfaceVariant).
  const primary = Color(0xFF066E59);
  const primaryVariant = Color(0xFF045444);
  const accent = Color(0xFF0D5E8C);
  const background = Color(0xFFF1FAF9);
  const surface = Color(0xFFFAFEFD);
  const surfaceVariant = Color(0xFFE3F3F5);
  const textPrimary = Color(0xFF072A3D);
  const textSecondary = Color(0xFF2B576E);

  return AppTheme(
    type: ThemeType.arcticAurora,
    isDark: false,

    // Primary: deep borealis spruce-emerald
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: surface,

    // Accent: polar fjord sapphire
    accentColor: accent,
    onAccent: surface,

    // Backgrounds: pristine glacial snow ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep polar fjord navy & glacier slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF6C93A6),

    // UI colors
    divider: const Color(0xFFBDDFE6),
    toolbarColor: surfaceVariant,
    error: const Color(0xFFC02A3A),
    success: primary,
    warning: const Color(0xFF945608),

    // Grid colors
    gridLine: const Color(0xFFD2EAF0),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2B066E59),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Sora Nordic geometric headings + Inter crisp UI body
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
        letterSpacing: 0.2,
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
    geometry: AppThemeGeometry.arcticAurora,
    flagship: buildArcticAuroraFlagshipConfig(),
  );
}

// ============================================================================
// ARCTIC AURORA BACKGROUND — STATELESS ZERO-BLUR POLAR FJORD & BOREALIS CANVAS
// ============================================================================

class ArcticAuroraBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const ArcticAuroraBackground({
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
      duration: ThemeType.arcticAurora.animationDuration,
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
        painter: _ArcticAuroraPainter(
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

class _DiamondDustSpec {
  final double x;
  final double y;
  final double radius;
  final double driftX;
  final double driftY;
  final double phase;
  final int cycles;
  final int tint; // 0 = emerald, 1 = cyan, 2 = violet

  const _DiamondDustSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.driftX,
    required this.driftY,
    required this.phase,
    required this.cycles,
    required this.tint,
  });
}

class _ArcticAuroraPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _ArcticAuroraPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;
  static const _auroraMint = Color(0xFF1CD4A3);
  static const _polarCyan = Color(0xFF2CC4EC);
  static const _frostViolet = Color(0xFF8B7DF0);

  // 16 calm drifting diamond-dust ice crystals
  static const _crystals = <_DiamondDustSpec>[
    _DiamondDustSpec(x: 0.08, y: 0.16, radius: 2.2, driftX: 5, driftY: 4, phase: 0.3, cycles: 1, tint: 0),
    _DiamondDustSpec(x: 0.15, y: 0.34, radius: 1.8, driftX: 4, driftY: 5, phase: 1.4, cycles: 2, tint: 1),
    _DiamondDustSpec(x: 0.23, y: 0.22, radius: 2.4, driftX: 6, driftY: 4, phase: 2.5, cycles: 1, tint: 2),
    _DiamondDustSpec(x: 0.31, y: 0.48, radius: 1.7, driftX: 5, driftY: 5, phase: 3.6, cycles: 2, tint: 0),
    _DiamondDustSpec(x: 0.39, y: 0.14, radius: 2.1, driftX: 4, driftY: 4, phase: 4.8, cycles: 1, tint: 1),
    _DiamondDustSpec(x: 0.46, y: 0.39, radius: 1.9, driftX: 6, driftY: 5, phase: 0.9, cycles: 2, tint: 0),
    _DiamondDustSpec(x: 0.54, y: 0.25, radius: 2.3, driftX: 5, driftY: 4, phase: 2.0, cycles: 1, tint: 1),
    _DiamondDustSpec(x: 0.62, y: 0.44, radius: 1.6, driftX: 4, driftY: 5, phase: 3.1, cycles: 2, tint: 2),
    _DiamondDustSpec(x: 0.69, y: 0.18, radius: 2.2, driftX: 5, driftY: 4, phase: 4.3, cycles: 1, tint: 0),
    _DiamondDustSpec(x: 0.77, y: 0.36, radius: 1.9, driftX: 6, driftY: 5, phase: 5.4, cycles: 2, tint: 1),
    _DiamondDustSpec(x: 0.85, y: 0.21, radius: 2.4, driftX: 5, driftY: 4, phase: 1.1, cycles: 1, tint: 2),
    _DiamondDustSpec(x: 0.91, y: 0.47, radius: 1.8, driftX: 4, driftY: 5, phase: 2.8, cycles: 2, tint: 0),
    _DiamondDustSpec(x: 0.19, y: 0.62, radius: 1.6, driftX: 5, driftY: 4, phase: 4.0, cycles: 1, tint: 1),
    _DiamondDustSpec(x: 0.49, y: 0.58, radius: 1.7, driftX: 5, driftY: 4, phase: 5.1, cycles: 2, tint: 0),
    _DiamondDustSpec(x: 0.72, y: 0.60, radius: 1.8, driftX: 4, driftY: 5, phase: 0.6, cycles: 1, tint: 1),
    _DiamondDustSpec(x: 0.88, y: 0.64, radius: 1.6, driftX: 5, driftY: 4, phase: 3.4, cycles: 2, tint: 2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintPolarSky(canvas, size, scale);
    _paintAuroraCurtains(canvas, size, theta, scale, compact);
    _paintGlacierMountains(canvas, size, compact);
    _paintPolarFjordAndFloes(canvas, size, theta, scale, compact);
    if (scale > 0.05) {
      _paintDiamondDust(canvas, size, theta, scale, compact);
    }
  }

  void _paintPolarSky(Canvas canvas, Size size, double scale) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFDDF3F7),
          Color(0xFFECF9F8),
          Color(0xFFF5FCFC),
          Color(0xFFE6F4F9),
        ],
        stops: [0.0, 0.34, 0.70, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Subtle sunlit polar horizon glow
    final horizonCenter = Offset(size.width * 0.52, size.height * 0.68);
    final glowR = size.longestSide * 0.48;
    canvas.drawCircle(
      horizonCenter,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: (0.48 * scale).clamp(0.0, 0.65)),
            _auroraMint.withValues(alpha: (0.06 * scale).clamp(0.0, 0.10)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: horizonCenter, radius: glowR)),
    );
  }

  void _paintAuroraCurtains(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    const ribbons = [
      (0.24, 0.19, 0.055, 0.0, _auroraMint, _polarCyan, 0.20),
      (0.35, 0.21, 0.062, 2.1, _polarCyan, _frostViolet, 0.16),
      (0.45, 0.16, 0.048, 4.2, _auroraMint, _polarCyan, 0.13),
    ];

    final w = size.width;
    final h = size.height;
    const steps = 24;

    for (final (baseYFrac, curtainHFrac, ampFrac, phase, bottomColor, topColor, baseAlpha) in ribbons) {
      final baseY = h * baseYFrac;
      final curtainH = h * curtainHFrac;
      final amp = h * ampFrac;
      final pulse = 0.80 + 0.20 * math.sin(theta + phase);
      final alpha = (baseAlpha * pulse * scale).clamp(0.0, 0.28);

      final foldPoints = <Offset>[];
      for (var i = 0; i <= steps; i++) {
        final frac = i / steps;
        final x = w * frac;
        final y = baseY +
            math.sin(frac * _tau * 1.0 + theta + phase) * amp +
            math.cos(frac * _tau * 2.0 - theta + phase) * (amp * 0.32);
        foldPoints.add(Offset(x, y));
      }

      final path = Path()..moveTo(foldPoints.first.dx, foldPoints.first.dy);
      for (var i = 1; i < foldPoints.length; i++) {
        path.lineTo(foldPoints[i].dx, foldPoints[i].dy);
      }
      for (var i = foldPoints.length - 1; i >= 0; i--) {
        path.lineTo(foldPoints[i].dx, foldPoints[i].dy - curtainH);
      }
      path.close();

      final bounds = Rect.fromLTWH(0, (baseY - curtainH - amp).clamp(0, h), w, curtainH + amp * 2.4);
      final curtainPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            bottomColor.withValues(alpha: alpha),
            topColor.withValues(alpha: alpha * 0.55),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(bounds);
      canvas.drawPath(path, curtainPaint);

      // Luminous lower ribbon edge highlight
      final edgePath = Path()..moveTo(foldPoints.first.dx, foldPoints.first.dy);
      for (var i = 1; i < foldPoints.length; i++) {
        edgePath.lineTo(foldPoints[i].dx, foldPoints[i].dy);
      }
      canvas.drawPath(
        edgePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = bottomColor.withValues(alpha: (alpha * 1.15).clamp(0.0, 0.34)),
      );

      // Delicate vertical aurora curtain striations
      if (!compact) {
        for (var i = 2; i < foldPoints.length - 1; i += 3) {
          final p = foldPoints[i];
          final rayH = curtainH * (0.58 + 0.25 * math.sin(theta + i * 0.9 + phase));
          final rayPaint = Paint()
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                bottomColor.withValues(alpha: alpha * 0.72),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(p.dx - 2, p.dy - rayH, 4, rayH));
          canvas.drawLine(p, Offset(p.dx, p.dy - rayH), rayPaint);
        }
      }
    }
  }

  void _paintGlacierMountains(Canvas canvas, Size size, bool compact) {
    final w = size.width;
    final h = size.height;
    final fjordY = h * 0.77;

    // Far sunlit glacier range
    final farRange = Path()
      ..moveTo(0, fjordY)
      ..lineTo(0, h * 0.65)
      ..lineTo(w * 0.14, h * 0.57)
      ..lineTo(w * 0.28, h * 0.66)
      ..lineTo(w * 0.44, h * 0.56)
      ..lineTo(w * 0.59, h * 0.67)
      ..lineTo(w * 0.76, h * 0.55)
      ..lineTo(w * 0.90, h * 0.64)
      ..lineTo(w, h * 0.60)
      ..lineTo(w, fjordY)
      ..close();
    canvas.drawPath(farRange, Paint()..color = const Color(0xFFC5E3EC));

    // Sunlit snow facets on far peaks
    if (!compact) {
      final facetPaint = Paint()..color = const Color(0xFFF6FDFE).withValues(alpha: 0.78);
      for (final (px, py, rx, ry) in const [
        (0.14, 0.57, 0.23, 0.65),
        (0.44, 0.56, 0.53, 0.66),
        (0.76, 0.55, 0.85, 0.64),
      ]) {
        final facet = Path()
          ..moveTo(w * px, h * py)
          ..lineTo(w * rx, h * ry)
          ..lineTo(w * (px + 0.025), h * (py + 0.10))
          ..close();
        canvas.drawPath(facet, facetPaint);
      }
    }

    // Mid-plane frosted fjord walls flanking the center inlet
    final leftCliff = Path()
      ..moveTo(0, fjordY)
      ..lineTo(0, h * 0.67)
      ..lineTo(w * 0.12, h * 0.63)
      ..lineTo(w * 0.26, h * 0.71)
      ..lineTo(w * 0.36, fjordY)
      ..close();
    canvas.drawPath(leftCliff, Paint()..color = const Color(0xFFAFD6E3));

    final rightCliff = Path()
      ..moveTo(w, fjordY)
      ..lineTo(w, h * 0.66)
      ..lineTo(w * 0.86, h * 0.62)
      ..lineTo(w * 0.72, h * 0.71)
      ..lineTo(w * 0.62, fjordY)
      ..close();
    canvas.drawPath(rightCliff, Paint()..color = const Color(0xFFAFD6E3));

    // Bright sunlit snow bevels on foreground cliffs
    final leftSnow = Path()
      ..moveTo(w * 0.12, h * 0.63)
      ..lineTo(w * 0.26, h * 0.71)
      ..lineTo(w * 0.16, h * 0.73)
      ..close();
    canvas.drawPath(leftSnow, Paint()..color = const Color(0xFFF2FBFC));

    final rightSnow = Path()
      ..moveTo(w * 0.86, h * 0.62)
      ..lineTo(w * 0.72, h * 0.71)
      ..lineTo(w * 0.83, h * 0.73)
      ..close();
    canvas.drawPath(rightSnow, Paint()..color = const Color(0xFFF2FBFC));
  }

  void _paintPolarFjordAndFloes(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final fjordY = h * 0.77;
    final fjordRect = Rect.fromLTWH(0, fjordY, w, h - fjordY);

    // Calm glacial fjord water
    canvas.drawRect(
      fjordRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFCDE9F0),
            Color(0xFFBCE1EC),
            Color(0xFFD9F1F6),
          ],
          stops: [0.0, 0.50, 1.0],
        ).createShader(fjordRect),
    );

    // Shimmering pastel aurora reflections on the fjord
    final rippleCount = compact ? 4 : 7;
    for (var i = 0; i < rippleCount; i++) {
      final frac = (i + 0.5) / rippleCount;
      final ry = fjordY + (h - fjordY) * frac;
      final sway = math.sin(theta + i * 0.9) * 8.0;
      final cx = w * (0.48 + (i.isEven ? -0.06 : 0.06));
      final halfW = (w * (0.14 - frac * 0.04)).clamp(16.0, 110.0);
      final color = i.isEven ? _auroraMint : _polarCyan;

      canvas.drawLine(
        Offset(cx - halfW + sway, ry),
        Offset(cx + halfW + sway, ry),
        Paint()
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: ((0.24 - frac * 0.12) * scale).clamp(0.04, 0.30)),
      );
    }

    // 2 sculpted floating sea-ice floes drifting gently (1 exact cycle)
    if (!compact) {
      const floes = [
        (0.24, 0.87, 0.085, 0.022, 0.0),
        (0.75, 0.91, 0.095, 0.024, 3.1),
      ];
      for (final (fx, fy, fw, fh, phase) in floes) {
        final drift = math.sin(theta + phase) * 5.0;
        final cx = w * fx + drift;
        final cy = h * fy;
        final halfW = (w * fw).clamp(24.0, 74.0);
        final halfH = (h * fh).clamp(6.0, 16.0);

        // Submerged glacier-teal bevel
        final bevel = Path()
          ..moveTo(cx - halfW, cy + halfH * 0.2)
          ..lineTo(cx - halfW * 0.72, cy + halfH * 1.15)
          ..lineTo(cx + halfW * 0.68, cy + halfH * 1.05)
          ..lineTo(cx + halfW, cy + halfH * 0.1)
          ..close();
        canvas.drawPath(bevel, Paint()..color = const Color(0xFF9ACBD9));

        // Crisp snow-white floe surface
        final top = Path()
          ..moveTo(cx - halfW, cy + halfH * 0.2)
          ..lineTo(cx - halfW * 0.52, cy - halfH * 0.85)
          ..lineTo(cx + halfW * 0.44, cy - halfH * 0.75)
          ..lineTo(cx + halfW, cy + halfH * 0.1)
          ..lineTo(cx + halfW * 0.56, cy + halfH * 0.55)
          ..lineTo(cx - halfW * 0.62, cy + halfH * 0.62)
          ..close();
        canvas.drawPath(top, Paint()..color = const Color(0xFFFAFEFE));
      }
    }
  }

  void _paintDiamondDust(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _crystals.take(7) : _crystals;
    for (final c in list) {
      final cx = size.width * c.x + math.sin(theta + c.phase) * c.driftX;
      final cy = size.height * c.y + math.cos(theta + c.phase) * c.driftY;
      final pulse = 0.45 + 0.55 * (0.5 + 0.5 * math.sin(theta * c.cycles + c.phase));
      final color = switch (c.tint) {
        0 => primaryColor,
        1 => accentColor,
        _ => _frostViolet,
      };
      final alpha = (0.38 * pulse * scale).clamp(0.0, 0.58);
      final r = c.radius;

      final star = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * 0.35, cy - r * 0.35)
        ..lineTo(cx + r, cy)
        ..lineTo(cx + r * 0.35, cy + r * 0.35)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * 0.35, cy + r * 0.35)
        ..lineTo(cx - r, cy)
        ..lineTo(cx - r * 0.35, cy - r * 0.35)
        ..close();
      canvas.drawPath(star, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _ArcticAuroraPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
