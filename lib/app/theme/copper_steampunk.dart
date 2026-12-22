import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/copper_steampunk_flagship.dart';
import 'theme.dart';

// ============================================================================
// COPPER STEAMPUNK THEME BUILDER — BURNISHED COPPER & VERDIGRIS FOUNDRY
// ============================================================================

AppTheme buildCopperSteampunkTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.cinzelTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Burnished hammered copper (~7.5:1 with forged iron onPrimary) + oxidized verdigris patina (~8.4:1).
  const primary = Color(0xFFE28E4F);
  const primaryVariant = Color(0xFFB86932);
  const accent = Color(0xFF49B89E);
  const background = Color(0xFF151210);
  const surface = Color(0xFF221D1A);
  const surfaceVariant = Color(0xFF2D2622);
  const textPrimary = Color(0xFFF5E9D3);
  const textSecondary = Color(0xFFD2B896);

  return AppTheme(
    type: ThemeType.copperSteampunk,
    isDark: true,

    // Primary: burnished hammered copper
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF14110F),

    // Accent: oxidized verdigris patina teal
    accentColor: accent,
    onAccent: const Color(0xFF12100E),

    // Backgrounds: dark forged iron ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm parchment cream & antique brass
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF84715E),

    // UI colors
    divider: const Color(0xFF3E342D),
    toolbarColor: surface,
    error: const Color(0xFFE86A6A),
    success: const Color(0xFF66C97A),
    warning: const Color(0xFFF0B43A),

    // Grid colors
    gridLine: const Color(0xFF3A312B),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30E28E4F),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Cinzel Victorian foundry headings + Inter crisp body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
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
        letterSpacing: 0.6,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.copperSteampunk,
    flagship: buildCopperSteampunkFlagshipConfig(),
  );
}

// ============================================================================
// COPPER STEAMPUNK BACKGROUND — STATELESS ZERO-BLUR COPPER & VERDIGRIS FOUNDRY
// ============================================================================

class CopperSteampunkBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CopperSteampunkBackground({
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
        painter: _CopperSteampunkPainter(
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

class _GearSpec {
  final double nx;
  final double ny;
  final double radiusRatio;
  final int teeth;
  final int cycles; // Exact integer cycles per 56s -> seamless wrap
  final double phaseOffset;
  final bool verdigris;
  final bool background;

  const _GearSpec({
    required this.nx,
    required this.ny,
    required this.radiusRatio,
    required this.teeth,
    required this.cycles,
    required this.phaseOffset,
    this.verdigris = false,
    this.background = false,
  });
}

class _EmberSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final int riseCycles;
  final bool hotOrange;

  const _EmberSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.riseCycles,
    required this.hotOrange,
  });
}

