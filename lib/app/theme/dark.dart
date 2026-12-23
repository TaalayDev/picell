import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/dark_mode_flagship.dart';
import 'theme.dart';

// ============================================================================
// DARK MODE THEME BUILDER — CARBON-OLED & EMERALD MINT
// ============================================================================

AppTheme buildDarkTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Luminous Emerald Mint (~10.4:1 with carbon ink, ~9.4:1 on surface) + Periwinkle (~7.4:1).
  const primary = Color(0xFF22D978);
  const primaryVariant = Color(0xFF17A85B);
  const accent = Color(0xFF7B9CFF);
  const background = Color(0xFF0D1011);
  const surface = Color(0xFF151A1C);
  const surfaceVariant = Color(0xFF1F2629);
  const textPrimary = Color(0xFFF0F4F3);
  const textSecondary = Color(0xFFA5B3B0);

  return AppTheme(
    type: ThemeType.darkMode,
    isDark: true,

    // Primary: luminous emerald mint
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF08120D),

    // Accent: periwinkle cobalt glow
    accentColor: accent,
    onAccent: const Color(0xFF090D1A),

    // Backgrounds: low-glare carbon-OLED ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: soft OLED white & cool carbon mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF5E6B69),

    // UI colors
    divider: const Color(0xFF2E373B),
    toolbarColor: const Color(0xFF111517),
    error: const Color(0xFFF26D7D),
    success: primary,
    warning: const Color(0xFFFFC15E),

    // Grid colors
    gridLine: const Color(0xFF283034),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x2E22D978),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Plus Jakarta Sans crisp headings + Inter low-glare body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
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
        letterSpacing: 0.25,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.darkMode,
    flagship: buildDarkModeFlagshipConfig(),
  );
}

// ============================================================================
// DARK MODE BACKGROUND — QUIET CARBON-OLED AMBIENT STUDIO
// ============================================================================

class DarkModeBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const DarkModeBackground({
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
        painter: _DarkModePainter(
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

class _AmbientMoteSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final bool indigo;

  const _AmbientMoteSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.indigo,
  });
}

class _DarkModePainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _carbonTop = Color(0xFF121719);
  static const Color _carbonMid = Color(0xFF0D1011);
  static const Color _carbonEdge = Color(0xFF080A0B);

  static final List<_AmbientMoteSpec> _motes = List.unmodifiable(
    List.generate(16, (i) {
      final rng = math.Random(2048 + i * 37);
      return _AmbientMoteSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.1 + rng.nextDouble() * 1.4,
        swayAmp: 6.0 + rng.nextDouble() * 10.0,
        indigo: i % 3 == 0,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _gridPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  Size? _cachedGridSize;
  Float32List? _cachedGridPoints;

  _DarkModePainter({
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

    _paintCarbonBase(canvas, size, phase);
    _paintPerimeterMicroGrid(canvas, size);
    _paintAmbientMotes(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintCarbonBase(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.28, size.height * 0.24),
      size.longestSide * 0.92,
      const [_carbonTop, _carbonMid, _carbonEdge],
      const [0.0, 0.50, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Whisper-soft breathing emerald & periwinkle corner glows (zero blur)
    final scale = intensity.clamp(0.3, 1.3);
    final breathA = 0.80 + 0.20 * (0.5 + 0.5 * math.sin(phase));
    final breathB = 0.80 + 0.20 * (0.5 + 0.5 * math.cos(phase));

    void glow(Offset center, double r, Color col, double alpha) {
      _fillPaint.shader = ui.Gradient.radial(
        center,
        r,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(center, r, _fillPaint);
    }

    glow(
      Offset(size.width * 0.14, size.height * 0.16),
      size.longestSide * 0.42,
      primaryColor,
      (0.065 * breathA * scale).clamp(0.0, 0.10),
    );
    glow(
      Offset(size.width * 0.88, size.height * 0.84),
      size.longestSide * 0.44,
      accentColor,
      (0.065 * breathB * scale).clamp(0.0, 0.10),
    );
    _fillPaint.shader = null;
  }

  /// Single-call batched perimeter pixel-vertex micro-grid keeping the center quiet.
  void _paintPerimeterMicroGrid(Canvas canvas, Size size) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    if (_cachedGridSize != size || _cachedGridPoints == null) {
      const step = 36.0;
      final cx = size.width * 0.5;
      final cy = size.height * 0.5;
      final coords = <double>[];

      for (var y = step * 0.5; y < size.height; y += step) {
        final ny = ((y - cy) / (size.height * 0.5)).abs();
        for (var x = step * 0.5; x < size.width; x += step) {
          final nx = ((x - cx) / (size.width * 0.5)).abs();
          // Keep the middle third ultra-clean; show subtle ticks toward outer margins
          if (nx * nx + ny * ny > 0.36) {
            coords
              ..add(x)
              ..add(y);
          }
        }
      }
      _cachedGridPoints = Float32List.fromList(coords);
      _cachedGridSize = size;
    }

    final pts = _cachedGridPoints;
    if (pts == null || pts.isEmpty) return;

    _gridPaint
      ..strokeWidth = 1.6
      ..color = const Color(0xFF425257).withValues(alpha: (0.28 * intensity).clamp(0.0, 0.40));
    canvas.drawRawPoints(ui.PointMode.points, pts, _gridPaint);
  }

  void _paintAmbientMotes(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 16.0;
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
      final twinkle = 0.50 + 0.50 * math.sin(phase * 2 + m.phase * _tau);
      final x = m.nx * size.width + math.sin(phase + m.phase * _tau) * m.swayAmp;
      final col = m.indigo ? accentColor : primaryColor;
      final alpha = (0.34 * edgeFade * twinkle * scale).clamp(0.0, 0.48);

      _fillPaint.shader = ui.Gradient.radial(
        Offset(x, y),
        m.radius * 2.8,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(Offset(x, y), m.radius * 2.8, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.82,
      [
        Colors.transparent,
        Colors.black.withValues(alpha: (0.34 * intensity).clamp(0.0, 0.50)),
      ],
      const [0.55, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _DarkModePainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
