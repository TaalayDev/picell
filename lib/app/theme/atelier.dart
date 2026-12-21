import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mix/pv_mix_tokens.dart';
import 'theme_type.dart';

enum WorkshopMotion { still, subtle, full }

extension AtelierContext on BuildContext {
  bool get atelier => Theme.of(this).extension<PvMixTokenSet>()?.theme.type == ThemeType.steampunk;
  bool get workshopMoves => Atelier.motion.value != WorkshopMotion.still && !MediaQuery.disableAnimationsOf(this);
}

abstract final class Atelier {
  static const motionKey = 'steampunk_motion';
  static final motion = ValueNotifier(WorkshopMotion.subtle);
  static const brass = Color(0xffd6a84b);
  static const copper = Color(0xffb86b38);
  static const teal = Color(0xff43b5a0);
  static const amber = Color(0xffffb547);
  static const paper = Color(0xfff5e6c8);
  static const iron = Color(0xff100e0d);
  static const wood = Color(0xff291a14);
  static const rim = Color(0xff795236);

  static BoxDecoration plate({bool lit = false, bool gold = false, double radius = 5, bool vertical = false}) =>
      BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: vertical ? Alignment.topRight : Alignment.bottomLeft,
              colors: gold
                  ? const [Color(0xffffe1a1), brass, Color(0xffedb75d), copper]
                  : lit
                      ? const [Color(0xff0a2525), Color(0xff16423c), Color(0xff205049), Color(0xff102722)]
                      : const [Color(0xff513425), Color(0xff35241c), Color(0xff241a16), Color(0xff160f0d)],
              stops: const [0, .09, .82, 1]),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
              color: lit
                  ? teal
                  : gold
                      ? amber
                      : rim),
          boxShadow: lit ? [const BoxShadow(color: Color(0x4843b5a0), blurRadius: 6)] : null);

  static Widget sprite(String name, double size) => Image.asset('assets/images/atelier_$name.png',
      width: size, height: size, fit: BoxFit.contain, filterQuality: FilterQuality.none, excludeFromSemantics: true);

  static Widget icon(IconData icon, Color color, {double size = 20}) {
    final rows = switch (icon) {
      Icons.grid_view_rounded || Icons.grid_view_outlined => [0x77, 0x55, 0x77, 0, 0x77, 0x55, 0x77],
      Icons.explore_outlined => [28, 34, 69, 73, 81, 34, 28],
      Icons.star_outline_rounded => [8, 8, 127, 62, 28, 54, 34],
      Icons.folder_open_outlined => [48, 72, 124, 66, 66, 66, 126],
      Icons.undo_rounded => [16, 32, 126, 33, 17, 1, 14],
      Icons.redo_rounded => [4, 2, 63, 66, 68, 64, 56],
      Icons.file_upload_outlined => [8, 28, 42, 8, 8, 65, 127],
      Icons.home_outlined => [8, 28, 54, 99, 34, 42, 42],
      _ => null
    };
    if (rows == null) return Icon(icon, size: size, color: color);
    return CustomPaint(size: Size.square(size), painter: _Glyph(rows, color));
  }
}

