import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'flagship/cherry_blossom_flagship.dart';
import 'theme.dart';

/// Refined Japanese *washi*-and-sakura flagship light theme.
///
/// Anchors interactive controls on WCAG AA+ sakura crimson-rose and Kyoto
/// matcha-jade accents over warm washi paper surfaces and deep sumi-plum ink,
/// while reserving soft pastel sakura blush for petals, blossoms, and washes.
AppTheme buildCherryBlossomTheme() {
  final baseTextTheme = appBaseTextTheme();

  // WCAG AA+ interactive accents (both >= 4.8:1 against white surface & white ink).
  const primary = Color(0xFFC4436C); // Sakura crimson-rose
  const primaryVariant = Color(0xFFA83359); // Deep blossom rose
  const accent = Color(0xFF2F7D67); // Kyoto matcha-jade leaf

  // Warm washi paper surface hierarchy.
  const background = Color(0xFFFAF2F5); // Soft sakura washi
  const surface = Color(0xFFFFFFFF); // Crisp studio paper
  const surfaceVariant = Color(0xFFF2E4E9); // Blush-tinted control well

  // Sumi-plum ink typography.
  const textPrimary = Color(0xFF2D1B22);
  const textSecondary = Color(0xFF6B4D58);
  const textDisabled = Color(0xFFB49BA4);

  return AppTheme(
    type: ThemeType.cherryBlossom,
    isDark: false,
    // Primary colors — sakura crimson-rose
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,
    // Secondary colors — Kyoto matcha-jade
    accentColor: accent,
    onAccent: Colors.white,
    // Background & surface hierarchy
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,
    // Text colors
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: textDisabled,
    // UI colors
    divider: const Color(0xFFE4D0D8),
    toolbarColor: const Color(0xFFFBF4F6),
    error: const Color(0xFFC9304C), // Camellia crimson
    success: const Color(0xFF2E8B63), // Matcha leaf green
    warning: const Color(0xFFC46F12), // Persimmon amber
    // Grid colors
    gridLine: const Color(0xFFE8D6DD),
    gridBackground: surface,
    // Canvas colors
    canvasBackground: surface,
    selectionOutline: primary,
    selectionFill: const Color(0x2EC4436C),
    // Icon colors — clear active vs. idle hierarchy
    activeIcon: primary,
    inactiveIcon: const Color(0xFF7A5B66),
    // Typography
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: baseTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: baseTextTheme.titleSmall!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: baseTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
      ),
      bodyMedium: baseTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
      ),
      bodySmall: baseTextTheme.bodySmall!.copyWith(
        color: textSecondary,
      ),
      labelLarge: baseTextTheme.labelLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.cherryBlossom,
    flagship: buildCherryBlossomFlagshipConfig(),
  );
}

/// Shared unit sakura petal path with authentic apical cleft notch.
/// Centered horizontally on X = 0, base at (0, 0), notched tip at (0, 1).
Path createSakuraPetalUnitPath() {
  return Path()
    ..moveTo(0, 0)
    ..cubicTo(-0.56, 0.16, -0.62, 0.68, -0.14, 0.96)
    ..quadraticBezierTo(-0.06, 0.99, 0, 0.87)
    ..quadraticBezierTo(0.06, 0.99, 0.14, 0.96)
    ..cubicTo(0.62, 0.68, 0.56, 0.16, 0, 0)
    ..close();
}

// ── Kyoto Spring Animated Background ─────────────────────────────────────────

/// Zero-blur, seamlessly looping Kyoto spring background featuring:
/// - Warm morning sunlit sky with soft gradient bokeh orbs
/// - Delicate corner cherry branches swaying gently in a 1-cycle breeze
/// - Layered 5-petal notched sakura blossom clusters with golden stamens
/// - 3-tier falling & fluttering sakura petals with exact integer loop periods
/// - Soft warm-washi edge vignette (respects system reduced-motion settings)
class CherryBlossomBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const CherryBlossomBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final animate = enableAnimation && !reducedMotion;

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
        painter: _CherryBlossomPainter(
          t: t,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.4, 1.8),
          animationEnabled: animate,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _PetalSpec {
  final double x;
  final double phase;
  final int fallCycles; // Exact integer -> seamless wrap at t = 0.0 / 1.0
  final int flutterCycles;
  final int spinCycles;
  final double swayAmp;
  final double width;
  final double height;
  final double tint;
  final double initialAngle;
  final int layer; // 0 = far, 1 = mid, 2 = near

  const _PetalSpec({
    required this.x,
    required this.phase,
    required this.fallCycles,
    required this.flutterCycles,
    required this.spinCycles,
    required this.swayAmp,
    required this.width,
    required this.height,
    required this.tint,
    required this.initialAngle,
    required this.layer,
  });
}

