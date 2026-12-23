import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/bioluminescent_brutalism_flagship.dart';
import 'theme.dart';

// ============================================================================
// BIOLUMINESCENT BRUTALISM THEME BUILDER — MONOLITHIC CONCRETE & MYCELIUM VAULT
// ============================================================================

AppTheme buildBioluminescentBrutalismTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.spaceMonoTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.spaceGroteskTextTheme);

  // Bioluminescent Spore-Lime (~14.6:1 on onPrimary, ~13.1:1 on surface, ~11.2:1 on surfaceVariant)
  // + Abyssal Bio-Cyan (~13.4:1 on onAccent, ~12.5:1 on surface, ~10.7:1 on surfaceVariant).
  const primary = Color(0xFF6BFF3B);
  const primaryVariant = Color(0xFF4CE01D);
  const onPrimary = Color(0xFF061404);
  const accent = Color(0xFF2CF2FF);
  const onAccent = Color(0xFF04161A);

  const background = Color(0xFF0D1110);
  const surface = Color(0xFF161C1B);
  const surfaceVariant = Color(0xFF212A28);
  const textPrimary = Color(0xFFEEF5F1);
  const textSecondary = Color(0xFFA9BCB6);

  return AppTheme(
    type: ThemeType.bioluminescentBrutalism,
    isDark: true,

    // Primary: bioluminescent spore-lime
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: abyssal bio-cyan
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: shuttered basalt-concrete ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: chalk-cast concrete white & brushed aggregate grey-sage
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF647570),

    // UI colors
    divider: const Color(0xFF364542),
    toolbarColor: surface,
    error: const Color(0xFFFF7878),
    success: primary,
    warning: const Color(0xFFFFC247),

    // Grid colors
    gridLine: const Color(0xFF2B3835),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF0E1312),
    selectionOutline: primary,
    selectionFill: const Color(0x336BFF3B),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — Space Mono brutalist headings + Space Grotesk architectural body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: displayTextTheme.labelLarge!.copyWith(
        color: primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.bioluminescentBrutalism,
    flagship: buildBioluminescentBrutalismFlagshipConfig(),
  );
}

// ============================================================================
// BIOLUMINESCENT BRUTALISM BACKGROUND — MONOLITHIC CONCRETE & MYCELIUM VAULT
// ============================================================================

class BioluminescentBrutalismBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const BioluminescentBrutalismBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: ThemeType.bioluminescentBrutalism.animationDuration,
    );

    useEffect(() {
      if (enableAnimation && !reducedMotion) {
        controller.repeat();
      } else {
        controller.stop();
        controller.value = 0.25;
      }
      return null;
    }, [enableAnimation, reducedMotion]);

    return RepaintBoundary(
      child: CustomPaint(
        painter: _BioluminescentBrutalismPainter(
          animation: controller,
          primaryColor: theme.primaryColor,
          accentColor: theme.accentColor,
          intensity: intensity.clamp(0.0, 2.0),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _ConcreteSlabSpec {
  final double leftFrac;
  final double topFrac;
  final double widthFrac;
  final double heightFrac;
  final double tone; // 0.0 dark basalt .. 1.0 lighter weathered concrete
  final bool hasCoffer;
  final bool hasBolts;

  const _ConcreteSlabSpec({
    required this.leftFrac,
    required this.topFrac,
    required this.widthFrac,
    required this.heightFrac,
    required this.tone,
    required this.hasCoffer,
    required this.hasBolts,
  });
}

class _MyceliumVeinSpec {
  final List<Offset> points; // Normalized 0..1 coordinates
  final bool isCyan;
  final double phaseOffset;
  final double strokeScale;

  const _MyceliumVeinSpec({
    required this.points,
    required this.isCyan,
    required this.phaseOffset,
    required this.strokeScale,
  });
}

class _ShelfFungiSpec {
  final double xFrac;
  final double yFrac;
  final double widthScale;
  final bool facingRight;
  final bool isCyan;
  final double phaseOffset;

  const _ShelfFungiSpec({
    required this.xFrac,
    required this.yFrac,
    required this.widthScale,
    required this.facingRight,
    required this.isCyan,
    required this.phaseOffset,
  });
}

class _SporeSpec {
  final double xFrac;
  final double phaseOffset;
  final int cycles; // Strict integer cycles per 76s loop (1 or 2)
  final double radius;
  final double swayAmp;
  final bool isCyan;

  const _SporeSpec({
    required this.xFrac,
    required this.phaseOffset,
    required this.cycles,
    required this.radius,
    required this.swayAmp,
    required this.isCyan,
  });
}

class _BioluminescentBrutalismPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const _vaultTop = Color(0xFF0A0E0D);
  static const _vaultMid = Color(0xFF111716);
  static const _vaultLow = Color(0xFF151D1B);
  static const _vaultDeep = Color(0xFF070A09);
  static const _concreteShadow = Color(0xFF131918);
  static const _concreteFace = Color(0xFF1D2624);
  static const _concreteBevel = Color(0xFF344441);
  static const _seamInk = Color(0xFF283533);
  static const _sporeCoreWhite = Color(0xFFF3FFE8);

  // Monumental brutalist concrete slabs & cantilevered pilasters flanking left/right
  static const List<_ConcreteSlabSpec> _slabs = [
    // Left flank monoliths
    _ConcreteSlabSpec(
      leftFrac: 0.0,
      topFrac: 0.05,
      widthFrac: 0.145,
      heightFrac: 0.24,
      tone: 0.45,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.0,
      topFrac: 0.305,
      widthFrac: 0.185,
      heightFrac: 0.17,
      tone: 0.72,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.0,
      topFrac: 0.49,
      widthFrac: 0.125,
      heightFrac: 0.26,
      tone: 0.35,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.0,
      topFrac: 0.765,
      widthFrac: 0.215,
      heightFrac: 0.235,
      tone: 0.62,
      hasCoffer: false,
      hasBolts: true,
    ),
    // Upper recessed brutalist lintel header
    _ConcreteSlabSpec(
      leftFrac: 0.16,
      topFrac: 0.0,
      widthFrac: 0.24,
      heightFrac: 0.085,
      tone: 0.32,
      hasCoffer: false,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.61,
      topFrac: 0.0,
      widthFrac: 0.23,
      heightFrac: 0.095,
      tone: 0.40,
      hasCoffer: false,
      hasBolts: true,
    ),
    // Right flank monoliths
    _ConcreteSlabSpec(
      leftFrac: 0.855,
      topFrac: 0.04,
      widthFrac: 0.145,
      heightFrac: 0.23,
      tone: 0.55,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.815,
      topFrac: 0.285,
      widthFrac: 0.185,
      heightFrac: 0.19,
      tone: 0.78,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.875,
      topFrac: 0.49,
      widthFrac: 0.125,
      heightFrac: 0.245,
      tone: 0.42,
      hasCoffer: true,
      hasBolts: true,
    ),
    _ConcreteSlabSpec(
      leftFrac: 0.785,
      topFrac: 0.75,
      widthFrac: 0.215,
      heightFrac: 0.25,
      tone: 0.66,
      hasCoffer: false,
      hasBolts: true,
    ),
  ];

  // Organic bioluminescent mycelium veins threading out of concrete expansion joints
  static const List<_MyceliumVeinSpec> _veins = [
    // Left expansion-joint veins (lime primary)
    _MyceliumVeinSpec(
      points: [
        Offset(0.0, 0.298),
        Offset(0.09, 0.298),
        Offset(0.145, 0.282),
        Offset(0.185, 0.305),
        Offset(0.228, 0.338),
        Offset(0.255, 0.375),
      ],
      isCyan: false,
      phaseOffset: 0.05,
      strokeScale: 1.15,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(0.145, 0.282),
        Offset(0.165, 0.245),
        Offset(0.205, 0.215),
      ],
      isCyan: false,
      phaseOffset: 0.18,
      strokeScale: 0.80,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(0.0, 0.758),
        Offset(0.105, 0.758),
        Offset(0.155, 0.735),
        Offset(0.215, 0.765),
        Offset(0.275, 0.792),
        Offset(0.325, 0.835),
      ],
      isCyan: true,
      phaseOffset: 0.42,
      strokeScale: 1.05,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(0.125, 0.56),
        Offset(0.165, 0.545),
        Offset(0.205, 0.585),
        Offset(0.235, 0.625),
      ],
      isCyan: false,
      phaseOffset: 0.68,
      strokeScale: 0.85,
    ),
    // Right expansion-joint veins (cyan & lime)
    _MyceliumVeinSpec(
      points: [
        Offset(1.0, 0.278),
        Offset(0.905, 0.278),
        Offset(0.845, 0.262),
        Offset(0.810, 0.295),
        Offset(0.762, 0.332),
        Offset(0.730, 0.370),
      ],
      isCyan: true,
      phaseOffset: 0.24,
      strokeScale: 1.15,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(0.845, 0.262),
        Offset(0.822, 0.222),
        Offset(0.785, 0.195),
      ],
      isCyan: true,
      phaseOffset: 0.36,
      strokeScale: 0.80,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(1.0, 0.742),
        Offset(0.895, 0.742),
        Offset(0.835, 0.720),
        Offset(0.780, 0.755),
        Offset(0.725, 0.788),
        Offset(0.675, 0.830),
      ],
      isCyan: false,
      phaseOffset: 0.58,
      strokeScale: 1.10,
    ),
    _MyceliumVeinSpec(
      points: [
        Offset(0.875, 0.555),
        Offset(0.830, 0.542),
        Offset(0.790, 0.578),
        Offset(0.762, 0.618),
      ],
      isCyan: false,
      phaseOffset: 0.82,
      strokeScale: 0.85,
    ),
  ];

  // Sculpted bioluminescent shelf fungi clinging to concrete monolith ledges
  static const List<_ShelfFungiSpec> _shelfFungi = [
    _ShelfFungiSpec(xFrac: 0.185, yFrac: 0.405, widthScale: 1.15, facingRight: true, isCyan: false, phaseOffset: 0.10),
    _ShelfFungiSpec(xFrac: 0.185, yFrac: 0.438, widthScale: 0.78, facingRight: true, isCyan: false, phaseOffset: 0.22),
    _ShelfFungiSpec(xFrac: 0.125, yFrac: 0.655, widthScale: 0.92, facingRight: true, isCyan: true, phaseOffset: 0.50),
    _ShelfFungiSpec(xFrac: 0.815, yFrac: 0.385, widthScale: 1.15, facingRight: false, isCyan: true, phaseOffset: 0.30),
    _ShelfFungiSpec(xFrac: 0.815, yFrac: 0.422, widthScale: 0.80, facingRight: false, isCyan: true, phaseOffset: 0.44),
    _ShelfFungiSpec(xFrac: 0.875, yFrac: 0.640, widthScale: 0.95, facingRight: false, isCyan: false, phaseOffset: 0.72),
  ];

  // 18 calm rising bioluminescent spores (strict integer 1-2 cycles over 76s)
  static const List<_SporeSpec> _spores = [
    _SporeSpec(xFrac: 0.08, phaseOffset: 0.04, cycles: 1, radius: 2.3, swayAmp: 7.0, isCyan: false),
    _SporeSpec(xFrac: 0.15, phaseOffset: 0.31, cycles: 2, radius: 1.9, swayAmp: 9.0, isCyan: true),
    _SporeSpec(xFrac: 0.21, phaseOffset: 0.62, cycles: 1, radius: 2.7, swayAmp: 11.0, isCyan: false),
    _SporeSpec(xFrac: 0.27, phaseOffset: 0.85, cycles: 2, radius: 1.7, swayAmp: 8.0, isCyan: false),
    _SporeSpec(xFrac: 0.33, phaseOffset: 0.19, cycles: 1, radius: 1.6, swayAmp: 10.0, isCyan: true),
    _SporeSpec(xFrac: 0.39, phaseOffset: 0.53, cycles: 1, radius: 1.5, swayAmp: 8.0, isCyan: false),
    _SporeSpec(xFrac: 0.45, phaseOffset: 0.77, cycles: 2, radius: 1.4, swayAmp: 9.0, isCyan: false),
    _SporeSpec(xFrac: 0.51, phaseOffset: 0.12, cycles: 1, radius: 1.5, swayAmp: 7.5, isCyan: true),
    _SporeSpec(xFrac: 0.57, phaseOffset: 0.46, cycles: 1, radius: 1.5, swayAmp: 8.5, isCyan: false),
    _SporeSpec(xFrac: 0.63, phaseOffset: 0.89, cycles: 2, radius: 1.6, swayAmp: 10.0, isCyan: true),
    _SporeSpec(xFrac: 0.69, phaseOffset: 0.25, cycles: 1, radius: 1.8, swayAmp: 9.0, isCyan: false),
    _SporeSpec(xFrac: 0.74, phaseOffset: 0.58, cycles: 2, radius: 2.2, swayAmp: 11.0, isCyan: true),
    _SporeSpec(xFrac: 0.79, phaseOffset: 0.92, cycles: 1, radius: 2.6, swayAmp: 8.5, isCyan: false),
    _SporeSpec(xFrac: 0.84, phaseOffset: 0.37, cycles: 2, radius: 2.0, swayAmp: 9.5, isCyan: true),
    _SporeSpec(xFrac: 0.89, phaseOffset: 0.68, cycles: 1, radius: 2.4, swayAmp: 7.5, isCyan: false),
    _SporeSpec(xFrac: 0.94, phaseOffset: 0.15, cycles: 2, radius: 1.9, swayAmp: 6.5, isCyan: true),
    _SporeSpec(xFrac: 0.24, phaseOffset: 0.44, cycles: 1, radius: 2.0, swayAmp: 8.0, isCyan: true),
    _SporeSpec(xFrac: 0.76, phaseOffset: 0.73, cycles: 1, radius: 2.1, swayAmp: 8.0, isCyan: false),
  ];

  _BioluminescentBrutalismPainter({
    required this.animation,
    required this.primaryColor,
    required this.accentColor,
    required this.intensity,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final t = animation.value;
    const tau = 2.0 * math.pi;
    final power = intensity.clamp(0.0, 2.0);
    final isCompact = size.width < 460 || size.height < 260;

    _paintBasaltVaultAndSkylights(canvas, size, t, tau, power);
    _paintBoardFormedSeamGrid(canvas, size, power, isCompact);
    _paintConcreteMonoliths(canvas, size, power, isCompact);
    _paintMyceliumVeins(canvas, size, t, tau, power, isCompact);
    _paintBioluminescentShelfFungi(canvas, size, t, tau, power, isCompact);
    _paintRisingSpores(canvas, size, t, tau, power, isCompact);
    _paintVaultVignette(canvas, size, power);
  }

  void _paintBasaltVaultAndSkylights(Canvas canvas, Size size, double t, double tau, double power) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_vaultTop, _vaultMid, _vaultLow, _vaultDeep],
          stops: [0.0, 0.38, 0.76, 1.0],
        ).createShader(rect),
    );

    // Two subtle diagonal concrete-oculus skylight shafts
    final shaftBreath = 0.86 + 0.14 * math.sin(t * tau);
    final shaft1 = Path()
      ..moveTo(size.width * 0.34, 0)
      ..lineTo(size.width * 0.46, 0)
      ..lineTo(size.width * 0.32, size.height)
      ..lineTo(size.width * 0.18, size.height)
      ..close();
    canvas.drawPath(
      shaft1,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor.withValues(alpha: (0.048 * shaftBreath * power).clamp(0.0, 0.11)),
            primaryColor.withValues(alpha: (0.015 * shaftBreath * power).clamp(0.0, 0.04)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(rect),
    );

    final shaft2 = Path()
      ..moveTo(size.width * 0.58, 0)
      ..lineTo(size.width * 0.69, 0)
      ..lineTo(size.width * 0.82, size.height)
      ..lineTo(size.width * 0.68, size.height)
      ..close();
    canvas.drawPath(
      shaft2,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accentColor.withValues(alpha: (0.042 * shaftBreath * power).clamp(0.0, 0.10)),
            accentColor.withValues(alpha: (0.012 * shaftBreath * power).clamp(0.0, 0.035)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(rect),
    );

    // Flank bioluminescent ambient cavern bounce (no MaskFilter.blur)
    final leftCenter = Offset(size.width * 0.14, size.height * 0.42);
    final leftRadius = size.longestSide * 0.36;
    canvas.drawCircle(
      leftCenter,
      leftRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: (0.085 * shaftBreath * power).clamp(0.0, 0.18)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: leftCenter, radius: leftRadius)),
    );

    final rightCenter = Offset(size.width * 0.86, size.height * 0.38);
    final rightRadius = size.longestSide * 0.35;
    canvas.drawCircle(
      rightCenter,
      rightRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: (0.08 * shaftBreath * power).clamp(0.0, 0.16)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: rightCenter, radius: rightRadius)),
    );
  }

  void _paintBoardFormedSeamGrid(Canvas canvas, Size size, double power, bool isCompact) {
    final rows = isCompact ? 6 : 10;
    final cols = isCompact ? 4 : 8;
    final seamPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = _seamInk.withValues(alpha: (0.36 * power).clamp(0.0, 0.58));

    for (var r = 1; r < rows; r++) {
      final y = (r / rows) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), seamPaint);
    }
    for (var c = 1; c < cols; c++) {
      final x = (c / cols) * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), seamPaint);
    }
  }

  void _paintConcreteMonoliths(Canvas canvas, Size size, double power, bool isCompact) {
    final boltR = isCompact ? 1.5 : 2.2;
    final bevelPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = _concreteBevel.withValues(alpha: (0.48 * power).clamp(0.0, 0.72));

    for (final slab in _slabs) {
      final rect = Rect.fromLTWH(
        slab.leftFrac * size.width,
        slab.topFrac * size.height,
        slab.widthFrac * size.width,
        slab.heightFrac * size.height,
      );
      if (rect.width < 4 || rect.height < 4) continue;

      final topTone = Color.lerp(_concreteShadow, _concreteFace, slab.tone)!;
      final botTone = Color.lerp(_vaultDeep, _concreteShadow, slab.tone * 0.75)!;

      // Cast hard brutalist offset shadow behind slab
      canvas.drawRect(
        rect.shift(Offset(slab.leftFrac < 0.5 ? 5.0 : -5.0, 6.0)),
        Paint()..color = _vaultDeep.withValues(alpha: (0.62 * power).clamp(0.0, 0.80)),
      );

      // Concrete slab body
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [topTone, botTone],
          ).createShader(rect),
      );

      // Subtle horizontal board-formed concrete shuttering lines inside slab
      final boardPaint = Paint()
        ..strokeWidth = 0.65
        ..color = Colors.black.withValues(alpha: 0.16);
      final boardCount = isCompact ? 3 : 5;
      for (var i = 1; i < boardCount; i++) {
        final by = rect.top + (rect.height * i / boardCount);
        canvas.drawLine(Offset(rect.left + 2, by), Offset(rect.right - 2, by), boardPaint);
      }

      // Recessed brutalist waffle-coffer relief bay
      if (slab.hasCoffer && rect.width > 24 && rect.height > 28) {
        final insetX = rect.width * 0.18;
        final insetY = rect.height * 0.18;
        final coffer = Rect.fromLTRB(
          rect.left + insetX,
          rect.top + insetY,
          rect.right - insetX,
          rect.bottom - insetY,
        );
        canvas.drawRect(
          coffer,
          Paint()..color = _vaultTop.withValues(alpha: 0.55),
        );
        canvas.drawRect(
          coffer,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.85
            ..color = _concreteBevel.withValues(alpha: (0.34 * power).clamp(0.0, 0.54)),
        );
      }

      // Crisp architectural top/side bevel edge
      canvas.drawRect(rect, bevelPaint);

      // Concrete formwork tie-rod bolt holes
      if (slab.hasBolts && rect.width > 18 && rect.height > 18) {
        final inset = isCompact ? 5.0 : 8.5;
        final bolts = [
          Offset(rect.left + inset, rect.top + inset),
          Offset(rect.right - inset, rect.top + inset),
          Offset(rect.left + inset, rect.bottom - inset),
          Offset(rect.right - inset, rect.bottom - inset),
        ];
        final holePaint = Paint()..color = _vaultDeep.withValues(alpha: 0.85);
        final rimPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = _concreteBevel.withValues(alpha: 0.42);
        for (final b in bolts) {
          canvas.drawCircle(b, boltR, holePaint);
          canvas.drawCircle(b, boltR, rimPaint);
        }
      }
    }
  }

  void _paintMyceliumVeins(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final baseStroke = isCompact ? 1.1 : 1.45;

    for (final vein in _veins) {
      final color = vein.isCyan ? accentColor : primaryColor;
      final pulse = 0.68 + 0.32 * math.sin((t * 2.0 + vein.phaseOffset) * tau);

      final pts = <Offset>[
        for (final p in vein.points) Offset(p.dx * size.width, p.dy * size.height),
      ];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        final prev = pts[i - 1];
        final curr = pts[i];
        final mid = Offset((prev.dx + curr.dx) * 0.5, (prev.dy + curr.dy) * 0.5);
        path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
        if (i == pts.length - 1) {
          path.lineTo(curr.dx, curr.dy);
        }
      }

      // Soft bioluminescent outer halo stroke (zero MaskFilter.blur)
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = baseStroke * vein.strokeScale * 4.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color.withValues(alpha: (0.10 * pulse * power).clamp(0.0, 0.22)),
      );

      // Luminous vein filament
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = baseStroke * vein.strokeScale
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color.withValues(alpha: (0.64 * pulse * power).clamp(0.0, 0.86)),
      );

      // Bright glowing mycelium tip node
      final tip = pts.last;
      final tipHaloR = isCompact ? 7.0 : 10.5;
      canvas.drawCircle(
        tip,
        tipHaloR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (0.36 * pulse * power).clamp(0.0, 0.55)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: tip, radius: tipHaloR)),
      );
      canvas.drawCircle(
        tip,
        isCompact ? 1.8 : 2.3,
        Paint()..color = _sporeCoreWhite.withValues(alpha: (0.85 * pulse * power).clamp(0.0, 0.96)),
      );
    }
  }

  void _paintBioluminescentShelfFungi(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final unitW = isCompact ? 16.0 : 28.0;
    final unitH = isCompact ? 6.5 : 10.5;

    for (final fungi in _shelfFungi) {
      final anchor = Offset(fungi.xFrac * size.width, fungi.yFrac * size.height);
      final color = fungi.isCyan ? accentColor : primaryColor;
      final pulse = 0.72 + 0.28 * math.sin((t * 2.0 + fungi.phaseOffset) * tau);
      final dir = fungi.facingRight ? 1.0 : -1.0;
      final w = unitW * fungi.widthScale;
      final h = unitH * fungi.widthScale;

      // Soft bioluminescent bounce glow onto adjacent concrete face
      final bounceCenter = Offset(anchor.dx + dir * w * 0.42, anchor.dy + h * 0.25);
      final bounceR = w * 1.45;
      canvas.drawCircle(
        bounceCenter,
        bounceR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (0.24 * pulse * power).clamp(0.0, 0.40)),
              color.withValues(alpha: (0.07 * pulse * power).clamp(0.0, 0.14)),
              Colors.transparent,
            ],
            stops: const [0.0, 0.52, 1.0],
          ).createShader(Rect.fromCircle(center: bounceCenter, radius: bounceR)),
      );

      // Sculpted bracket-fungus cap silhouette
      final cap = Path()
        ..moveTo(anchor.dx, anchor.dy - h * 0.42)
        ..cubicTo(
          anchor.dx + dir * w * 0.45,
          anchor.dy - h * 0.95,
          anchor.dx + dir * w * 0.98,
          anchor.dy - h * 0.30,
          anchor.dx + dir * w,
          anchor.dy + h * 0.10,
        )
        ..quadraticBezierTo(
          anchor.dx + dir * w * 0.50,
          anchor.dy + h * 0.42,
          anchor.dx,
          anchor.dy + h * 0.28,
        )
        ..close();

      canvas.drawPath(
        cap,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(_concreteFace, color, 0.44)!.withValues(alpha: (0.85 * power).clamp(0.0, 0.95)),
              color.withValues(alpha: (0.72 * pulse * power).clamp(0.0, 0.88)),
            ],
          ).createShader(cap.getBounds()),
      );

      // Luminous gill rim highlight along underside
      final rim = Path()
        ..moveTo(anchor.dx + dir * 2.0, anchor.dy + h * 0.16)
        ..quadraticBezierTo(
          anchor.dx + dir * w * 0.52,
          anchor.dy + h * 0.34,
          anchor.dx + dir * w * 0.96,
          anchor.dy + h * 0.08,
        );
      canvas.drawPath(
        rim,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25
          ..strokeCap = StrokeCap.round
          ..color = _sporeCoreWhite.withValues(alpha: (0.78 * pulse * power).clamp(0.0, 0.94)),
      );
    }
  }

  void _paintRisingSpores(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final scale = isCompact ? 0.78 : 1.0;

    for (final spore in _spores) {
      final color = spore.isCyan ? accentColor : primaryColor;
      final progress = (t * spore.cycles + spore.phaseOffset) % 1.0;
      // Rises gently from below bottom edge to above top edge
      final y = size.height + 16.0 - progress * (size.height + 32.0);
      final sway = math.sin((t * 2.0 + spore.phaseOffset) * tau) * spore.swayAmp * scale;
      final x = spore.xFrac * size.width + sway;

      final edgeFade = (progress < 0.08)
          ? (progress / 0.08)
          : (progress > 0.92 ? ((1.0 - progress) / 0.08) : 1.0);
      final twinkle = 0.70 + 0.30 * math.sin((t * 3.0 + spore.phaseOffset) * tau);
      final alpha = (edgeFade * twinkle * power).clamp(0.0, 1.0);
      if (alpha <= 0.01) continue;

      final r = spore.radius * scale;
      final haloR = r * 4.4;
      canvas.drawCircle(
        Offset(x, y),
        haloR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (0.34 * alpha).clamp(0.0, 0.52)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(x, y), radius: haloR)),
      );

      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = color.withValues(alpha: (0.76 * alpha).clamp(0.0, 0.92)),
      );
      canvas.drawCircle(
        Offset(x, y),
        r * 0.45,
        Paint()..color = _sporeCoreWhite.withValues(alpha: (0.90 * alpha).clamp(0.0, 0.98)),
      );
    }
  }

  void _paintVaultVignette(Canvas canvas, Size size, double power) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = size.longestSide * 0.80;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            _vaultDeep.withValues(alpha: (0.28 * power).clamp(0.0, 0.46)),
            _vaultDeep.withValues(alpha: (0.66 * power).clamp(0.0, 0.84)),
          ],
          stops: const [0.44, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _BioluminescentBrutalismPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.intensity != intensity;
}
