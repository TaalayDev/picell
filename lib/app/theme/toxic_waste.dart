import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/toxic_waste_flagship.dart';
import 'theme.dart';

// ============================================================================
// TOXIC WASTE THEME BUILDER — BIO-CONTAINMENT LAB & ISOTOPE ACID
// ============================================================================

AppTheme buildToxicWasteTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.chakraPetchTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.jetBrainsMonoTextTheme);

  // Isotope Acid Lime (~15.3:1 with ink, ~14.1:1 on surface, ~12.1:1 on surfaceVariant)
  // + Hazard Caution Yellow (~14.9:1 with ink, ~13.8:1 on surface).
  const primary = Color(0xFF6CFF52);
  const primaryVariant = Color(0xFF32C82B);
  const accent = Color(0xFFF5E24B);
  const background = Color(0xFF0A0F0D);
  const surface = Color(0xFF121B16);
  const surfaceVariant = Color(0xFF1B2821);
  const textPrimary = Color(0xFFECF7EC);
  const textSecondary = Color(0xFFA9C7AC);

  return AppTheme(
    type: ThemeType.toxicWaste,
    isDark: true,

    // Primary: isotope acid lime
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: const Color(0xFF081408),

    // Accent: hazard caution yellow
    accentColor: accent,
    onAccent: const Color(0xFF141205),

    // Backgrounds: armored bio-containment steel ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: lab phosphor mist & cool acid slate
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF5E7863),

    // UI colors
    divider: const Color(0xFF2E4537),
    toolbarColor: surface,
    error: const Color(0xFFFF6B78),
    success: primary,
    warning: accent,

    // Grid colors
    gridLine: const Color(0xFF24372B),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: background,
    selectionOutline: primary,
    selectionFill: const Color(0x306CFF52),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Chakra Petch industrial headings + JetBrains Mono telemetry
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.75,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(color: textPrimary),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(color: textSecondary),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    ),
    primaryFontWeight: FontWeight.w600,
    geometry: AppThemeGeometry.toxicWaste,
    flagship: buildToxicWasteFlagshipConfig(),
  );
}

// ============================================================================
// TOXIC WASTE BACKGROUND — STATELESS ZERO-BLUR BIO-CONTAINMENT VAT
// ============================================================================

class ToxicWasteBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const ToxicWasteBackground({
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
      duration: ThemeType.toxicWaste.animationDuration,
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

    final scene = useMemoized(_ToxicSceneData.generate);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _ToxicWastePainter(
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

class _BubbleSpec {
  final double x0;
  final double y0;
  final int riseCycles;
  final int wobbleCycles;
  final double wobbleAmp;
  final double radius;
  final double phase;

  const _BubbleSpec({
    required this.x0,
    required this.y0,
    required this.riseCycles,
    required this.wobbleCycles,
    required this.wobbleAmp,
    required this.radius,
    required this.phase,
  });
}

class _DripSpec {
  final double xFrac;
  final double maxLengthFrac;
  final int dripCycles;
  final double phase;
  final double width;

  const _DripSpec({
    required this.xFrac,
    required this.maxLengthFrac,
    required this.dripCycles,
    required this.phase,
    required this.width,
  });
}

class _TrefoilSpec {
  final double xFrac;
  final double yFrac;
  final double radius;
  final int driftCycles;
  final int rotCycles;
  final double direction;
  final double phase;

  const _TrefoilSpec({
    required this.xFrac,
    required this.yFrac,
    required this.radius,
    required this.driftCycles,
    required this.rotCycles,
    required this.direction,
    required this.phase,
  });
}

class _MoteSpec {
  final double x0;
  final double y0;
  final double radius;
  final int driftCycles;
  final int twinkleCycles;
  final double phase;

  const _MoteSpec({
    required this.x0,
    required this.y0,
    required this.radius,
    required this.driftCycles,
    required this.twinkleCycles,
    required this.phase,
  });
}

class _ToxicSceneData {
  final List<_BubbleSpec> bubbles;
  final List<_DripSpec> drips;
  final List<_TrefoilSpec> trefoils;
  final List<_MoteSpec> motes;

  const _ToxicSceneData({
    required this.bubbles,
    required this.drips,
    required this.trefoils,
    required this.motes,
  });

  factory _ToxicSceneData.generate() {
    final rng = math.Random(23892);

    final bubbles = List<_BubbleSpec>.generate(22, (_) {
      return _BubbleSpec(
        x0: 0.04 + rng.nextDouble() * 0.92,
        y0: rng.nextDouble(),
        riseCycles: 2 + rng.nextInt(4),
        wobbleCycles: 2 + rng.nextInt(3),
        wobbleAmp: 4.0 + rng.nextDouble() * 8.0,
        radius: 3.5 + rng.nextDouble() * 8.5,
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    final drips = List<_DripSpec>.generate(7, (i) {
      return _DripSpec(
        xFrac: 0.08 + (i / 6.0) * 0.84 + (rng.nextDouble() - 0.5) * 0.04,
        maxLengthFrac: 0.06 + rng.nextDouble() * 0.11,
        dripCycles: 3 + rng.nextInt(3),
        phase: rng.nextDouble(),
        width: 2.2 + rng.nextDouble() * 1.6,
      );
    });

    const trefoils = <_TrefoilSpec>[
      _TrefoilSpec(xFrac: 0.16, yFrac: 0.24, radius: 13.0, driftCycles: 1, rotCycles: 1, direction: 1.0, phase: 0.4),
      _TrefoilSpec(xFrac: 0.82, yFrac: 0.22, radius: 11.0, driftCycles: 1, rotCycles: 2, direction: -1.0, phase: 2.0),
      _TrefoilSpec(xFrac: 0.52, yFrac: 0.36, radius: 14.0, driftCycles: 2, rotCycles: 1, direction: 1.0, phase: 3.6),
      _TrefoilSpec(xFrac: 0.28, yFrac: 0.62, radius: 10.0, driftCycles: 1, rotCycles: 2, direction: -1.0, phase: 4.8),
      _TrefoilSpec(xFrac: 0.74, yFrac: 0.58, radius: 12.0, driftCycles: 2, rotCycles: 1, direction: 1.0, phase: 5.5),
    ];

    final motes = List<_MoteSpec>.generate(18, (_) {
      return _MoteSpec(
        x0: rng.nextDouble(),
        y0: 0.08 + rng.nextDouble() * 0.80,
        radius: 1.0 + rng.nextDouble() * 1.4,
        driftCycles: 1 + rng.nextInt(2),
        twinkleCycles: 2 + rng.nextInt(4),
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });

    return _ToxicSceneData(
      bubbles: bubbles,
      drips: drips,
      trefoils: trefoils,
      motes: motes,
    );
  }
}

class _ToxicWastePainter extends CustomPainter {
  final Animation<double> progress;
  final _ToxicSceneData scene;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const double _twoPi = math.pi * 2.0;
  static const double _twoPiThird = math.pi * 2.0 / 3.0;
  static const Color _chamberTop = Color(0xFF080D0B);
  static const Color _chamberMid = Color(0xFF0E1713);
  static const Color _chamberLow = Color(0xFF13241A);
  static const Color _gridColor = Color(0xFF2B4535);

  _ToxicWastePainter({
    required this.progress,
    required this.scene,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = progress.value;
    final alphaScale = (0.55 + 0.45 * intensity).clamp(0.0, 1.35);

    _paintChamberAndGrid(canvas, size, t, alphaScale);
    _paintTrefoilsAndMotes(canvas, size, t, alphaScale);
    _paintSludgeVat(canvas, size, t, alphaScale);
    _paintBubbles(canvas, size, t, alphaScale);
    _paintCeilingDrips(canvas, size, t, alphaScale);
    _paintVignette(canvas, size, alphaScale);
  }

  void _paintChamberAndGrid(Canvas canvas, Size size, double t, double alphaScale) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [_chamberTop, _chamberMid, _chamberLow],
          const [0.0, 0.58, 1.0],
        ),
    );

    // Zero-blur reactor acid up-glow from lower containment vat
    final glowCenter = Offset(size.width * 0.5, size.height * 0.96);
    final pulse = 0.92 + 0.08 * math.sin(_twoPi * 2.0 * t);
    final glowRadius = (size.longestSide * 0.62).clamp(60.0, 680.0) * pulse;

    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          glowCenter,
          glowRadius,
          [
            primaryColor.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.24)),
            accentColor.withValues(alpha: (0.05 * alphaScale).clamp(0.0, 0.10)),
            primaryColor.withValues(alpha: 0.0),
          ],
          const [0.0, 0.42, 1.0],
        ),
    );

    // Faint laboratory telemetry grid
    final spacing = (size.shortestSide * 0.10).clamp(28.0, 72.0);
    final gridPaint = Paint()
      ..color = _gridColor.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.24))
      ..strokeWidth = 0.7;

    final maxCols = (size.width / spacing).ceil().clamp(1, 32);
    for (var i = 1; i < maxCols; i++) {
      final x = i * spacing;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    final maxRows = (size.height / spacing).ceil().clamp(1, 24);
    for (var j = 1; j < maxRows; j++) {
      final y = j * spacing;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  void _paintSludgeVat(Canvas canvas, Size size, double t, double alphaScale) {
    final steps = (size.width / 16).ceil().clamp(12, 96);

    void drawWave({
      required double levelFrac,
      required double amp,
      required double freq,
      required int timeCycles,
      required double phaseOffset,
      required double topAlpha,
      required double bottomAlpha,
      required bool drawMeniscus,
    }) {
      final level = size.height * levelFrac;
      final path = Path()..moveTo(0, size.height);
      final crestPath = Path();

      for (var i = 0; i <= steps; i++) {
        final frac = i / steps;
        final x = frac * size.width;
        final w1 = math.sin(frac * _twoPi * freq + _twoPi * timeCycles * t + phaseOffset) * amp;
        final w2 = math.sin(frac * _twoPi * (freq * 1.5) - _twoPi * (timeCycles + 1) * t) * (amp * 0.42);
        final y = level + w1 + w2;
        path.lineTo(x, y);
        if (i == 0) {
          crestPath.moveTo(x, y);
        } else {
          crestPath.lineTo(x, y);
        }
      }

      path
        ..lineTo(size.width, size.height)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, level - amp),
            Offset(0, size.height),
            [
              primaryColor.withValues(alpha: (topAlpha * alphaScale).clamp(0.0, 0.34)),
              primaryColor.withValues(alpha: (bottomAlpha * alphaScale).clamp(0.0, 0.50)),
            ],
          ),
      );

      if (drawMeniscus) {
        canvas.drawPath(
          crestPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = accentColor.withValues(alpha: (0.42 * alphaScale).clamp(0.0, 0.62)),
        );
      }
    }

    // Far translucent sludge tide
    drawWave(
      levelFrac: 0.85,
      amp: (size.height * 0.012).clamp(3.0, 9.0),
      freq: 2.0,
      timeCycles: 3,
      phaseOffset: 0.0,
      topAlpha: 0.12,
      bottomAlpha: 0.24,
      drawMeniscus: false,
    );

    // Near glowing isotope vat crest
    drawWave(
      levelFrac: 0.89,
      amp: (size.height * 0.010).clamp(2.5, 7.5),
      freq: 3.0,
      timeCycles: 4,
      phaseOffset: 1.8,
      topAlpha: 0.18,
      bottomAlpha: 0.34,
      drawMeniscus: true,
    );
  }

  void _paintBubbles(Canvas canvas, Size size, double t, double alphaScale) {
    final fillPaint = Paint()..style = PaintingStyle.fill;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final specPaint = Paint()..style = PaintingStyle.fill;

    for (final b in scene.bubbles) {
      final prog = (b.y0 + t * b.riseCycles) % 1.0;
      final y = size.height * (1.04 - prog * 1.08);
      final wobble = math.sin(_twoPi * b.wobbleCycles * t + b.phase) * b.wobbleAmp;
      final x = b.x0 * size.width + wobble;

      final edgeFade = math.sin(prog * math.pi).clamp(0.0, 1.0);
      final alpha = (edgeFade * alphaScale).clamp(0.0, 1.2);
      if (alpha < 0.04) continue;

      final r = b.radius * (0.85 + 0.15 * intensity);
      final center = Offset(x, y);

      fillPaint.color = primaryColor.withValues(alpha: (0.14 * alpha).clamp(0.0, 0.28));
      canvas.drawCircle(center, r, fillPaint);

      rimPaint.color = accentColor.withValues(alpha: (0.34 * alpha).clamp(0.0, 0.52));
      canvas.drawCircle(center, r, rimPaint);

      specPaint.color = Colors.white.withValues(alpha: (0.32 * alpha).clamp(0.0, 0.48));
      canvas.drawCircle(center + Offset(-r * 0.30, -r * 0.30), r * 0.24, specPaint);
    }
  }

  void _paintCeilingDrips(Canvas canvas, Size size, double t, double alphaScale) {
    final dripPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = primaryColor.withValues(alpha: (0.28 * alphaScale).clamp(0.0, 0.44));
    final tipPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = accentColor.withValues(alpha: (0.38 * alphaScale).clamp(0.0, 0.56));

    for (final d in scene.drips) {
      final cycle = (d.phase + t * d.dripCycles) % 1.0;
      final x = d.xFrac * size.width;
      final maxLen = (d.maxLengthFrac * size.height).clamp(12.0, 96.0);

      // 0..0.65: stalactite grows downward; 0.65..1.0: retracts while a drop falls
      final growth = cycle < 0.65
          ? Curves.easeInOut.transform(cycle / 0.65)
          : (1.0 - (cycle - 0.65) / 0.35) * 0.55;
      final len = (maxLen * growth).clamp(4.0, maxLen);
      final halfW = d.width * 0.5;

      final path = Path()
        ..moveTo(x - halfW * 1.4, 0)
        ..lineTo(x + halfW * 1.4, 0)
        ..lineTo(x + halfW * 0.55, len)
        ..lineTo(x - halfW * 0.55, len)
        ..close();
      canvas.drawPath(path, dripPaint);
      canvas.drawCircle(Offset(x, len), d.width * 0.95, tipPaint);

      if (cycle >= 0.65) {
        final fallProg = (cycle - 0.65) / 0.35;
        final dropY = maxLen + fallProg * fallProg * (size.height * 0.32);
        final dropAlpha = (1.0 - fallProg).clamp(0.0, 1.0);
        if (dropAlpha > 0.04) {
          canvas.drawCircle(
            Offset(x, dropY),
            d.width * 0.85,
            Paint()..color = accentColor.withValues(alpha: (0.42 * dropAlpha * alphaScale).clamp(0.0, 0.6)),
          );
        }
      }
    }
  }

  void _paintTrefoilsAndMotes(Canvas canvas, Size size, double t, double alphaScale) {
    final trefoilPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = accentColor.withValues(alpha: (0.14 * alphaScale).clamp(0.0, 0.24));
    final corePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = primaryColor.withValues(alpha: (0.16 * alphaScale).clamp(0.0, 0.26));

    for (final tf in scene.trefoils) {
      final dx = math.sin(_twoPi * tf.driftCycles * t + tf.phase) * 18.0;
      final dy = math.cos(_twoPi * tf.driftCycles * t + tf.phase) * 12.0;
      final center = Offset(tf.xFrac * size.width + dx, tf.yFrac * size.height + dy);
      final rot = _twoPi * tf.rotCycles * t * tf.direction + tf.phase;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(rot);
      for (var k = 0; k < 3; k++) {
        final a = k * _twoPiThird;
        canvas.drawCircle(
          Offset(math.cos(a) * tf.radius * 0.58, math.sin(a) * tf.radius * 0.58),
          tf.radius * 0.46,
          trefoilPaint,
        );
      }
      canvas.drawCircle(Offset.zero, tf.radius * 0.24, corePaint);
      canvas.restore();
    }

    final motePaint = Paint()..style = PaintingStyle.fill;
    for (final m in scene.motes) {
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(_twoPi * m.twinkleCycles * t + m.phase));
      final dx = math.sin(_twoPi * m.driftCycles * t + m.phase) * 14.0;
      final dy = math.cos(_twoPi * m.driftCycles * t + m.phase) * 10.0;
      final pos = Offset(m.x0 * size.width + dx, m.y0 * size.height + dy);

      motePaint.color = primaryColor.withValues(alpha: (0.22 * twinkle * alphaScale).clamp(0.0, 0.40));
      canvas.drawCircle(pos, m.radius, motePaint);
    }
  }

  void _paintVignette(Canvas canvas, Size size, double alphaScale) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.5, size.height * 0.48),
          size.longestSide * 0.84,
          [
            Colors.transparent,
            const Color(0xFF060B08).withValues(alpha: (0.26 * alphaScale).clamp(0.0, 0.40)),
            const Color(0xFF030604).withValues(alpha: (0.62 * alphaScale).clamp(0.0, 0.76)),
          ],
          const [0.48, 0.80, 1.0],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _ToxicWastePainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.intensity != intensity ||
        oldDelegate.scene != scene;
  }
}
