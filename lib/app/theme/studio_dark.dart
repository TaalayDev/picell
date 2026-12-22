import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/studio_dark_flagship.dart';
import 'theme.dart';

// ============================================================================
// STUDIO DARK THEME BUILDER
// ============================================================================
//
// A machined, precision pro-design-tool aesthetic — hairline borders, a single
// luminous signal-blue accent, batched dot-grid & drafting calibration marks,
// and tabular monospace metadata. Restrained and distraction-free by design.

AppTheme buildStudioDarkTheme() {
  final baseTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);
  final monoTextTheme = appFontTextTheme(GoogleFonts.jetBrainsMonoTextTheme);

  // Luminous pro-studio signal blue (>= 6.0:1 with deep obsidian onPrimary & on all graphite surfaces).
  const primary = Color(0xFF4C9AFF);
  const textPrimary = Color(0xFFEDEDF0);
  const textSecondary = Color(0xFF9A9AA6);

  return AppTheme(
    type: ThemeType.studioDark,
    isDark: true,

    // Primary — single bold signal-blue accent
    primaryColor: primary,
    primaryVariant: const Color(0xFF1E63C4),
    onPrimary: const Color(0xFF0B0B0D),

    // Secondary — a lighter tint of the same hue, kept restrained
    accentColor: const Color(0xFF8ABFFF),
    onAccent: const Color(0xFF0B0B0D),

    // Background — true neutral graphite, no color tint
    background: const Color(0xFF0B0B0D),
    surface: const Color(0xFF131316),
    surfaceVariant: const Color(0xFF1C1C20),

    // Text
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF4E4E57),

    // UI colors
    divider: const Color(0xFF232327),
    toolbarColor: const Color(0xFF0F0F12),
    error: const Color(0xFFF2495C),
    success: const Color(0xFF34D399),
    warning: const Color(0xFFFBBF24),

    // Grid colors
    gridLine: const Color(0xFF1E1E22),
    gridBackground: const Color(0xFF131316),

    // Canvas colors
    canvasBackground: const Color(0xFF0B0B0D),
    selectionOutline: primary,
    selectionFill: const Color(0x334C9AFF),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Inter for body, JetBrains Mono for titles/labels
    textTheme: baseTextTheme.copyWith(
      displayLarge: monoTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.5,
      ),
      displayMedium: monoTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: monoTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: monoTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: baseTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: baseTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: monoTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.studioDark,
    flagship: buildStudioDarkFlagshipConfig(),
  );
}

// ============================================================================
// STUDIO DARK ANIMATED BACKGROUND — PRECISION DRAFTING STUDIO
// ============================================================================

class StudioDarkBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const StudioDarkBackground({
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
        painter: _StudioDarkPainter(
          animation: controller,
          primaryColor: theme.primaryColor,
          backgroundColor: theme.background,
          surfaceColor: theme.surface,
          intensity: intensity.clamp(0.0, 2.0),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _StudioDarkPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final double intensity;
  final bool animationEnabled;

  static const double _minorSpacing = 28.0;
  static const double _majorSpacing = _minorSpacing * 4.0; // 112px major drafting cell
  static const double _tau = math.pi * 2.0;

  // Size-cached batched dot-grid buffer -> 1 GPU drawRawPoints call per frame.
  static Size? _cachedDotSize;
  static Float32List? _cachedDotCoords;

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _linePaint = Paint()..style = PaintingStyle.stroke;
  final Paint _dotPaint = Paint()
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round;

  _StudioDarkPainter({
    required this.animation,
    required this.primaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  static Float32List _getDotCoords(Size size) {
    if (_cachedDotSize == size && _cachedDotCoords != null) {
      return _cachedDotCoords!;
    }
    final cols = ((size.width - _minorSpacing * 0.5) / _minorSpacing).floor().clamp(0, 240) + 1;
    final rows = ((size.height - _minorSpacing * 0.5) / _minorSpacing).floor().clamp(0, 240) + 1;
    final coords = Float32List(cols * rows * 2);
    var idx = 0;
    for (var r = 0; r < rows; r++) {
      final y = _minorSpacing * 0.5 + r * _minorSpacing;
      for (var c = 0; c < cols; c++) {
        coords[idx++] = _minorSpacing * 0.5 + c * _minorSpacing;
        coords[idx++] = y;
      }
    }
    _cachedDotSize = size;
    _cachedDotCoords = coords;
    return coords;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animationEnabled ? animation.value : 0.25;

    _paintBase(canvas, size);
    _paintDraftingGrid(canvas, size);
    _paintEdgeRulerTicks(canvas, size);
    _paintStudioLightAndSheen(canvas, size, t);
    _paintReticleCorners(canvas, size, t);
    _paintVignette(canvas, size);
  }

  void _paintBase(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, size.height),
      [
        backgroundColor,
        Color.lerp(backgroundColor, surfaceColor, 0.42)!,
      ],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;
  }

  void _paintDraftingGrid(Canvas canvas, Size size) {
    if (intensity <= 0.02) return;
    final scale = intensity.clamp(0.0, 1.5);

    // 1. Batched minor dot grid (single GPU draw call).
    final dots = _getDotCoords(size);
    if (dots.isNotEmpty) {
      _dotPaint.color = Colors.white.withValues(alpha: (0.042 * scale).clamp(0.0, 0.08));
      canvas.drawRawPoints(ui.PointMode.points, dots, _dotPaint);
    }

    // 2. Subtle major drafting hairlines every 112px.
    _linePaint
      ..strokeWidth = 0.75
      ..color = Colors.white.withValues(alpha: (0.022 * scale).clamp(0.0, 0.05));

    for (double x = _majorSpacing; x < size.width; x += _majorSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), _linePaint);
    }
    for (double y = _majorSpacing; y < size.height; y += _majorSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _linePaint);
    }

    // 3. Tiny '+' calibration crosshairs at major drafting intersections.
    _linePaint
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.075 * scale).clamp(0.0, 0.14));
    const arm = 3.5;
    for (double y = _majorSpacing; y < size.height; y += _majorSpacing) {
      for (double x = _majorSpacing; x < size.width; x += _majorSpacing) {
        canvas.drawLine(Offset(x - arm, y), Offset(x + arm, y), _linePaint);
        canvas.drawLine(Offset(x, y - arm), Offset(x, y + arm), _linePaint);
      }
    }
  }

  /// Subtle machined studio ruler ticks along the top and left outer edges.
  void _paintEdgeRulerTicks(Canvas canvas, Size size) {
    if (intensity <= 0.05 || size.shortestSide < 100) return;
    final scale = intensity.clamp(0.3, 1.3);

    // Top ruler ticks
    for (double x = _minorSpacing; x < size.width - _minorSpacing; x += _minorSpacing) {
      final isMajor = ((x / _minorSpacing).round() % 4) == 0;
      final tickLen = isMajor ? 7.0 : 3.5;
      _linePaint
        ..strokeWidth = isMajor ? 1.0 : 0.75
        ..color = (isMajor ? primaryColor : Colors.white)
            .withValues(alpha: (isMajor ? 0.14 : 0.055) * scale);
      canvas.drawLine(Offset(x, 0), Offset(x, tickLen), _linePaint);
    }

    // Left ruler ticks
    for (double y = _minorSpacing; y < size.height - _minorSpacing; y += _minorSpacing) {
      final isMajor = ((y / _minorSpacing).round() % 4) == 0;
      final tickLen = isMajor ? 7.0 : 3.5;
      _linePaint
        ..strokeWidth = isMajor ? 1.0 : 0.75
        ..color = (isMajor ? primaryColor : Colors.white)
            .withValues(alpha: (isMajor ? 0.14 : 0.055) * scale);
      canvas.drawLine(Offset(0, y), Offset(tickLen, y), _linePaint);
    }
  }

  void _paintStudioLightAndSheen(Canvas canvas, Size size, double t) {
    if (intensity <= 0.02) return;
    final scale = intensity.clamp(0.0, 1.4);

    // Soft overhead machined-aluminum studio keylight.
    final keyCenter = Offset(size.width * 0.5, -size.height * 0.05);
    final keyRadius = math.max(size.width, size.height) * 0.68;
    _fillPaint.shader = ui.Gradient.radial(
      keyCenter,
      keyRadius,
      [
        primaryColor.withValues(alpha: (0.052 * scale).clamp(0.0, 0.085)),
        Colors.transparent,
      ],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);

    // Seamless anodized diagonal sheen with smooth sin(pi*t) fade-in/out envelope.
    final envelope = math.sin(math.pi * t).clamp(0.0, 1.0);
    if (envelope > 0.005) {
      final span = size.width + size.height * 0.65;
      final offset = -size.height * 0.35 + t * span * 1.2;
      final start = Offset(offset, 0);
      final end = Offset(offset - size.height * 0.55, size.height);

      _fillPaint.shader = ui.Gradient.linear(
        start,
        end,
        [
          Colors.transparent,
          primaryColor.withValues(alpha: (0.048 * envelope * scale).clamp(0.0, 0.08)),
          Colors.white.withValues(alpha: (0.018 * envelope * scale).clamp(0.0, 0.03)),
          Colors.transparent,
        ],
        const [0.0, 0.45, 0.52, 1.0],
      );
      canvas.drawRect(Offset.zero & size, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintReticleCorners(Canvas canvas, Size size, double t) {
    if (size.shortestSide < 80) return;
    final pulse = 0.5 + 0.5 * math.sin(t * _tau);
    final alpha = ((0.18 + pulse * 0.09) * intensity).clamp(0.0, 0.34);

    _linePaint
      ..strokeWidth = 1.3
      ..color = primaryColor.withValues(alpha: alpha);

    const len = 18.0;
    const inset = 22.0;

    void bracket(Offset origin, double dx, double dy) {
      canvas.drawLine(origin, origin + Offset(dx * len, 0), _linePaint);
      canvas.drawLine(origin, origin + Offset(0, dy * len), _linePaint);
    }

    bracket(const Offset(inset, inset), 1, 1);
    bracket(Offset(size.width - inset, inset), -1, 1);
    bracket(Offset(inset, size.height - inset), 1, -1);
    bracket(Offset(size.width - inset, size.height - inset), -1, -1);

    // Subtle breathing telemetry dot inside top-right viewfinder bracket.
    _fillPaint.color = primaryColor.withValues(alpha: ((0.22 + pulse * 0.24) * intensity).clamp(0.0, 0.55));
    canvas.drawCircle(Offset(size.width - inset - 6.0, inset + 6.0), 2.0, _fillPaint);
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.78,
      [Colors.transparent, Colors.black.withValues(alpha: (0.24 * intensity).clamp(0.0, 0.40))],
      const [0.58, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _StudioDarkPainter oldDelegate) =>
      oldDelegate.intensity != intensity ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.animationEnabled != animationEnabled;
}
