import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3, Matrix4;

import 'flagship/origami_flagship.dart';
import 'theme.dart';

// ============================================================================
// ORIGAMI PAPER THEME BUILDER
// ============================================================================

AppTheme buildOrigamiTheme() {
  // Clean, geometric fonts to match the folding style
  final baseTextTheme = appFontTextTheme(GoogleFonts.quicksandTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.mulishTextTheme);

  // WCAG AA+ Japanese moss-sage primary & washi coral-plum accent (>= 5.2:1 on white & with white ink).
  const primary = Color(0xFF4A7362);
  const primaryVariant = Color(0xFF395B4D);
  const accent = Color(0xFFB84C6E);

  return AppTheme(
    type: ThemeType.origami,
    isDark: false, // Bright and airy

    // Primary: Japanese Moss Sage
    primaryColor: primary,
    // Variant: Deep Pine Moss
    primaryVariant: primaryVariant,
    onPrimary: Colors.white,

    // Accent: Washi Coral-Plum
    accentColor: accent,
    onAccent: Colors.white,

    // Backgrounds: Textured Paper (Washi)
    background: const Color(0xFFF7F4EE), // Warm washi cream
    surface: const Color(0xFFFFFFFF), // Pure paper white
    surfaceVariant: const Color(0xFFEDE7DC), // Folded beige well

    // Text: Charcoal / Sumi Ink
    textPrimary: const Color(0xFF322E2A),
    textSecondary: const Color(0xFF615B55),
    textDisabled: const Color(0xFFA9A29B),

    // UI Colors
    divider: const Color(0xFFDDD4C9),
    toolbarColor: const Color(0xFFF7F4EE),
    error: const Color(0xFFC43E4B),
    success: const Color(0xFF387A57),
    warning: const Color(0xFFB57214),

    // Grid
    gridLine: const Color(0xFFE7DFD5),
    gridBackground: const Color(0xFFF7F4EE),

    // Canvas
    canvasBackground: const Color(0xFFFCFAF7),
    selectionOutline: primary,
    selectionFill: const Color(0x2E4A7362),

    // Icons
    activeIcon: primary,
    inactiveIcon: const Color(0xFF6D665F),

    // Typography
    textTheme: baseTextTheme.copyWith(
      displayLarge: baseTextTheme.displayLarge!.copyWith(
        color: const Color(0xFF322E2A),
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
      displayMedium: baseTextTheme.displayMedium!.copyWith(
        color: const Color(0xFF322E2A),
        fontWeight: FontWeight.w600,
      ),
      titleLarge: baseTextTheme.titleLarge!.copyWith(
        color: primaryVariant,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: const Color(0xFF322E2A),
        fontSize: 16,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: const Color(0xFF615B55),
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.origami,
    flagship: buildOrigamiFlagshipConfig(),
  );
}

// ============================================================================
// ORIGAMI ANIMATED BACKGROUND
// ============================================================================

class OrigamiBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const OrigamiBackground({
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
        painter: _OrigamiPainter(
          animation: controller,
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

enum _OrigamiKind { crane, plane, boat, pinwheel }

class _WashiFiber {
  final double nx;
  final double ny;
  final double length;
  final double angle;
  final double thickness;
  final double alpha;
  final bool warm;

  const _WashiFiber({
    required this.nx,
    required this.ny,
    required this.length,
    required this.angle,
    required this.thickness,
    required this.alpha,
    required this.warm,
  });
}

class _OrigamiSpec {
  final _OrigamiKind kind;
  final int paletteIndex;
  final double baseX;
  final double baseY;
  final double depth; // 0.35 (far) .. 1.0 (near)
  final double size;
  final int driftX; // integer cycles across wrapped width: -1, 0, or 1
  final double bobAmp;
  final int bobCycles;
  final double rx0;
  final double ry0;
  final double rz0;
  final double rxAmp;
  final double rzAmp;
  final int spinCycles; // integer cycles per loop for seamless wrap
  final int rockCycles;
  final double phase;

  const _OrigamiSpec({
    required this.kind,
    required this.paletteIndex,
    required this.baseX,
    required this.baseY,
    required this.depth,
    required this.size,
    required this.driftX,
    required this.bobAmp,
    required this.bobCycles,
    required this.rx0,
    required this.ry0,
    required this.rz0,
    required this.rxAmp,
    required this.rzAmp,
    required this.spinCycles,
    required this.rockCycles,
    required this.phase,
  });
}

class _PaperMote {
  final double nx;
  final double ny;
  final double size;
  final double driftAmpX;
  final double driftAmpY;
  final int cycles;
  final double phase;
  final double alpha;

  const _PaperMote({
    required this.nx,
    required this.ny,
    required this.size,
    required this.driftAmpX,
    required this.driftAmpY,
    required this.cycles,
    required this.phase,
    required this.alpha,
  });
}

class _FaceSpec {
  final Vector3 a;
  final Vector3 b;
  final Vector3 c;
  final double tint; // 0.0 = base paper color, >0 lightens slightly, <0 deepens

  const _FaceSpec(this.a, this.b, this.c, {this.tint = 0.0});
}

class _OrigamiPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;
  static const Color _washiIvory = Color(0xFFFAF8F2);
  static const Color _sumiInk = Color(0xFF322E2A);
  static const Color _creaseTint = Color(0xFF7D7469);
  static const Color _parchmentDeep = Color(0xFFEAE2D4);
  static const Color _edgeParchment = Color(0xFFD6CCBC);

  // Normalized directional studio light from upper-left front.
  static final Vector3 _lightDir = Vector3(-0.42, -0.52, 0.74).normalized();

  // Precomputed once — zero per-frame Random allocation.
  static final List<_WashiFiber> _fibers = _buildFibers();
  static final List<_OrigamiSpec> _specs = _buildSpecs();
  static final List<_PaperMote> _motes = _buildMotes();

  // Reusable Paint instances per painter (no per-triangle Paint churn).
  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.miter;
  final Paint _shadowPaint = Paint()..style = PaintingStyle.fill;

  _OrigamiPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.backgroundColor,
    required this.intensity,
    required this.animationEnabled,
  }) : super(repaint: animation);

  static List<_WashiFiber> _buildFibers() {
    final rng = math.Random(709);
    return List<_WashiFiber>.unmodifiable(
      List.generate(72, (i) {
        return _WashiFiber(
          nx: rng.nextDouble(),
          ny: rng.nextDouble(),
          length: 6.0 + rng.nextDouble() * 14.0,
          angle: (rng.nextDouble() - 0.5) * math.pi,
          thickness: 0.5 + rng.nextDouble() * 0.7,
          alpha: 0.025 + rng.nextDouble() * 0.035,
          warm: i % 3 == 0,
        );
      }),
    );
  }

  static List<_OrigamiSpec> _buildSpecs() {
    final rng = math.Random(42);
    const total = 14;
    final list = <_OrigamiSpec>[];

    for (var i = 0; i < total; i++) {
      final kind = _OrigamiKind.values[i % _OrigamiKind.values.length];
      final depth = 0.38 + (i / (total - 1)) * 0.62; // Pre-sorted back-to-front
      final driftDir = i % 3 == 0 ? -1 : 1;
      list.add(
        _OrigamiSpec(
          kind: kind,
          paletteIndex: i % 6,
          baseX: (i + 0.35 + rng.nextDouble() * 0.35) / total,
          baseY: 0.12 + rng.nextDouble() * 0.76,
          depth: depth,
          size: (20.0 + depth * 22.0) * (0.9 + rng.nextDouble() * 0.25),
          driftX: driftDir,
          bobAmp: 8.0 + depth * 10.0,
          bobCycles: 1,
          rx0: (rng.nextDouble() - 0.5) * 0.65,
          ry0: rng.nextDouble() * _tau,
          rz0: (rng.nextDouble() - 0.5) * 0.38,
          rxAmp: 0.16 + rng.nextDouble() * 0.18,
          rzAmp: 0.10 + rng.nextDouble() * 0.14,
          spinCycles: i.isEven ? 0 : (i % 4 == 1 ? 1 : -1),
          rockCycles: 1,
          phase: rng.nextDouble(),
        ),
      );
    }

    return List<_OrigamiSpec>.unmodifiable(list);
  }

  static List<_PaperMote> _buildMotes() {
    final rng = math.Random(1337);
    return List<_PaperMote>.unmodifiable(
      List.generate(18, (i) {
        return _PaperMote(
          nx: rng.nextDouble(),
          ny: rng.nextDouble(),
          size: 1.8 + rng.nextDouble() * 2.4,
          driftAmpX: 8.0 + rng.nextDouble() * 14.0,
          driftAmpY: 6.0 + rng.nextDouble() * 12.0,
          cycles: 1,
          phase: rng.nextDouble(),
          alpha: 0.14 + rng.nextDouble() * 0.16,
        );
      }),
    );
  }

  List<Color> _buildPaperPalette() {
    return [
      Color.lerp(_washiIvory, primaryColor, 0.42)!, // Soft moss-sage washi
      Color.lerp(_washiIvory, accentColor, 0.38)!, // Soft coral-plum washi
      _washiIvory, // Pure mulberry ivory
      const Color(0xFFA9BECE), // Indigo-slate chiyogami
      const Color(0xFFE0CAA0), // Warm ochre rice-paper
      const Color(0xFFB5C9BE), // Pale celadon
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Static serene snapshot at t = 0.25 when animation is paused / reduced motion.
    final t = animationEnabled ? animation.value : 0.25;

    _paintWashiCanvas(canvas, size);
    _paintCreasePattern(canvas, size);
    _paintWashiFibers(canvas, size);
    _paintOrigamiModels(canvas, size, t);
    _paintPaperMotes(canvas, size, t);
    _paintEdgeFrame(canvas, size);
  }

  void _paintWashiCanvas(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(size.width, size.height),
      [
        Color.lerp(backgroundColor, _washiIvory, 0.45)!,
        backgroundColor,
        Color.lerp(backgroundColor, _parchmentDeep, 0.58)!,
      ],
      const [0.0, 0.48, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);

    // Subtle soft studio daylight from top-left corner.
    final lightRadius = math.max(size.width, size.height) * 0.85;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.18, size.height * 0.14),
      lightRadius,
      [
        _washiIvory.withValues(alpha: 0.55),
        _washiIvory.withValues(alpha: 0.0),
      ],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;
  }

  void _paintCreasePattern(Canvas canvas, Size size) {
    if (intensity <= 0.02) return;

    final cell = (size.shortestSide.clamp(220.0, 460.0)) * 0.44;
    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;

    // Subtle mountain-fold architectural grid (solid hairline).
    _strokePaint
      ..color = _creaseTint.withValues(alpha: (0.055 * intensity).clamp(0.0, 0.12))
      ..strokeWidth = 0.75;

    for (var c = 0; c <= cols; c++) {
      final x = c * cell;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), _strokePaint);
    }
    for (var r = 0; r <= rows; r++) {
      final y = r * cell;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _strokePaint);
    }

    // Subtle diagonal valley-fold creases (dashed) & intersection diamonds.
    final dashAlpha = (0.065 * intensity).clamp(0.0, 0.14);
    _strokePaint
      ..color = _creaseTint.withValues(alpha: dashAlpha)
      ..strokeWidth = 0.7;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x0 = c * cell;
        final y0 = r * cell;
        final x1 = x0 + cell;
        final y1 = y0 + cell;
        if ((r + c).isEven) {
          _drawDashedSegment(canvas, Offset(x0, y0), Offset(x1, y1), 6.0, 6.0);
        } else {
          _drawDashedSegment(canvas, Offset(x1, y0), Offset(x0, y1), 6.0, 6.0);
        }
      }
    }

    // Tiny architectural diamond fold marks at alternate intersections.
    _strokePaint
      ..color = primaryColor.withValues(alpha: (0.08 * intensity).clamp(0.0, 0.16))
      ..strokeWidth = 0.8;
    const mark = 3.5;
    for (var r = 1; r < rows; r++) {
      for (var c = 1; c < cols; c++) {
        if ((r + c).isEven) {
          final cx = c * cell;
          final cy = r * cell;
          final diamond = Path()
            ..moveTo(cx, cy - mark)
            ..lineTo(cx + mark, cy)
            ..lineTo(cx, cy + mark)
            ..lineTo(cx - mark, cy)
            ..close();
          canvas.drawPath(diamond, _strokePaint);
        }
      }
    }
  }

  void _drawDashedSegment(
    Canvas canvas,
    Offset start,
    Offset end,
    double dash,
    double gap,
  ) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist <= 0.001) return;
    final ux = dx / dist;
    final uy = dy / dist;
    final step = dash + gap;

    for (var d = 0.0; d < dist; d += step) {
      final dEnd = math.min(d + dash, dist);
      canvas.drawLine(
        Offset(start.dx + ux * d, start.dy + uy * d),
        Offset(start.dx + ux * dEnd, start.dy + uy * dEnd),
        _strokePaint,
      );
    }
  }

  void _paintWashiFibers(Canvas canvas, Size size) {
    if (intensity <= 0.02) return;
    final scale = intensity.clamp(0.0, 1.4);

    for (final fiber in _fibers) {
      final x = fiber.nx * size.width;
      final y = fiber.ny * size.height;
      final dx = math.cos(fiber.angle) * fiber.length * 0.5;
      final dy = math.sin(fiber.angle) * fiber.length * 0.5;

      _strokePaint
        ..color = (fiber.warm ? _creaseTint : _sumiInk)
            .withValues(alpha: (fiber.alpha * scale).clamp(0.0, 0.1))
        ..strokeWidth = fiber.thickness;
      canvas.drawLine(Offset(x - dx, y - dy), Offset(x + dx, y + dy), _strokePaint);
    }
  }

  void _paintOrigamiModels(Canvas canvas, Size size, double t) {
    final count = (10 * intensity).round().clamp(4, _specs.length);
    final palette = _buildPaperPalette();
    const margin = 64.0;
    final spanX = size.width + margin * 2.0;

    // Distribute selection evenly across back-to-front pre-sorted specs.
    final step = _specs.length / count;

    for (var i = 0; i < count; i++) {
      final spec = _specs[(i * step).floor().clamp(0, _specs.length - 1)];

      // Seamless wrapped horizontal drift + harmonic vertical float.
      final wrappedX = (spec.baseX + t * spec.driftX) % 1.0;
      final normX = wrappedX < 0 ? wrappedX + 1.0 : wrappedX;
      final cx = -margin + normX * spanX;
      final cy = spec.baseY * size.height +
          math.sin(_tau * (t * spec.bobCycles + spec.phase)) * spec.bobAmp;

      // Exact periodic 3D orientation (t=0 matches t=1).
      final rx = spec.rx0 +
          math.sin(_tau * (t * spec.rockCycles + spec.phase)) * spec.rxAmp;
      final ry = spec.ry0 + _tau * t * spec.spinCycles;
      final rz = spec.rz0 +
          math.cos(_tau * (t * spec.rockCycles + spec.phase)) * spec.rzAmp;

      final matrix = Matrix4.identity()
        ..rotateY(ry)
        ..rotateX(rx)
        ..rotateZ(rz);

      final rawColor = palette[spec.paletteIndex % palette.length];
      // Atmospheric paper softening for farther shapes.
      final paperColor = Color.lerp(
        backgroundColor,
        rawColor,
        (0.55 + spec.depth * 0.45).clamp(0.0, 1.0),
      )!;

      final faces = _facesForKind(spec.kind, t, spec.phase);
      final shapeScale = spec.size * (0.78 + intensity.clamp(0.4, 1.4) * 0.22);

      _paintModelFaces(
        canvas: canvas,
        origin: Offset(cx, cy),
        scale: shapeScale,
        depth: spec.depth,
        matrix: matrix,
        baseColor: paperColor,
        faces: faces,
      );
    }
  }

  List<_FaceSpec> _facesForKind(_OrigamiKind kind, double t, double phase) {
    switch (kind) {
      case _OrigamiKind.crane:
        // Articulated origami tsuru crane with calm slow wingbeats, raised back, neck & tail.
        final flap = math.sin(_tau * (t * 4.0 + phase)) * 0.28;
        final peak = Vector3(0.0, -0.05, 0.24);
        final breast = Vector3(0.0, -0.32, -0.05);
        final tailBase = Vector3(0.0, 0.30, -0.04);
        final leftMid = Vector3(-0.34, -0.06, 0.08 + flap * 0.35);
        final rightMid = Vector3(0.34, -0.06, 0.08 + flap * 0.35);
        final leftTip = Vector3(-1.02, -0.18 + flap * 0.25, -0.18 + flap);
        final rightTip = Vector3(1.02, -0.18 + flap * 0.25, -0.18 + flap);
        final neckMid = Vector3(0.04, -0.70, 0.14);
        final beak = Vector3(0.22, -0.84, 0.06);
        final tailTip = Vector3(-0.04, 0.88, 0.26);

        return [
          // Central diamond body facets
          _FaceSpec(peak, breast, leftMid, tint: 0.06),
          _FaceSpec(peak, rightMid, breast, tint: 0.02),
          _FaceSpec(peak, leftMid, tailBase, tint: -0.04),
          _FaceSpec(peak, tailBase, rightMid, tint: -0.06),
          // Swept folded wings
          _FaceSpec(peak, leftMid, leftTip, tint: 0.10),
          _FaceSpec(leftMid, tailBase, leftTip, tint: -0.02),
          _FaceSpec(peak, rightTip, rightMid, tint: 0.08),
          _FaceSpec(rightMid, rightTip, tailBase, tint: -0.04),
          // Slender neck, head & tail
          _FaceSpec(breast, leftMid * 0.55, neckMid, tint: -0.05),
          _FaceSpec(breast, neckMid, rightMid * 0.55, tint: 0.03),
          _FaceSpec(neckMid, Vector3(-0.04, -0.60, 0.08), beak, tint: -0.08),
          _FaceSpec(tailBase, leftMid * 0.45, tailTip, tint: 0.05),
          _FaceSpec(tailBase, tailTip, rightMid * 0.45, tint: -0.06),
        ];

      case _OrigamiKind.plane:
        // Classic dart paper plane with dihedral wings and recessed keel.
        final nose = Vector3(0.0, -1.0, 0.02);
        final keelTail = Vector3(0.0, 0.64, -0.26);
        final spineTail = Vector3(0.0, 0.58, 0.06);
        final leftFold = Vector3(-0.22, 0.56, 0.02);
        final rightFold = Vector3(0.22, 0.56, 0.02);
        final leftTip = Vector3(-0.78, 0.72, 0.26);
        final rightTip = Vector3(0.78, 0.72, 0.26);

        return [
          _FaceSpec(nose, leftFold, keelTail, tint: -0.10),
          _FaceSpec(nose, keelTail, rightFold, tint: -0.06),
          _FaceSpec(nose, spineTail, leftFold, tint: 0.05),
          _FaceSpec(nose, rightFold, spineTail, tint: 0.02),
          _FaceSpec(nose, leftTip, leftFold, tint: 0.12),
          _FaceSpec(nose, rightFold, rightTip, tint: 0.08),
        ];

      case _OrigamiKind.boat:
        // Traditional origami paper boat with 3D faceted hull & central sail peak.
        final bow = Vector3(-0.92, 0.04, 0.0);
        final stern = Vector3(0.92, 0.04, 0.0);
        final hullLeftBottom = Vector3(-0.52, 0.44, 0.18);
        final hullRightBottom = Vector3(0.52, 0.44, 0.18);
        final hullBackLeft = Vector3(-0.52, 0.44, -0.18);
        final hullBackRight = Vector3(0.52, 0.44, -0.18);
        final deckMid = Vector3(0.0, 0.10, 0.16);
        final deckBack = Vector3(0.0, 0.10, -0.16);
        final sailPeak = Vector3(0.0, -0.76, 0.0);

        return [
          // Front hull
          _FaceSpec(bow, hullLeftBottom, deckMid, tint: -0.04),
          _FaceSpec(deckMid, hullLeftBottom, hullRightBottom, tint: -0.08),
          _FaceSpec(deckMid, hullRightBottom, stern, tint: -0.02),
          // Back hull
          _FaceSpec(bow, deckBack, hullBackLeft, tint: -0.10),
          _FaceSpec(deckBack, hullBackRight, hullBackLeft, tint: -0.12),
          _FaceSpec(deckBack, stern, hullBackRight, tint: -0.08),
          // Raised twin sail peak
          _FaceSpec(sailPeak, Vector3(-0.44, 0.08, 0.0), deckMid, tint: 0.12),
          _FaceSpec(sailPeak, deckMid, Vector3(0.44, 0.08, 0.0), tint: 0.04),
          _FaceSpec(sailPeak, deckBack, Vector3(-0.44, 0.08, 0.0), tint: 0.02),
          _FaceSpec(sailPeak, Vector3(0.44, 0.08, 0.0), deckBack, tint: -0.06),
        ];

      case _OrigamiKind.pinwheel:
        // Folded 4-blade origami shuriken / pinwheel with alternating ridges.
        final centerFront = Vector3(0.0, 0.0, 0.22);
        final faces = <_FaceSpec>[];
        for (var k = 0; k < 4; k++) {
          final a0 = k * (math.pi / 2.0);
          final a1 = a0 + math.pi / 2.0;
          final aTip = a0 + math.pi * 0.22;
          final inner0 = Vector3(math.cos(a0) * 0.34, math.sin(a0) * 0.34, 0.04);
          final inner1 = Vector3(math.cos(a1) * 0.34, math.sin(a1) * 0.34, -0.04);
          final tip = Vector3(math.cos(aTip) * 0.94, math.sin(aTip) * 0.94, 0.14);
          final crease = Vector3(
            math.cos(a0 + 0.12) * 0.54,
            math.sin(a0 + 0.12) * 0.54,
            -0.12,
          );
          faces.add(_FaceSpec(centerFront, inner0, tip, tint: 0.10));
          faces.add(_FaceSpec(centerFront, tip, inner1, tint: -0.04));
          faces.add(_FaceSpec(inner0, crease, tip, tint: -0.08));
        }
        return faces;
    }
  }

  void _paintModelFaces({
    required Canvas canvas,
    required Offset origin,
    required double scale,
    required double depth,
    required Matrix4 matrix,
    required Color baseColor,
    required List<_FaceSpec> faces,
  }) {
    final shadowDx = 7.0 + depth * 9.0;
    final shadowDy = 11.0 + depth * 13.0;
    final shadowAlpha = (0.045 + depth * 0.045).clamp(0.0, 0.12);
    _shadowPaint.color = _sumiInk.withValues(alpha: shadowAlpha);

    // Transform & sort facets by average transformed Z (painter's order).
    final projected = <_ProjectedFace>[];
    for (final face in faces) {
      final p0 = matrix.transformed3(face.a.clone());
      final p1 = matrix.transformed3(face.b.clone());
      final p2 = matrix.transformed3(face.c.clone());

      final e1 = p1 - p0;
      final e2 = p2 - p0;
      final normal = e1.cross(e2);
      final len = normal.length;
      if (len < 1e-5) continue;

      final isReverseSide = normal.z < 0;
      if (isReverseSide) normal.negate();
      normal.scale(1.0 / len);

      final avgZ = (p0.z + p1.z + p2.z) / 3.0;
      projected.add(
        _ProjectedFace(
          o0: Offset(origin.dx + p0.x * scale, origin.dy + p0.y * scale),
          o1: Offset(origin.dx + p1.x * scale, origin.dy + p1.y * scale),
          o2: Offset(origin.dx + p2.x * scale, origin.dy + p2.y * scale),
          normal: normal,
          avgZ: avgZ,
          isReverseSide: isReverseSide,
          tint: face.tint,
        ),
      );
    }

    projected.sort((a, b) => a.avgZ.compareTo(b.avgZ));

    // Pass 1: crisp flat paper drop shadow (no blur filter overhead).
    for (final f in projected) {
      final shadowPath = Path()
        ..moveTo(f.o0.dx + shadowDx, f.o0.dy + shadowDy)
        ..lineTo(f.o1.dx + shadowDx, f.o1.dy + shadowDy)
        ..lineTo(f.o2.dx + shadowDx, f.o2.dy + shadowDy)
        ..close();
      canvas.drawPath(shadowPath, _shadowPaint);
    }

    // Pass 2: shaded facets + crisp fold crease hairlines.
    _strokePaint
      ..color = _sumiInk.withValues(alpha: (0.10 + depth * 0.08).clamp(0.0, 0.22))
      ..strokeWidth = 0.7;

    for (final f in projected) {
      // Authentic kami paper: colored front, warm ivory back.
      final sideBase = f.isReverseSide
          ? Color.lerp(baseColor, _washiIvory, 0.58)!
          : baseColor;

      final lambert = f.normal.dot(_lightDir).clamp(0.0, 1.0);
      final shadeFactor = (lambert * 0.55 + f.tint).clamp(-0.35, 0.45);
      final faceColor = shadeFactor >= 0
          ? Color.lerp(sideBase, Colors.white, shadeFactor * 0.55)!
          : Color.lerp(sideBase, _sumiInk, -shadeFactor * 0.42)!;

      final path = Path()
        ..moveTo(f.o0.dx, f.o0.dy)
        ..lineTo(f.o1.dx, f.o1.dy)
        ..lineTo(f.o2.dx, f.o2.dy)
        ..close();

      _fillPaint.color = faceColor;
      canvas.drawPath(path, _fillPaint);
      canvas.drawPath(path, _strokePaint);
    }
  }

  void _paintPaperMotes(Canvas canvas, Size size, double t) {
    if (intensity <= 0.05) return;

    for (var i = 0; i < _motes.length; i++) {
      final m = _motes[i];
      final angle = _tau * (t * m.cycles + m.phase);
      final x = m.nx * size.width + math.cos(angle) * m.driftAmpX;
      final y = m.ny * size.height + math.sin(angle) * m.driftAmpY;
      final twinkle = 0.65 + 0.35 * math.sin(angle + m.phase * _tau);
      final alpha = (m.alpha * twinkle * intensity).clamp(0.0, 0.35);

      _fillPaint.color = (i % 3 == 0
              ? primaryColor
              : i % 3 == 1
                  ? accentColor
                  : _creaseTint)
          .withValues(alpha: alpha);

      final r = m.size;
      final diamond = Path()
        ..moveTo(x, y - r)
        ..lineTo(x + r * 0.85, y)
        ..lineTo(x, y + r)
        ..lineTo(x - r * 0.85, y)
        ..close();
      canvas.drawPath(diamond, _fillPaint);
    }
  }

  void _paintEdgeFrame(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      math.max(size.width, size.height) * 0.82,
      [
        Colors.transparent,
        Colors.transparent,
        _edgeParchment.withValues(alpha: 0.24),
      ],
      const [0.0, 0.62, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _OrigamiPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}

class _ProjectedFace {
  final Offset o0;
  final Offset o1;
  final Offset o2;
  final Vector3 normal;
  final double avgZ;
  final bool isReverseSide;
  final double tint;

  const _ProjectedFace({
    required this.o0,
    required this.o1,
    required this.o2,
    required this.normal,
    required this.avgZ,
    required this.isReverseSide,
    required this.tint,
  });
}
