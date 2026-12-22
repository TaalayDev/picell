import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/cosmic_flagship.dart';
import 'theme.dart';

// ============================================================================
// COSMIC THEME BUILDER
// ============================================================================

AppTheme buildCosmicTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spaceGroteskTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Vibrant supernova orange with crisp dark ink (>= 6.2:1 contrast) & electric cyan accent.
  const primary = Color(0xFFFF7847);
  const accent = Color(0xFF00D9FF);
  const textPrimary = Color(0xFFE8E9FF);
  const textSecondary = Color(0xFFB8BADF);

  return AppTheme(
    type: ThemeType.cosmic,
    isDark: true,

    // Primary colors - supernova orange
    primaryColor: primary,
    primaryVariant: const Color(0xFFE55A2B),
    onPrimary: const Color(0xFF121026),

    // Secondary colors - electric nebula cyan
    accentColor: accent,
    onAccent: const Color(0xFF0B0E24),

    // Background colors - deep space indigo/purple ladder
    background: const Color(0xFF1A1B3A),
    surface: const Color(0xFF252653),
    surfaceVariant: const Color(0xFF2D2E5F),

    // Text colors
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF7A7BA0),

    // UI colors
    divider: const Color(0xFF3A3C6B),
    toolbarColor: const Color(0xFF252653),
    error: const Color(0xFFFF4757),
    success: const Color(0xFF5CE65C),
    warning: const Color(0xFFFFA726),

    // Grid colors
    gridLine: const Color(0xFF3A3C6B),
    gridBackground: const Color(0xFF252653),

    // Canvas colors
    canvasBackground: const Color(0xFF1A1B3A),
    selectionOutline: accent,
    selectionFill: const Color(0x3000D9FF),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Space Grotesk for sci-fi geometric display, Inter for clean body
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
        letterSpacing: 0.4,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.cosmic,
    flagship: buildCosmicFlagshipConfig(),
  );
}

// ============================================================================
// COSMIC ANIMATED BACKGROUND — PROCEDURAL DEEP-SPACE NEBULA & OBSERVATORY
// ============================================================================

class CosmicBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CosmicBackground({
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
        painter: _CosmicPainter(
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

class _StarSpec {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final int cycles; // Exact integer cycles per 52s loop -> seamless wrap
  final int colorIndex;
  final bool hero;

  const _StarSpec({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.cycles,
    required this.colorIndex,
    required this.hero,
  });
}

class _NebulaSpec {
  final double nx;
  final double ny;
  final double radiusRatio;
  final double orbitX;
  final double orbitY;
  final double phase;
  final int colorIndex;
  final double alpha;

  const _NebulaSpec({
    required this.nx,
    required this.ny,
    required this.radiusRatio,
    required this.orbitX,
    required this.orbitY,
    required this.phase,
    required this.colorIndex,
    required this.alpha,
  });
}

class _MeteorSpec {
  final double startX;
  final double startY;
  final double dx;
  final double dy;
  final double windowStart;
  final double windowLen;
  final bool cyanTint;

  const _MeteorSpec({
    required this.startX,
    required this.startY,
    required this.dx,
    required this.dy,
    required this.windowStart,
    required this.windowLen,
    required this.cyanTint,
  });
}

class _CosmicPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  // Deep-space cosmic palette
  static const Color _abyss = Color(0xFF070816);
  static const Color _deepSpace = Color(0xFF10122D);
  static const Color _cosmicCore = Color(0xFF1D1E46);
  static const Color _violet = Color(0xFF7A6BFF);
  static const Color _nebulaPlum = Color(0xFFB354D6);
  static const Color _cobalt = Color(0xFF2E54B5);
  static const Color _starWhite = Color(0xFFF2F5FF);
  static const Color _starWarm = Color(0xFFFFCBA8);
  static const Color _starCool = Color(0xFFA6EDFF);

  static const List<_NebulaSpec> _nebulae = [
    _NebulaSpec(
      nx: 0.22,
      ny: 0.28,
      radiusRatio: 0.44,
      orbitX: 0.032,
      orbitY: 0.022,
      phase: 0.2,
      colorIndex: 0, // supernova orange
      alpha: 0.14,
    ),
    _NebulaSpec(
      nx: 0.78,
      ny: 0.30,
      radiusRatio: 0.46,
      orbitX: -0.028,
      orbitY: 0.024,
      phase: 1.7,
      colorIndex: 1, // electric cyan
      alpha: 0.15,
    ),
    _NebulaSpec(
      nx: 0.52,
      ny: 0.66,
      radiusRatio: 0.50,
      orbitX: 0.024,
      orbitY: -0.020,
      phase: 3.2,
      colorIndex: 2, // cosmic violet
      alpha: 0.17,
    ),
    _NebulaSpec(
      nx: 0.16,
      ny: 0.78,
      radiusRatio: 0.38,
      orbitX: -0.020,
      orbitY: -0.026,
      phase: 4.4,
      colorIndex: 3, // nebula plum
      alpha: 0.13,
    ),
    _NebulaSpec(
      nx: 0.84,
      ny: 0.76,
      radiusRatio: 0.42,
      orbitX: 0.022,
      orbitY: -0.018,
      phase: 5.5,
      colorIndex: 4, // deep cobalt
      alpha: 0.18,
    ),
  ];

  // Subtle geometric constellation polylines tucked in opposite outer quadrants
  static const List<List<Offset>> _constellations = [
    [
      Offset(0.08, 0.22),
      Offset(0.14, 0.17),
      Offset(0.21, 0.20),
      Offset(0.18, 0.29),
      Offset(0.11, 0.31),
    ],
    [
      Offset(0.76, 0.74),
      Offset(0.83, 0.70),
      Offset(0.90, 0.75),
      Offset(0.86, 0.84),
    ],
  ];

  static const List<_MeteorSpec> _meteors = [
    _MeteorSpec(
      startX: 0.12,
      startY: 0.12,
      dx: 0.24,
      dy: 0.13,
      windowStart: 0.14,
      windowLen: 0.08,
      cyanTint: true,
    ),
    _MeteorSpec(
      startX: 0.68,
      startY: 0.54,
      dx: 0.22,
      dy: 0.12,
      windowStart: 0.64,
      windowLen: 0.08,
      cyanTint: false,
    ),
  ];

  static final List<_StarSpec> _stars = _buildStars();

  static List<_StarSpec> _buildStars() {
    final rng = math.Random(42108);
    return List<_StarSpec>.unmodifiable(
      List.generate(110, (i) {
        final isHero = i < 16;
        final isMid = !isHero && i < 52;
        return _StarSpec(
          x: rng.nextDouble(),
          y: rng.nextDouble(),
          radius: isHero
              ? 1.5 + rng.nextDouble() * 0.9
              : isMid
                  ? 0.9 + rng.nextDouble() * 0.6
                  : 0.45 + rng.nextDouble() * 0.45,
          phase: rng.nextDouble() * _tau,
          cycles: (i % 2) + 2, // 2 or 3 gentle cycles per 52s (17s–26s period)
          colorIndex: i % 5,
          hero: isHero,
        );
      }),
    );
  }

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;

  _CosmicPainter({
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

    _paintSpaceVoid(canvas, size);
    _paintNebulae(canvas, size, phase);
    _paintOrbitalArcsAndPlanet(canvas, size, unit, phase);
    _paintStarfield(canvas, size, phase);
    if (animationEnabled) {
      _paintShootingStars(canvas, size, t);
    }
    _paintVignette(canvas, size);
  }

  void _paintSpaceVoid(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.48, size.height * 0.38),
      size.longestSide * 0.92,
      const [_cosmicCore, _deepSpace, _abyss],
      const [0.0, 0.48, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    // Subtle diagonal Milky Way galactic dust veil
    if (intensity > 0.05) {
      final scale = intensity.clamp(0.3, 1.3);
      _fillPaint.shader = ui.Gradient.linear(
        Offset(size.width * 0.05, size.height * 0.85),
        Offset(size.width * 0.95, size.height * 0.15),
        [
          Colors.transparent,
          _violet.withValues(alpha: 0.065 * scale),
          accentColor.withValues(alpha: 0.045 * scale),
          primaryColor.withValues(alpha: 0.04 * scale),
          Colors.transparent,
        ],
        const [0.0, 0.28, 0.52, 0.72, 1.0],
      );
      canvas.drawRect(rect, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintNebulae(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.02) return;
    final scale = intensity.clamp(0.0, 1.4);
    final palette = [primaryColor, accentColor, _violet, _nebulaPlum, _cobalt];

    for (final n in _nebulae) {
      final cx = (n.nx + math.cos(phase + n.phase) * n.orbitX) * size.width;
      final cy = (n.ny + math.sin(phase + n.phase) * n.orbitY) * size.height;
      final breath = 0.88 + 0.12 * math.sin(phase + n.phase * 1.4);
      final r = size.longestSide * n.radiusRatio * breath;
      final col = palette[n.colorIndex % palette.length];
      final alpha = (n.alpha * breath * scale).clamp(0.0, 0.24);

      _fillPaint.shader = ui.Gradient.radial(
        Offset(cx, cy),
        r,
        [
          col.withValues(alpha: alpha),
          col.withValues(alpha: alpha * 0.35),
          Colors.transparent,
        ],
        const [0.0, 0.48, 1.0],
      );
      canvas.drawCircle(Offset(cx, cy), r, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  /// Subtle celestial orbital arcs and a backlit ringed exoplanet in the upper-right sky.
  void _paintOrbitalArcsAndPlanet(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.05 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.3, 1.3);

    // 1. Hairline celestial coordinate arcs in opposite outer corners
    _strokePaint
      ..strokeWidth = 0.85
      ..color = accentColor.withValues(alpha: (0.08 * scale).clamp(0.0, 0.14));

    final upperArcR = unit * 0.62;
    canvas.drawCircle(Offset(size.width * 0.96, size.height * 0.06), upperArcR, _strokePaint);

    _strokePaint.color = primaryColor.withValues(alpha: (0.065 * scale).clamp(0.0, 0.12));
    canvas.drawCircle(Offset(size.width * 0.04, size.height * 0.96), unit * 0.54, _strokePaint);

    // 2. Backlit ringed exoplanet tucked softly in the upper-right perimeter
    final drift = Offset(
      math.cos(phase + 0.7) * 5.0 * scale,
      math.sin(phase + 0.7) * 4.0 * scale,
    );
    final planetCenter = Offset(size.width * 0.84, size.height * 0.20) + drift;
    final pr = (unit * 0.072).clamp(14.0, 44.0);
    const ringTilt = -0.34;
    final ringRx = pr * 2.15;
    final ringRy = pr * 0.52;

    // Soft atmospheric halo behind planet
    _fillPaint.shader = ui.Gradient.radial(
      planetCenter,
      pr * 2.4,
      [
        accentColor.withValues(alpha: (0.14 * scale).clamp(0.0, 0.22)),
        primaryColor.withValues(alpha: (0.06 * scale).clamp(0.0, 0.10)),
        Colors.transparent,
      ],
      const [0.0, 0.45, 1.0],
    );
    canvas.drawCircle(planetCenter, pr * 2.4, _fillPaint);
    _fillPaint.shader = null;

    void drawRingArc({required double startAngle, required double sweepAngle, required double alphaMul}) {
      canvas.save();
      canvas.translate(planetCenter.dx, planetCenter.dy);
      canvas.rotate(ringTilt);

      final outerRect = Rect.fromCenter(center: Offset.zero, width: ringRx * 2, height: ringRy * 2);
      final innerRect = Rect.fromCenter(center: Offset.zero, width: ringRx * 1.62, height: ringRy * 1.62);

      _strokePaint
        ..strokeWidth = (pr * 0.16).clamp(2.0, 5.5)
        ..strokeCap = StrokeCap.butt
        ..color = accentColor.withValues(alpha: (0.20 * alphaMul * scale).clamp(0.0, 0.30));
      canvas.drawArc(outerRect, startAngle, sweepAngle, false, _strokePaint);

      _strokePaint
        ..strokeWidth = (pr * 0.08).clamp(1.0, 2.8)
        ..color = primaryColor.withValues(alpha: (0.22 * alphaMul * scale).clamp(0.0, 0.32));
      canvas.drawArc(innerRect, startAngle, sweepAngle, false, _strokePaint);

      canvas.restore();
    }

    // Back half of ring (behind planet)
    drawRingArc(startAngle: math.pi, sweepAngle: math.pi, alphaMul: 0.72);

    // Planet body (dark nightside with supernova-orange crescent limb & cyan rim scatter)
    _fillPaint.shader = ui.Gradient.radial(
      planetCenter.translate(-pr * 0.38, -pr * 0.34),
      pr * 1.35,
      [
        Color.lerp(primaryColor, _starWarm, 0.35)!.withValues(alpha: (0.48 * scale).clamp(0.0, 0.62)),
        const Color(0xFF1F1E4C).withValues(alpha: 0.88),
        const Color(0xFF0A0B20).withValues(alpha: 0.94),
      ],
      const [0.0, 0.42, 1.0],
    );
    canvas.drawCircle(planetCenter, pr, _fillPaint);
    _fillPaint.shader = null;

    // Delicate backlit limb highlight arc
    _strokePaint
      ..strokeWidth = 1.2
      ..color = accentColor.withValues(alpha: (0.34 * scale).clamp(0.0, 0.48));
    canvas.drawArc(
      Rect.fromCircle(center: planetCenter, radius: pr),
      -math.pi * 0.92,
      math.pi * 0.62,
      false,
      _strokePaint,
    );

    // Front half of ring (passing in front of planet)
    drawRingArc(startAngle: 0.0, sweepAngle: math.pi, alphaMul: 1.0);
  }

  void _paintStarfield(Canvas canvas, Size size, double phase) {
    final scale = intensity.clamp(0.0, 1.2);
    if (scale <= 0.02) return;

    // 1. Faint geometric constellation filaments
    _strokePaint
      ..strokeWidth = 0.7
      ..color = accentColor.withValues(alpha: (0.085 * scale).clamp(0.0, 0.14));
    for (final group in _constellations) {
      for (var i = 0; i < group.length - 1; i++) {
        canvas.drawLine(
          Offset(group[i].dx * size.width, group[i].dy * size.height),
          Offset(group[i + 1].dx * size.width, group[i + 1].dy * size.height),
          _strokePaint,
        );
      }
      for (final node in group) {
        final p = Offset(node.dx * size.width, node.dy * size.height);
        _fillPaint.color = _starCool.withValues(alpha: (0.48 * scale).clamp(0.0, 0.65));
        canvas.drawCircle(p, 1.6, _fillPaint);
      }
    }

    // 2. 3-tier parallax starfield with chromatic hero diffraction spikes
    final starPalette = [_starWhite, _starCool, _starWarm, accentColor, primaryColor];
    final count = (_stars.length * intensity.clamp(0.45, 1.0)).round();

    _strokePaint
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final s = _stars[i];
      final twinkle = 0.5 + 0.5 * math.sin(phase * s.cycles + s.phase);
      final pos = Offset(s.x * size.width, s.y * size.height);
      final tint = starPalette[s.colorIndex % starPalette.length];
      final alpha = ((s.hero ? 0.42 : 0.22) + (s.hero ? 0.52 : 0.48) * twinkle) * scale;

      if (s.hero && twinkle > 0.52) {
        final haloR = s.radius * (2.6 + twinkle * 1.4);
        _fillPaint.shader = ui.Gradient.radial(
          pos,
          haloR,
          [tint.withValues(alpha: (alpha * 0.34).clamp(0.0, 0.38)), Colors.transparent],
        );
        canvas.drawCircle(pos, haloR, _fillPaint);
        _fillPaint.shader = null;

        final arm = (3.6 + 3.2 * twinkle) * intensity.clamp(0.55, 1.3);
        _strokePaint.color = tint.withValues(alpha: (alpha * 0.68).clamp(0.0, 0.72));
        canvas.drawLine(pos.translate(-arm, 0), pos.translate(arm, 0), _strokePaint);
        canvas.drawLine(pos.translate(0, -arm), pos.translate(0, arm), _strokePaint);
      }

      _fillPaint.color = Color.lerp(_starWhite, tint, 0.32)!.withValues(alpha: alpha.clamp(0.0, 0.92));
      canvas.drawCircle(pos, s.radius * intensity.clamp(0.55, 1.25), _fillPaint);
    }
  }

  void _paintShootingStars(Canvas canvas, Size size, double t) {
    if (intensity <= 0.05) return;
    final scale = intensity.clamp(0.3, 1.3);

    for (final m in _meteors) {
      if (t < m.windowStart || t > m.windowStart + m.windowLen) continue;
      final u = ((t - m.windowStart) / m.windowLen).clamp(0.0, 1.0);
      final envelope = math.sin(math.pi * u).clamp(0.0, 1.0);

      final head = Offset(
        (m.startX + m.dx * u) * size.width,
        (m.startY + m.dy * u) * size.height,
      );
      final tailU = (u - 0.26).clamp(0.0, 1.0);
      final tail = Offset(
        (m.startX + m.dx * tailU) * size.width,
        (m.startY + m.dy * tailU) * size.height,
      );

      final col = m.cyanTint ? accentColor : primaryColor;
      _strokePaint
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(
          head,
          tail,
          [
            _starWhite.withValues(alpha: (0.85 * envelope * scale).clamp(0.0, 0.9)),
            col.withValues(alpha: (0.45 * envelope * scale).clamp(0.0, 0.55)),
            Colors.transparent,
          ],
          const [0.0, 0.35, 1.0],
        );
      canvas.drawLine(head, tail, _strokePaint);
      _strokePaint.shader = null;

      _fillPaint.color = _starWhite.withValues(alpha: (0.9 * envelope * scale).clamp(0.0, 0.95));
      canvas.drawCircle(head, 1.8, _fillPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.80,
      [
        Colors.transparent,
        _abyss.withValues(alpha: (0.34 * intensity).clamp(0.0, 0.50)),
      ],
      const [0.55, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _CosmicPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
