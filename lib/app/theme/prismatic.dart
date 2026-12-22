import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/prismatic_flagship.dart';
import 'theme.dart';

// ============================================================================
// PRISMATIC THEME BUILDER — OPTICAL OBSIDIAN & DICHROIC PRISM
// ============================================================================

AppTheme buildPrismaticTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spaceGroteskTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Spectral Orchid (~6.6:1 with obsidian ink, ~6.1:1 on surface) + Refracted Cyan (~12.7:1).
  const primary = Color(0xFFE864D4);
  const primaryVariant = Color(0xFFC442B1);
  const accent = Color(0xFF38E4FF);
  const background = Color(0xFF0A0B12);
  const surface = Color(0xFF131524);
  const surfaceVariant = Color(0xFF1C2036);
  const textPrimary = Color(0xFFF7F8FF);
  const textSecondary = Color(0xFFC8CEEA);

  return AppTheme(
    type: ThemeType.prismatic,
    isDark: true,

    // Primary: luminous spectral orchid
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF0C0A14),

    // Accent: refracted optical cyan
    accentColor: accent,
    onAccent: const Color(0xFF0A0B12),

    // Backgrounds: optical obsidian bench ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: pure optical white & prismatic mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF747B9E),

    // UI colors
    divider: const Color(0xFF2D3252),
    toolbarColor: surface,
    error: const Color(0xFFFF5B7F),
    success: const Color(0xFF4AE396),
    warning: const Color(0xFFFFD65A),

    // Grid colors
    gridLine: const Color(0xFF282D4B),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30E864D4),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Space Grotesk optical headings + Inter studio body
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
        letterSpacing: 0.4,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.prismatic,
    flagship: buildPrismaticFlagshipConfig(),
  );
}

// ============================================================================
// PRISMATIC BACKGROUND — STATELESS ZERO-BLUR OPTICAL DISPERSION BENCH
// ============================================================================

class PrismaticBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const PrismaticBackground({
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
        painter: _PrismaticPainter(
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

class _DichroicShardSpec {
  final double nx;
  final double ny;
  final double sizeRatio;
  final double aspect;
  final double baseAngle;
  final double swayAngle;
  final double driftX;
  final double driftY;
  final int spectrumIndex;
  final double phase;

  const _DichroicShardSpec({
    required this.nx,
    required this.ny,
    required this.sizeRatio,
    required this.aspect,
    required this.baseAngle,
    required this.swayAngle,
    required this.driftX,
    required this.driftY,
    required this.spectrumIndex,
    required this.phase,
  });
}

class _SpectralMoteSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final int spectrumIndex;

  const _SpectralMoteSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.spectrumIndex,
  });
}

