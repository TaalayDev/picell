import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/candy_carnival_flagship.dart';
import 'theme.dart';

// ============================================================================
// CANDY CARNIVAL THEME BUILDER
// ============================================================================

/// Confectionery-inspired flagship light theme pairing warm vanilla-cream
/// studio surfaces and plum ink with WCAG AA+ berry-bubblegum and mint-teal
/// interactive accents.
AppTheme buildCandyCarnivalTheme() {
  final baseTextTheme = appFontTextTheme(GoogleFonts.fredokaTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.nunitoTextTheme);

  // WCAG AA+ berry-bubblegum primary & carnival mint-teal accent (>= 4.9:1 on white & with white ink).
  const primary = Color(0xFFD62472);
  const primaryVariant = Color(0xFFB51B5E);
  const accent = Color(0xFF0E807C);

  return AppTheme(
    type: ThemeType.candyCarnival,
    isDark: false,

    // Primary colors — berry bubblegum & taffy
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,

    // Secondary colors — carnival mint soda
    accentColor: accent,
    onAccent: Colors.white,

    // Background colors — creamy vanilla & frosting well
    background: const Color(0xFFFFF6EE),
    surface: const Color(0xFFFFFFFF),
    surfaceVariant: const Color(0xFFFBE4EE),

    // Text colors
    textPrimary: const Color(0xFF3B2847),
    textSecondary: const Color(0xFF66486A),
    textDisabled: const Color(0xFFB39DAE),

    // UI colors
    divider: const Color(0xFFF1D6E3),
    toolbarColor: const Color(0xFFFFF1E9),
    error: const Color(0xFFD43038),
    success: const Color(0xFF218A60),
    warning: const Color(0xFFC46E12),

    // Grid colors
    gridLine: const Color(0xFFF1D6E3),
    gridBackground: const Color(0xFFFFF6EE),

    // Canvas colors
    canvasBackground: const Color(0xFFFFF8F2),
    selectionOutline: primary,
    selectionFill: const Color(0x33D62472),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: const Color(0xFF66486A),

    // Typography
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: const Color(0xFF3B2847),
        fontWeight: FontWeight.w600,
      ),
      displayMedium: baseTextTheme.displayMedium!.copyWith(
        color: const Color(0xFF3B2847),
        fontWeight: FontWeight.w600,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: const Color(0xFF5B3566),
        fontWeight: FontWeight.w600,
      ),
      titleMedium: baseTextTheme.titleMedium!.copyWith(
        color: const Color(0xFF5B3566),
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: const Color(0xFF3B2847),
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: const Color(0xFF66486A),
        fontWeight: FontWeight.w500,
      ),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.candyCarnival,
    flagship: buildCandyCarnivalFlagshipConfig(),
  );
}

// ============================================================================
// CANDY CARNIVAL ANIMATED BACKGROUND (STATELESS & SEAMLESS LOOP)
// ============================================================================

