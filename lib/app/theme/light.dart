import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/light_mode_flagship.dart';
import 'theme.dart';

// ============================================================================
// LIGHT MODE THEME BUILDER — DAYLIGHT PORCELAIN & STUDIO EMERALD
// ============================================================================

AppTheme buildLightTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.plusJakartaSansTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.interTextTheme);

  // Studio Emerald (~5.9:1 with white & surface, ~5.0:1 on surfaceVariant) + Cobalt Indigo (~6.8:1).
  const primary = Color(0xFF0E7343);
  const primaryVariant = Color(0xFF095531);
  const accent = Color(0xFF3B52B8);
  const background = Color(0xFFF4F7F6);
  const surface = Color(0xFFFFFFFF);
  const surfaceVariant = Color(0xFFE7EFEC);
  const textPrimary = Color(0xFF15211E);
  const textSecondary = Color(0xFF465954);

  return AppTheme(
    type: ThemeType.lightMode,
    isDark: false,

    // Primary: studio emerald
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,

    // Accent: studio cobalt indigo
    accentColor: accent,
    onAccent: Colors.white,

    // Backgrounds: crisp daylight porcelain ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: deep ink charcoal & studio slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF879994),

    // UI colors
    divider: const Color(0xFFD0DDD8),
    toolbarColor: surface,
    error: const Color(0xFFB8263C),
    success: primary,
    warning: const Color(0xFFA66308),

    // Grid colors
    gridLine: const Color(0xFFD7E2DE),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x280E7343),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Plus Jakarta Sans crisp headings + Inter clean studio body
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
    geometry: AppThemeGeometry.lightMode,
    flagship: buildLightModeFlagshipConfig(),
  );
}

// ============================================================================
// LIGHT MODE BACKGROUND — QUIET DAYLIGHT PORCELAIN STUDIO
// ============================================================================

class LightModeBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const LightModeBackground({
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
        painter: _LightModePainter(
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

class _DaylightMoteSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final bool indigo;

  const _DaylightMoteSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.indigo,
  });
}

class _LightModePainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _porcelainTop = Color(0xFFFFFFFF);
  static const Color _porcelainMid = Color(0xFFF4F7F6);
  static const Color _porcelainEdge = Color(0xFFEAF0EE);

  static final List<_DaylightMoteSpec> _motes = List.unmodifiable(
    List.generate(14, (i) {
      final rng = math.Random(1024 + i * 41);
      return _DaylightMoteSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.3 + rng.nextDouble() * 1.4,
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

  _LightModePainter({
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

    _paintPorcelainBase(canvas, size, phase);
    _paintPerimeterMicroGrid(canvas, size);
    _paintDaylightMotes(canvas, size, t, phase);
  }

  void _paintPorcelainBase(Canvas canvas, Size size, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.28, size.height * 0.24),
      size.longestSide * 0.92,
      const [_porcelainTop, _porcelainMid, _porcelainEdge],
      const [0.0, 0.50, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    if (intensity <= 0.04) {
      _fillPaint.shader = null;
      return;
    }

    // Whisper-soft breathing emerald & cobalt-indigo corner tints (zero blur)
    final scale = intensity.clamp(0.3, 1.3);
    final breathA = 0.80 + 0.20 * (0.5 + 0.5 * math.sin(phase));
    final breathB = 0.80 + 0.20 * (0.5 + 0.5 * math.cos(phase));

    void wash(Offset center, double r, Color col, double alpha) {
      _fillPaint.shader = ui.Gradient.radial(
        center,
        r,
        [col.withValues(alpha: alpha), Colors.transparent],
      );
      canvas.drawCircle(center, r, _fillPaint);
    }

    wash(
      Offset(size.width * 0.14, size.height * 0.16),
      size.longestSide * 0.42,
      primaryColor,
      (0.055 * breathA * scale).clamp(0.0, 0.09),
    );
    wash(
      Offset(size.width * 0.88, size.height * 0.84),
      size.longestSide * 0.44,
      accentColor,
      (0.050 * breathB * scale).clamp(0.0, 0.085),
    );
    _fillPaint.shader = null;
  }

  /// Single-call batched perimeter pixel-vertex micro-grid keeping the center pristine.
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
      ..color = const Color(0xFF9EB0AA).withValues(alpha: (0.34 * intensity).clamp(0.0, 0.46));
    canvas.drawRawPoints(ui.PointMode.points, pts, _gridPaint);
  }

  void _paintDaylightMotes(Canvas canvas, Size size, double t, double phase) {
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
      final twinkle = 0.55 + 0.45 * math.sin(phase * 2 + m.phase * _tau);
      final x = m.nx * size.width + math.sin(phase + m.phase * _tau) * m.swayAmp;
      final col = m.indigo ? accentColor : primaryColor;

      _fillPaint.color = col.withValues(alpha: (0.16 * edgeFade * twinkle * scale).clamp(0.0, 0.24));
      canvas.drawCircle(Offset(x, y), m.radius * scale, _fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightModePainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
