import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_fonts/google_fonts.dart';

import 'flagship/data_stream_flagship.dart';
import 'theme.dart';

// ============================================================================
// DATA STREAM THEME BUILDER — FIBER-OPTIC TELEMETRY VAULT & MATRIX CONSOLE
// ============================================================================

AppTheme buildDataStreamTheme() {
  final displayTextTheme = appFontTextTheme(GoogleFonts.jetBrainsMonoTextTheme);
  final bodyTextTheme = appFontTextTheme(GoogleFonts.firaCodeTextTheme);

  // Phosphor Matrix-Emerald (~12.8:1 on onPrimary, ~12.7:1 on surface, ~10.8:1 on surfaceVariant)
  // + Fiber-Optic Telemetry Cyan (~11.6:1 on onAccent/surface, ~9.9:1 on surfaceVariant).
  const primary = Color(0xFF1FF592);
  const primaryVariant = Color(0xFF0FD178);
  const onPrimary = Color(0xFF03170D);
  const accent = Color(0xFF3EE0FF);
  const onAccent = Color(0xFF04161C);

  const background = Color(0xFF040C09);
  const surface = Color(0xFF091712);
  const surfaceVariant = Color(0xFF10251E);
  const textPrimary = Color(0xFFDDFCF0);
  const textSecondary = Color(0xFF8BC9B0);

  return AppTheme(
    type: ThemeType.dataStream,
    isDark: true,

    // Primary: phosphor matrix-emerald
    primaryColor: primary,
    primaryVariant: primaryVariant,
    onPrimary: onPrimary,

    // Accent: fiber-optic telemetry cyan
    accentColor: accent,
    onAccent: onAccent,

    // Backgrounds: obsidian console surface ladder
    background: background,
    surface: surface,
    surfaceVariant: surfaceVariant,

    // Text: phosphor-mint pearl & console sage-mint
    textPrimary: textPrimary,
    textSecondary: textSecondary,
    textDisabled: const Color(0xFF4A7A68),

    // UI colors
    divider: const Color(0xFF1F4538),
    toolbarColor: surface,
    error: const Color(0xFFFF738B),
    success: primary,
    warning: const Color(0xFFFFBF47),

    // Grid colors
    gridLine: const Color(0xFF1A3A2F),
    gridBackground: surface,

    // Canvas colors
    canvasBackground: const Color(0xFF050F0B),
    selectionOutline: primary,
    selectionFill: const Color(0x331FF592),

    // Icon colors
    activeIcon: primary,
    inactiveIcon: textSecondary,

    // Typography — JetBrains Mono terminal headings + Fira Code crisp body
    textTheme: bodyTextTheme.copyWith(
      displayLarge: displayTextTheme.displayLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
      displayMedium: displayTextTheme.displayMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
      titleLarge: displayTextTheme.titleLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.75,
      ),
      titleMedium: displayTextTheme.titleMedium!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
      bodyLarge: bodyTextTheme.bodyLarge!.copyWith(
        color: textPrimary,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: bodyTextTheme.bodyMedium!.copyWith(
        color: textSecondary,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: bodyTextTheme.labelLarge!.copyWith(
        color: accent,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),
    primaryFontWeight: FontWeight.w500,
    geometry: AppThemeGeometry.dataStream,
    flagship: buildDataStreamFlagshipConfig(),
  );
}

// ============================================================================
// DATA STREAM BACKGROUND — STATELESS ZERO-BLUR FIBER-OPTIC TELEMETRY VAULT
// ============================================================================

class DataStreamBackground extends HookWidget {
  final AppTheme theme;
  final double intensity;
  final bool enableAnimation;

  const DataStreamBackground({
    super.key,
    required this.theme,
    this.intensity = 1.0,
    this.enableAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: ThemeType.dataStream.animationDuration,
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
        painter: _DataStreamPainter(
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

class _PacketStreamSpec {
  final double xFrac;
  final int cycles; // Strict integer cycles per 76s loop (1 or 2)
  final double phaseOffset;
  final int segmentCount;
  final double widthScale;
  final double opacityScale;
  final bool isCyan;
  final int patternSeed;

  const _PacketStreamSpec({
    required this.xFrac,
    required this.cycles,
    required this.phaseOffset,
    required this.segmentCount,
    required this.widthScale,
    required this.opacityScale,
    required this.isCyan,
    required this.patternSeed,
  });
}

class _PcbTraceSpec {
  final List<Offset> points; // Normalized 0..1 coordinates
  final bool isCyan;
  final double packetPhase;
  final bool hasPacket;

  const _PcbTraceSpec({
    required this.points,
    required this.isCyan,
    required this.packetPhase,
    required this.hasPacket,
  });
}

class _TerminalNodeSpec {
  final double xFrac;
  final double yFrac;
  final double radius;
  final double phaseOffset;
  final bool isCyan;

  const _TerminalNodeSpec({
    required this.xFrac,
    required this.yFrac,
    required this.radius,
    required this.phaseOffset,
    required this.isCyan,
  });
}

class _DataStreamPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color accentColor;
  final double intensity;

  static const _vaultTop = Color(0xFF040C09);
  static const _vaultMid = Color(0xFF071610);
  static const _vaultLow = Color(0xFF0A1E17);
  static const _vaultDeep = Color(0xFF030A07);
  static const _gridInk = Color(0xFF1C4637);
  static const _traceDim = Color(0xFF194B3B);
  static const _phosphorWhite = Color(0xFFECFFF7);

  // 14 deterministic geometric binary/hex data-packet streams
  // Stronger on flanks, calm & breathable across the center content region.
  static const List<_PacketStreamSpec> _streams = [
    _PacketStreamSpec(
      xFrac: 0.045,
      cycles: 2,
      phaseOffset: 0.12,
      segmentCount: 11,
      widthScale: 1.05,
      opacityScale: 0.95,
      isCyan: false,
      patternSeed: 11,
    ),
    _PacketStreamSpec(
      xFrac: 0.105,
      cycles: 1,
      phaseOffset: 0.58,
      segmentCount: 9,
      widthScale: 0.90,
      opacityScale: 0.85,
      isCyan: true,
      patternSeed: 23,
    ),
    _PacketStreamSpec(
      xFrac: 0.175,
      cycles: 2,
      phaseOffset: 0.81,
      segmentCount: 10,
      widthScale: 1.0,
      opacityScale: 0.82,
      isCyan: false,
      patternSeed: 37,
    ),
    _PacketStreamSpec(
      xFrac: 0.255,
      cycles: 1,
      phaseOffset: 0.34,
      segmentCount: 8,
      widthScale: 0.82,
      opacityScale: 0.54,
      isCyan: false,
      patternSeed: 49,
    ),
    _PacketStreamSpec(
      xFrac: 0.335,
      cycles: 2,
      phaseOffset: 0.67,
      segmentCount: 7,
      widthScale: 0.78,
      opacityScale: 0.44,
      isCyan: true,
      patternSeed: 61,
    ),
    _PacketStreamSpec(
      xFrac: 0.420,
      cycles: 1,
      phaseOffset: 0.19,
      segmentCount: 8,
      widthScale: 0.75,
      opacityScale: 0.40,
      isCyan: false,
      patternSeed: 73,
    ),
    _PacketStreamSpec(
      xFrac: 0.505,
      cycles: 1,
      phaseOffset: 0.74,
      segmentCount: 7,
      widthScale: 0.75,
      opacityScale: 0.38,
      isCyan: false,
      patternSeed: 89,
    ),
    _PacketStreamSpec(
      xFrac: 0.585,
      cycles: 2,
      phaseOffset: 0.42,
      segmentCount: 8,
      widthScale: 0.78,
      opacityScale: 0.42,
      isCyan: true,
      patternSeed: 103,
    ),
    _PacketStreamSpec(
      xFrac: 0.670,
      cycles: 1,
      phaseOffset: 0.91,
      segmentCount: 8,
      widthScale: 0.82,
      opacityScale: 0.52,
      isCyan: false,
      patternSeed: 117,
    ),
    _PacketStreamSpec(
      xFrac: 0.745,
      cycles: 2,
      phaseOffset: 0.26,
      segmentCount: 9,
      widthScale: 0.88,
      opacityScale: 0.68,
      isCyan: false,
      patternSeed: 131,
    ),
    _PacketStreamSpec(
      xFrac: 0.820,
      cycles: 1,
      phaseOffset: 0.63,
      segmentCount: 10,
      widthScale: 0.96,
      opacityScale: 0.82,
      isCyan: true,
      patternSeed: 149,
    ),
    _PacketStreamSpec(
      xFrac: 0.885,
      cycles: 2,
      phaseOffset: 0.05,
      segmentCount: 11,
      widthScale: 1.02,
      opacityScale: 0.90,
      isCyan: false,
      patternSeed: 163,
    ),
    _PacketStreamSpec(
      xFrac: 0.935,
      cycles: 1,
      phaseOffset: 0.47,
      segmentCount: 9,
      widthScale: 0.92,
      opacityScale: 0.88,
      isCyan: false,
      patternSeed: 179,
    ),
    _PacketStreamSpec(
      xFrac: 0.972,
      cycles: 2,
      phaseOffset: 0.88,
      segmentCount: 10,
      widthScale: 0.95,
      opacityScale: 0.92,
      isCyan: true,
      patternSeed: 197,
    ),
  ];

  // Routed 45°/90° PCB fiber-optic bus pathways framing left and right flanks
  // with 4 gliding optical data packets (1 exact cycle per 76s).
  static const List<_PcbTraceSpec> _pcbTraces = [
    // Left upper bus (with emerald packet)
    _PcbTraceSpec(
      points: [
        Offset(0.0, 0.16),
        Offset(0.08, 0.16),
        Offset(0.14, 0.24),
        Offset(0.14, 0.44),
        Offset(0.09, 0.50),
        Offset(0.09, 0.68),
      ],
      isCyan: false,
      packetPhase: 0.08,
      hasPacket: true,
    ),
    // Left secondary rail (with cyan packet)
    _PcbTraceSpec(
      points: [
        Offset(0.0, 0.20),
        Offset(0.06, 0.20),
        Offset(0.11, 0.26),
        Offset(0.11, 0.42),
        Offset(0.06, 0.48),
        Offset(0.06, 0.76),
        Offset(0.13, 0.82),
      ],
      isCyan: true,
      packetPhase: 0.56,
      hasPacket: true,
    ),
    // Left branch spur
    _PcbTraceSpec(
      points: [
        Offset(0.14, 0.34),
        Offset(0.21, 0.34),
        Offset(0.25, 0.39),
      ],
      isCyan: false,
      packetPhase: 0.0,
      hasPacket: false,
    ),
    // Right upper bus (with cyan packet)
    _PcbTraceSpec(
      points: [
        Offset(1.0, 0.18),
        Offset(0.91, 0.18),
        Offset(0.85, 0.26),
        Offset(0.85, 0.47),
        Offset(0.90, 0.53),
        Offset(0.90, 0.72),
      ],
      isCyan: true,
      packetPhase: 0.31,
      hasPacket: true,
    ),
    // Right secondary rail (with emerald packet)
    _PcbTraceSpec(
      points: [
        Offset(1.0, 0.22),
        Offset(0.93, 0.22),
        Offset(0.88, 0.28),
        Offset(0.88, 0.45),
        Offset(0.93, 0.51),
        Offset(0.93, 0.78),
        Offset(0.86, 0.84),
      ],
      isCyan: false,
      packetPhase: 0.79,
      hasPacket: true,
    ),
    // Right branch spur
    _PcbTraceSpec(
      points: [
        Offset(0.85, 0.37),
        Offset(0.78, 0.37),
        Offset(0.74, 0.42),
      ],
      isCyan: true,
      packetPhase: 0.0,
      hasPacket: false,
    ),
  ];

  // 8 glowing PCB terminal via nodes
  static const List<_TerminalNodeSpec> _nodes = [
    _TerminalNodeSpec(xFrac: 0.14, yFrac: 0.24, radius: 4.0, phaseOffset: 0.00, isCyan: false),
    _TerminalNodeSpec(xFrac: 0.25, yFrac: 0.39, radius: 3.4, phaseOffset: 0.25, isCyan: false),
    _TerminalNodeSpec(xFrac: 0.09, yFrac: 0.68, radius: 3.8, phaseOffset: 0.50, isCyan: false),
    _TerminalNodeSpec(xFrac: 0.13, yFrac: 0.82, radius: 3.6, phaseOffset: 0.75, isCyan: true),
    _TerminalNodeSpec(xFrac: 0.85, yFrac: 0.26, radius: 4.0, phaseOffset: 0.15, isCyan: true),
    _TerminalNodeSpec(xFrac: 0.74, yFrac: 0.42, radius: 3.4, phaseOffset: 0.40, isCyan: true),
    _TerminalNodeSpec(xFrac: 0.90, yFrac: 0.72, radius: 3.8, phaseOffset: 0.65, isCyan: true),
    _TerminalNodeSpec(xFrac: 0.86, yFrac: 0.84, radius: 3.6, phaseOffset: 0.90, isCyan: false),
  ];

  _DataStreamPainter({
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

    _paintVaultAtmosphere(canvas, size, t, tau, power);
    _paintOscilloscopeGridAndHud(canvas, size, t, tau, power, isCompact);
    _paintPcbFiberBus(canvas, size, t, tau, power, isCompact);
    _paintDataPacketStreams(canvas, size, t, tau, power, isCompact);
    _paintLowerOscilloscopeBus(canvas, size, t, tau, power, isCompact);
    _paintHorizonScan(canvas, size, t, power);
    _paintVaultVignette(canvas, size, power);
  }

  void _paintVaultAtmosphere(Canvas canvas, Size size, double t, double tau, double power) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_vaultTop, _vaultMid, _vaultLow, _vaultDeep],
        stops: [0.0, 0.36, 0.74, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Subtle breathing optical glows anchored to flanks (no MaskFilter.blur)
    final breathe = 0.85 + 0.15 * math.sin(t * tau);
    final leftCenter = Offset(size.width * 0.10, size.height * 0.24);
    final leftRadius = size.longestSide * 0.44;
    canvas.drawCircle(
      leftCenter,
      leftRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: (0.095 * breathe * power).clamp(0.0, 0.20)),
            primaryColor.withValues(alpha: (0.028 * breathe * power).clamp(0.0, 0.08)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: leftCenter, radius: leftRadius)),
    );

    final rightCenter = Offset(size.width * 0.90, size.height * 0.32);
    final rightRadius = size.longestSide * 0.40;
    canvas.drawCircle(
      rightCenter,
      rightRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: (0.085 * breathe * power).clamp(0.0, 0.18)),
            accentColor.withValues(alpha: (0.022 * breathe * power).clamp(0.0, 0.07)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: rightCenter, radius: rightRadius)),
    );

    final lowerCenter = Offset(size.width * 0.50, size.height * 0.92);
    final lowerRadius = size.longestSide * 0.48;
    canvas.drawCircle(
      lowerCenter,
      lowerRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primaryColor.withValues(alpha: (0.07 * power).clamp(0.0, 0.16)),
            Colors.transparent,
          ],
          stops: const [0.0, 1.0],
        ).createShader(Rect.fromCircle(center: lowerCenter, radius: lowerRadius)),
    );
  }

  void _paintOscilloscopeGridAndHud(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final cols = isCompact ? 8 : 16;
    final rows = isCompact ? 6 : 10;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    final minorPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..color = _gridInk.withValues(alpha: (0.20 * power).clamp(0.0, 0.36));

    final majorPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = primaryColor.withValues(alpha: (0.085 * power).clamp(0.0, 0.18));

    for (var c = 1; c < cols; c++) {
      final x = c * cellW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), c % 4 == 0 ? majorPaint : minorPaint);
    }
    for (var r = 1; r < rows; r++) {
      final y = r * cellH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), r % 2 == 0 ? majorPaint : minorPaint);
    }

    // Crisp calibration reticles at major intersections
    final reticlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..color = accentColor.withValues(alpha: (0.16 * power).clamp(0.0, 0.32));
    for (var c = 4; c < cols; c += 4) {
      for (var r = 2; r < rows; r += 2) {
        final cx = c * cellW;
        final cy = r * cellH;
        canvas.drawLine(Offset(cx - 3.5, cy), Offset(cx + 3.5, cy), reticlePaint);
        canvas.drawLine(Offset(cx, cy - 3.5), Offset(cx, cy + 3.5), reticlePaint);
      }
    }

    // Corner HUD registration brackets
    if (size.width >= 100 && size.height >= 70) {
      final pad = isCompact ? 10.0 : 18.0;
      final arm = isCompact ? 14.0 : 24.0;
      final pulse = 0.78 + 0.22 * math.sin(t * tau * 2.0);
      final bracketPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.square
        ..color = primaryColor.withValues(alpha: (0.34 * pulse * power).clamp(0.0, 0.56));

      // Top-left
      canvas.drawPath(
        Path()
          ..moveTo(pad, pad + arm)
          ..lineTo(pad, pad)
          ..lineTo(pad + arm, pad),
        bracketPaint,
      );
      // Top-right
      canvas.drawPath(
        Path()
          ..moveTo(size.width - pad - arm, pad)
          ..lineTo(size.width - pad, pad)
          ..lineTo(size.width - pad, pad + arm),
        bracketPaint,
      );
      // Bottom-left
      canvas.drawPath(
        Path()
          ..moveTo(pad, size.height - pad - arm)
          ..lineTo(pad, size.height - pad)
          ..lineTo(pad + arm, size.height - pad),
        bracketPaint,
      );
      // Bottom-right
      canvas.drawPath(
        Path()
          ..moveTo(size.width - pad - arm, size.height - pad)
          ..lineTo(size.width - pad, size.height - pad)
          ..lineTo(size.width - pad, size.height - pad - arm),
        bracketPaint,
      );

      // Small telemetry status ticks near top-left & top-right brackets
      final tickPaint = Paint()
        ..color = accentColor.withValues(alpha: (0.42 * power).clamp(0.0, 0.65));
      for (var i = 0; i < 3; i++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(pad + arm + 6 + i * 7, pad - 1, 4.5, 2.2),
            const Radius.circular(1),
          ),
          tickPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(size.width - pad - arm - 10.5 - i * 7, pad - 1, 4.5, 2.2),
            const Radius.circular(1),
          ),
          tickPaint,
        );
      }
    }
  }

  void _paintPcbFiberBus(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final traceWidth = isCompact ? 1.05 : 1.35;

    for (final trace in _pcbTraces) {
      final color = trace.isCyan ? accentColor : primaryColor;
      final pts = <Offset>[
        for (final p in trace.points) Offset(p.dx * size.width, p.dy * size.height),
      ];

      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }

      // Soft trace aura
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = traceWidth * 3.2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: (0.065 * power).clamp(0.0, 0.14)),
      );

      // Crisp etched PCB trace
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = traceWidth
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(_traceDim, color, 0.52)!.withValues(alpha: (0.48 * power).clamp(0.0, 0.72)),
      );

      // Gliding optical data packet along polyline (1 exact cycle per 76s)
      if (trace.hasPacket) {
        final progress = (t + trace.packetPhase) % 1.0;
        _paintPacketAlongPolyline(canvas, pts, progress, color, power, isCompact);
      }
    }

    // 8 glowing PCB terminal via nodes
    for (final node in _nodes) {
      final center = Offset(node.xFrac * size.width, node.yFrac * size.height);
      final color = node.isCyan ? accentColor : primaryColor;
      final pulse = 0.72 + 0.28 * math.sin((t * 2.0 + node.phaseOffset) * tau);
      final r = (isCompact ? node.radius * 0.82 : node.radius) * (0.94 + 0.08 * pulse);

      // Radial node halo
      final haloR = r * 4.4;
      canvas.drawCircle(
        center,
        haloR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: (0.28 * pulse * power).clamp(0.0, 0.45)),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: haloR)),
      );

      // Via copper/phosphor ring
      canvas.drawCircle(center, r, Paint()..color = _vaultTop);
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..color = color.withValues(alpha: (0.82 * pulse * power).clamp(0.0, 0.96)),
      );

      // Center optical core pin
      canvas.drawCircle(
        center,
        r * 0.42,
        Paint()..color = _phosphorWhite.withValues(alpha: (0.90 * pulse * power).clamp(0.0, 1.0)),
      );
    }
  }

  void _paintPacketAlongPolyline(
    Canvas canvas,
    List<Offset> pts,
    double progress,
    Color color,
    double power,
    bool isCompact,
  ) {
    final segLengths = <double>[];
    var totalLen = 0.0;
    for (var i = 0; i < pts.length - 1; i++) {
      final d = (pts[i + 1] - pts[i]).distance;
      segLengths.add(d);
      totalLen += d;
    }
    if (totalLen <= 0.001) return;

    Offset pointAt(double frac) {
      var target = frac.clamp(0.0, 1.0) * totalLen;
      for (var i = 0; i < segLengths.length; i++) {
        final len = segLengths[i];
        if (target <= len || i == segLengths.length - 1) {
          final local = len <= 0.001 ? 0.0 : (target / len).clamp(0.0, 1.0);
          return Offset.lerp(pts[i], pts[i + 1], local)!;
        }
        target -= len;
      }
      return pts.last;
    }

    // Fade gently near trace entry/exit so wrap is completely seamless
    final edgeFade = (progress < 0.06)
        ? (progress / 0.06)
        : (progress > 0.94 ? ((1.0 - progress) / 0.06) : 1.0);
    if (edgeFade <= 0.01) return;

    // 5-step comet trail behind the optical packet
    for (var step = 4; step >= 1; step--) {
      final trailFrac = progress - step * 0.015;
      if (trailFrac < 0.0) continue;
      final pos = pointAt(trailFrac);
      final fade = (1.0 - step / 5.0) * edgeFade;
      canvas.drawCircle(
        pos,
        (isCompact ? 2.0 : 2.6) * fade,
        Paint()..color = color.withValues(alpha: (0.48 * fade * power).clamp(0.0, 0.72)),
      );
    }

    final head = pointAt(progress);
    final haloR = isCompact ? 8.5 : 12.0;
    canvas.drawCircle(
      head,
      haloR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: (0.48 * edgeFade * power).clamp(0.0, 0.68)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: head, radius: haloR)),
    );
    canvas.drawCircle(
      head,
      isCompact ? 2.5 : 3.2,
      Paint()..color = _phosphorWhite.withValues(alpha: (0.95 * edgeFade * power).clamp(0.0, 1.0)),
    );
  }

  void _paintDataPacketStreams(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final stepY = isCompact ? 11.5 : 15.5;
    final baseW = isCompact ? 6.5 : 9.0;
    final barH = isCompact ? 3.2 : 4.2;

    for (final stream in _streams) {
      final x = stream.xFrac * size.width;
      final color = stream.isCyan ? accentColor : primaryColor;
      final trailHeight = stream.segmentCount * stepY;

      // Exact integer cycle wrap: head travels smoothly from -trailHeight to size.height + trailHeight
      final progress = (t * stream.cycles + stream.phaseOffset) % 1.0;
      final headY = -stepY + progress * (size.height + trailHeight + stepY * 2.0);
      final w = baseW * stream.widthScale;

      // Draw trail segments upward from the bottom-leading head (i = 1..segmentCount-1)
      for (var i = stream.segmentCount - 1; i >= 1; i--) {
        final y = headY - i * stepY;
        if (y < -stepY || y > size.height + stepY) continue;

        final ratio = 1.0 - (i / stream.segmentCount);
        final shimmer = 0.78 + 0.22 * math.sin((t * 3.0 + stream.phaseOffset + i * 0.17) * tau);
        final alpha = (math.pow(ratio, 1.45) * 0.62 * stream.opacityScale * shimmer * power).clamp(0.0, 0.78);
        if (alpha <= 0.01) continue;

        final segPaint = Paint()..color = color.withValues(alpha: alpha);
        final bitKind = (stream.patternSeed + i * 7) % 4;

        switch (bitKind) {
          case 0:
            // Full hex data bar
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x, y), width: w, height: barH),
                const Radius.circular(1.5),
              ),
              segPaint,
            );
            break;
          case 1:
            // Split binary bit pair (10 / 01)
            final halfW = w * 0.40;
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x - w * 0.28, y), width: halfW, height: barH),
                const Radius.circular(1.2),
              ),
              segPaint,
            );
            canvas.drawCircle(Offset(x + w * 0.28, y), barH * 0.45, segPaint);
            break;
          case 2:
            // Centered narrow pulse capsule
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x, y), width: w * 0.64, height: barH),
                const Radius.circular(1.5),
              ),
              segPaint,
            );
            break;
          default:
            // Dual binary micro-bits
            canvas.drawCircle(Offset(x - w * 0.24, y), barH * 0.44, segPaint);
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x + w * 0.24, y), width: w * 0.42, height: barH),
                const Radius.circular(1.2),
              ),
              segPaint,
            );
        }
      }

      // Luminous bottom-leading head capsule
      if (headY >= -stepY && headY <= size.height + stepY) {
        final headHaloR = w * 1.45;
        canvas.drawCircle(
          Offset(x, headY),
          headHaloR,
          Paint()
            ..shader = RadialGradient(
              colors: [
                color.withValues(alpha: (0.42 * stream.opacityScale * power).clamp(0.0, 0.62)),
                Colors.transparent,
              ],
            ).createShader(Rect.fromCircle(center: Offset(x, headY), radius: headHaloR)),
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, headY), width: w * 1.08, height: barH * 1.25),
            const Radius.circular(2.0),
          ),
          Paint()..color = _phosphorWhite.withValues(alpha: (0.92 * stream.opacityScale * power).clamp(0.0, 0.98)),
        );
      }
    }
  }

  void _paintLowerOscilloscopeBus(
    Canvas canvas,
    Size size,
    double t,
    double tau,
    double power,
    bool isCompact,
  ) {
    final baseY = size.height * 0.895;
    final amp = (isCompact ? 9.0 : 15.0) * power.clamp(0.5, 1.4);

    // Subtle oscilloscope baseline axis + calibration ticks
    final axisPaint = Paint()
      ..strokeWidth = 0.8
      ..color = _gridInk.withValues(alpha: (0.42 * power).clamp(0.0, 0.65));
    canvas.drawLine(Offset(0, baseY), Offset(size.width, baseY), axisPaint);

    final tickCount = isCompact ? 16 : 32;
    for (var i = 1; i < tickCount; i++) {
      final tx = (i / tickCount) * size.width;
      final halfTick = (i % 4 == 0) ? 4.5 : 2.2;
      canvas.drawLine(Offset(tx, baseY - halfTick), Offset(tx, baseY + halfTick), axisPaint);
    }

    // Primary calm telemetry wave (exact 1 phase cycle over 76s)
    final wavePath = Path();
    final fillPath = Path();
    const steps = 72;
    for (var i = 0; i <= steps; i++) {
      final frac = i / steps;
      final x = frac * size.width;
      final envelope = math.sin(frac * math.pi); // Tapers softly into edges
      final yOffset = (math.sin(frac * tau * 3.0 - t * tau) * 0.56 +
              math.sin(frac * tau * 7.0 + t * tau * 2.0) * 0.28 +
              math.cos(frac * tau * 11.0 - t * tau) * 0.16) *
          amp *
          (0.35 + 0.65 * envelope);
      final y = baseY + yOffset;
      if (i == 0) {
        wavePath.moveTo(x, y);
        fillPath.moveTo(x, baseY);
        fillPath.lineTo(x, y);
      } else {
        wavePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath
      ..lineTo(size.width, baseY)
      ..close();

    final waveRect = Rect.fromLTWH(0, baseY - amp * 1.4, size.width, amp * 2.8);

    // Translucent ribbon wash
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.11 * power).clamp(0.0, 0.22)),
            accentColor.withValues(alpha: (0.11 * power).clamp(0.0, 0.22)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.28, 0.72, 1.0],
        ).createShader(waveRect),
    );

    // Soft wave aura
    canvas.drawPath(
      wavePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.18 * power).clamp(0.0, 0.34)),
            accentColor.withValues(alpha: (0.18 * power).clamp(0.0, 0.34)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.22, 0.78, 1.0],
        ).createShader(waveRect),
    );

    // Crisp signal trace
    canvas.drawPath(
      wavePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.58 * power).clamp(0.0, 0.80)),
            accentColor.withValues(alpha: (0.58 * power).clamp(0.0, 0.80)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.20, 0.80, 1.0],
        ).createShader(waveRect),
    );
  }

  void _paintHorizonScan(Canvas canvas, Size size, double t, double power) {
    // One ultra-gentle horizon scanline drifting downward over the full 76s loop
    const bandH = 38.0;
    final scanY = -bandH + t * (size.height + bandH * 2.0);
    final bandRect = Rect.fromLTWH(0, scanY - bandH * 0.5, size.width, bandH);

    canvas.drawRect(
      bandRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            primaryColor.withValues(alpha: (0.045 * power).clamp(0.0, 0.10)),
            accentColor.withValues(alpha: (0.065 * power).clamp(0.0, 0.14)),
            primaryColor.withValues(alpha: (0.045 * power).clamp(0.0, 0.10)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.34, 0.50, 0.66, 1.0],
        ).createShader(bandRect),
    );

    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..strokeWidth = 0.85
        ..color = primaryColor.withValues(alpha: (0.16 * power).clamp(0.0, 0.30)),
    );
  }

  void _paintVaultVignette(Canvas canvas, Size size, double power) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = size.longestSide * 0.78;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            _vaultDeep.withValues(alpha: (0.28 * power).clamp(0.0, 0.44)),
            _vaultDeep.withValues(alpha: (0.64 * power).clamp(0.0, 0.82)),
          ],
          stops: const [0.42, 0.78, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _DataStreamPainter oldDelegate) =>
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.intensity != intensity;
}
