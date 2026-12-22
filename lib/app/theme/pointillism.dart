import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/pointillism_flagship.dart';
import 'theme.dart';

// ============================================================================
// POINTILLISM THEME BUILDER — NEO-IMPRESSIONIST SEURAT GALLERY ATELIER
// ============================================================================

AppTheme buildPointillismTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.playfairDisplayTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.sourceSerif4TextTheme);

  // Seurat Ultramarine Cobalt (~7.1:1 with canvas white & surface) + Signac Burnt Vermilion (~5.3:1).
  const primary = Color(0xFF2E548E);
  const primaryVariant = Color(0xFF1F3B68);
  const accent = Color(0xFFAE4614);
  const background = Color(0xFFF4EFE4);
  const surface = Color(0xFFFAF6EE);
  const surfaceVariant = Color(0xFFEFE8DB);
  const textPrimary = Color(0xFF241E14);
  const textSecondary = Color(0xFF53493B);

  return AppTheme(
    type: ThemeType.pointillism,
    isDark: false,

    // Primary: Seurat ultramarine cobalt
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFFFAF7F0),

    // Accent: Signac burnt vermilion ochre
    accentColor: accent,
    onAccent: const Color(0xFFFAF7F0),

    // Backgrounds: primed warm linen canvas ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm walnut charcoal ink
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF8F8576),

    // UI colors
    divider: const Color(0xFFD6CCB9),
    toolbarColor: surface,
    error: const Color(0xFFB33939),
    success: const Color(0xFF3A7348),
    warning: const Color(0xFF9C6414),

    // Grid colors
    gridLine: const Color(0xFFD6CCB9),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x282E548E),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Playfair Display museum headings + Source Serif 4 editorial body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.35,
      ),
      titleMedium: bodyTextTheme.titleMedium!.copyWith(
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
    geometry: AppThemeGeometry.pointillism,
    flagship: buildPointillismFlagshipConfig(),
  );
}

// ============================================================================
// POINTILLISM BACKGROUND — BATCHED drawRawPoints NEO-IMPRESSIONIST CANVAS
// ============================================================================

class PointillismBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const PointillismBackground({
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
        painter: _PointillismPainter(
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

class _StippleBatch {
  final Color color;
  final double strokeWidth;
  final double baseAlpha;
  final double phaseOffset;
  final double swayX;
  final double swayY;
  // Interleaved normalized coordinates [nx0, ny0, nx1, ny1, ...]
  final Float32List normCoords;

  const _StippleBatch({
    required this.color,
    required this.strokeWidth,
    required this.baseAlpha,
    required this.phaseOffset,
    required this.swayX,
    required this.swayY,
    required this.normCoords,
  });
}

class _FloatingSpeck {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final int pigmentIndex;

  const _FloatingSpeck({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.pigmentIndex,
  });
}

class _PointillismPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _linenSun = Color(0xFFFCF8EE);
  static const Color _linenBase = Color(0xFFF4EFE4);
  static const Color _linenWarm = Color(0xFFEBE2D1);

  static const List<Color> _pigments = [
    Color(0xFF2E548E), // 0 Ultramarine
    Color(0xFF4B84C4), // 1 Cerulean
    Color(0xFF7C62A6), // 2 Iris Violet
    Color(0xFF4D8A5A), // 3 Viridian
    Color(0xFF7AA86B), // 4 Meadow Sage
    Color(0xFFE0B43E), // 5 Chrome Gold
    Color(0xFFD86730), // 6 Vermilion
    Color(0xFFC45A72), // 7 Rose Madder
  ];

  // Precomputed once at class load — zero per-frame Random allocations.
  static final List<_StippleBatch> _batches = _buildBatches();

  static final List<_FloatingSpeck> _specks = List.unmodifiable(
    List.generate(22, (i) {
      final rng = math.Random(1884 + i * 37); // Year Seurat began La Grande Jatte
      return _FloatingSpeck(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.5 + rng.nextDouble() * 1.6,
        swayAmp: 7.0 + rng.nextDouble() * 12.0,
        pigmentIndex: i % _pigments.length,
      );
    }),
  );

  static List<_StippleBatch> _buildBatches() {
    final rng = math.Random(1886); // La Grande Jatte exhibition year

    Float32List makeBand({
      required int count,
      required double xMin,
      required double xMax,
      required double yMin,
      required double yMax,
      double edgeBias = 0.0,
    }) {
      final out = Float32List(count * 2);
      for (var i = 0; i < count; i++) {
        var u = rng.nextDouble();
        var v = rng.nextDouble();
        if (edgeBias > 0) {
          v = math.pow(v, edgeBias).toDouble();
        }
        out[i * 2] = xMin + u * (xMax - xMin);
        out[i * 2 + 1] = yMin + v * (yMax - yMin);
      }
      return out;
    }

    Float32List makeSunArc(int count) {
      final out = Float32List(count * 2);
      for (var i = 0; i < count; i++) {
        final a = rng.nextDouble() * _tau;
        final d = math.sqrt(rng.nextDouble());
        out[i * 2] = (0.78 + math.cos(a) * d * 0.16).clamp(0.0, 1.0);
        out[i * 2 + 1] = (0.14 + math.sin(a) * d * 0.11).clamp(0.0, 1.0);
      }
      return out;
    }

    return List.unmodifiable([
      // 1. Upper impressionist sky stipple band (ultramarine, cerulean, violet)
      _StippleBatch(
        color: _pigments[1],
        strokeWidth: 4.2,
        baseAlpha: 0.24,
        phaseOffset: 0.0,
        swayX: 1.8,
        swayY: 0.8,
        normCoords: makeBand(count: 95, xMin: 0.0, xMax: 1.0, yMin: 0.0, yMax: 0.24, edgeBias: 1.5),
      ),
      _StippleBatch(
        color: _pigments[0],
        strokeWidth: 3.6,
        baseAlpha: 0.19,
        phaseOffset: 0.9,
        swayX: 1.5,
        swayY: 0.7,
        normCoords: makeBand(count: 70, xMin: 0.0, xMax: 1.0, yMin: 0.0, yMax: 0.19, edgeBias: 1.6),
      ),
      _StippleBatch(
        color: _pigments[2],
        strokeWidth: 3.4,
        baseAlpha: 0.17,
        phaseOffset: 1.8,
        swayX: 1.4,
        swayY: 0.7,
        normCoords: makeBand(count: 55, xMin: 0.0, xMax: 0.72, yMin: 0.0, yMax: 0.16, edgeBias: 1.4),
      ),

      // 2. Warm sunlit afternoon glow in upper-right sky (chrome gold & vermilion)
      _StippleBatch(
        color: _pigments[5],
        strokeWidth: 4.5,
        baseAlpha: 0.28,
        phaseOffset: 2.3,
        swayX: 1.2,
        swayY: 1.2,
        normCoords: makeSunArc(52),
      ),
      _StippleBatch(
        color: _pigments[6],
        strokeWidth: 3.2,
        baseAlpha: 0.20,
        phaseOffset: 3.1,
        swayX: 1.1,
        swayY: 1.0,
        normCoords: makeSunArc(30),
      ),

      // 3. Framing parkland cypress & sunlit foliage along left & right edges
      _StippleBatch(
        color: _pigments[3],
        strokeWidth: 4.8,
        baseAlpha: 0.24,
        phaseOffset: 0.6,
        swayX: 2.0,
        swayY: 1.4,
        normCoords: makeBand(count: 68, xMin: 0.0, xMax: 0.14, yMin: 0.18, yMax: 0.78),
      ),
      _StippleBatch(
        color: _pigments[4],
        strokeWidth: 4.0,
        baseAlpha: 0.24,
        phaseOffset: 1.4,
        swayX: 2.2,
        swayY: 1.4,
        normCoords: makeBand(count: 56, xMin: 0.0, xMax: 0.17, yMin: 0.22, yMax: 0.76),
      ),
      _StippleBatch(
        color: _pigments[3],
        strokeWidth: 4.6,
        baseAlpha: 0.23,
        phaseOffset: 2.5,
        swayX: 2.0,
        swayY: 1.4,
        normCoords: makeBand(count: 60, xMin: 0.86, xMax: 1.0, yMin: 0.24, yMax: 0.80),
      ),
      _StippleBatch(
        color: _pigments[7],
        strokeWidth: 3.3,
        baseAlpha: 0.18,
        phaseOffset: 3.8,
        swayX: 1.6,
        swayY: 1.2,
        normCoords: makeBand(count: 34, xMin: 0.85, xMax: 1.0, yMin: 0.30, yMax: 0.78),
      ),

      // 4. Shimmering Seine water reflections along the lower margin
      _StippleBatch(
        color: _pigments[0],
        strokeWidth: 4.6,
        baseAlpha: 0.24,
        phaseOffset: 0.4,
        swayX: 4.5,
        swayY: 0.8,
        normCoords: makeBand(count: 85, xMin: 0.0, xMax: 1.0, yMin: 0.80, yMax: 1.0),
      ),
      _StippleBatch(
        color: _pigments[1],
        strokeWidth: 4.2,
        baseAlpha: 0.25,
        phaseOffset: 1.7,
        swayX: 5.0,
        swayY: 0.9,
        normCoords: makeBand(count: 80, xMin: 0.0, xMax: 1.0, yMin: 0.82, yMax: 1.0),
      ),
      _StippleBatch(
        color: _pigments[5],
        strokeWidth: 3.6,
        baseAlpha: 0.26,
        phaseOffset: 2.9,
        swayX: 4.0,
        swayY: 0.7,
        normCoords: makeBand(count: 42, xMin: 0.55, xMax: 0.96, yMin: 0.83, yMax: 0.98),
      ),
      _StippleBatch(
        color: _pigments[6],
        strokeWidth: 3.2,
        baseAlpha: 0.20,
        phaseOffset: 4.2,
        swayX: 3.6,
        swayY: 0.7,
        normCoords: makeBand(count: 28, xMin: 0.06, xMax: 0.45, yMin: 0.85, yMax: 0.99),
      ),
    ]);
  }

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _pointsPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  // Reused scratch buffer for batched drawRawPoints calls.
  Float32List _scratch = Float32List(256);

  _PointillismPainter({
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

    _paintPrimedLinen(canvas, size, phase);
    _paintStippleLandscape(canvas, size, phase);
    _paintFloatingSpecks(canvas, size, t, phase);
    _paintLinenVignette(canvas, size);
  }

  void _paintPrimedLinen(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.74, size.height * 0.18),
      size.longestSide * 0.95,
      const [_linenSun, _linenBase, _linenWarm],
      const [0.0, 0.52, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Whisper-soft warm afternoon sun wash in upper right
    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(phase));
    final sunCenter = Offset(size.width * 0.78, size.height * 0.15);
    final sunR = size.longestSide * 0.34;
    _fillPaint.shader = ui.Gradient.radial(
      sunCenter,
      sunR,
      [
        _pigments[5].withValues(alpha: (0.09 * pulse * scale).clamp(0.0, 0.14)),
        Colors.transparent,
      ],
    );
    canvas.drawCircle(sunCenter, sunR, _fillPaint);
    _fillPaint.shader = null;
  }

  void _paintStippleLandscape(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.35, 1.3);

    for (final batch in _batches) {
      final norm = batch.normCoords;
      final len = norm.length;
      if (_scratch.length < len) {
        _scratch = Float32List(len);
      }

      final dx = math.sin(phase + batch.phaseOffset) * batch.swayX * scale;
      final dy = math.cos(phase + batch.phaseOffset) * batch.swayY * scale;
      final pulse = 0.84 + 0.16 * (0.5 + 0.5 * math.sin(phase + batch.phaseOffset));

      for (var i = 0; i < len; i += 2) {
        _scratch[i] = norm[i] * size.width + dx;
        _scratch[i + 1] = norm[i + 1] * size.height + dy;
      }

      _pointsPaint
        ..strokeWidth = (batch.strokeWidth * scale).clamp(2.0, 7.0)
        ..color = batch.color.withValues(alpha: (batch.baseAlpha * pulse * scale).clamp(0.0, 0.42));

      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(_scratch, 0, len),
        _pointsPaint,
      );
    }
  }

  void _paintFloatingSpecks(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 16.0;
    final travelY = size.height + margin * 2.0;

    for (final s in _specks) {
      final life = (t + s.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final pulse = 0.60 + 0.40 * math.sin(phase * 2 + s.phase * _tau);
      final x = s.nx * size.width + math.sin(phase + s.phase * _tau) * s.swayAmp;

      _fillPaint.color = _pigments[s.pigmentIndex].withValues(
        alpha: (0.28 * edgeFade * pulse * scale).clamp(0.0, 0.40),
      );
      canvas.drawCircle(Offset(x, y), s.radius * scale, _fillPaint);
    }
  }

  void _paintLinenVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.82,
      [
        Colors.transparent,
        const Color(0xFF4A3D2B).withValues(alpha: (0.10 * intensity).clamp(0.0, 0.16)),
      ],
      const [0.58, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _PointillismPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