class _PrismaticPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _obsidianTop = Color(0xFF14172B);
  static const Color _obsidianMid = Color(0xFF0C0D18);
  static const Color _obsidianEdge = Color(0xFF07080F);
  static const Color _opticalWhite = Color(0xFFF7F8FF);

  static const List<Color> _spectrum = [
    Color(0xFFFF5B7F), // Ruby
    Color(0xFFFFAE42), // Amber
    Color(0xFFFFE45E), // Solar
    Color(0xFF4AE396), // Emerald
    Color(0xFF38E4FF), // Cyan
    Color(0xFF7B8CFF), // Indigo
    Color(0xFFE864D4), // Orchid
  ];

  // Outer-perimeter dichroic glass diamond facets (keeps center workspace quiet).
  static const List<_DichroicShardSpec> _shards = [
    _DichroicShardSpec(
      nx: 0.88,
      ny: 0.22,
      sizeRatio: 0.068,
      aspect: 0.58,
      baseAngle: 0.24,
      swayAngle: 0.08,
      driftX: 10,
      driftY: 14,
      spectrumIndex: 4,
      phase: 0.0,
    ),
    _DichroicShardSpec(
      nx: 0.92,
      ny: 0.68,
      sizeRatio: 0.056,
      aspect: 0.62,
      baseAngle: -0.35,
      swayAngle: 0.10,
      driftX: 12,
      driftY: 10,
      spectrumIndex: 6,
      phase: 1.4,
    ),
    _DichroicShardSpec(
      nx: 0.11,
      ny: 0.78,
      sizeRatio: 0.064,
      aspect: 0.55,
      baseAngle: 0.42,
      swayAngle: 0.09,
      driftX: 10,
      driftY: 12,
      spectrumIndex: 0,
      phase: 2.7,
    ),
    _DichroicShardSpec(
      nx: 0.22,
      ny: 0.88,
      sizeRatio: 0.042,
      aspect: 0.66,
      baseAngle: -0.20,
      swayAngle: 0.11,
      driftX: 8,
      driftY: 10,
      spectrumIndex: 3,
      phase: 3.9,
    ),
    _DichroicShardSpec(
      nx: 0.78,
      ny: 0.86,
      sizeRatio: 0.046,
      aspect: 0.60,
      baseAngle: 0.18,
      swayAngle: 0.08,
      driftX: 9,
      driftY: 11,
      spectrumIndex: 2,
      phase: 5.1,
    ),
  ];

  static final List<_SpectralMoteSpec> _motes = List.unmodifiable(
    List.generate(28, (i) {
      final rng = math.Random(1672 + i * 47); // Year of Newton's Opticks paper
      return _SpectralMoteSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.3 + rng.nextDouble() * 1.9,
        swayAmp: 8.0 + rng.nextDouble() * 14.0,
        spectrumIndex: i % _spectrum.length,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;
  final Path _path = Path();

  _PrismaticPainter({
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

    _paintObsidianVoid(canvas, size, phase);
    _paintNewtonianPrismAndSpectrum(canvas, size, unit, phase);
    _paintDichroicShards(canvas, size, unit, phase);
    _paintSpectralMotes(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintObsidianVoid(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.24, size.height * 0.24),
      size.longestSide * 0.92,
      const [_obsidianTop, _obsidianMid, _obsidianEdge],
      const [0.0, 0.48, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.84 + 0.16 * (0.5 + 0.5 * math.sin(phase));

    void causticWash(Offset center, double r, Color col, double alpha) {
      _fillPaint.shader = ui.Gradient.radial(
        center,
        r,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(center, r, _fillPaint);
    }

    // Opposite-corner zero-blur spectral edge washes
    causticWash(
      Offset(size.width * 0.86, size.height * 0.20),
      size.longestSide * 0.38,
      accentColor,
      (0.08 * pulse * scale).clamp(0.0, 0.13),
    );
    causticWash(
      Offset(size.width * 0.14, size.height * 0.84),
      size.longestSide * 0.36,
      primaryColor,
      (0.075 * pulse * scale).clamp(0.0, 0.12),
    );
    causticWash(
      Offset(size.width * 0.52, size.height * 0.04),
      size.width * 0.48,
      const Color(0xFF7B8CFF),
      (0.06 * pulse * scale).clamp(0.0, 0.10),
    );
    _fillPaint.shader = null;
  }

  /// Renders a clean geometric glass prism in the upper-left margin splitting
  /// an incident white beam into a calm 7-band refracted spectral fan.
  void _paintNewtonianPrismAndSpectrum(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final breath = 0.84 + 0.16 * (0.5 + 0.5 * math.sin(phase));
    final tilt = math.sin(phase) * 0.035;

    final prismCenter = Offset(size.width * 0.16, size.height * 0.26);
    final prismR = (unit * 0.085).clamp(24.0, 62.0);

    // Equilateral glass prism vertices
    Offset vert(double deg) {
      final a = deg * math.pi / 180.0 + tilt;
      return prismCenter + Offset(math.cos(a) * prismR, math.sin(a) * prismR);
    }

    final vTop = vert(-90);
    final vRight = vert(30);
    final vLeft = vert(150);

    // 1. Incident pure-white light beam from upper-left edge hitting left prism face
    final entryPt = Offset.lerp(vTop, vLeft, 0.56)!;
    final beamOrigin = Offset(0, entryPt.dy + size.height * 0.08);
    _strokePaint
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7.0
      ..shader = ui.Gradient.linear(
        beamOrigin,
        entryPt,
        [
          _opticalWhite.withValues(alpha: 0.0),
          _opticalWhite.withValues(alpha: (0.09 * breath * scale).clamp(0.0, 0.14)),
        ],
      );
    canvas.drawLine(beamOrigin, entryPt, _strokePaint);

    _strokePaint
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.linear(
        beamOrigin,
        entryPt,
        [
          _opticalWhite.withValues(alpha: 0.03),
          _opticalWhite.withValues(alpha: (0.42 * breath * scale).clamp(0.0, 0.55)),
        ],
      );
    canvas.drawLine(beamOrigin, entryPt, _strokePaint);
    _strokePaint.shader = null;

    // 2. Refracted 7-band spectral light fan exiting right face of prism
    final exitTop = Offset.lerp(vTop, vRight, 0.42)!;
    final exitBot = Offset.lerp(vTop, vRight, 0.72)!;
    final fanLen = size.width * 0.78;
    const baseFanAngle = -0.10;
    const fanSpread = 0.34;

    for (var i = 0; i < _spectrum.length; i++) {
      final f0 = i / _spectrum.length;
      final f1 = (i + 1) / _spectrum.length;
      final start0 = Offset.lerp(exitTop, exitBot, f0)!;
      final start1 = Offset.lerp(exitTop, exitBot, f1)!;

      final wave = math.sin(phase + i * 0.45) * 0.012;
      final a0 = baseFanAngle + (f0 - 0.32) * fanSpread + wave;
      final a1 = baseFanAngle + (f1 - 0.32) * fanSpread + wave;
      final end0 = start0 + Offset(math.cos(a0) * fanLen, math.sin(a0) * fanLen);
      final end1 = start1 + Offset(math.cos(a1) * fanLen, math.sin(a1) * fanLen);

      _path
        ..reset()
        ..moveTo(start0.dx, start0.dy)
        ..lineTo(end0.dx, end0.dy)
        ..lineTo(end1.dx, end1.dy)
        ..lineTo(start1.dx, start1.dy)
        ..close();

      final col = _spectrum[i];
      final bandAlpha = (0.068 * breath * scale).clamp(0.0, 0.11);
      _fillPaint.shader = ui.Gradient.linear(
        Offset.lerp(start0, start1, 0.5)!,
        Offset.lerp(end0, end1, 0.5)!,
        [
          col.withValues(alpha: bandAlpha),
          col.withValues(alpha: bandAlpha * 0.35),
          Colors.transparent,
        ],
        const [0.0, 0.45, 1.0],
      );
      canvas.drawPath(_path, _fillPaint);
    }
    _fillPaint.shader = null;

    // 3. Internal dispersive glass ray + translucent glass prism body
    final internalMid = Offset.lerp(exitTop, exitBot, 0.5)!;
    _path
      ..reset()
      ..moveTo(entryPt.dx, entryPt.dy)
      ..lineTo(exitTop.dx, exitTop.dy)
      ..lineTo(exitBot.dx, exitBot.dy)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      entryPt,
      internalMid,
      [
        _opticalWhite.withValues(alpha: (0.18 * breath * scale).clamp(0.0, 0.26)),
        accentColor.withValues(alpha: (0.10 * breath * scale).clamp(0.0, 0.16)),
      ],
    );
    canvas.drawPath(_path, _fillPaint);

    // Prism body fill
    _path
      ..reset()
      ..moveTo(vTop.dx, vTop.dy)
      ..lineTo(vRight.dx, vRight.dy)
      ..lineTo(vLeft.dx, vLeft.dy)
      ..close();
    _fillPaint.shader = ui.Gradient.linear(
      vTop,
      Offset.lerp(vLeft, vRight, 0.5)!,
      [
        _opticalWhite.withValues(alpha: (0.10 * scale).clamp(0.0, 0.15)),
        primaryColor.withValues(alpha: (0.05 * scale).clamp(0.0, 0.09)),
        accentColor.withValues(alpha: (0.07 * scale).clamp(0.0, 0.11)),
      ],
      const [0.0, 0.55, 1.0],
    );
    canvas.drawPath(_path, _fillPaint);
    _fillPaint.shader = null;

    // Specular glass edge outline + inner bevel facet
    _strokePaint
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.miter
      ..color = _opticalWhite.withValues(alpha: (0.34 * breath * scale).clamp(0.0, 0.48));
    canvas.drawPath(_path, _strokePaint);

    _strokePaint
      ..strokeWidth = 0.85
      ..color = accentColor.withValues(alpha: (0.24 * scale).clamp(0.0, 0.34));
    canvas.drawLine(vTop, prismCenter, _strokePaint);
    canvas.drawLine(vRight, prismCenter, _strokePaint);
    canvas.drawLine(vLeft, prismCenter, _strokePaint);

    // Subtle refraction point glint at entry vertex
    _fillPaint.shader = ui.Gradient.radial(
      entryPt,
      14.0,
      [
        _opticalWhite.withValues(alpha: (0.40 * breath * scale).clamp(0.0, 0.52)),
        Colors.transparent,
      ],
    );
    canvas.drawCircle(entryPt, 14.0, _fillPaint);
    _fillPaint.shader = null;
  }

  /// Floating minimalist dichroic glass diamond facets along the outer margins.
  void _paintDichroicShards(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    for (final s in _shards) {
      final cx = s.nx * size.width + math.sin(phase + s.phase) * s.driftX * scale;
      final cy = s.ny * size.height + math.cos(phase + s.phase) * s.driftY * scale;
      final r = s.sizeRatio * unit * scale;
      final rx = r * s.aspect;
      final rot = s.baseAngle + math.sin(phase + s.phase) * s.swayAngle;
      final colA = _spectrum[s.spectrumIndex];
      final colB = _spectrum[(s.spectrumIndex + 2) % _spectrum.length];
      final shimmer = 0.65 + 0.35 * (0.5 + 0.5 * math.sin(phase * 2 + s.phase));

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rot);

      _path
        ..reset()
        ..moveTo(0, -r)
        ..lineTo(rx, 0)
        ..lineTo(0, r)
        ..lineTo(-rx, 0)
        ..close();

      _fillPaint.shader = ui.Gradient.linear(
        Offset(-rx, -r),
        Offset(rx, r),
        [
          colA.withValues(alpha: (0.10 * shimmer * scale).clamp(0.0, 0.16)),
          colB.withValues(alpha: (0.05 * shimmer * scale).clamp(0.0, 0.09)),
        ],
      );
      canvas.drawPath(_path, _fillPaint);
      _fillPaint.shader = null;

      _strokePaint
        ..strokeWidth = 1.1
        ..color = colA.withValues(alpha: (0.28 * shimmer * scale).clamp(0.0, 0.40));
      canvas.drawPath(_path, _strokePaint);

      // Internal facet axis
      _strokePaint
        ..strokeWidth = 0.75
        ..color = _opticalWhite.withValues(alpha: (0.20 * shimmer * scale).clamp(0.0, 0.30));
      canvas.drawLine(Offset(0, -r), Offset(0, r), _strokePaint);
      canvas.restore();
    }
  }

  /// Zero-blur rising spectral light motes with gentle optical glint.
  void _paintSpectralMotes(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 18.0;
    final travelY = size.height + margin * 2.0;

    for (final m in _motes) {
      final life = (t + m.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final twinkle = 0.50 + 0.50 * math.sin(phase * 3 + m.phase * _tau);
      final x = m.nx * size.width + math.sin(phase + m.phase * _tau) * m.swayAmp;
      final col = _spectrum[m.spectrumIndex];
      final alpha = (0.46 * edgeFade * twinkle * scale).clamp(0.0, 0.60);

      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y),
        m.radius * 3.0,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(Offset(x, y), m.radius * 3.0, _fillPaint);

      // Tiny crisp white glint core on peak twinkle
      if (twinkle > 0.80) {
        _fillPaint
          ..shader = null
          ..color = _opticalWhite.withValues(alpha: (0.45 * edgeFade * scale).clamp(0.0, 0.6));
        canvas.drawCircle(Offset(x, y), m.radius * 0.45, _fillPaint);
      }
    }
    _fillPaint.shader = null;
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.80,
      [
        Colors.transparent,
        Colors.black.withValues(alpha: (0.36 * intensity).clamp(0.0, 0.52)),
      ],
      const [0.54, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _PrismaticPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
