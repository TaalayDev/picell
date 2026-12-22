import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/stained_glass_flagship.dart';
import 'theme.dart';

// ============================================================================
// STAINED GLASS THEME BUILDER — CATHEDRAL ROSE WINDOW & LEADED JEWEL GLASS
// ============================================================================

AppTheme buildStainedGlassTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.cinzelTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.latoTextTheme);

  // Illuminated Ruby Rose (~5.6:1 with lead ink, ~5.2:1 on surface) + Cathedral Gold (~11.6:1).
  const primary = Color(0xFFF0526E);
  const primaryVariant = Color(0xFFC4324E);
  const accent = Color(0xFFF2C14E);
  const background = Color(0xFF0D0C14);
  const surface = Color(0xFF161522);
  const surfaceVariant = Color(0xFF201E30);
  const textPrimary = Color(0xFFF6F1E3);
  const textSecondary = Color(0xFFC6C1D4);

  return AppTheme(
    type: ThemeType.stainedGlass,
    isDark: true,

    // Primary: illuminated cathedral ruby rose
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF14080D),

    // Accent: cathedral gold leaf
    accentColor: accent,
    onAccent: const Color(0xFF120F0A),

    // Backgrounds: gothic cathedral nave slate ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: illuminated vellum & clerestory silver mist
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF757087),

    // UI colors
    divider: const Color(0xFF35334C),
    toolbarColor: surface,
    error: const Color(0xFFF06060),
    success: const Color(0xFF4CC38A),
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF2A2840),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: accent,
    selectionFill: const Color(0x30F2C14E),

    // Icon colors
    activeIcon: accent,
    inactiveIcon: textSecondary,

    // Typography — Cinzel gothic monumental headings + Lato clean body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.75,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.stainedGlass,
    flagship: buildStainedGlassFlagshipConfig(),
  );
}

// ============================================================================
// STAINED GLASS BACKGROUND — FULL-SCREEN BACKLIT LEADED MOSAIC (ZERO-BLUR)
// ============================================================================

class StainedGlassBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const StainedGlassBackground({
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

    final geometryCache = useMemoized(() => _GeometryCache());

    return RepaintBoundary(
      child: CustomPaint(
        painter: _StainedGlassPainter(
          animation: controller,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
          geometryCache: geometryCache,
          animationEnabled: animate,
        ),
        size: Size.infinite,
        isComplex: true,
        willChange: animate,
      ),
    );
  }
}

class _GeometryCache {
  List<_Shard> shards = [];
  List<_DustMote> dust = [];
  Size? size;
}

class _Shard {
  final Path path;
  final Offset center;
  final double radius;
  final int type;
  final double baseOpacity;
  final double pulseOffset;

  const _Shard({
    required this.path,
    required this.center,
    required this.radius,
    required this.type,
    required this.baseOpacity,
    required this.pulseOffset,
  });
}

class _DustMote {
  final int id;
  final double nx;
  final double ny;
  final double size;
  final int speedCycles;
  final double baseAlpha;

  const _DustMote({
    required this.id,
    required this.nx,
    required this.ny,
    required this.size,
    required this.speedCycles,
    required this.baseAlpha,
  });
}

