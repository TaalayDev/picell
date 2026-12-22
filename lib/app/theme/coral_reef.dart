import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/coral_reef_flagship.dart';
import 'theme.dart';

// ============================================================================
// CORAL REEF THEME BUILDER — SUNLIT TROPICAL LAGOON & LIVING REEF
// ============================================================================

AppTheme buildCoralReefTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.quicksandTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.openSansTextTheme);

  // Deep Reef Coral (~5.3:1 with pearl white & surface) + Tropical Lagoon Teal (~5.6:1).
  const primary = Color(0xFFBD3B23);
  const primaryVariant = Color(0xFF992C18);
  const accent = Color(0xFF0E6F78);
  const background = Color(0xFFEBF9FA);
  const surface = Color(0xFFF4FDFD);
  const surfaceVariant = Color(0xFFDDF3F5);
  const textPrimary = Color(0xFF0B3A42);
  const textSecondary = Color(0xFF255D66);

  return AppTheme(
    type: ThemeType.coralReef,
    isDark: false,

    // Primary: deep reef vermilion coral
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFFFFF9F6),

    // Accent: deep tropical lagoon teal
    accentColor: accent,
    onAccent: const Color(0xFFF4FDFD),

    // Backgrounds: sunlit lagoon shallows ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep abyssal reef teal
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF68949B),

    // UI colors
    divider: const Color(0xFFB2DCE1),
    toolbarColor: surface,
    error: const Color(0xFFC62828),
    success: const Color(0xFF237A57),
    warning: const Color(0xFF9E6200),

    // Grid colors
    gridLine: const Color(0xFFC4E6EA),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x28BD3B23),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Quicksand buoyant headings + Open Sans crisp studio body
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
    geometry: AppThemeGeometry.coralReef,
    flagship: buildCoralReefFlagshipConfig(),
  );
}

// ============================================================================
// CORAL REEF BACKGROUND — STATELESS ZERO-BLUR SUNLIT TROPICAL LAGOON
// ============================================================================

class CoralReefBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CoralReefBackground({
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
        painter: _CoralReefPainter(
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

class _ReefCoralSpec {
  final double nx;
  final double heightRatio;
  final double widthRatio;
  final int kind; // 0: staghorn, 1: sea-fan, 2: tube cluster
  final int colorIndex;
  final double phase;

  const _ReefCoralSpec({
    required this.nx,
    required this.heightRatio,
    required this.widthRatio,
    required this.kind,
    required this.colorIndex,
    required this.phase,
  });
}

class _KelpSpec {
  final double nx;
  final double heightRatio;
  final double phase;
  final bool seafoam;

  const _KelpSpec({
    required this.nx,
    required this.heightRatio,
    required this.phase,
    this.seafoam = false,
  });
}

class _ReefFishSpec {
  final double ny;
  final double sizeRatio;
  final int cycles;
  final double phase;
  final int colorIndex;
  final bool facingRight;

  const _ReefFishSpec({
    required this.ny,
    required this.sizeRatio,
    required this.cycles,
    required this.phase,
    required this.colorIndex,
    required this.facingRight,
  });
}

class _BubbleSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;

  const _BubbleSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
  });
}