class _Glyph extends CustomPainter {
  final List<int> rows;
  final Color color;
  _Glyph(this.rows, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final d = size.width / 8;
    final paint = Paint()..isAntiAlias = false;
    for (int y = 0; y < 7; y++) {
      for (int x = 0; x < 7; x++) {
        if (rows[y] & (64 >> x) == 0) continue;
        final cell = Rect.fromLTWH((x + .5) * d, (y + .5) * d, d, d);
        canvas.drawRect(cell.shift(const Offset(0, 1)), paint..color = Colors.black45);
        canvas.drawRect(cell, paint..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_Glyph old) => old.color != color || old.rows != rows;
}

/// Physical dial. The parent owns the actual control and its semantics.
class PressureDial extends CustomPainter {
  final double value;
  const PressureDial(this.value);
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.shortestSide / 2;
    final p = Paint()..color = Atelier.brass;
    c.drawCircle(o, r, p);
    c.drawCircle(o, r - 1.5, p..color = Atelier.iron);
    for (int i = 0; i <= 10; i++) {
      final a = math.pi * (.75 + 1.5 * i / 10);
      c.drawLine(o + Offset.fromDirection(a, r * .62), o + Offset.fromDirection(a, r * .85),
          p..color = i > 8 ? Atelier.amber : Atelier.paper);
    }
    c.drawLine(
        o,
        o + Offset.fromDirection(math.pi * (.75 + 1.5 * value.clamp(0, 1)), r * .68),
        p
          ..color = Atelier.teal
          ..strokeWidth = 2);
    c.drawCircle(o, 2, p..color = Atelier.amber);
  }

  @override
  bool shouldRepaint(PressureDial old) => old.value != value;
}

/// Film perforations are painted outside the image content.
class FilmEdge extends CustomPainter {
  const FilmEdge();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Atelier.brass;
    for (double x = 6; x < s.width - 4; x += 8) {
      for (final y in [1.0, s.height - 3]) {
        c.drawRect(Rect.fromLTWH(x, y, 4, 2), p);
      }
    }
  }

  @override
  bool shouldRepaint(FilmEdge old) => false;
}

class WorkshopFinish extends CustomPainter {
  final bool leather;
  const WorkshopFinish({this.leather = false});
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..strokeWidth = .6;
    final rng = math.Random(17);
    for (double y = 2; y < s.height - 1; y += 2) {
      final x = rng.nextDouble() * s.width;
      c.drawLine(
          Offset(x, y),
          Offset(math.min(x + 4 + rng.nextDouble() * (leather ? 9 : 80), s.width), y + (leather ? 1 : 0)),
          p..color = rng.nextBool() ? Colors.white10 : Colors.black12);
    }
    for (final x in [6.0, s.width - 6]) {
      for (final y in [6.0, s.height - 6]) {
        c.drawCircle(Offset(x, y), 3, p..color = Atelier.iron);
        c.drawCircle(Offset(x, y), 2.3, p..color = Atelier.brass);
        c.drawLine(
            Offset(x - 1.5, y + 1.5),
            Offset(x + 1.5, y - 1.5),
            p
              ..color = Atelier.iron
              ..strokeWidth = 1);
      }
    }
  }

  @override
  bool shouldRepaint(WorkshopFinish old) => old.leather != leather;
}

/// Indeterminate work. The needle sweeps rather than claiming a percentage.
class WorkshopLoader extends StatefulWidget {
  const WorkshopLoader({super.key});
  @override
  State<WorkshopLoader> createState() => _WorkshopLoaderState();
}

class _WorkshopLoaderState extends State<WorkshopLoader> with SingleTickerProviderStateMixin {
  late final clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.workshopMoves) {
      if (!clock.isAnimating) clock.repeat(reverse: true);
    } else {
      clock.stop();
      clock.value = .5;
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: AnimatedBuilder(
          animation: clock,
          child: TweenAnimationBuilder<double>(
              tween: Tween(begin: context.workshopMoves ? 0.0 : 1.0, end: 1.0),
              duration: Duration(milliseconds: context.workshopMoves ? 240 : 0),
              child: Atelier.sprite('gearbox', 64),
              builder: (_, v, child) => Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final left in [true, false])
                      Transform.translate(
                          offset: Offset((left ? -1 : 1) * (1 - v) * 16, 0),
                          child: ClipRect(
                              child: Align(
                                  alignment: left ? Alignment.centerLeft : Alignment.centerRight,
                                  widthFactor: .5,
                                  child: child)))
                  ])),
          builder: (_, child) => SizedBox.square(
              dimension: 80,
              child: Stack(alignment: Alignment.center, children: [
                Transform.rotate(angle: clock.value * .5, child: child),
                Positioned(
                    bottom: 0,
                    right: 0,
                    child: CustomPaint(size: const Size.square(38), painter: PressureDial(clock.value)))
              ]))));
}

class SteamPainter extends CustomPainter {
  final double progress;
  SteamPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: (1 - progress) * 0.35)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    for (int i = 0; i < 3; i++) {
      final x = size.width * (0.2 + i * 0.3);
      final y = size.height * (1 - progress) - i * 4.0;
      final radius = 3.0 + progress * 5 + i * 2.0;
      if (y > -radius) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(SteamPainter old) => old.progress != progress;
}