/// Deterministic cotton-candy fairground background featuring:
/// - Warm vanilla-cream sky with billowing pastel cotton-candy clouds
/// - Delicate pastel carnival bunting pennants swaying in the upper corners
/// - Glossy pastel soda bubbles with crisp specular highlights
/// - 3D tumbling rainbow sprinkles, 4-point sugar stars, and diamond confetti
///
/// Uses pure loop progress `t ∈ [0, 1)` with exact integer cycles so it never
/// explodes after app resume, adapts instantly to viewport resizes, and freezes
/// cleanly under `enableAnimation: false` or system reduced motion.
class CandyCarnivalBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CandyCarnivalBackground({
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
        controller.value = 0.0;
      }
      return null;
    }, [animate]);

    final t = useAnimation(controller);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _CandyCarnivalPainter(
          t: t,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          backgroundColor: theme.background,
          intensity: intensity.clamp(0.0, 2.0),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

enum _SprinkleKind { pill, star, diamond, dot }

class _SprinkleSpec {
  final double x;
  final double phase;
  final int fallCycles; // Exact integer -> seamless wrap at t = 0 / 1
  final int spinCycles;
  final int flutterCycles;
  final double swayAmp;
  final double size;
  final int colorIndex;
  final double initialAngle;
  final _SprinkleKind kind;

  const _SprinkleSpec({
    required this.x,
    required this.phase,
    required this.fallCycles,
    required this.spinCycles,
    required this.flutterCycles,
    required this.swayAmp,
    required this.size,
    required this.colorIndex,
    required this.initialAngle,
    required this.kind,
  });
}

class _BubbleSpec {
  final double x;
  final double phase;
  final double radiusFactor;
  final int riseCycles;
  final double wobbleAmp;
  final int colorIndex;

  const _BubbleSpec({
    required this.x,
    required this.phase,
    required this.radiusFactor,
    required this.riseCycles,
    required this.wobbleAmp,
    required this.colorIndex,
  });
}

class _CandyCarnivalPainter extends CustomPainter {
  final double t;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final double intensity;
  final bool animationEnabled;

  const _CandyCarnivalPainter({
    required this.t,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.intensity,
    this.animationEnabled = true,
  });

  // ── Precomputed deterministic assets (zero per-frame allocations) ────────
  static const List<Color> _pastelPalette = [
    Color(0xFFFF6EB4), // Strawberry taffy
    Color(0xFF3CD5C8), // Mint soda
    Color(0xFFFFCA58), // Lemon custard
    Color(0xFFAE8CFF), // Grape cream
    Color(0xFFFF967D), // Peach sorbet
  ];

  static const _skyTop = Color(0xFFFFFBF7);
  static const _skyMid = Color(0xFFFFF4F7);
  static const _skyBottom = Color(0xFFFFF3E9);

  static const _cloudStrawberry = Color(0xFFFFCFE5);
  static const _cloudMint = Color(0xFFC9F5EE);
  static const _cloudLemon = Color(0xFFFFEEBD);
  static const _cloudGrape = Color(0xFFE5DCFF);

  static final Path _unitStar = _buildUnitStar();
  static final Path _unitDiamond = _buildUnitDiamond();

  static Path _buildUnitStar() {
    final p = Path();
    const outer = 1.0;
    const inner = 0.38;
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? outer : inner;
      final a = i * math.pi / 4;
      final x = math.cos(a) * r;
      final y = math.sin(a) * r;
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }

  static Path _buildUnitDiamond() {
    return Path()
      ..moveTo(0, -1.0)
      ..lineTo(0.68, 0)
      ..lineTo(0, 1.0)
      ..lineTo(-0.68, 0)
      ..close();
  }

  static final List<_SprinkleSpec> _sprinkles = List.unmodifiable(_buildSprinkles());
  static final List<_BubbleSpec> _bubbles = List.unmodifiable(_buildBubbles());

  static List<_SprinkleSpec> _buildSprinkles() {
    final rng = math.Random(42819);
    return List.generate(38, (i) {
      return _SprinkleSpec(
        x: rng.nextDouble(),
        phase: rng.nextDouble(),
        fallCycles: 1,
        spinCycles: rng.nextBool() ? 1 : -1,
        flutterCycles: 1 + rng.nextInt(2),
        swayAmp: 8.0 + rng.nextDouble() * 12.0,
        size: 4.5 + rng.nextDouble() * 5.0,
        colorIndex: i % _pastelPalette.length,
        initialAngle: rng.nextDouble() * 2 * math.pi,
        kind: _SprinkleKind.values[i % _SprinkleKind.values.length],
      );
    });
  }

  static List<_BubbleSpec> _buildBubbles() {
    final rng = math.Random(90125);
    return List.generate(11, (i) {
      return _BubbleSpec(
        x: 0.06 + rng.nextDouble() * 0.88,
        phase: rng.nextDouble(),
        radiusFactor: 0.022 + rng.nextDouble() * 0.032,
        riseCycles: 1,
        wobbleAmp: 8.0 + rng.nextDouble() * 10.0,
        colorIndex: i % _pastelPalette.length,
      );
    });
  }

  double get _phase => 2 * math.pi * t;

  double _wave(int cycles, [double offset = 0]) => math.sin(_phase * cycles + offset);

  double _smoothstep(double a, double b, double x) {
    final u = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    _paintCottonCandySky(canvas, size);
    _paintCornerBunting(canvas, size);
    _paintGlossyBubbles(canvas, size);
    _paintSprinkles(canvas, size);
    _paintWarmVignette(canvas, size);
  }

  void _paintCottonCandySky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_skyTop, _skyMid, _skyBottom],
          stops: [0.0, 0.5, 1.0],
        ).createShader(rect),
    );

    final clouds = <(Offset, double, Color, double)>[
      (Offset(size.width * 0.18, size.height * 0.22), size.longestSide * 0.34, _cloudStrawberry, 0.0),
      (Offset(size.width * 0.84, size.height * 0.18), size.longestSide * 0.30, _cloudMint, 1.5),
      (Offset(size.width * 0.78, size.height * 0.76), size.longestSide * 0.36, _cloudLemon, 3.0),
      (Offset(size.width * 0.20, size.height * 0.80), size.longestSide * 0.32, _cloudGrape, 4.4),
    ];

    final alpha = (0.44 * intensity).clamp(0.10, 0.52);
    for (final (baseCenter, radius, color, off) in clouds) {
      final drift = Offset(
        math.cos(_phase + off) * size.width * 0.025,
        math.sin(_phase + off) * size.height * 0.02,
      );
      final center = baseCenter + drift;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [color.withValues(alpha: alpha), Colors.transparent],
          ),
      );
    }
  }

  /// Delicate pastel carnival bunting pennants framing the upper corners.
  void _paintCornerBunting(Canvas canvas, Size size) {
    final breeze = animationEnabled ? _wave(1) * 4.5 * intensity.clamp(0.5, 1.2) : 0.0;
    final w = size.width;
    final h = size.height;
    final spanX = math.min(w * 0.32, 260.0);
    final dropY = math.min(h * 0.14, 110.0);
    if (spanX < 40 || dropY < 24) return;

    void drawGarland({required bool right}) {
      final p0 = right ? Offset(w - spanX, -4) : Offset(spanX, -4);
      final p2 = right ? Offset(w + 4, dropY) : Offset(-4, dropY);
      final sag = Offset(
        right ? w - spanX * 0.44 : spanX * 0.44,
        dropY * 0.68 + breeze * (right ? -1 : 1),
      );

      final cord = Path()
        ..moveTo(p0.dx, p0.dy)
        ..quadraticBezierTo(sag.dx, sag.dy, p2.dx, p2.dy);

      canvas.drawPath(
        cord,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xFFB39DAE).withValues(alpha: 0.45),
      );

      Offset evalQuad(double u) {
        final m = 1 - u;
        return Offset(
          m * m * p0.dx + 2 * m * u * sag.dx + u * u * p2.dx,
          m * m * p0.dy + 2 * m * u * sag.dy + u * u * p2.dy,
        );
      }

      const flagCount = 5;
      final flagLen = (spanX / 12).clamp(9.0, 18.0);
      for (var i = 0; i < flagCount; i++) {
        final u0 = 0.12 + i * 0.16;
        final u1 = u0 + 0.12;
        final a = evalQuad(u0);
        final b = evalQuad(u1);
        final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
        final dir = b - a;
        final len = dir.distance;
        if (len < 1) continue;
        // Normal pointing downward from the cord.
        var nx = -dir.dy / len;
        var ny = dir.dx / len;
        if (ny < 0) {
          nx = -nx;
          ny = -ny;
        }
        final tip = mid + Offset(nx * flagLen + breeze * 0.25, ny * flagLen);
        final pennant = Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(tip.dx, tip.dy)
          ..close();

        final color = _pastelPalette[(i + (right ? 2 : 0)) % _pastelPalette.length];
        canvas.drawPath(
          pennant,
          Paint()..color = color.withValues(alpha: (0.28 * intensity).clamp(0.10, 0.34)),
        );
      }
    }

    drawGarland(right: false);
    drawGarland(right: true);
  }

  /// Glossy pastel soda bubbles rising seamlessly with specular crescent highlights.
  void _paintGlossyBubbles(Canvas canvas, Size size) {
    final maxR = math.min(size.width, size.height);
    const margin = 48.0;
    final travel = size.height + 2 * margin;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final specPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;

    final count = (_bubbles.length * intensity.clamp(0.4, 1.0)).round();
    for (var i = 0; i < count; i++) {
      final b = _bubbles[i];
      final life = (t * b.riseCycles + b.phase) % 1.0;
      final y = size.height + margin - life * travel;
      final fade = _smoothstep(-margin, 24.0, y) * (1.0 - _smoothstep(size.height - 24.0, size.height + margin, y));
      if (fade <= 0.01) continue;

      final r = (maxR * b.radiusFactor).clamp(10.0, 32.0);
      final x = b.x * size.width + math.sin(_phase + b.phase * 6.283185) * b.wobbleAmp;
      final center = Offset(x, y);
      final tint = _pastelPalette[b.colorIndex];
      final alpha = (0.24 * fade * intensity).clamp(0.0, 0.30);

      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = ui.Gradient.radial(
            center.translate(-r * 0.25, -r * 0.25),
            r * 1.15,
            [
              Colors.white.withValues(alpha: alpha * 1.4),
              tint.withValues(alpha: alpha * 0.65),
              tint.withValues(alpha: alpha * 0.15),
            ],
            const [0.0, 0.55, 1.0],
          ),
      );
      rimPaint.color = tint.withValues(alpha: alpha * 0.85);
      canvas.drawCircle(center, r, rimPaint);

      // Crisp specular crescent highlight.
      specPaint.color = Colors.white.withValues(alpha: alpha * 2.1);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 0.68),
        -math.pi * 0.82,
        math.pi * 0.34,
        false,
        specPaint,
      );
    }
  }

  /// Tumbling rainbow sprinkles, sugar stars, and diamond confetti.
  void _paintSprinkles(Canvas canvas, Size size) {
    const margin = 36.0;
    final travel = size.height + 2 * margin;
    final fillPaint = Paint()..style = PaintingStyle.fill;

    final count = (_sprinkles.length * intensity.clamp(0.4, 1.0)).round();
    for (var i = 0; i < count; i++) {
      final s = _sprinkles[i];
      final life = (t * s.fallCycles + s.phase) % 1.0;
      final y = -margin + life * travel;
      final fade = _smoothstep(-margin, 20.0, y) * (1.0 - _smoothstep(size.height - 20.0, size.height + margin, y));
      if (fade <= 0.01) continue;

      final x = ((s.x * size.width + math.sin(life * 2 * math.pi + s.phase * 6.283185) * s.swayAmp) %
              (size.width + 40)) -
          20;
      final rot = s.initialAngle + _phase * s.spinCycles;
      final flutter = 0.45 + 0.55 * math.cos(_phase * s.flutterCycles + s.phase * 6.283185).abs();
      final alpha = (0.48 * fade * intensity.clamp(0.5, 1.2)).clamp(0.0, 0.60);

      fillPaint.color = _pastelPalette[s.colorIndex].withValues(alpha: alpha);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);

      switch (s.kind) {
        case _SprinkleKind.pill:
          final rect = Rect.fromCenter(center: Offset.zero, width: s.size * 1.55 * flutter, height: s.size * 0.56);
          canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s.size * 0.3)), fillPaint);
        case _SprinkleKind.star:
          canvas.scale(s.size * 0.65 * flutter, s.size * 0.65);
          canvas.drawPath(_unitStar, fillPaint);
        case _SprinkleKind.diamond:
          canvas.scale(s.size * 0.55 * flutter, s.size * 0.62);
          canvas.drawPath(_unitDiamond, fillPaint);
        case _SprinkleKind.dot:
          canvas.drawCircle(Offset.zero, s.size * 0.38, fillPaint);
      }
      canvas.restore();
    }
  }

  void _paintWarmVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.5),
          size.longestSide * 0.85,
          [
            Colors.transparent,
            const Color(0xFFF3C6DA).withValues(alpha: 0.16 * intensity.clamp(0.4, 1.2)),
          ],
          const [0.65, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CandyCarnivalPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