class _CopperSteampunkPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _voidTop = Color(0xFF28201A);
  static const Color _voidMid = Color(0xFF171311);
  static const Color _voidEdge = Color(0xFF0C0A09);
  static const Color _darkIron = Color(0xFF2E2622);
  static const Color _ember = Color(0xFFFF7A3D);
  static const Color _steam = Color(0xFFE9E2D4);
  static const Color _patina = Color(0xFF49B89E);

  // Outer-perimeter meshing gear trains (exact integer rotations -> 0 wrap snap).
  static const List<_GearSpec> _gears = [
    // Deep recessed monumental foundry gears
    _GearSpec(nx: 0.08, ny: 0.22, radiusRatio: 0.16, teeth: 20, cycles: 1, phaseOffset: 0.0, background: true),
    _GearSpec(nx: 0.92, ny: 0.18, radiusRatio: 0.14, teeth: 18, cycles: -1, phaseOffset: 0.4, background: true),
    _GearSpec(nx: 0.10, ny: 0.86, radiusRatio: 0.15, teeth: 18, cycles: 1, phaseOffset: 0.9, background: true),
    _GearSpec(nx: 0.90, ny: 0.84, radiusRatio: 0.16, teeth: 20, cycles: -1, phaseOffset: 1.5, background: true),

    // Foreground meshing copper & verdigris pairs tucked in outer corners
    _GearSpec(nx: 0.15, ny: 0.25, radiusRatio: 0.068, teeth: 12, cycles: 2, phaseOffset: 0.1),
    _GearSpec(nx: 0.23, ny: 0.17, radiusRatio: 0.046, teeth: 8, cycles: -3, phaseOffset: 0.35, verdigris: true),
    _GearSpec(nx: 0.84, ny: 0.74, radiusRatio: 0.072, teeth: 12, cycles: -2, phaseOffset: 0.2),
    _GearSpec(nx: 0.76, ny: 0.82, radiusRatio: 0.048, teeth: 8, cycles: 3, phaseOffset: 0.5, verdigris: true),
    _GearSpec(nx: 0.90, ny: 0.46, radiusRatio: 0.056, teeth: 10, cycles: 2, phaseOffset: 0.7),
  ];

  static final List<_EmberSpec> _embers = List.unmodifiable(
    List.generate(26, (i) {
      final rng = math.Random(1889 + i * 53);
      return _EmberSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.2 + rng.nextDouble() * 1.8,
        swayAmp: 8.0 + rng.nextDouble() * 14.0,
        riseCycles: 1,
        hotOrange: i % 3 == 0,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;
  final Path _path = Path();

  _CopperSteampunkPainter({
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

    _paintFoundryVoid(canvas, size, phase);
    _paintPlatesAndPipes(canvas, size, phase);
    _paintClockworkGears(canvas, size, unit, phase);
    _paintPressureDial(canvas, size, unit, phase);
    _paintSteamAndEmbers(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintFoundryVoid(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.28, size.height * 0.26),
      size.longestSide * 0.90,
      const [_voidTop, _voidMid, _voidEdge],
      const [0.0, 0.48, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.82 + 0.18 * (0.5 + 0.5 * math.sin(phase));

    // Soft zero-blur oxidized verdigris patina washes in opposite outer corners
    void patinaWash(Offset center, double r, Color col, double alpha) {
      _fillPaint.shader = ui.Gradient.radial(
        center,
        r,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(center, r, _fillPaint);
    }

    patinaWash(
      Offset(size.width * 0.86, size.height * 0.18),
      size.longestSide * 0.36,
      _patina,
      (0.08 * pulse * scale).clamp(0.0, 0.13),
    );
    patinaWash(
      Offset(size.width * 0.14, size.height * 0.86),
      size.longestSide * 0.38,
      _patina,
      (0.07 * pulse * scale).clamp(0.0, 0.12),
    );
    // Warm forge-hearth glow along the bottom rim
    patinaWash(
      Offset(size.width * 0.5, size.height * 1.05),
      size.width * 0.55,
      _ember,
      (0.08 * pulse * scale).clamp(0.0, 0.13),
    );
    _fillPaint.shader = null;
  }

  void _paintPlatesAndPipes(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.3, 1.3);

    // 1. Steady perimeter riveted bulkhead frame
    const inset = 14.0;
    _strokePaint
      ..strokeWidth = 1.0
      ..color = primaryColor.withValues(alpha: (0.14 * scale).clamp(0.0, 0.22));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(inset, inset, size.width - inset, size.height - inset),
        const Radius.circular(6),
      ),
      _strokePaint,
    );

    // Corner rivets on the outer bulkhead
    _fillPaint.color = primaryColor.withValues(alpha: (0.24 * scale).clamp(0.0, 0.34));
    for (final pt in [
      const Offset(inset + 8, inset + 8),
      Offset(size.width - inset - 8, inset + 8),
      Offset(inset + 8, size.height - inset - 8),
      Offset(size.width - inset - 8, size.height - inset - 8),
    ]) {
      canvas.drawCircle(pt, 2.2, _fillPaint);
    }

    // 2. Subtle copper steam pipes hugging outer margins
    final pipes = <(Offset, Offset)>[
      (Offset(0, size.height * 0.44), Offset(size.width * 0.16, size.height * 0.44)),
      (Offset(size.width * 0.16, size.height * 0.44), Offset(size.width * 0.16, size.height * 0.74)),
      (Offset(size.width * 0.84, 0), Offset(size.width * 0.84, size.height * 0.30)),
      (Offset(size.width * 0.84, size.height * 0.30), Offset(size.width, size.height * 0.30)),
    ];

    final pipeBreath = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(phase));
    for (final (a, b) in pipes) {
      // Pipe body
      _strokePaint
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7.0
        ..color = _darkIron.withValues(alpha: (0.36 * scale).clamp(0.0, 0.48));
      canvas.drawLine(a, b, _strokePaint);

      // Burnished copper top specular edge
      _strokePaint
        ..strokeWidth = 1.6
        ..color = primaryColor.withValues(alpha: (0.16 * pipeBreath * scale).clamp(0.0, 0.24));
      canvas.drawLine(a.translate(-1.5, -1.5), b.translate(-1.5, -1.5), _strokePaint);

      // Flanged collar joints
      _drawFlange(canvas, b, scale);
    }
  }

  void _drawFlange(Canvas canvas, Offset pos, double scale) {
    _strokePaint
      ..strokeWidth = 1.4
      ..color = primaryColor.withValues(alpha: (0.20 * scale).clamp(0.0, 0.28));
    canvas.drawCircle(pos, 9.0, _strokePaint);
    _fillPaint.color = accentColor.withValues(alpha: (0.22 * scale).clamp(0.0, 0.32));
    for (var i = 0; i < 4; i++) {
      final a = i * (math.pi / 2) + math.pi / 4;
      canvas.drawCircle(pos + Offset(math.cos(a) * 6.5, math.sin(a) * 6.5), 1.3, _fillPaint);
    }
  }

  void _paintClockworkGears(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    for (final g in _gears) {
      final center = Offset(g.nx * size.width, g.ny * size.height);
      final radius = g.radiusRatio * unit * scale;
      final rot = phase * g.cycles + g.phaseOffset;
      final baseColor = g.verdigris ? accentColor : primaryColor;
      final alpha = g.background
          ? (0.065 * scale).clamp(0.0, 0.11)
          : (0.15 * scale).clamp(0.0, 0.24);

      _drawGear(
        canvas: canvas,
        center: center,
        radius: radius,
        rotation: rot,
        teeth: g.teeth,
        color: baseColor.withValues(alpha: alpha),
        strokeWidth: g.background ? 2.0 : 1.5,
        spokes: g.background ? 6 : 4,
      );
    }
  }

  void _drawGear({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double rotation,
    required int teeth,
    required Color color,
    required double strokeWidth,
    required int spokes,
  }) {
    if (radius < 6) return;
    final toothH = radius * 0.16;
    final innerR = radius * 0.68;
    final hubR = radius * 0.26;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    _path.reset();
    for (var i = 0; i < teeth; i++) {
      final a0 = (i / teeth) * _tau;
      final a1 = ((i + 0.22) / teeth) * _tau;
      final a2 = ((i + 0.50) / teeth) * _tau;
      final a3 = ((i + 0.78) / teeth) * _tau;

      final p0 = Offset(math.cos(a0) * (radius - toothH * 0.4), math.sin(a0) * (radius - toothH * 0.4));
      final p1 = Offset(math.cos(a1) * (radius + toothH), math.sin(a1) * (radius + toothH));
      final p2 = Offset(math.cos(a2) * (radius + toothH), math.sin(a2) * (radius + toothH));
      final p3 = Offset(math.cos(a3) * (radius - toothH * 0.4), math.sin(a3) * (radius - toothH * 0.4));

      if (i == 0) {
        _path.moveTo(p0.dx, p0.dy);
      } else {
        _path.lineTo(p0.dx, p0.dy);
      }
      _path
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy);
    }
    _path.close();

    _strokePaint
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.miter
      ..color = color;
    canvas.drawPath(_path, _strokePaint);
    canvas.drawCircle(Offset.zero, innerR, _strokePaint);
    canvas.drawCircle(Offset.zero, hubR, _strokePaint);

    for (var i = 0; i < spokes; i++) {
      final a = (i / spokes) * _tau;
      canvas.drawLine(
        Offset(math.cos(a) * hubR, math.sin(a) * hubR),
        Offset(math.cos(a) * innerR, math.sin(a) * innerR),
        _strokePaint,
      );
    }

    _fillPaint.color = color.withValues(alpha: (color.a * 0.55).clamp(0.0, 1.0));
    canvas.drawCircle(Offset.zero, hubR * 0.42, _fillPaint);
    canvas.restore();
  }

  /// Compact animated boiler pressure dial tucked in the upper-left corner.
  void _paintPressureDial(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 150) return;
    final scale = intensity.clamp(0.35, 1.3);
    final center = Offset(size.width * 0.08, size.height * 0.13);
    final r = (unit * 0.044).clamp(16.0, 30.0);
    final pressure = 0.5 + 0.5 * math.sin(phase * 2 + 0.8);

    _strokePaint
      ..strokeWidth = 1.5
      ..color = primaryColor.withValues(alpha: (0.24 * scale).clamp(0.0, 0.34));
    canvas.drawCircle(center, r, _strokePaint);

    _strokePaint
      ..strokeWidth = 2.4
      ..color = _ember.withValues(alpha: (0.22 * scale).clamp(0.0, 0.30));
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 0.72),
      -math.pi * 0.25,
      math.pi * 0.45,
      false,
      _strokePaint,
    );

    final needleAngle = -math.pi * 0.75 + pressure * math.pi * 1.45;
    _strokePaint
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = Color.lerp(primaryColor, _ember, pressure)!.withValues(alpha: (0.38 * scale).clamp(0.0, 0.52));
    canvas.drawLine(
      center,
      center + Offset(math.cos(needleAngle) * r * 0.68, math.sin(needleAngle) * r * 0.68),
      _strokePaint,
    );

    _fillPaint.color = accentColor.withValues(alpha: (0.35 * scale).clamp(0.0, 0.48));
    canvas.drawCircle(center, 2.5, _fillPaint);
  }

  /// Zero-blur rising radial-gradient steam puffs & drifting forge embers.
  void _paintSteamAndEmbers(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);

    // 1. Soft rising steam puffs from 2 outer pipe vents (zero MaskFilter.blur)
    final vents = [
      Offset(size.width * 0.16, size.height * 0.74),
      Offset(size.width * 0.84, size.height * 0.30),
    ];

    for (var v = 0; v < vents.length; v++) {
      final vent = vents[v];
      for (var i = 0; i < 4; i++) {
        final life = (t * 2 + i * 0.25 + v * 0.13) % 1.0;
        final fade = math.sin(math.pi * life).clamp(0.0, 1.0);
        final rise = life * size.height * 0.22;
        final drift = math.sin(life * _tau + v * 1.4) * 18.0 * scale;
        final r = (14.0 + life * 34.0) * scale;
        final pos = vent + Offset(drift, -rise);

        _fillPaint.shader = ui.Gradient.radial(
          pos,
          r,
          [
            _steam.withValues(alpha: (0.075 * fade * scale).clamp(0.0, 0.12)),
            Colors.transparent,
          ],
        );
        canvas.drawCircle(pos, r, _fillPaint);
      }
    }
    _fillPaint.shader = null;

    // 2. Drifting forge ember sparks rising seamlessly over 56s
    const margin = 20.0;
    final travelY = size.height + margin * 2.0;
    for (final e in _embers) {
      final life = (t * e.riseCycles + e.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final twinkle = 0.55 + 0.45 * math.sin(phase * 3 + e.phase * _tau);
      final x = e.nx * size.width + math.sin(phase + e.phase * _tau) * e.swayAmp;
      final col = e.hotOrange ? _ember : primaryColor;
      final alpha = (0.48 * edgeFade * twinkle * scale).clamp(0.0, 0.62);

      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y),
        e.radius * 2.8,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(Offset(x, y), e.radius * 2.8, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.80,
      [
        Colors.transparent,
        Colors.black.withValues(alpha: (0.38 * intensity).clamp(0.0, 0.55)),
      ],
      const [0.52, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _CopperSteampunkPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
