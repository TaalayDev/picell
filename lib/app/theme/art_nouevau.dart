import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/art_nouveau_flagship.dart';
import 'theme.dart';

// ============================================================================
// ART NOUVEAU THEME BUILDER — ALPHONSE MUCHA BELLE ÉPOQUE SALON
// ============================================================================

AppTheme buildArtNouveauTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.playfairDisplayTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.aliceTextTheme);

  // Mucha Peacock Teal (~7.1:1 with ivory & surface) + Burnished Antique Bronze (~5.6:1).
  const primary = Color(0xFF1F5B63);
  const primaryVariant = Color(0xFF144248);
  const accent = Color(0xFF825B14);
  const background = Color(0xFFF7F0DF);
  const surface = Color(0xFFFBF6EA);
  const surfaceVariant = Color(0xFFEFE6D1);
  const textPrimary = Color(0xFF2A2118);
  const textSecondary = Color(0xFF564738);

  return AppTheme(
    type: ThemeType.artNouveau,
    isDark: false,

    // Primary: Mucha peacock teal
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFFFAF5EA),

    // Accent: burnished antique bronze
    accentColor: accent,
    onAccent: const Color(0xFFFAF5EA),

    // Backgrounds: gilded Belle Époque parchment ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: warm dark sepia ink
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF958672),

    // UI colors
    divider: const Color(0xFFD6C7A3),
    toolbarColor: surface,
    error: const Color(0xFFA63E4E),
    success: const Color(0xFF3E6F46),
    warning: const Color(0xFF9A6818),

    // Grid colors
    gridLine: const Color(0xFFD9CBA8),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x261F5B63),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Playfair Display Belle Époque headings + Alice literary body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.italic,
        letterSpacing: 0.6,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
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
        letterSpacing: 0.4,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.artNouveau,
    flagship: buildArtNouveauFlagshipConfig(),
  );
}

// ============================================================================
// ART NOUVEAU BACKGROUND — STATELESS ZERO-BLUR MUCHA WHIPLASH SALON
// ============================================================================

class ArtNouveauBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const ArtNouveauBackground({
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
        painter: _ArtNouveauPainter(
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

class _PollenSpec {
  final double nx;
  final double phase;
  final double radius;
  final double swayAmp;
  final bool roseTint;

  const _PollenSpec({
    required this.nx,
    required this.phase,
    required this.radius,
    required this.swayAmp,
    required this.roseTint,
  });
}

class _ArtNouveauPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;
  final bool animationEnabled;

  static const double _tau = math.pi * 2.0;

  static const Color _parchmentLight = Color(0xFFFDF8EC);
  static const Color _parchmentMid = Color(0xFFF6EEDC);
  static const Color _parchmentWarm = Color(0xFFEBE0C6);
  static const Color _leafGold = Color(0xFFC9A24B);
  static const Color _sageLeaf = Color(0xFF6B8860);
  static const Color _dustyRose = Color(0xFFA65261);

  static final List<_PollenSpec> _pollen = List.unmodifiable(
    List.generate(20, (i) {
      final rng = math.Random(1900 + i * 41); // Paris Exposition Universelle 1900
      return _PollenSpec(
        nx: rng.nextDouble(),
        phase: rng.nextDouble(),
        radius: 1.4 + rng.nextDouble() * 1.5,
        swayAmp: 8.0 + rng.nextDouble() * 12.0,
        roseTint: i % 4 == 0,
      );
    }),
  );

  final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  final Paint _strokePaint = Paint()..style = PaintingStyle.stroke;
  final Path _path = Path();

  _ArtNouveauPainter({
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
    final unit = size.shortestSide.clamp(220.0, 900.0);

    _paintParchmentAndHalo(canvas, size, unit, phase);
    _paintWhiplashFrameAndVines(canvas, size, unit, phase);
    _paintGildedPollen(canvas, size, t, phase);
    _paintVignette(canvas, size);
  }

  void _paintParchmentAndHalo(Canvas canvas, Size size, double unit, double phase) {
    final rect = Offset.zero & size;
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.20),
      size.longestSide * 0.92,
      const [_parchmentLight, _parchmentMid, _parchmentWarm],
      const [0.0, 0.48, 1.0],
    );
    canvas.drawRect(rect, _fillPaint);
    _fillPaint.shader = null;

    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final pulse = 0.86 + 0.14 * (0.5 + 0.5 * math.sin(phase));

    // Faint Alphonse Mucha concentric decorative halo arch near top center
    final haloCenter = Offset(size.width * 0.5, size.height * 0.04);
    final outerR = (unit * 0.34).clamp(90.0, 260.0);
    final innerR = outerR * 0.84;

    _strokePaint
      ..strokeWidth = 1.2
      ..color = _leafGold.withValues(alpha: (0.20 * pulse * scale).clamp(0.0, 0.30));
    canvas.drawArc(
      Rect.fromCircle(center: haloCenter, radius: outerR),
      0.0,
      math.pi,
      false,
      _strokePaint,
    );

    _strokePaint
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.14 * pulse * scale).clamp(0.0, 0.22));
    canvas.drawArc(
      Rect.fromCircle(center: haloCenter, radius: innerR),
      0.0,
      math.pi,
      false,
      _strokePaint,
    );

    // Subtle petal medallions seated between the two halo arcs
    final midR = (outerR + innerR) * 0.5;
    _fillPaint.color = _leafGold.withValues(alpha: (0.14 * pulse * scale).clamp(0.0, 0.22));
    for (var i = 1; i < 12; i++) {
      final a = (i / 12) * math.pi;
      final pt = haloCenter + Offset(math.cos(a) * midR, math.sin(a) * midR);
      canvas.drawCircle(pt, 2.2 * scale, _fillPaint);
    }
  }

  /// Symmetrical Belle Époque whiplash side vines, lily buds & corner scrollwork
  /// hugging the outer perimeter so the central workspace stays pristine.
  void _paintWhiplashFrameAndVines(Canvas canvas, Size size, double unit, double phase) {
    if (intensity <= 0.04 || size.shortestSide < 120) return;
    final scale = intensity.clamp(0.35, 1.3);
    final sway = math.sin(phase) * 7.0 * scale;

    // 1. Sinuous left & right margin whiplash vines
    void drawSideVine(bool isLeft) {
      final dir = isLeft ? 1.0 : -1.0;
      final baseX = isLeft ? size.width * 0.045 : size.width * 0.955;
      final reach = (size.width * 0.065).clamp(18.0, 62.0);
      final localSway = isLeft ? sway : -sway;

      final p0 = Offset(baseX, size.height);
      final p1 = Offset(baseX + dir * reach * 0.72 + localSway * 0.4, size.height * 0.68);
      final p2 = Offset(baseX + dir * reach * 0.34 - localSway * 0.3, size.height * 0.38);
      final p3 = Offset(baseX + dir * reach * 0.64 + localSway * 0.5, size.height * 0.14);

      _path
        ..reset()
        ..moveTo(p0.dx, p0.dy)
        ..cubicTo(
          baseX + dir * reach * 1.15,
          size.height * 0.86,
          baseX + dir * reach * 0.15,
          size.height * 0.78,
          p1.dx,
          p1.dy,
        )
        ..cubicTo(
          baseX + dir * reach * 1.10,
          size.height * 0.56,
          baseX + dir * reach * 0.05,
          size.height * 0.48,
          p2.dx,
          p2.dy,
        )
        ..cubicTo(
          baseX + dir * reach * 0.88,
          size.height * 0.28,
          baseX + dir * reach * 0.20,
          size.height * 0.22,
          p3.dx,
          p3.dy,
        );

      _strokePaint
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.0 * scale
        ..color = primaryColor.withValues(alpha: (0.18 * scale).clamp(0.0, 0.26));
      canvas.drawPath(_path, _strokePaint);

      // Sweeping sage leaves at vine inflection nodes
      _drawBotanicalLeaf(canvas, p1, (isLeft ? -0.45 : math.pi + 0.45) + sway * 0.015, 18.0 * scale, scale);
      _drawBotanicalLeaf(canvas, p2, (isLeft ? -0.30 : math.pi + 0.30) - sway * 0.012, 16.0 * scale, scale);

      // Stylized Mucha dusty-rose iris/lily bud crowning the vine
      _drawMuchaBud(canvas, p3, 13.0 * scale, phase + (isLeft ? 0.0 : 1.5), scale);
    }

    drawSideVine(true);
    drawSideVine(false);

    // 2. Four delicate Art Nouveau whiplash corner flourishes
    final cornerLen = (unit * 0.13).clamp(34.0, 86.0);
    _strokePaint
      ..strokeWidth = 1.4
      ..color = _leafGold.withValues(alpha: (0.34 * scale).clamp(0.0, 0.46));

    void drawCorner(Offset origin, double sx, double sy) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.scale(sx, sy);
      _path
        ..reset()
        ..moveTo(10, cornerLen)
        ..cubicTo(10, cornerLen * 0.45, cornerLen * 0.18, 10, cornerLen, 10)
        ..moveTo(10, cornerLen * 0.72)
        ..cubicTo(cornerLen * 0.26, cornerLen * 0.68, cornerLen * 0.52, cornerLen * 0.38, cornerLen * 0.72, 10);
      canvas.drawPath(_path, _strokePaint);
      canvas.restore();
    }

    drawCorner(Offset.zero, 1, 1);
    drawCorner(Offset(size.width, 0), -1, 1);
    drawCorner(Offset(0, size.height), 1, -1);
    drawCorner(Offset(size.width, size.height), -1, -1);
  }

  void _drawBotanicalLeaf(Canvas canvas, Offset pos, double angle, double len, double scale) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    _path
      ..reset()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.65, -len * 0.36, len * 1.25, 0)
      ..quadraticBezierTo(len * 0.65, len * 0.36, 0, 0)
      ..close();

    _fillPaint.color = _sageLeaf.withValues(alpha: (0.20 * scale).clamp(0.0, 0.30));
    canvas.drawPath(_path, _fillPaint);

    _strokePaint
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.20 * scale).clamp(0.0, 0.28));
    canvas.drawPath(_path, _strokePaint);
    canvas.restore();
  }

  void _drawMuchaBud(Canvas canvas, Offset pos, double r, double phase, double scale) {
    final breathe = 1.0 + 0.05 * math.sin(phase * 2);
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(breathe);

    // Outer dusty-rose petals
    _path
      ..reset()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-r * 0.85, -r * 0.85, 0, -r * 1.75)
      ..quadraticBezierTo(r * 0.85, -r * 0.85, 0, 0)
      ..close();
    _fillPaint.color = _dustyRose.withValues(alpha: (0.26 * scale).clamp(0.0, 0.36));
    canvas.drawPath(_path, _fillPaint);

    // Gilded stamen dot
    _fillPaint.color = _leafGold.withValues(alpha: (0.42 * scale).clamp(0.0, 0.56));
    canvas.drawCircle(Offset(0, -r * 0.92), r * 0.22, _fillPaint);
    canvas.restore();
  }

  void _paintGildedPollen(Canvas canvas, Size size, double t, double phase) {
    if (intensity <= 0.04) return;
    final scale = intensity.clamp(0.3, 1.3);
    const margin = 16.0;
    final travelY = size.height + margin * 2.0;

    for (final p in _pollen) {
      final life = (t + p.phase) % 1.0;
      final y = size.height + margin - life * travelY;
      final edgeFade = (life < 0.08
              ? life / 0.08
              : life > 0.90
                  ? (1.0 - life) / 0.10
                  : 1.0)
          .clamp(0.0, 1.0);
      final twinkle = 0.55 + 0.45 * math.sin(phase * 2 + p.phase * _tau);
      final x = p.nx * size.width + math.sin(phase + p.phase * _tau) * p.swayAmp;
      final col = p.roseTint ? _dustyRose : _leafGold;

      _fillPaint.color = col.withValues(alpha: (0.28 * edgeFade * twinkle * scale).clamp(0.0, 0.40));
      canvas.drawCircle(Offset(x, y), p.radius * scale, _fillPaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size) {
    _fillPaint.shader = ui.Gradient.radial(
      Offset(size.width * 0.5, size.height * 0.5),
      size.longestSide * 0.82,
      [
        Colors.transparent,
        const Color(0xFF4F3E28).withValues(alpha: (0.10 * intensity).clamp(0.0, 0.16)),
      ],
      const [0.58, 1.0],
    );
    canvas.drawRect(Offset.zero & size, _fillPaint);
    _fillPaint.shader = null;
  }

  @override
  bool shouldRepaint(covariant _ArtNouveauPainter oldDelegate) {
    return oldDelegate.intensity != intensity ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.animationEnabled != animationEnabled;
  }
}