class _BlossomAnchor {
  final double x;
  final double y;
  final double radius;
  final double angle;
  final bool rightBranch;

  const _BlossomAnchor(this.x, this.y, this.radius, this.angle, {this.rightBranch = false});
}

class _CherryBlossomPainter extends CustomPainter {
  final double t; // Master loop progress in [0.0, 1.0).
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  const _CherryBlossomPainter({
    required this.t,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    this.animationEnabled = true,
  });

  // ── Precomputed static geometry (zero per-frame allocations) ─────────────
  static final Path _unitPetal = createSakuraPetalUnitPath();

  static final List<_PetalSpec> _petals = List.unmodifiable(_buildPetals());

  static List<_PetalSpec> _buildPetals() {
    final rng = math.Random(202504);
    final list = <_PetalSpec>[];

    void addLayer(int count, int layer, double minSz, double maxSz, int minCycles, int maxCycles) {
      for (var i = 0; i < count; i++) {
        final sz = minSz + rng.nextDouble() * (maxSz - minSz);
        list.add(_PetalSpec(
          x: rng.nextDouble(),
          phase: rng.nextDouble(),
          fallCycles: minCycles + rng.nextInt(maxCycles - minCycles + 1),
          flutterCycles: 2 + rng.nextInt(3),
          spinCycles: rng.nextBool() ? 1 : -1,
          swayAmp: (12.0 + rng.nextDouble() * 14.0) * (layer == 0 ? 0.6 : 1.0),
          width: sz * (0.88 + rng.nextDouble() * 0.2),
          height: sz * (1.15 + rng.nextDouble() * 0.22),
          tint: rng.nextDouble(),
          initialAngle: rng.nextDouble() * 2 * math.pi,
          layer: layer,
        ));
      }
    }

    addLayer(18, 0, 6.0, 9.5, 1, 1); // Far soft petals
    addLayer(24, 1, 8.5, 13.5, 1, 2); // Mid fluttering petals
    addLayer(8, 2, 12.5, 18.0, 2, 2); // Crisp foreground petals
    return list;
  }

  // Blossom clusters anchored directly along the sweeping corner branches.
  static const List<_BlossomAnchor> _blossoms = [
    // Top-left arching branch
    _BlossomAnchor(0.055, 0.085, 17, 0.2),
    _BlossomAnchor(0.115, 0.125, 14, 1.1),
    _BlossomAnchor(0.175, 0.112, 12, 2.3),
    _BlossomAnchor(0.095, 0.195, 11, 0.7),
    // Top-right arching branch
    _BlossomAnchor(0.935, 0.095, 18, -0.3, rightBranch: true),
    _BlossomAnchor(0.865, 0.145, 14, 0.8, rightBranch: true),
    _BlossomAnchor(0.805, 0.130, 11, -1.4, rightBranch: true),
    _BlossomAnchor(0.905, 0.225, 12, 1.9, rightBranch: true),
  ];

  // ── Kyoto spring palette ─────────────────────────────────────────────────
  static const _skyTop = Color(0xFFFFFDFB);
  static const _skyMid = Color(0xFFFFF3F7);
  static const _skyBottom = Color(0xFFFAE6EE);
  static const _sunGlow = Color(0xFFFFEFE0);
  static const _petalPale = Color(0xFFFFE5EE);
  static const _petalBlush = Color(0xFFFFB7C8);
  static const _petalDeep = Color(0xFFE3789B);
  static const _branchBark = Color(0xFF5C3A46);
  static const _stamenGold = Color(0xFFF3C64E);
  static const _washiVignette = Color(0xFFE8C4D2);

  double get _phase => 2 * math.pi * t;