class _StainedGlassPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final _GeometryCache geometryCache;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _bgVoid = Color(0xFF040408);
  static const Color _leadDark = Color(0xFF08080D);
  static const Color _warmHighlight = Color(0xFFFFF5DC);

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _leadPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _leadHighlightPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _rayPaint = Paint()..style = PaintingStyle.fill;
  final Path _rayPath = Path();

  _StainedGlassPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
    required this.geometryCache,
    required this.animationEnabled,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    if (geometryCache.size != size || geometryCache.shards.isEmpty) {
      _generateGeometry(size);
      _generateDust();
      geometryCache.size = size;
    }

    final t = animationEnabled ? animation.value : 0.25;
    final phase = _tau * t;
    final pulse = 0.5 + 0.5 * math.sin(phase * 4);

    // Deep cathedral backing
    _fillPaint
      ..shader = null
      ..color = _bgVoid;
    canvas.drawRect(Offset.zero & size, _fillPaint);

    // Smooth figure-8 backlit sunbeam gliding behind the stained-glass mosaic
    final lightX = size.width * 0.5 + math.cos(phase) * size.width * 0.34;
    final lightY = size.height * 0.40 + math.sin(phase * 2) * size.height * 0.16;
    final lightPos = Offset(lightX, lightY);

    // 1. Volumetric cathedral god rays behind the glass
    _paintGodRays(canvas, size, lightPos, phase, pulse);

    // 2. Backlit faceted stained-glass mosaic shards
    _paintGlassLayer(canvas, size, lightPos, pulse);

    // 3. Thick 3D lead cames with crisp zero-blur metallic bevel highlight
    _paintLeadLines(canvas);

    // 4. Sunlit floating dust motes catching light near the beam
    _paintDustMotes(canvas, size, lightPos, t, phase);

    // 5. Deep cathedral vignette
    _paintVignette(canvas, size);
  }

  void _paintGodRays(Canvas canvas, Size size, Offset lightPos, double phase, double pulse) {
    if (intensity < 0.08) return;
    final scale = intensity.clamp(0.3, 1.3);
    const count = 5;

    canvas.save();
    canvas.translate(lightPos.dx, lightPos.dy);
    // Gentle exact-cycle oscillation so there is never a snap at loop wrap
    canvas.rotate(math.sin(phase) * 0.24);

    for (var i = 0; i < count; i++) {
      final angle = (_tau * i) / count;
      final rayIntensity = 0.5 + 0.5 * math.sin(phase * 2 + i * 1.1);
      final alpha = (0.075 * rayIntensity * scale * (0.85 + 0.15 * pulse)).clamp(0.0, 0.12);

      _rayPaint.shader = ui.Gradient.radial(
        Offset.zero,
        size.longestSide * 0.80,
        [accentColor.withValues(alpha: alpha), Colors.transparent],
        const [0.0, 0.72],
      );

      _rayPath
        ..reset()
        ..moveTo(0, 0)
        ..lineTo(math.cos(angle - 0.28) * size.longestSide, math.sin(angle - 0.28) * size.longestSide)
        ..lineTo(math.cos(angle + 0.28) * size.longestSide, math.sin(angle + 0.28) * size.longestSide)
        ..close();

      canvas.drawPath(_rayPath, _rayPaint);
    }
    _rayPaint.shader = null;
    canvas.restore();
  }

  void _paintGlassLayer(Canvas canvas, Size size, Offset lightPos, double pulse) {
    final maxDist = size.longestSide;
    final scale = intensity.clamp(0.3, 1.3);

    for (final shard in geometryCache.shards) {
      final dist = (shard.center - lightPos).distance;
      final proximity = (1.0 - (dist / (maxDist * 0.62))).clamp(0.0, 1.0);

      var alpha = shard.baseOpacity + (proximity * 0.44) + (pulse * 0.08 * shard.pulseOffset);
      alpha = (alpha * scale).clamp(0.0, 0.76);
      if (alpha < 0.01) continue;

      var color = _getShardColor(shard.type);

      // Warm backlit jewel glow near the light source (capped to keep UI text crisp)
      if (proximity > 0.65) {
        final glow = ((proximity - 0.65) / 0.35).clamp(0.0, 1.0);
        color = Color.lerp(color, _warmHighlight, glow * 0.42)!;
      }

      _fillPaint.shader = ui.Gradient.radial(
        shard.center,
        math.max(shard.radius * 1.5, 1.0),
        [
          color.withValues(alpha: alpha),
          color.withValues(alpha: alpha * 0.56),
        ],
        const [0.10, 1.0],
      );
      canvas.drawPath(shard.path, _fillPaint);
    }
    _fillPaint.shader = null;
  }

  Color _getShardColor(int type) {
    switch (type) {
      case 0:
        return const Color(0xFFD92646); // Cathedral Ruby
      case 1:
        return const Color(0xFF1B4965); // Deep Sapphire
      case 2:
        return accentColor; // Illuminated Gold
      case 3:
        return const Color(0xFF2D6A4F); // Bottle Emerald
      case 4:
        return const Color(0xFF7209B7); // Royal Amethyst
      case 5:
        return const Color(0xFFE87A14); // Cathedral Amber
      default:
        return primaryColor;
    }
  }

  void _paintLeadLines(Canvas canvas) {
    final scale = intensity.clamp(0.4, 1.3);

    // 1. Thick dark lead cames separating every glass pane
    _leadPaint
      ..color = _leadDark
      ..strokeWidth = 3.0 * scale;

    for (final shard in geometryCache.shards) {
      canvas.drawPath(shard.path, _leadPaint);
    }

    // 2. Crisp zero-blur pewter bevel highlight offset top-left for 3D lead volume
    if (intensity > 0.4) {
      _leadHighlightPaint
        ..strokeWidth = 0.9 * scale
        ..color = Colors.white.withValues(alpha: (0.14 * scale).clamp(0.0, 0.20));

      canvas.save();
      canvas.translate(-1.0, -1.0);
      for (final shard in geometryCache.shards) {
        canvas.drawPath(shard.path, _leadHighlightPaint);
      }
      canvas.restore();
    }
  }

  void _paintDustMotes(Canvas canvas, Size size, Offset lightPos, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);

    for (final mote in geometryCache.dust) {
      final dy = ((mote.ny + t * mote.speedCycles) % 1.0) * size.height;
      final dx = mote.nx * size.width + math.sin(phase + mote.id * 0.7) * 18.0 * scale;
      final pos = Offset(dx, dy);

      final dist = (pos - lightPos).distance;
      final proximity = (1.0 - (dist / (size.longestSide * 0.42))).clamp(0.0, 1.0);
      if (proximity <= 0.01) continue;

      final alpha = (proximity * mote.baseAlpha * 0.85 * scale).clamp(0.0, 0.72);
      _fillPaint.color = accentColor.withValues(alpha: alpha);
      canvas.drawCircle(pos, mote.size * scale, _fillPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.75,
      [
        Colors.transparent,
        Colors.black.withValues(alpha: (0.36 * intensity).clamp(0.0, 0.52)),
        Colors.black.withValues(alpha: (0.82 * intensity).clamp(0.0, 0.92)),
      ],
      const [0.38, 0.76, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;
  }

  // ==========================================================================
  // GEOMETRY GENERATION
  // ==========================================================================

  void _generateGeometry(Size size) {
    geometryCache.shards.clear();
    final rng = math.Random(777);

    const cols = 7;
    const rows = 12;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final points = <Offset>[];

    for (var y = 0; y <= rows; y++) {
      for (var x = 0; x <= cols; x++) {
        var dx = 0.0;
        var dy = 0.0;
        if (x > 0 && x < cols) dx = (rng.nextDouble() - 0.5) * cellW * 0.6;
        if (y > 0 && y < rows) dy = (rng.nextDouble() - 0.5) * cellH * 0.6;
        points.add(Offset(x * cellW + dx, y * cellH + dy));
      }
    }

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final tl = y * (cols + 1) + x;
        final tr = tl + 1;
        final bl = (y + 1) * (cols + 1) + x;
        final br = bl + 1;

        final shapeType = rng.nextDouble();
        if (shapeType > 0.85) {
          _addShard(rng, [points[tl], points[tr], points[br], points[bl]]);
        } else if (rng.nextBool()) {
          _addShard(rng, [points[tl], points[tr], points[br]]);
          _addShard(rng, [points[tl], points[br], points[bl]]);
        } else {
          _addShard(rng, [points[tr], points[br], points[bl]]);
          _addShard(rng, [points[tl], points[tr], points[bl]]);
        }
      }
    }
  }

  void _addShard(math.Random rng, List<Offset> polyPoints) {
    final path = Path()..moveTo(polyPoints[0].dx, polyPoints[0].dy);
    for (var i = 1; i < polyPoints.length; i++) {
      path.lineTo(polyPoints[i].dx, polyPoints[i].dy);
    }
    path.close();

    var cx = 0.0;
    var cy = 0.0;
    for (final p in polyPoints) {
      cx += p.dx;
      cy += p.dy;
    }
    final center = Offset(cx / polyPoints.length, cy / polyPoints.length);

    var maxR = 0.0;
    for (final p in polyPoints) {
      final r = (p - center).distance;
      if (r > maxR) maxR = r;
    }

    geometryCache.shards.add(_Shard(
      path: path,
      center: center,
      radius: maxR,
      type: rng.nextInt(6),
      baseOpacity: 0.16 + rng.nextDouble() * 0.28,
      pulseOffset: rng.nextDouble(),
    ));
  }

  void _generateDust() {
    if (geometryCache.dust.isNotEmpty) return;
    final rng = math.Random(123);
    for (var i = 0; i < 48; i++) {
      geometryCache.dust.add(_DustMote(
        id: i,
        nx: rng.nextDouble(),
        ny: rng.nextDouble(),
        size: 1.0 + rng.nextDouble() * 1.8,
        speedCycles: 1 + (i % 2), // Exact integer cycles per 56s -> seamless wrap
        baseAlpha: 0.35 + rng.nextDouble() * 0.55,
      ));
    }
  }

  @override
  bool shouldRepaint(covariant _StainedGlassPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
