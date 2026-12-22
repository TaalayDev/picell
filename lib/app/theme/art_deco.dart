import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/art_deco_flagship.dart';
import 'theme.dart';

// ============================================================================
// ART DECO THEME BUILDER — ROARING-20S GILDED OBSIDIAN FLAGSHIP
// ============================================================================

AppTheme buildArtDecoTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.poiretOneTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.josefinSansTextTheme);

  // Burnished champagne gold (~9.9:1 with obsidian) + luminous peacock jade-teal (~7.8:1).
  const primary = Color(0xFFD9B44A);
  const primaryVariant = Color(0xFFB58E26);
  const accent = Color(0xFF2AB3A6);
  const background = Color(0xFF0C0B0E);
  const surface = Color(0xFF17161B);
  const surfaceVariant = Color(0xFF232129);
  const textPrimary = Color(0xFFF5EFE0);
  const textSecondary = Color(0xFFC4B696);

  return AppTheme(
    type: ThemeType.artDeco,
    isDark: true,

    // Primary: burnished champagne gold
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: background,

    // Accent: luminous Art Deco peacock jade-teal
    accentColor: accent,
    onAccent: background,

    // Backgrounds: deep obsidian-onyx lacquer ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm parchment cream & muted champagne
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF6B6559),

    // UI colors
    divider: const Color(0xFF342F25),
    toolbarColor: surface,
    error: const Color(0xFFE56B7A),
    success: const Color(0xFF4CC38A),
    warning: const Color(0xFFFFB732),

    // Grid colors
    gridLine: const Color(0xFF2E2A22),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x30D9B44A),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Poiret One architectural display + Josefin Sans clean geometric body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
        letterSpacing: 3.2,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
        letterSpacing: 2.4,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
      ),
      titleMedium: bodyTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
        letterSpacing: 0.35,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
        letterSpacing: 0.3,
      ),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.artDeco,
    flagship: buildArtDecoFlagshipConfig(),
  );
}

// ============================================================================
// ART DECO ANIMATED BACKGROUND — ARCHITECTURAL CHRYSLER SUNBURST & STEPPED FANS
// ============================================================================

class ArtDecoBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const ArtDecoBackground({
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
        painter: _ArtDecoPainter(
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

class _DecoDustSpec {
  final double nx;
  final double ny;
  final double size;
  final double orbitX;
  final double orbitY;
  final double phase;
  final int cycles; // Exact integer cycles per 52s -> seamless wrap
  final int shapeKind; // 0 = diamond, 1 = square, 2 = dot

  const _DecoDustSpec({
    required this.nx,
    required this.ny,
    required this.size,
    required this.orbitX,
    required this.orbitY,
    required this.phase,
    required this.cycles,
    required this.shapeKind,
  });
}

class _ArtDecoPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _voidTop = Color(0xFF19161E);
  static const Color _voidMid = Color(0xFF0E0D11);
  static const Color _voidEdge = Color(0xFF060608);
  static const Color _champagne = Color(0xFFF3D98B);
  static const Color _bronze = Color(0xFF9C7B2A);

  // Precomputed once — zero per-frame Random allocations.
  static final List<_DecoDustSpec> _dust = List.unmodifiable(
    List.generate(28, (i) {
      final rng = math.Random(1925 + i * 43);
      return _DecoDustSpec(
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        size: 1.8 + rng.nextDouble() * 2.8,
        orbitX: 6.0 + rng.nextDouble() * 12.0,
        orbitY: 5.0 + rng.nextDouble() * 10.0,
        phase: rng.nextDouble() * _tau,
        cycles: (i % 2) + 2, // 2 or 3 gentle cycles per 52s
        shapeKind: i % 3,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.square
    ..strokeJoin = StrokeJoin.miter;
  final Path _path = Path();

  _ArtDecoPainter({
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

    _paintObsidianVoid(canvas, size);
    _paintChryslerSunburst(canvas, size, phase);
    _paintCornerFans(canvas, size, phase);
    _paintArchitecturalFrame(canvas, size, phase);
    _paintGoldDustAndSheen(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintObsidianVoid(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.14),
      size.longestSide * 0.92,
      const [_voidTop, _voidMid, _voidEdge],
      const [0.0, 0.52, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;
  }

  /// Architectural Chrysler Building sunburst crest radiating quietly from the upper horizon.
  void _paintChryslerSunburst(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    final origin = Offset(size.width * 0.5, size.height * 0.04);
    final maxR = size.longestSide * 0.68;
    const rayCount = 24;
    final breath = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(phase));

    // Soft radial champagne aura (zero MaskFilter.blur overhead)
    _fillPaint.shader = ui.Gradient.radial(
      origin,
      size.shortestSide * 0.45,
      [
        primaryColor.withValues(alpha: (0.11 * breath * scale).clamp(0.0, 0.16)),
        primaryColor.withValues(alpha: (0.03 * breath * scale).clamp(0.0, 0.06)),
        Colors.transparent,
      ],
      const [0.0, 0.45, 1.0],
    );
    canvas.drawCircle(origin, size.shortestSide * 0.45, _fillPaint);
    _fillPaint.shader = null;

    // Alternating slim & wide radiating sunburst rays across the lower semicircle
    for (var i = 0; i < rayCount; i++) {
      final a0 = (i / rayCount) * math.pi;
      final a1 = ((i + 0.52) / rayCount) * math.pi;
      final isMajor = i.isEven;
      final shimmer = 0.72 + 0.28 * (0.5 + 0.5 * math.sin(phase + i * 0.55));
      final rayR = maxR * (isMajor ? 1.0 : 0.72);
      final alpha = ((isMajor ? 0.055 : 0.028) * shimmer * scale).clamp(0.0, 0.09);

      _path
        ..reset()
        ..moveTo(origin.dx, origin.dy)
        ..lineTo(origin.dx + math.cos(a0) * rayR, origin.dy + math.sin(a0) * rayR)
        ..lineTo(origin.dx + math.cos(a1) * rayR, origin.dy + math.sin(a1) * rayR)
        ..close();

      _fillPaint.shader = ui.Gradient.radial(
        origin,
        rayR,
        [
          primaryColor.withValues(alpha: alpha),
          primaryColor.withValues(alpha: 0.0),
        ],
      );
      canvas.drawPath(_path, _fillPaint);
    }
    _fillPaint.shader = null;

    // 3 stepped concentric Chrysler spire arch ribs framing the upper crest
    final archBase = size.shortestSide.clamp(220.0, 760.0) * 0.22;
    for (var r = 1; r <= 3; r++) {
      final radius = archBase * (0.55 + r * 0.34);
      _strokePaint
        ..strokeWidth = r == 2 ? 1.1 : 0.8
        ..color = (r == 2 ? accentColor : primaryColor)
            .withValues(alpha: ((0.14 - r * 0.025) * breath * scale).clamp(0.0, 0.18));
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: radius),
        0.08,
        math.pi - 0.16,
        false,
        _strokePaint,
      );
    }
  }

  /// Symmetrical stepped Art Deco corner fans tucked cleanly in the 4 outer corners.
  void _paintCornerFans(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.3, 1.3);
    final fanR = (size.shortestSide * 0.20).clamp(48.0, 165.0);

    final corners = <(Offset, double)>[
      (Offset.zero, 0.0),
      (Offset(size.width, 0), math.pi * 0.5),
      (Offset(0, size.height), -math.pi * 0.5),
      (Offset(size.width, size.height), math.pi),
    ];

    const petals = 7;
    for (var f = 0; f < corners.length; f++) {
      final (origin, startAngle) = corners[f];
      for (var i = 0; i < petals; i++) {
        final a0 = startAngle + i * (math.pi * 0.5 / petals);
        final a1 = startAngle + (i + 1) * (math.pi * 0.5 / petals);
        final shimmer = 0.72 + 0.28 * (0.5 + 0.5 * math.sin(phase + f * 1.4 + i * 0.45));
        final isGold = i.isEven;

        _path
          ..reset()
          ..moveTo(origin.dx, origin.dy)
          ..lineTo(origin.dx + math.cos(a0) * fanR, origin.dy + math.sin(a0) * fanR)
          ..arcTo(Rect.fromCircle(center: origin, radius: fanR), a0, a1 - a0, false)
          ..close();

        _fillPaint.color = (isGold ? primaryColor : accentColor)
            .withValues(alpha: ((isGold ? 0.075 : 0.060) * shimmer * scale).clamp(0.0, 0.12));
        canvas.drawPath(_path, _fillPaint);

        _strokePaint
          ..strokeWidth = 0.75
          ..color = primaryColor.withValues(alpha: (0.16 * scale).clamp(0.0, 0.24));
        canvas.drawPath(_path, _strokePaint);
      }

      // Concentric gold fan rib arcs
      for (var ring = 1; ring <= 2; ring++) {
        final r = fanR * (ring / 3.0);
        _strokePaint
          ..strokeWidth = 0.8
          ..color = primaryColor.withValues(alpha: (0.15 * scale).clamp(0.0, 0.22));
        canvas.drawArc(
          Rect.fromCircle(center: origin, radius: r),
          startAngle,
          math.pi * 0.5,
          false,
          _strokePaint,
        );
      }
    }
  }

  /// Crisp inset double-hairline Deco perimeter frame, diamond keystones & quiet edge chevrons.
  void _paintArchitecturalFrame(Canvas canvas, Size size, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 110) return;
    final scale = intensity.clamp(0.3, 1.3);
    final pulse = 0.82 + 0.18 * (0.5 + 0.5 * math.sin(phase));

    const outerInset = 14.0;
    const innerInset = 19.0;

    // Outer & inner hairline frame rectangles
    _strokePaint
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.20 * pulse * scale).clamp(0.0, 0.28));
    canvas.drawRect(
      Rect.fromLTRB(outerInset, outerInset, size.width - outerInset, size.height - outerInset),
      _strokePaint,
    );

    _strokePaint
      ..strokeWidth = 0.65
      ..color = _bronze.withValues(alpha: (0.18 * pulse * scale).clamp(0.0, 0.25));
    canvas.drawRect(
      Rect.fromLTRB(innerInset, innerInset, size.width - innerInset, size.height - innerInset),
      _strokePaint,
    );

    // Midpoint diamond keystones on top & bottom rails
    void drawKeystone(Offset center, double halfW, double halfH) {
      _path
        ..reset()
        ..moveTo(center.dx, center.dy - halfH)
        ..lineTo(center.dx + halfW, center.dy)
        ..lineTo(center.dx, center.dy + halfH)
        ..lineTo(center.dx - halfW, center.dy)
        ..close();
      _fillPaint.color = accentColor.withValues(alpha: (0.32 * pulse * scale).clamp(0.0, 0.45));
      canvas.drawPath(_path, _fillPaint);
      _strokePaint
        ..strokeWidth = 0.9
        ..color = primaryColor.withValues(alpha: (0.42 * pulse * scale).clamp(0.0, 0.55));
      canvas.drawPath(_path, _strokePaint);
    }

    drawKeystone(Offset(size.width * 0.5, outerInset), 9.0, 4.5);
    drawKeystone(Offset(size.width * 0.5, size.height - outerInset), 9.0, 4.5);

    // Quiet vertical stepped-chevron pilasters hugging far left & right rails
    if (size.width >= 320) {
      const steps = 6;
      final topY = size.height * 0.24;
      final spanY = size.height * 0.52;
      final stepY = spanY / steps;
      const depthX = 11.0;

      _strokePaint
        ..strokeWidth = 0.85
        ..color = primaryColor.withValues(alpha: (0.14 * pulse * scale).clamp(0.0, 0.22));

      for (var i = 0; i < steps; i++) {
        final y = topY + (i + 0.5) * stepY;
        // Left edge chevron
        _path
          ..reset()
          ..moveTo(innerInset, y - 6)
          ..lineTo(innerInset + depthX, y)
          ..lineTo(innerInset, y + 6);
        canvas.drawPath(_path, _strokePaint);

        // Right edge chevron
        _path
          ..reset()
          ..moveTo(size.width - innerInset, y - 6)
          ..lineTo(size.width - innerInset - depthX, y)
          ..lineTo(size.width - innerInset, y + 6);
        canvas.drawPath(_path, _strokePaint);
      }
    }
  }

  void _paintGoldDustAndSheen(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);

    // 1. Precomputed floating champagne-gold geometric micro-diamonds
    for (final d in _dust) {
      final twinkle = 0.5 + 0.5 * math.sin(phase * d.cycles + d.phase);
      if (twinkle <= 0.35) continue;

      final strength = ((twinkle - 0.35) / 0.65).clamp(0.0, 1.0);
      final x = d.nx * size.width + math.sin(phase + d.phase) * d.orbitX;
      final y = d.ny * size.height + math.cos(phase + d.phase) * d.orbitY;
      final r = d.size;
      final alpha = (0.36 * strength * scale).clamp(0.0, 0.48);

      if (d.shapeKind == 0) {
        _path
          ..reset()
          ..moveTo(x, y - r)
          ..lineTo(x + r * 0.65, y)
          ..lineTo(x, y + r)
          ..lineTo(x - r * 0.65, y)
          ..close();
        _fillPaint.color = _champagne.withValues(alpha: alpha);
        canvas.drawPath(_path, _fillPaint);
      } else if (d.shapeKind == 1) {
        _fillPaint.color = accentColor.withValues(alpha: alpha * 0.85);
        canvas.drawRect(Rect.fromCenter(center: Offset(x, y), width: r, height: r), _fillPaint);
      } else {
        _fillPaint.color = primaryColor.withValues(alpha: alpha * 0.75);
        canvas.drawCircle(Offset(x, y), r * 0.5, _fillPaint);
      }
    }

    // 2. Seamless diagonal gilded light sheen enveloped by sin(pi * t)
    final envelope = math.sin(math.pi * t).clamp(0.0, 1.0);
    if (envelope > 0.005) {
      final span = size.width + size.height * 0.6;
      final offset = -size.height * 0.3 + t * span * 1.15;
      _fillPaint.shader = ui.Gradient.linear(
        Offset(offset, 0),
        Offset(offset - size.height * 0.55, size.height),
        [
          Colors.transparent,
          primaryColor.withValues(alpha: (0.045 * envelope * scale).clamp(0.0, 0.075)),
          _champagne.withValues(alpha: (0.025 * envelope * scale).clamp(0.0, 0.045)),
          Colors.transparent,
        ],
        const [0.0, 0.44, 0.52, 1.0],
      );
      canvas.drawRect(Offset.zero & size, _fillPaint);
      _fillPaint.shader = null;
    }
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
  bool shouldRepaint(covariant _ArtDecoPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