  double _wave(int cycles, [double offset = 0]) => math.sin(_phase * cycles + offset);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    _paintSky(canvas, size);
    _paintBranchesAndBlossoms(canvas, size);
    _paintFallingPetals(canvas, size);
    _paintWashiVignette(canvas, size);
  }

  void _paintSky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_skyTop, _skyMid, _skyBottom],
          stops: [0.0, 0.52, 1.0],
        ).createShader(rect),
    );

    // Warm sunlit wash from upper-right (radial gradient — zero GPU blur).
    final sunCenter = Offset(size.width * 0.82, size.height * 0.14);
    final sunRadius = size.longestSide * 0.55;
    canvas.drawCircle(
      sunCenter,
      sunRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _sunGlow.withValues(alpha: 0.72),
            _petalPale.withValues(alpha: 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: sunRadius)),
    );

    // Soft sunlit bokeh orbs using pure RadialGradients (no MaskFilter.blur).
    final sway = _wave(1);
    for (var i = 0; i < 5; i++) {
      final cx = size.width * (0.14 + 0.19 * i) + sway * 8.0 * (i.isEven ? 1 : -1);
      final cy = size.height * (0.20 + 0.10 * math.sin(i * 1.4)) + _wave(1, i * 0.9) * 6.0;
      final r = 34.0 + i * 10.0;
      final orbRect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.32),
              _petalPale.withValues(alpha: 0.10),
              Colors.transparent,
            ],
            stops: const [0.0, 0.6, 1.0],
          ).createShader(orbRect),
      );
    }
  }

  void _paintBranchesAndBlossoms(Canvas canvas, Size size) {
    final breeze = animationEnabled ? _wave(1) * 5.0 * intensity.clamp(0.5, 1.2) : 0.0;
    final w = size.width;
    final h = size.height;

    final branchPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _branchBark.withValues(alpha: 0.24);

    // Top-left sweeping cherry branch.
    final leftMain = Path()
      ..moveTo(-12, h * 0.04)
      ..quadraticBezierTo(w * 0.09, h * 0.12 + breeze * 0.5, w * 0.21, h * 0.105 + breeze);
    final leftTwig = Path()
      ..moveTo(w * 0.06, h * 0.09 + breeze * 0.3)
      ..quadraticBezierTo(w * 0.09, h * 0.16 + breeze * 0.6, w * 0.115, h * 0.215 + breeze * 0.9);

    branchPaint.strokeWidth = 3.2;
    canvas.drawPath(leftMain, branchPaint);
    branchPaint.strokeWidth = 1.9;
    canvas.drawPath(leftTwig, branchPaint);

    // Top-right sweeping cherry branch.
    final rightMain = Path()
      ..moveTo(w + 12, h * 0.05)
      ..quadraticBezierTo(w * 0.90, h * 0.14 - breeze * 0.5, w * 0.77, h * 0.125 - breeze);
    final rightTwig = Path()
      ..moveTo(w * 0.92, h * 0.11 - breeze * 0.3)
      ..quadraticBezierTo(w * 0.91, h * 0.18 - breeze * 0.6, w * 0.89, h * 0.245 - breeze * 0.9);

    branchPaint.strokeWidth = 3.2;
    canvas.drawPath(rightMain, branchPaint);
    branchPaint.strokeWidth = 1.9;
    canvas.drawPath(rightTwig, branchPaint);

    // Scale blossoms softly for compact viewports.
    final scaleFactor = (math.min(w, h) / 680.0).clamp(0.55, 1.15);
    for (var i = 0; i < _blossoms.length; i++) {
      final b = _blossoms[i];
      final dy = b.rightBranch ? -breeze * 0.75 : breeze * 0.75;
      final rot = b.angle + (animationEnabled ? _wave(1, i * 0.8) * 0.08 : 0.0);
      _drawBlossom(
        canvas,
        Offset(b.x * w, b.y * h + dy),
        b.radius * scaleFactor,
        rot,
        opacity: 0.86,
      );
    }
  }

  void _drawBlossom(Canvas canvas, Offset center, double r, double rot, {double opacity = 1.0}) {
    final petalFill = Color.lerp(_petalPale, _petalBlush, 0.55)!.withValues(alpha: 0.90 * opacity);
    final baseBlush = _petalDeep.withValues(alpha: 0.22 * opacity);
    final edgeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..color = _petalDeep.withValues(alpha: 0.26 * opacity);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rot);

    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * (2 * math.pi / 5));
      canvas.scale(r * 0.92, r * 1.15);
      canvas.drawPath(_unitPetal, Paint()..color = petalFill);
      canvas.drawPath(_unitPetal, edgeStroke);
      canvas.restore();
    }

    // Soft rose blush at flower center.
    canvas.drawCircle(Offset.zero, r * 0.34, Paint()..color = baseBlush);
    canvas.drawCircle(Offset.zero, r * 0.16, Paint()..color = Colors.white.withValues(alpha: 0.78 * opacity));

    // Delicate golden stamens.
    final stamenPaint = Paint()..color = _stamenGold.withValues(alpha: 0.88 * opacity);
    final filamentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = _petalDeep.withValues(alpha: 0.32 * opacity);
    for (var i = 0; i < 7; i++) {
      final a = i * (2 * math.pi / 7);
      final tip = Offset(math.cos(a) * r * 0.36, math.sin(a) * r * 0.36);
      canvas.drawLine(Offset.zero, tip, filamentPaint);
      canvas.drawCircle(tip, r * 0.065, stamenPaint);
    }

    canvas.restore();
  }

  double _smoothstep(double a, double b, double x) {
    final u = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return u * u * (3 - 2 * u);
  }

  void _paintFallingPetals(Canvas canvas, Size size) {
    const fallMargin = 48.0;
    final travel = size.height + 2 * fallMargin;
    final globalBreeze = 18.0 * intensity * _wave(1);
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.04; // Scaled into unit petal space.

    // Scale active petal budget smoothly with intensity.
    final maxCount = (_petals.length * intensity.clamp(0.5, 1.0)).round();
    for (var i = 0; i < maxCount; i++) {
      final p = _petals[i];
      // Integer cycles ensure t = 0.0 and t = 1.0 align with zero seam jump.
      final life = (t * p.fallCycles + p.phase) % 1.0;
      final y = -fallMargin + life * travel;

      final fadeIn = _smoothstep(-fallMargin, 16.0, y);
      final fadeOut = 1.0 - _smoothstep(size.height - 20.0, size.height + fallMargin, y);
      final edgeFade = (fadeIn * fadeOut).clamp(0.0, 1.0);
      if (edgeFade <= 0.01) continue;

      final drift = math.sin(life * 2 * math.pi + p.phase * 6.283185) * p.swayAmp;
      final x = ((p.x * size.width + globalBreeze * (0.4 + p.layer * 0.3) + drift) % (size.width + 60)) - 30;
      final rotation = p.initialAngle + _phase * p.spinCycles;
      // 3D tumbling flutter width scale (never flattens to exact 0).
      final flutter = 0.42 + 0.58 * math.cos(_phase * p.flutterCycles + p.phase * 6.283185).abs();

      final layerAlpha = switch (p.layer) {
        0 => 0.40,
        1 => 0.68,
        _ => 0.84,
      };
      final color = Color.lerp(
        p.layer == 0 ? _petalPale : _petalBlush,
        Color.lerp(primaryColor, _petalDeep, 0.7)!,
        p.tint * (p.layer == 0 ? 0.25 : 0.42),
      )!;

      final alpha = (layerAlpha * edgeFade).clamp(0.0, 1.0);
      fillPaint.color = color.withValues(alpha: alpha);
      strokePaint.color = _petalDeep.withValues(alpha: alpha * 0.25);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      canvas.scale(p.width * flutter, p.height);
      canvas.drawPath(_unitPetal, fillPaint);
      if (p.layer > 0) {
        canvas.drawPath(_unitPetal, strokePaint);
      }
      canvas.restore();
    }
  }

  void _paintWashiVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.05),
          radius: 0.98,
          colors: [
            Colors.transparent,
            _washiVignette.withValues(alpha: 0.20),
          ],
          stops: const [0.68, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _CherryBlossomPainter old) {
    return old.t != t ||
        old.intensity != intensity ||
        old.primaryColor != primaryColor ||
        old.accentColor != accentColor ||
        old.animationEnabled != animationEnabled;
  }
}
