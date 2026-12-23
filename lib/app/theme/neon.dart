import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/neon_flagship.dart';
import 'theme.dart';

// ============================================================================
// NEON THEME BUILDER — MIDNIGHT NEON-TUBE STUDIO & GLASS SIGNCRAFT
// ============================================================================

AppTheme buildNeonTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.audiowideTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.outfitTextTheme);

  // Phosphor Neon Mint (~15.1:1 with ink, ~14.3:1 on surface, ~12.8:1 on surfaceVariant)
  // + Electric Orchid-Magenta (~7.44:1 with ink, ~6.93:1 on surface, ~6.18:1 on surfaceVariant).
  const primary = Color(0xFF2BFFA8);
  const primaryVariant = Color(0xFF00CC7A);
  const accent = Color(0xFFFF5CF0);
  const background = Color(0xFF090A16);
  const surface = Color(0xFF121428);
  const surfaceVariant = Color(0xFF1B1E3B);
  const textPrimary = Color(0xFFECFFF9);
  const textSecondary = Color(0xFFA5C4C4);

  return AppTheme(
    type: ThemeType.neon,
    isDark: true,

    // Primary: phosphor neon mint
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF051610),

    // Accent: electric orchid-magenta
    accentColor: accent,
    onAccent: const Color(0xFF1A0518),

    // Backgrounds: midnight glass-studio indigo ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: mint-ice white & cool glass-mint slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF5E7580),

    // UI colors
    divider: const Color(0xFF313666),
    toolbarColor: surface,
    error: const Color(0xFFFF5C7C),
    success: primary,
    warning: const Color(0xFFFFE047),

    // Grid colors
    gridLine: const Color(0xFF282D54),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x2E2BFFA8),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Audiowide neon-tube display headings + Outfit geometric body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
        letterSpacing: 1.0,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.7,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.9,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.neon,
    flagship: buildNeonFlagshipConfig(),
  );
}

// ============================================================================
// NEON BACKGROUND — STATELESS ZERO-BLUR MIDNIGHT NEON-TUBE STUDIO
// ============================================================================

class NeonBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const NeonBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final shouldAnimate = enableAnimation && !disableAnimations;

    final controller = useAnimationController(
      duration: ThemeType.neon.animationDuration,
    );

    useEffect(() {
      if (shouldAnimate) {
        controller.repeat();
      } else {
        controller.stop();
        controller.value = 0.25;
      }
      return null;
    }, [shouldAnimate]);

    final scene = useMemoized(_NeonSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _NeonPainter(
          progress: controller,
          scene: scene,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _PhosphorMoteSpec {
  final double x0;
  final double y0;
  final double radius;
  final int driftCycles;
  final int twinkleCycles;
  final double phase;
  final int colorKind; // 0 = mint, 1 = orchid, 2 = electric cyan

  const _PhosphorMoteSpec({
    required this.x0,
    required this.y0,
    required this.radius,
    required this.driftCycles,
    required this.twinkleCycles,
    required this.phase,
    required this.colorKind,
  });
}

class _NeonSceneData {
  final List<_PhosphorMoteSpec> motes;

  const _NeonSceneData({required this.motes});

  factory _NeonSceneData.generate() {
    final rng = math.Random(198411);
    final motes = List<_PhosphorMoteSpec>.generate(12, (i) {
      return _PhosphorMoteSpec(
        x0: 0.08 + rng.nextDouble() * 0.84,
        y0: 0.08 + rng.nextDouble() * 0.78,
        radius: 1.0 + rng.nextDouble() * 1.4,
        driftCycles: 1,
        twinkleCycles: 1 + (i % 2),
        phase: rng.nextDouble() * math.pi * 2.0,
        colorKind: i % 3,
      );
    });
    return _NeonSceneData(motes: motes);
  }
}

class _NeonPainter extends CustomPainter {
  final Animation<double> progress;
  final _NeonSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const Color _wallTop = Color(0xFF070812);
  static const Color _wallMid = Color(0xFF0E1022);
  static const Color _wallLow = Color(0xFF151833);
  static const Color _brickSeam = Color(0xFF262A52);
  static const Color _electricCyan = Color(0xFF53C9FF);
  static const Color _electrodeCap = Color(0xFF1A1D36);

  _NeonPainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: progress);

  Color _colorFor(int kind) {
    switch (kind) {
      case 1:
        return accentColor;
      case 2:
        return _electricCyan;
      default:
        return primaryColor;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.value;
    final alphaScale = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintStudioWallAndWashes(canvas, size, t, alphaScale);
    _paintSculptedNeonSigns(canvas, size, t, alphaScale);
    _paintReflectiveFloor(canvas, size, t, alphaScale);
    _paintPhosphorMotes(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintStudioWallAndWashes(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_wallTop, _wallMid, _wallLow],
          const [0.0, 0.56, 1.0],
        ),
    );

    // Subtle dark architectural brick/tile studio seams
    final brickH = (size.shortestSide * 0.055).clamp(18.0, 38.0);
    final brickW = brickH * 2.2;
    final seamPaint = Paint()
      ..color = _brickSeam.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.24))
      ..strokeWidth = 0.7;

    final rows = (size.height * 0.89 / brickH).ceil().clamp(2, 28);
    final cols = (size.width / brickW).ceil().clamp(2, 24);
    for (var r = 1; r <= rows; r++) {
      final y = r * brickH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), seamPaint);
      final stagger = r.isEven ? brickW * 0.5 : 0.0;
      for (var c = 0; c <= cols; c++) {
        final x = c * brickW + stagger;
        if (x > 0 && x < size.width) {
          canvas.drawLine(Offset(x, y - brickH), Offset(x, y), seamPaint);
        }
      }
    }

    // Zero-blur ambient wall washes cast by the left mint & right orchid glass signs
    final humA = 0.90 + 0.10 * math.sin(_twoPi * t);
    final humB = 0.90 + 0.10 * math.cos(_twoPi * t);
    final washR = (size.longestSide * 0.44).clamp(64.0, 480.0);

    final leftWash = Offset(size.width * 0.22, size.height * 0.42);
    canvas.drawCircle(
      leftWash,
      washR * humA,
      Paint()
        ..shader = ui.Gradient.radial(
          leftWash,
          washR * humA,
          [
            primaryColor.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.24)),
            _electricCyan.withValues(alpha: (0.05 * alphaScale).clamp(0.0, 0.10)),
            Colors.transparent,
          ],
          const [0.0, 0.48, 1.0],
        ),
    );

    final rightWash = Offset(size.width * 0.76, size.height * 0.36);
    canvas.drawCircle(
      rightWash,
      washR * humB,
      Paint()
        ..shader = ui.Gradient.radial(
          rightWash,
          washR * humB,
          [
            accentColor.withValues(alpha: (0.15 * alphaScale).clamp(0.0, 0.25)),
            _electricCyan.withValues(alpha: (0.05 * alphaScale).clamp(0.0, 0.10)),
            Colors.transparent,
          ],
          const [0.0, 0.46, 1.0],
        ),
    );
  }

  void _drawGlassTube(
    Canvas canvas,
    Path path,
    Color color, {
    required double coreWidth,
    required double hum,
    required double alphaScale,
  }) {
    final s = hum * alphaScale;
    // 1. Wide soft outer glass bloom (zero blur)
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = coreWidth * 5.2
        ..color = color.withValues(alpha: (0.08 * s).clamp(0.0, 0.15)),
    );
    // 2. Mid neon glass halo
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = coreWidth * 2.5
        ..color = color.withValues(alpha: (0.20 * s).clamp(0.0, 0.34)),
    );
    // 3. Vibrant glass tube
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = coreWidth
        ..color = color.withValues(alpha: (0.68 * s).clamp(0.0, 0.88)),
    );
    // 4. White-hot inner gas filament
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = (coreWidth * 0.35).clamp(0.7, 1.8)
        ..color = Colors.white.withValues(alpha: (0.58 * s).clamp(0.0, 0.78)),
    );
  }

  void _drawElectrodeCap(Canvas canvas, Offset p) {
    canvas.drawCircle(p, 3.0, Paint()..color = _electrodeCap);
    canvas.drawCircle(
      p,
      3.0,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: 0.25),
    );
  }

  void _paintSculptedNeonSigns(Canvas canvas, Size size, double t, double alphaScale) {
    final w = size.width;
    final h = size.height;
    final humMint = 0.88 + 0.12 * math.sin(_twoPi * t);
    final humOrchid = 0.88 + 0.12 * math.sin(_twoPi * 2.0 * t + 1.4);
    final humCyan = 0.90 + 0.10 * math.cos(_twoPi * t + 0.8);

    // 1. Left sculpted double-tube neon-mint wave arch sign
    final archStart = Offset(w * 0.06, h * 0.54);
    final archEnd = Offset(w * 0.36, h * 0.36);
    final waveUpper = Path()
      ..moveTo(archStart.dx, archStart.dy)
      ..cubicTo(w * 0.14, h * 0.30, w * 0.26, h * 0.58, archEnd.dx, archEnd.dy);
    final waveLower = Path()
      ..moveTo(archStart.dx + 6, archStart.dy + 14)
      ..cubicTo(w * 0.15, h * 0.36, w * 0.27, h * 0.64, archEnd.dx + 6, archEnd.dy + 14);

    _drawGlassTube(canvas, waveUpper, primaryColor, coreWidth: 2.6, hum: humMint, alphaScale: alphaScale);
    _drawGlassTube(canvas, waveLower, _electricCyan, coreWidth: 1.9, hum: humCyan, alphaScale: alphaScale);
    _drawElectrodeCap(canvas, archStart);
    _drawElectrodeCap(canvas, archEnd);

    // 2. Right concentric neon-orchid halo ring & inscribed cyan glass diamond
    final ringCenter = Offset(w * 0.76, h * 0.36);
    final ringR = (size.shortestSide * 0.16).clamp(24.0, 124.0);

    final outerArcA = Path()
      ..addArc(Rect.fromCircle(center: ringCenter, radius: ringR), -math.pi * 0.82, math.pi * 1.18);
    final outerArcB = Path()
      ..addArc(Rect.fromCircle(center: ringCenter, radius: ringR), math.pi * 0.46, math.pi * 0.62);
    _drawGlassTube(canvas, outerArcA, accentColor, coreWidth: 2.8, hum: humOrchid, alphaScale: alphaScale);
    _drawGlassTube(canvas, outerArcB, primaryColor, coreWidth: 2.2, hum: humMint, alphaScale: alphaScale);

    // Inscribed glowing cyan glass diamond
    final dr = ringR * 0.64;
    final diamond = Path()
      ..moveTo(ringCenter.dx, ringCenter.dy - dr)
      ..lineTo(ringCenter.dx + dr, ringCenter.dy)
      ..lineTo(ringCenter.dx, ringCenter.dy + dr)
      ..lineTo(ringCenter.dx - dr, ringCenter.dy)
      ..close();
    _drawGlassTube(canvas, diamond, _electricCyan, coreWidth: 2.0, hum: humCyan, alphaScale: alphaScale);

    // Mounting electrode standoffs on the ring
    _drawElectrodeCap(
      canvas,
      ringCenter + Offset(math.cos(-math.pi * 0.82) * ringR, math.sin(-math.pi * 0.82) * ringR),
    );
    _drawElectrodeCap(
      canvas,
      ringCenter + Offset(math.cos(math.pi * 0.36) * ringR, math.sin(math.pi * 0.36) * ringR),
    );

    // 3. Minimalist curved neon corner framing brackets (top-left & bottom-right)
    final bracketLen = (size.shortestSide * 0.08).clamp(16.0, 56.0);
    final tlBracket = Path()
      ..moveTo(w * 0.04, h * 0.14 + bracketLen)
      ..lineTo(w * 0.04, h * 0.14 + 10)
      ..quadraticBezierTo(w * 0.04, h * 0.14, w * 0.04 + 10, h * 0.14)
      ..lineTo(w * 0.04 + bracketLen, h * 0.14);
    _drawGlassTube(canvas, tlBracket, accentColor, coreWidth: 1.8, hum: humOrchid * 0.85, alphaScale: alphaScale);

    final brBracket = Path()
      ..moveTo(w * 0.96 - bracketLen, h * 0.78)
      ..lineTo(w * 0.96 - 10, h * 0.78)
      ..quadraticBezierTo(w * 0.96, h * 0.78, w * 0.96, h * 0.78 - 10)
      ..lineTo(w * 0.96, h * 0.78 - bracketLen);
    _drawGlassTube(canvas, brBracket, primaryColor, coreWidth: 1.8, hum: humMint * 0.85, alphaScale: alphaScale);
  }

  void _paintReflectiveFloor(Canvas canvas, Size size, double t, double alphaScale) {
    final floorY = size.height * 0.89;
    final floorRect = Rect.fromLTWH(0, floorY, size.width, size.height - floorY);

    canvas.drawRect(
      floorRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, floorY),
          Offset(0, size.height),
          const [Color(0xFF0B0D1D), Color(0xFF05060E)],
        ),
    );

    // Horizon glass reflection seam
    canvas.drawLine(
      Offset(0, floorY),
      Offset(size.width, floorY),
      Paint()
        ..strokeWidth = 1.0
        ..shader = ui.Gradient.linear(
          Offset(0, floorY),
          Offset(size.width, floorY),
          [
            primaryColor.withValues(alpha: 0.0),
            primaryColor.withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.38)),
            accentColor.withValues(alpha: (0.26 * alphaScale).clamp(0.0, 0.40)),
            accentColor.withValues(alpha: 0.0),
          ],
          const [0.0, 0.25, 0.76, 1.0],
        ),
    );

    // Soft vertical specular reflections on the dark studio floor
    final shimmer = 0.84 + 0.16 * math.sin(_twoPi * t);
    final pools = [
      (x: 0.22, w: 0.26, col: primaryColor),
      (x: 0.76, w: 0.28, col: accentColor),
    ];
    for (final p in pools) {
      final cx = size.width * p.x;
      final pw = size.width * p.w;
      canvas.drawRect(
        Rect.fromLTWH(cx - pw * 0.5, floorY, pw, size.height - floorY),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, floorY),
            Offset(cx, size.height),
            [
              p.col.withValues(alpha: (0.14 * shimmer * alphaScale).clamp(0.0, 0.24)),
              p.col.withValues(alpha: 0.0),
            ],
          ),
      );
    }
  }

  void _paintPhosphorMotes(Canvas canvas, Size size, double t, double alphaScale) {
    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in scene.motes) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * m.twinkleCycles * t + m.phase));
      final dx = math.sin(_twoPi * m.driftCycles * t + m.phase) * 12.0;
      final dy = math.cos(_twoPi * m.driftCycles * t + m.phase) * 10.0;
      final pos = Offset(m.x0 * size.width + dx, m.y0 * size.height + dy);
      final col = _colorFor(m.colorKind);

      motePaint.color = col.withValues(alpha: (0.22 * twinkle * alphaScale).clamp(0.0, 0.38));
      canvas.drawCircle(pos, m.radius * 2.0, motePaint);
      motePaint.color = Colors.white.withValues(alpha: (0.45 * twinkle * alphaScale).clamp(0.0, 0.65));
      canvas.drawCircle(pos, m.radius * 0.7, motePaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.46),
          size.longestSide * 0.86,
          [
            Colors.transparent,
            const Color(0xFF050610).withValues(alpha: (0.24 * alphaScale).clamp(0.0, 0.38)),
            const Color(0xFF020309).withValues(alpha: (0.58 * alphaScale).clamp(0.0, 0.72)),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _NeonPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
