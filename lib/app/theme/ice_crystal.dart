import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/ice_crystal_flagship.dart';
import 'theme.dart';

// ============================================================================
// ICE CRYSTAL THEME BUILDER — SUBGLACIAL ICE CAVERN & FROST-CRYSTAL VAULT
// ============================================================================

AppTheme buildIceCrystalTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.rajdhaniTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Glacial Frost-Cyan (~12.7:1 on onPrimary, ~11.4:1 on surface, ~9.3:1 on surfaceVariant)
  // + Prismatic Ice-Periwinkle (~12.3:1 on onAccent, ~11.1:1 on surface, ~9.0:1 on surfaceVariant).
  const primary = Color(0xFF4EE8FF);
  const primaryVariant = Color(0xFF21C9EB);
  const onPrimary = Color(0xFF041522);
  const accent = Color(0xFFB8D4FF);
  const onAccent = Color(0xFF071426);

  const background = Color(0xFF06101E);
  const surface = Color(0xFF0D1E34);
  const surfaceVariant = Color(0xFF162E4D);
  const textPrimary = Color(0xFFEDF8FF);
  const textSecondary = Color(0xFFA9CBE8);

  return AppTheme(
    type: ThemeType.iceCrystal,
    isDark: true,

    // Primary: glacial frost-cyan
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: prismatic ice-periwinkle
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: subglacial sapphire-navy ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: crystalline frost-white & glacier mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF5B7D9C),

    // UI colors
    divider: const Color(0xFF2A4D75),
    toolbarColor: surface,
    error: const Color(0xFFFF8598),
    success: const Color(0xFF5EF2C2),
    warning: const Color(0xFFFFD166),

    // Grid colors
    gridLine: const Color(0xFF213F63),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF081426),
    selectionOutline: primary,
    selectionFill: const Color(0x334EE8FF),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Rajdhani crystalline headings + Inter crisp UI body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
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
    geometry: AppThemeGeometry.iceCrystal,
    flagship: buildIceCrystalFlagshipConfig(),
  );
}

// ============================================================================
// ICE CRYSTAL BACKGROUND — STATELESS ZERO-BLUR SUBGLACIAL ICE CAVERN CANVAS
// ============================================================================

class IceCrystalBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const IceCrystalBackground({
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
      duration: ThemeType.iceCrystal.animationDuration,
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
        painter: _IceCrystalPainter(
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

class _FloatingPrismSpec {
  final double x;
  final double y;
  final double size;
  final double driftX;
  final double driftY;
  final double baseAngle;
  final double phase;

  const _FloatingPrismSpec({
    required this.x,
    required this.y,
    required this.size,
    required this.driftX,
    required this.driftY,
    required this.baseAngle,
    required this.phase,
  });
}

class _FrostGlintSpec {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final int cycles;
  final bool isCyan;

  const _FrostGlintSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.cycles,
    required this.isCyan,
  });
}

class _IceCrystalPainter extends CustomPainter {
  final Animation<double> animation;
  final double intensity;
  final Color primaryColor;
  final Color accentColor;

  const _IceCrystalPainter({
    required this.animation,
    required this.intensity,
    required this.primaryColor,
    required this.accentColor,
  }) : super(repaint: animation);

  static const _tau = math.pi * 2.0;

  // 6 gently hovering faceted diamond ice prisms
  static const _prisms = <_FloatingPrismSpec>[
    _FloatingPrismSpec(x: 0.22, y: 0.34, size: 11.0, driftX: 7, driftY: 9, baseAngle: 0.3, phase: 0.4),
    _FloatingPrismSpec(x: 0.37, y: 0.24, size: 8.0, driftX: 6, driftY: 7, baseAngle: -0.4, phase: 1.8),
    _FloatingPrismSpec(x: 0.64, y: 0.30, size: 10.0, driftX: 7, driftY: 8, baseAngle: 0.5, phase: 3.1),
    _FloatingPrismSpec(x: 0.78, y: 0.44, size: 9.5, driftX: 6, driftY: 9, baseAngle: -0.25, phase: 4.4),
    _FloatingPrismSpec(x: 0.31, y: 0.62, size: 7.5, driftX: 5, driftY: 7, baseAngle: 0.6, phase: 2.5),
    _FloatingPrismSpec(x: 0.70, y: 0.64, size: 8.5, driftX: 6, driftY: 7, baseAngle: -0.5, phase: 5.5),
  ];

  // 16 softly pulsing crystalline frost-dust glints
  static const _glints = <_FrostGlintSpec>[
    _FrostGlintSpec(x: 0.10, y: 0.24, radius: 2.1, phase: 0.3, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.18, y: 0.48, radius: 1.7, phase: 1.4, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.27, y: 0.18, radius: 2.3, phase: 2.5, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.34, y: 0.42, radius: 1.6, phase: 3.6, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.42, y: 0.14, radius: 2.0, phase: 4.8, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.48, y: 0.36, radius: 1.8, phase: 0.9, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.55, y: 0.22, radius: 2.4, phase: 2.0, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.61, y: 0.48, radius: 1.6, phase: 3.2, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.68, y: 0.16, radius: 2.1, phase: 4.3, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.75, y: 0.38, radius: 1.8, phase: 5.4, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.83, y: 0.24, radius: 2.2, phase: 1.1, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.90, y: 0.50, radius: 1.7, phase: 2.8, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.20, y: 0.72, radius: 1.9, phase: 4.0, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.46, y: 0.68, radius: 1.6, phase: 5.1, cycles: 2, isCyan: false),
    _FrostGlintSpec(x: 0.63, y: 0.74, radius: 2.0, phase: 0.6, cycles: 1, isCyan: true),
    _FrostGlintSpec(x: 0.84, y: 0.70, radius: 1.8, phase: 3.4, cycles: 2, isCyan: false),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    final theta = t * _tau;
    final scale = intensity.clamp(0.0, 2.0);
    final compact = size.shortestSide < 180;

    _paintIceVaultAndSkylight(canvas, size, theta, scale);
    _paintHangingStalactites(canvas, size, scale, compact);
    _paintFrozenMirrorFloor(canvas, size, theta, scale, compact);
    _paintIceCrystalClusters(canvas, size, theta, scale, compact);

    if (scale > 0.05) {
      if (!compact) {
        _paintFloatingPrisms(canvas, size, theta, scale);
      }
      _paintFrostGlints(canvas, size, theta, scale, compact);
    }

    _paintCavernVignette(canvas, size);
  }

  void _paintIceVaultAndSkylight(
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
            Color(0xFF0E2542),
            Color(0xFF08172B),
            Color(0xFF050F1E),
            Color(0xFF030812),
          ],
          stops: [0.0, 0.36, 0.74, 1.0],
        ).createShader(rect),
    );

    // Glacial skylight crevasse light beams slanting down into the vault
    const beams = [
      (0.38, 0.10, 0.82, 0.0, true),
      (0.60, 0.09, 0.76, 2.4, false),
    ];
    for (final (originX, widthFrac, lenFrac, phase, isCyan) in beams) {
      final sway = math.sin(theta + phase) * 0.024;
      final topX = size.width * (originX + sway * 0.4);
      final bottomX = size.width * (originX + 0.09 + sway);
      final topHalfW = size.width * widthFrac * 0.36;
      final bottomHalfW = size.width * widthFrac * 1.15;
      final bottomY = size.height * lenFrac;
      final pulse = 0.78 + 0.22 * math.sin(theta + phase);
      final color = isCyan ? primaryColor : accentColor;
      final alpha = (0.075 * pulse * scale).clamp(0.0, 0.13);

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
              color.withValues(alpha: alpha),
              color.withValues(alpha: alpha * 0.36),
              Colors.transparent,
            ],
            stops: const [0.0, 0.50, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, size.width, bottomY)),
      );
    }
  }

  void _paintHangingStalactites(
    Canvas canvas,
    Size size,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    const icicles = [
      (0.04, 0.030, 0.17),
      (0.09, 0.022, 0.11),
      (0.15, 0.026, 0.14),
      (0.84, 0.024, 0.13),
      (0.90, 0.028, 0.16),
      (0.96, 0.032, 0.19),
    ];
    final list = compact ? icicles.take(2) : icicles;

    for (final (xFrac, wFrac, hFrac) in list) {
      final cx = w * xFrac;
      final halfW = (w * wFrac * 0.5).clamp(5.0, 22.0);
      final len = (h * hFrac).clamp(16.0, 125.0);

      final leftFacet = Path()
        ..moveTo(cx - halfW, 0)
        ..lineTo(cx, 0)
        ..lineTo(cx, len)
        ..close();
      final rightFacet = Path()
        ..moveTo(cx, 0)
        ..lineTo(cx + halfW, 0)
        ..lineTo(cx, len)
        ..close();

      canvas.drawPath(
        leftFacet,
        Paint()..color = const Color(0xFF153458).withValues(alpha: (0.72 * scale).clamp(0.0, 0.85)),
      );
      canvas.drawPath(
        rightFacet,
        Paint()..color = const Color(0xFF255482).withValues(alpha: (0.64 * scale).clamp(0.0, 0.78)),
      );
      canvas.drawLine(
        Offset(cx, 0),
        Offset(cx, len),
        Paint()
          ..strokeWidth = 0.85
          ..color = primaryColor.withValues(alpha: (0.38 * scale).clamp(0.0, 0.52)),
      );
    }
  }

  void _paintFrozenMirrorFloor(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final floorY = h * 0.85;
    final floorRect = Rect.fromLTWH(0, floorY, w, h - floorY);

    canvas.drawRect(
      floorRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0C213B),
            Color(0xFF071528),
            Color(0xFF040B16),
          ],
          stops: [0.0, 0.50, 1.0],
        ).createShader(floorRect),
    );

    // Subtle crystalline ice horizon sheen
    canvas.drawLine(
      Offset(0, floorY),
      Offset(w, floorY),
      Paint()
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.28 * scale).clamp(0.0, 0.42)),
            const Color(0xFFEDF8FF).withValues(alpha: (0.36 * scale).clamp(0.0, 0.48)),
            accentColor.withValues(alpha: (0.24 * scale).clamp(0.0, 0.36)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.25, 0.50, 0.75, 1.0],
        ).createShader(Rect.fromLTWH(0, floorY - 1, w, 2)),
    );

    // Delicate subsurface frost reflections on the frozen floor
    final count = compact ? 3 : 6;
    for (var i = 0; i < count; i++) {
      final frac = (i + 0.5) / count;
      final ry = floorY + (h - floorY) * frac;
      final sway = math.sin(theta + i * 0.9) * 5.0;
      final cx = w * (0.50 + (i.isEven ? -0.10 : 0.10));
      final halfW = (w * (0.14 - frac * 0.04)).clamp(16.0, 110.0);
      canvas.drawLine(
        Offset(cx - halfW + sway, ry),
        Offset(cx + halfW + sway, ry),
        Paint()
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round
          ..color = primaryColor.withValues(alpha: ((0.18 - frac * 0.10) * scale).clamp(0.02, 0.24)),
      );
    }
  }

  void _paintIceCrystalClusters(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final w = size.width;
    final h = size.height;
    final unit = (size.shortestSide * (compact ? 0.14 : 0.18)).clamp(22.0, 128.0);
    final pulse = 0.86 + 0.14 * math.sin(theta);

    _drawIceCluster(canvas, Offset(w * 0.11, h * 0.91), unit, pulse * scale, mirror: false);
    _drawIceCluster(canvas, Offset(w * 0.89, h * 0.92), unit * 0.92, pulse * scale, mirror: true);
  }

  void _drawIceCluster(
    Canvas canvas,
    Offset base,
    double unit,
    double alphaMul, {
    required bool mirror,
  }) {
    final dir = mirror ? -1.0 : 1.0;

    // Soft zero-blur cyan crystal core aura
    canvas.drawCircle(
      Offset(base.dx, base.dy - unit * 0.4),
      unit * 1.15,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: (0.14 * alphaMul).clamp(0.0, 0.22)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(base.dx, base.dy - unit * 0.4), radius: unit * 1.15)),
    );

    _drawIceSpire(
      canvas,
      Offset(base.dx - dir * unit * 0.34, base.dy),
      width: unit * 0.30,
      height: unit * 0.92,
      angle: -dir * 0.28,
      alphaMul: alphaMul * 0.80,
    );
    _drawIceSpire(
      canvas,
      base,
      width: unit * 0.38,
      height: unit * 1.32,
      angle: dir * 0.08,
      alphaMul: alphaMul,
    );
    _drawIceSpire(
      canvas,
      Offset(base.dx + dir * unit * 0.34, base.dy + 4),
      width: unit * 0.28,
      height: unit * 0.78,
      angle: dir * 0.34,
      alphaMul: alphaMul * 0.86,
    );
  }

  void _drawIceSpire(
    Canvas canvas,
    Offset base, {
    required double width,
    required double height,
    required double angle,
    required double alphaMul,
  }) {
    final a = alphaMul.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final halfW = width * 0.5;
    final shoulderY = -height * 0.74;

    // Shaded deep sapphire facet
    final leftFacet = Path()
      ..moveTo(0, -height)
      ..lineTo(-halfW, shoulderY)
      ..lineTo(-halfW * 0.84, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      leftFacet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor.withValues(alpha: 0.48 * a),
            const Color(0xFF1A4B7A).withValues(alpha: 0.64 * a),
            const Color(0xFF0D2744).withValues(alpha: 0.78 * a),
          ],
        ).createShader(Rect.fromLTWH(-halfW, -height, width, height)),
    );

    // Refracting sunlit cyan-white facet
    final rightFacet = Path()
      ..moveTo(0, -height)
      ..lineTo(halfW, shoulderY)
      ..lineTo(halfW * 0.84, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(
      rightFacet,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFEDF8FF).withValues(alpha: 0.62 * a),
            primaryColor.withValues(alpha: 0.34 * a),
            const Color(0xFF163D66).withValues(alpha: 0.62 * a),
          ],
        ).createShader(Rect.fromLTWH(-halfW, -height, width, height)),
    );

    // Crisp rim & bright specular ridge line
    final outline = Path()
      ..moveTo(0, -height)
      ..lineTo(halfW, shoulderY)
      ..lineTo(halfW * 0.84, 0)
      ..lineTo(-halfW * 0.84, 0)
      ..lineTo(-halfW, shoulderY)
      ..close();
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95
        ..color = primaryColor.withValues(alpha: 0.56 * a),
    );
    canvas.drawLine(
      Offset(0, -height),
      Offset.zero,
      Paint()
        ..strokeWidth = 1.0
        ..color = const Color(0xFFEDF8FF).withValues(alpha: 0.68 * a),
    );

    canvas.restore();
  }

  void _paintFloatingPrisms(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
  ) {
    for (final p in _prisms) {
      final cx = size.width * p.x + math.sin(theta + p.phase) * p.driftX;
      final cy = size.height * p.y + math.cos(theta + p.phase) * p.driftY;
      final rot = p.baseAngle + math.sin(theta + p.phase) * 0.22;
      final pulse = 0.72 + 0.28 * math.sin(theta * 2.0 + p.phase);
      final alpha = (0.42 * pulse * scale).clamp(0.0, 0.58);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);

      final diamond = Path()
        ..moveTo(0, -p.size)
        ..lineTo(p.size * 0.62, 0)
        ..lineTo(0, p.size)
        ..lineTo(-p.size * 0.62, 0)
        ..close();

      canvas.drawPath(diamond, Paint()..color = primaryColor.withValues(alpha: alpha * 0.35));
      canvas.drawPath(
        diamond,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..color = accentColor.withValues(alpha: alpha),
      );
      canvas.drawLine(
        Offset(0, -p.size),
        Offset(0, p.size),
        Paint()
          ..strokeWidth = 0.7
          ..color = const Color(0xFFEDF8FF).withValues(alpha: alpha * 0.75),
      );
      canvas.restore();
    }
  }

  void _paintFrostGlints(
    Canvas canvas,
    Size size,
    double theta,
    double scale,
    bool compact,
  ) {
    final list = compact ? _glints.take(7) : _glints;
    for (final g in list) {
      final cx = size.width * g.x;
      final cy = size.height * g.y;
      final pulse = 0.38 + 0.62 * (0.5 + 0.5 * math.sin(theta * g.cycles + g.phase));
      final color = g.isCyan ? primaryColor : accentColor;
      final alpha = (0.58 * pulse * scale).clamp(0.0, 0.80);
      final r = g.radius * (0.85 + 0.25 * pulse);

      final star = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * 0.34, cy - r * 0.34)
        ..lineTo(cx + r, cy)
        ..lineTo(cx + r * 0.34, cy + r * 0.34)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * 0.34, cy + r * 0.34)
        ..lineTo(cx - r, cy)
        ..lineTo(cx - r * 0.34, cy - r * 0.34)
        ..close();
      canvas.drawPath(star, Paint()..color = color.withValues(alpha: alpha));
    }
  }

  void _paintCavernVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, -0.05),
          radius: 1.06,
          colors: [
            Colors.transparent,
            const Color(0xFF020710).withValues(alpha: 0.44),
          ],
          stops: const [0.58, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _IceCrystalPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor;
}