class _CoralReefPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _waterTop = Color(0xFFF3FDFE);
  static const Color _waterMid = Color(0xFFE4F7F9);
  static const Color _waterLow = Color(0xFFCBEEF2);
  static const Color _turquoise = Color(0xFF2EC4B6);
  static const Color _seafoam = Color(0xFF70DFD4);
  static const Color _kelp = Color(0xFF3AA87A);
  static const Color _sand = Color(0xFFF0E1C4);
  static const Color _white = Color(0xFFFFFFFF);

  static const List<Color> _coralPalette = [
    Color(0xFFFF7F50), // Luminous Coral
    Color(0xFFEE768E), // Reef Rose
    Color(0xFF2EC4B6), // Turquoise
    Color(0xFFF5C542), // Sun Tang Gold
    Color(0xFF9B72CF), // Anemone Violet
  ];

  // Perimeter-anchored coral clusters tucked gracefully along the lower seafloor.
  static const List<_ReefCoralSpec> _corals = [
    _ReefCoralSpec(nx: 0.06, heightRatio: 0.16, widthRatio: 0.08, kind: 0, colorIndex: 0, phase: 0.0),
    _ReefCoralSpec(nx: 0.16, heightRatio: 0.13, widthRatio: 0.09, kind: 1, colorIndex: 1, phase: 1.1),
    _ReefCoralSpec(nx: 0.28, heightRatio: 0.11, widthRatio: 0.07, kind: 2, colorIndex: 3, phase: 2.2),
    _ReefCoralSpec(nx: 0.72, heightRatio: 0.12, widthRatio: 0.08, kind: 2, colorIndex: 2, phase: 3.3),
    _ReefCoralSpec(nx: 0.84, heightRatio: 0.14, widthRatio: 0.09, kind: 1, colorIndex: 4, phase: 4.4),
    _ReefCoralSpec(nx: 0.94, heightRatio: 0.17, widthRatio: 0.08, kind: 0, colorIndex: 0, phase: 5.5),
  ];

  static const List<_KelpSpec> _kelps = [
    _KelpSpec(nx: 0.03, heightRatio: 0.24, phase: 0.0),
    _KelpSpec(nx: 0.11, heightRatio: 0.18, phase: 1.4, seafoam: true),
    _KelpSpec(nx: 0.89, heightRatio: 0.19, phase: 2.8, seafoam: true),
    _KelpSpec(nx: 0.97, heightRatio: 0.23, phase: 4.1),
  ];

  // 4 serene tropical reef fish gliding smoothly on exact integer cycles.
  static const List<_ReefFishSpec> _fish = [
    _ReefFishSpec(ny: 0.14, sizeRatio: 0.026, cycles: 1, phase: 0.12, colorIndex: 3, facingRight: true),
    _ReefFishSpec(ny: 0.22, sizeRatio: 0.022, cycles: 1, phase: 0.58, colorIndex: 0, facingRight: false),
    _ReefFishSpec(ny: 0.76, sizeRatio: 0.024, cycles: 1, phase: 0.35, colorIndex: 2, facingRight: true),
    _ReefFishSpec(ny: 0.82, sizeRatio: 0.020, cycles: 1, phase: 0.80, colorIndex: 1, facingRight: false),
  ];

  static final List<_BubbleSpec> _bubbles = List.unmodifiable(
    List.generate(18, (i) {
      final rng = math.Random(1975 + i * 59);
      return _BubbleSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 2.2 + rng.nextDouble() * 3.4,
        swayAmp: 6.0 + rng.nextDouble() * 10.0,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;
  final Path _path = Path();

  _CoralReefPainter({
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

    _paintWaterAndCaustics(canvas, size, phase);
    _paintSunShaftsAndSurface(canvas, size, phase);
    _paintKelpAndCorals(canvas, size, unit, phase);
    _paintSandyFloor(canvas, size);
    _paintReefFish(canvas, size, unit, t, phase);
    _paintBubbles(canvas, size, t, phase);
  }

  void _paintWaterAndCaustics(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      const [_waterTop, _waterMid, _waterLow],
      const [0.0, 0.52, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Zero-blur radial sunlit caustic glints near the upper shallows
    final scale = intensity.clamp(0.3, 1.3);
    for (var i = 0; i < 4; i++) {
      final cx = size.width * (0.16 + i * 0.22) + math.sin(phase + i * 1.4) * 24.0 * scale;
      final cy = size.height * (0.12 + (i % 2) * 0.10) + math.cos(phase + i * 1.1) * 12.0 * scale;
      final r = size.longestSide * 0.24;
      final pulse = 0.72 + 0.28 * (0.5 + 0.5 * math.sin(phase * 2 + i * 1.5));

      _fillPaint.shader = ui.Gradient.radial(
        Offset(cx, cy),
        r,
        [
          _white.withValues(alpha: (0.22 * pulse * scale).clamp(0.0, 0.32)),
          Colors.transparent,
        ],
      );
      canvas.drawCircle(Offset(cx, cy), r, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintSunShaftsAndSurface(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    // 4 gentle diagonal translucent sunbeams descending from the sunlit surface
    for (var i = 0; i < 4; i++) {
      final baseX = size.width * (0.14 + i * 0.24);
      final sway = math.sin(phase + i * 1.3) * 18.0 * scale;
      final pulse = 0.75 + 0.25 * (0.5 + 0.5 * math.sin(phase + i * 1.7));
      final halfW = (24.0 + i * 4.0) * scale;

      _path
        ..reset()
        ..moveTo(baseX - halfW + sway * 0.4, 0)
        ..lineTo(baseX + halfW + sway * 0.4, 0)
        ..lineTo(baseX + halfW * 2.4 + sway, size.height * 0.62)
        ..lineTo(baseX - halfW * 1.2 + sway, size.height * 0.62)
        ..close();

      _fillPaint.shader = ui.Gradient.linear(
        Offset(baseX, 0),
        Offset(baseX + sway, size.height * 0.62),
        [
          _white.withValues(alpha: (0.24 * pulse * scale).clamp(0.0, 0.34)),
          Colors.transparent,
        ],
      );
      canvas.drawPath(_path, _fillPaint);
    }
    _fillPaint.shader = null;

    // Gentle sunlit water-surface wave ribbon along the top edge
    _path
      ..reset()
      ..moveTo(0, 0);
    final step = (size.width / 24).clamp(12.0, 48.0);
    for (var x = 0.0; x <= size.width + step; x += step) {
      final waveY = 8.0 + math.sin(phase * 2 + x * 0.018) * 3.0 * scale;
      _path.lineTo(x, waveY);
    }
    _path
      ..lineTo(size.width, 0)
      ..close();

    _fillPaint.color = _turquoise.withValues(alpha: (0.12 * scale).clamp(0.0, 0.18));
    canvas.drawPath(_path, _fillPaint);
  }

  void _paintKelpAndCorals(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final floorY = size.height * 0.94;

    // 1. Swaying translucent kelp blades framing the far left & right edges
    for (final k in _kelps) {
      final bx = k.nx * size.width;
      final h = k.heightRatio * size.height * scale;
      final col = k.seafoam ? _seafoam : _kelp;

      for (var blade = 0; blade < 3; blade++) {
        final x = bx + (blade - 1) * 7.0 * scale;
        final bh = h * (0.72 + blade * 0.14);
        final sway = math.sin(phase * 2 + k.phase + blade * 0.6) * 10.0 * scale;

        _path
          ..reset()
          ..moveTo(x - 2.2 * scale, size.height)
          ..cubicTo(
            x + sway * 0.3,
            size.height - bh * 0.35,
            x + sway * 0.75,
            size.height - bh * 0.70,
            x + sway,
            size.height - bh,
          )
          ..cubicTo(
            x + sway * 0.75 + 3.2 * scale,
            size.height - bh * 0.70,
            x + sway * 0.3 + 3.0 * scale,
            size.height - bh * 0.35,
            x + 2.2 * scale,
            size.height,
          )
          ..close();

        _fillPaint.color = col.withValues(alpha: (0.26 * scale).clamp(0.0, 0.38));
        canvas.drawPath(_path, _fillPaint);
      }
    }

    // 2. Delicate illustrated coral formations along the lower reef corners
    for (final c in _corals) {
      final cx = c.nx * size.width;
      final ch = c.heightRatio * unit * scale;
      final cw = c.widthRatio * unit * scale;
      final sway = math.sin(phase + c.phase) * 3.0 * scale;
      final col = _coralPalette[c.colorIndex].withValues(alpha: (0.34 * scale).clamp(0.0, 0.46));

      switch (c.kind) {
        case 0:
          _drawStaghornCoral(canvas, Offset(cx + sway, floorY), ch, col, scale);
        case 1:
          _drawSeaFanCoral(canvas, Offset(cx + sway, floorY), ch, cw, col, scale);
        case 2:
          _drawTubeCoral(canvas, Offset(cx, floorY), ch, cw, col, scale);
      }
    }
  }

  void _drawStaghornCoral(Canvas canvas, Offset base, double height, Color color, double scale) {
    _strokePaint
      ..strokeCap = StrokeCap.round
      ..color = color;

    void branch(Offset start, double len, double angle, double width, int depth) {
      if (depth > 3 || len < 6) return;
      final end = start + Offset(math.sin(angle) * len, -math.cos(angle) * len);
      _strokePaint.strokeWidth = width * scale;
      canvas.drawLine(start, end, _strokePaint);
      if (depth < 3) {
        branch(end, len * 0.68, angle - 0.44, width * 0.72, depth + 1);
        branch(end, len * 0.64, angle + 0.38, width * 0.70, depth + 1);
      }
    }

    branch(base, height * 0.46, 0.0, 4.2, 0);
    branch(base, height * 0.36, -0.34, 3.4, 1);
    branch(base, height * 0.38, 0.30, 3.6, 1);
  }

  void _drawSeaFanCoral(Canvas canvas, Offset base, double height, double width, Color color, double scale) {
    _path
      ..reset()
      ..moveTo(base.dx, base.dy);
    const segs = 12;
    for (var i = 0; i <= segs; i++) {
      final p = i / segs;
      final a = -math.pi * 0.40 + p * math.pi * 0.80;
      final r = height * (0.86 + math.sin(p * math.pi) * 0.14);
      _path.lineTo(base.dx + math.sin(a) * width * 0.9, base.dy - math.cos(a) * r);
    }
    _path.close();

    _fillPaint.color = color;
    canvas.drawPath(_path, _fillPaint);

    _strokePaint
      ..strokeWidth = 0.85 * scale
      ..color = _white.withValues(alpha: (0.28 * scale).clamp(0.0, 0.40));
    for (var i = 2; i < segs; i += 2) {
      final p = i / segs;
      final a = -math.pi * 0.40 + p * math.pi * 0.80;
      canvas.drawLine(
        base,
        Offset(base.dx + math.sin(a) * width * 0.8, base.dy - math.cos(a) * height * 0.84),
        _strokePaint,
      );
    }
  }

  void _drawTubeCoral(Canvas canvas, Offset base, double height, double width, Color color, double scale) {
    const tubes = 4;
    final tubeW = (width / tubes * 0.72).clamp(4.0, 14.0);
    for (var i = 0; i < tubes; i++) {
      final tx = base.dx - width * 0.38 + i * (width * 0.76 / (tubes - 1));
      final th = height * (0.55 + ((i + 1) % 3) * 0.22);
      _fillPaint.color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(tx - tubeW * 0.5, base.dy - th, tubeW, th),
          Radius.circular(tubeW * 0.45),
        ),
        _fillPaint,
      );
    }
  }

  void _paintSandyFloor(Canvas canvas, Size size) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    _path
      ..reset()
      ..moveTo(0, size.height);
    final step = (size.width / 20).clamp(16.0, 64.0);
    for (var x = 0.0; x <= size.width + step; x += step) {
      final dune = math.sin(x * 0.015 + 1.2) * 5.0 * scale;
      _path.lineTo(x, size.height * 0.92 + dune);
    }
    _path
      ..lineTo(size.width, size.height)
      ..close();

    _fillPaint.shader = ui.Gradient.linear(
      Offset(0, size.height * 0.90),
      Offset(0, size.height),
      [
        _sand.withValues(alpha: (0.42 * scale).clamp(0.0, 0.56)),
        _sand.withValues(alpha: (0.64 * scale).clamp(0.0, 0.78)),
      ],
    );
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.shader = null;
  }

  void _paintReefFish(Canvas canvas, Size size, double unit, double t, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);

    for (final f in _fish) {
      final prog = (t * f.cycles + f.phase) % 1.0;
      final x = f.facingRight ? (-0.12 + prog * 1.24) * size.width : (1.12 - prog * 1.24) * size.width;
      final y = f.ny * size.height + math.sin(phase * 3 + f.phase * _tau) * 6.0 * scale;
      final s = (f.sizeRatio * unit * scale).clamp(8.0, 22.0);
      final col = _coralPalette[f.colorIndex].withValues(alpha: (0.36 * scale).clamp(0.0, 0.48));

      canvas.save();
      canvas.translate(x, y);
      if (!f.facingRight) canvas.scale(-1, 1);

      // Tail + teardrop body
      _path
        ..reset()
        ..moveTo(-s * 0.78, 0)
        ..lineTo(-s * 1.25, -s * 0.40)
        ..quadraticBezierTo(-s * 1.02, 0, -s * 1.25, s * 0.40)
        ..close();
      _fillPaint.color = col;
      canvas.drawPath(_path, _fillPaint);

      _path
        ..reset()
        ..moveTo(-s * 0.80, 0)
        ..quadraticBezierTo(-s * 0.25, -s * 0.48, s * 0.55, 0)
        ..quadraticBezierTo(-s * 0.25, s * 0.48, -s * 0.80, 0)
        ..close();
      canvas.drawPath(_path, _fillPaint);

      // Tiny bright eye dot
      _fillPaint.color = _white.withValues(alpha: (0.65 * scale).clamp(0.0, 0.8));
      canvas.drawCircle(Offset(s * 0.20, -s * 0.06), s * 0.10, _fillPaint);
      canvas.restore();
    }
  }

  void _paintBubbles(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 16.0;
    final travelY = size.height + margin * 2.0;

    for (final b in _bubbles) {
      final life = (t + b.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final x = b.nx * size.width + math.sin(phase * 2 + b.phase * _tau) * b.swayAmp;
      final r = b.radius * scale * (0.85 + life * 0.30);

      _strokePaint
        ..strokeWidth = 1.05
        ..color = accentColor.withValues(alpha: (0.28 * edgeFade * scale).clamp(0.0, 0.40));
      canvas.drawCircle(Offset(x, y), r, _strokePaint);

      _fillPaint.color = _white.withValues(alpha: (0.55 * edgeFade * scale).clamp(0.0, 0.72));
      canvas.drawCircle(Offset(x - r * 0.32, y - r * 0.32), r * 0.26, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CoralReefPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
