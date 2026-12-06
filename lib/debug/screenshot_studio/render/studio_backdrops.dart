import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/studio_models.dart';

/// Draws all 9 studio backgrounds (`scene`, `synthgrid`, `aurora`, `spotlight`,
/// `prism`, `flat`, `retro`, `blueprint`, `gallery`) plus `minimal` pixel-grid overlay.
class StudioBackdrops {
  static const _bayer = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
  ];

  static const _spriteGlyphs = <List<String>>[
    ['...xx...', '..xoxx..', '.xo..xx.', 'xxxxxxxx', 'xxaaxxxx', '.xxxxxx.', '..xxxx..', '...xx...'],
    ['.xx..xx.', 'xooxxxxx', 'xoxxxxxx', 'xxxxxxxx', '.xxxxxx.', '..xxxx..', '...xx...', '........'],
    ['...xx...', '...ox...', '.xxoxxx.', '..xxxx..', '..xxxx..', '.xx..xx.', 'xx....xx', '........'],
    ['.x.ox.x.', '.xxoxxx.', '.xxxxxx.', '.xaxaxx.', 'xxxxxxxx', '........', '........', '........'],
    ['.....xo.', '....xox.', '...xxx..', '..xxx...', '.axx....', 'aax.....', '.a......', '........'],
    ['..xxxx..', '.xxxxxx.', 'xxoxxoxx', 'xxxxxxxx', 'xxxxxxxx', 'x.xx.xx.', '........', '........'],
    ['...xx...', '..xoxx..', '..xxxx..', '.xxoxxx.', '.xxaaxx.', '..xxxx..', '...xx...', '........'],
    ['..xxxx..', '.xoxxxx.', 'xoxxxxxx', 'xxaaxxxx', '.xxxxxx.', '..xxxx..', '...xx...', '........'],
    ['..aaaa..', '...aa...', '..xxxx..', '.xoxxxx.', 'xoxxxxxx', 'xxxxxxxx', '.xxxxxx.', '........'],
    ['..xxxx..', '.xx..xx.', '.xx..xx.', '..xxxx..', '...xx...', '...xxx..', '...xx...', '...xxx..'],
    ['....xx..', '...xx...', '..xxx...', '.xxxxxx.', '...xxx..', '..xx....', '.xx.....', '........'],
    ['..xxxx..', '.xoxxxx.', 'xxxxoxxx', 'xxxxxxxx', '..aaaa..', '..aaaa..', '..aaaa..', '........'],
    ['..xxxx..', '.xxxxxx.', 'xx.xx.xx', 'xxxxxxxx', '.xx..xx.', '..xxxx..', '..x..x..', '........'],
    ['...xx...', '..xxxx..', '.xxxxxx.', 'xxxxxxxx', '.xxxxxx.', '...aa...', '...aa...', '..aaaa..'],
    ['..xxxx..', '.xoxxxx.', 'xo.xx.xx', 'xx.xx.xx', 'xx.xx.xx', '.xxxxxx.', '..xxxx..', '........'],
    ['...xx...', '..xoxx..', '..xxxx..', '.xxxxxx.', 'xx.xx.xx', 'x..aa..x', '...aa...', '........'],
  ];

  static void draw({
    required Canvas canvas,
    required double w,
    required double h,
    required StudioSceneId scene,
    required Color accent,
    required Color soft,
    Color? bgTop,
    Color? secondary,
    required StudioTheme theme,
    required bool wide,
    required bool mirror,
    required double detail,
    required BackgroundId background,
  }) {
    final topColor = bgTop ?? scene.bgTop;
    final secColor = secondary ?? scene.secondary;

    if (background == BackgroundId.scene) {
      _drawScenePixelWorld(
        canvas: canvas,
        w: w,
        h: h,
        scene: scene,
        accent: accent,
        soft: soft,
        bgTop: topColor,
        secondary: secColor,
        theme: theme,
        wide: wide,
        mirror: mirror,
        detail: detail,
      );
      return;
    }

    switch (background) {
      case BackgroundId.flat:
        _drawFlat(canvas, w, h, accent, soft, secColor, topColor, wide, mirror, detail);
      case BackgroundId.retro:
        _drawRetro(canvas, w, h, accent, secColor, wide, mirror, detail);
      case BackgroundId.synthgrid:
        _drawSynthGrid(canvas, w, h, accent, secColor, topColor, wide, mirror, detail);
      case BackgroundId.gallery:
        _drawGallery(canvas, w, h, accent, soft, secColor, topColor, wide, mirror, detail);
      case BackgroundId.aurora:
      case BackgroundId.spotlight:
      case BackgroundId.prism:
      case BackgroundId.blueprint:
        _drawEditorialBackdrop(canvas, w, h, background, accent, soft, secColor, topColor, wide, mirror, detail);
      case BackgroundId.scene:
        break;
    }

    if (theme == StudioTheme.minimal) {
      _drawPixelGridOverlay(canvas, w, h, 0.08 + detail * 0.08);
    }
  }

  static void _drawGlow(Canvas canvas, double w, double h, double x, double y, double radius, Color color, double opacity) {
    if (opacity <= 0.001) return;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(x, y),
          radius,
          [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.38),
            color.withValues(alpha: 0),
          ],
          const [0.0, 0.5, 1.0],
        ),
    );
  }

  static void _drawScenePixelWorld({
    required Canvas canvas,
    required double w,
    required double h,
    required StudioSceneId scene,
    required Color accent,
    required Color soft,
    required Color bgTop,
    required Color secondary,
    required StudioTheme theme,
    required bool wide,
    required bool mirror,
    required double detail,
  }) {
    final bottom = Color.lerp(soft, const Color(0xFF090B1C), 0.52)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(wide ? w : w * 0.35, h),
          [bgTop, soft, bottom],
          const [0.0, 0.46, 1.0],
        ),
    );

    final strength = (theme == StudioTheme.minimal ? 0.42 : 1.0) * detail;
    final focusX = wide ? w * (mirror ? 0.32 : 0.68) : w * 0.5;
    final focusY = h * (wide ? 0.54 : 0.60);
    final auraR = math.max(w, h) * 0.46;
    _drawGlow(canvas, w, h, focusX, focusY, auraR, accent, 0.24 * (0.45 + strength * 0.55));
    _drawGlow(canvas, w, h, focusX + (wide ? 0 : w * 0.2), focusY + h * 0.14, auraR * 0.9, secondary, 0.16 * (0.45 + strength * 0.55));

    if (strength > 0.01) {
      canvas.save();
      if (wide && mirror) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }

      switch (scene) {
        case StudioSceneId.drawing:
          _drawRidgesMotif(canvas, w, h, accent, secondary, strength);
        case StudioSceneId.rig:
          _drawSkeletonMotif(canvas, w, h, accent, wide, strength);
        case StudioSceneId.effects:
          _drawEmbersMotif(canvas, w, h, accent, secondary, strength);
        case StudioSceneId.animation:
          _drawFilmStripMotif(canvas, w, h, accent, secondary, strength);
        case StudioSceneId.filters:
          _drawDitherBandsMotif(canvas, w, h, accent, soft, secondary, strength);
        case StudioSceneId.materials:
          _drawMaterialsBlocksMotif(canvas, w, h, accent, secondary, strength);
        case StudioSceneId.export:
          _drawSpriteGridMotif(canvas, w, h, accent, secondary, strength);
      }
      canvas.restore();
    }

    if (theme == StudioTheme.minimal) {
      _drawPixelGridOverlay(canvas, w, h, 0.11);
    }

    _drawCopyVignette(canvas, w, h, wide, mirror, bgTop, 0.84);
  }

  static void _drawRidgesMotif(Canvas canvas, double w, double h, Color accent, Color secondary, double s) {
    const cell = 16.0;
    final cols = (w / cell).ceil();
    var seed = 19;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    for (var i = 0; i < 40; i++) {
      final sx = (rand() * w / 8).round() * 8.0;
      final sy = (rand() * h * 0.46 / 8).round() * 8.0;
      final sz = i % 6 == 0 ? 8.0 : 4.0;
      canvas.drawRect(
        Rect.fromLTWH(sx, sy, sz, sz),
        Paint()..color = (i % 3 != 0 ? const Color(0xFFFFF7D6) : secondary).withValues(alpha: (0.22 + rand() * 0.5) * s),
      );
    }

    final layers = [
      (0.72, const Color(0xFF394D86), const Color(0xFF7C93CC)),
      (0.81, const Color(0xFF223666), const Color(0xFF4E6AA8)),
      (0.90, const Color(0xFF111E3F), accent),
    ];
    for (var idx = 0; idx < layers.length; idx++) {
      final (baseFrac, fill, rim) = layers[idx];
      final fillPaint = Paint()..color = fill.withValues(alpha: 0.96 * s + 0.04);
      final rimPaint = Paint()..color = rim.withValues(alpha: 0.55 * s);
      for (var c = 0; c < cols; c++) {
        final wave = math.sin(c * (0.14 + idx * 0.05) + idx * 1.7) * (32 - idx * 7) +
            math.cos(c * 0.37 + idx) * 14;
        final topY = ((h * baseFrac + wave) / cell).round() * cell;
        canvas.drawRect(Rect.fromLTWH(c * cell, topY, cell, h - topY), fillPaint);
        canvas.drawRect(Rect.fromLTWH(c * cell, topY, cell, 4), rimPaint);
      }
    }
  }

  static void _drawSkeletonMotif(Canvas canvas, double w, double h, Color accent, bool wide, double s) {
    final floorY = h * (wide ? 0.80 : 0.84);
    canvas.drawRect(Rect.fromLTWH(0, floorY, w, h - floorY), Paint()..color = const Color(0xEA040E1D));
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, w, 5),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, floorY),
          Offset(w, floorY),
          [accent.withValues(alpha: 0.15 * s), Colors.white.withValues(alpha: 0.9 * s), accent.withValues(alpha: 0.15 * s)],
          const [0.0, 0.5, 1.0],
        ),
    );
    final gridPaint = Paint()
      ..color = accent.withValues(alpha: 0.24 * s)
      ..strokeWidth = 2;
    for (var i = -10; i <= 10; i++) {
      canvas.drawLine(Offset(w / 2 + i * 24, floorY + 5), Offset(w / 2 + i * 130, h), gridPaint);
    }

    final bonePaint = Paint()
      ..color = const Color(0xFFE8FBFF).withValues(alpha: 0.34 * s)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.square;
    final jointPaint = Paint()..color = accent.withValues(alpha: 0.55 * s);
    final ringPaint = Paint()
      ..color = accent.withValues(alpha: 0.45 * s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final pts = [
      Offset(w * 0.16, h * 0.54),
      Offset(w * 0.24, h * 0.66),
      Offset(w * 0.18, h * 0.80),
      Offset(w * 0.84, h * 0.50),
      Offset(w * 0.78, h * 0.65),
      Offset(w * 0.88, h * 0.76),
    ];
    canvas.drawLine(pts[0], pts[1], bonePaint);
    canvas.drawLine(pts[1], pts[2], bonePaint);
    canvas.drawLine(pts[3], pts[4], bonePaint);
    canvas.drawLine(pts[4], pts[5], bonePaint);
    for (final p in pts) {
      canvas.drawRect(Rect.fromCenter(center: p, width: 14, height: 14), jointPaint);
    }
    canvas.drawCircle(pts[5], 34, ringPaint);
    canvas.drawCircle(pts[2], 26, ringPaint);
  }

  static void _drawEmbersMotif(Canvas canvas, double w, double h, Color accent, Color secondary, double s) {
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.58, w, h * 0.42),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.58),
          Offset(0, h),
          [secondary.withValues(alpha: 0), secondary.withValues(alpha: 0.24 * s), accent.withValues(alpha: 0.42 * s)],
          const [0.0, 0.65, 1.0],
        ),
    );
    var seed = 42;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    for (var i = 0; i < 84; i++) {
      final x = rand() * w;
      final y = h * 0.22 + rand() * h * 0.76;
      final sz = (i % 6 == 0) ? 12.0 : 7.0;
      final col = i % 5 == 0 ? const Color(0xFFFFF6CC) : (i % 2 == 0 ? accent : secondary);
      canvas.drawRect(
        Rect.fromLTWH(x, y, sz, sz),
        Paint()..color = col.withValues(alpha: (0.20 + rand() * 0.50) * s),
      );
    }
  }

  static void _drawFilmStripMotif(Canvas canvas, double w, double h, Color accent, Color secondary, double s) {
    final stripPaint = Paint()..color = const Color(0xFF0A0416).withValues(alpha: 0.52 * s);
    final holePaint = Paint()..color = accent.withValues(alpha: 0.36 * s);
    for (final x in [0.0, w - 42.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 42, h), stripPaint);
      for (var y = 20.0; y < h; y += 44) {
        canvas.drawRect(Rect.fromLTWH(x + 13, y, 16, 22), holePaint);
      }
    }
    canvas.drawRect(Rect.fromLTWH(42, h - 60, w - 84, 36), Paint()..color = const Color(0xFF0B0518).withValues(alpha: 0.62 * s));
    canvas.drawRect(Rect.fromLTWH(w * 0.38, h - 66, 5, 48), Paint()..color = secondary.withValues(alpha: 0.9 * s));
  }

  static void _drawDitherBandsMotif(Canvas canvas, double w, double h, Color accent, Color soft, Color secondary, double s) {
    const cell = 16.0;
    final cols = (w / cell).ceil();
    final rows = (h / cell).ceil();
    final paint = Paint()..color = accent.withValues(alpha: 0.22 * s);
    for (var r = (rows * 0.42).floor(); r < rows; r++) {
      final t = (r - rows * 0.42) / (rows * 0.58);
      for (var c = 0; c < cols; c++) {
        final threshold = (_bayer[r & 3][c & 3] + 0.5) / 16.0;
        if (t * 0.85 > threshold) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), paint);
        }
      }
    }
    final chips = [const Color(0xFF140B2E), const Color(0xFF3A1E6D), accent, secondary, const Color(0xFFFFF1C7)];
    final cw = w / chips.length;
    for (var i = 0; i < chips.length; i++) {
      canvas.drawRect(Rect.fromLTWH(i * cw, h - 22, cw + 1, 22), Paint()..color = chips[i].withValues(alpha: 0.75 * s));
    }
  }

  static void _drawMaterialsBlocksMotif(Canvas canvas, double w, double h, Color accent, Color secondary, double s) {
    const bw = 72.0;
    const bh = 36.0;
    final hi = Paint()..color = Colors.white.withValues(alpha: 0.14 * s);
    final lo = Paint()..color = Colors.black.withValues(alpha: 0.24 * s);
    for (var row = 0; row < (h / bh).ceil(); row++) {
      final y = row * bh;
      final offset = row.isOdd ? bw / 2 : 0.0;
      for (var x = -bw + offset; x < w; x += bw) {
        canvas.drawRect(Rect.fromLTWH(x + 2, y + 2, bw - 4, 2), hi);
        canvas.drawRect(Rect.fromLTWH(x + 2, y + bh - 4, bw - 4, 2), lo);
      }
    }
    final plateY = h - 104;
    canvas.drawRect(Rect.fromLTWH(0, plateY, w, 104), Paint()..color = const Color(0xE00A1620));
    canvas.drawRect(Rect.fromLTWH(0, plateY, w, 4), Paint()..color = accent.withValues(alpha: 0.55 * s));
    for (var x = 32.0; x < w; x += 96) {
      canvas.drawRect(Rect.fromLTWH(x, plateY + 34, 14, 14), Paint()..color = const Color(0x88050A12));
      canvas.drawRect(Rect.fromLTWH(x + 2, plateY + 36, 6, 6), Paint()..color = secondary.withValues(alpha: 0.65 * s));
    }
  }

  static void _drawSpriteGridMotif(Canvas canvas, double w, double h, Color accent, Color secondary, double s) {
    const step = 64.0;
    final paint = Paint()
      ..color = secondary.withValues(alpha: 0.18 * s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var x = 0.0; x < w; x += step) {
      canvas.drawLine(Offset(x, h * 0.45), Offset(x, h), paint);
    }
    for (var y = h * 0.45; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }
    // Highlighted sprite cells
    canvas.drawRect(
      Rect.fromLTWH(step * 1, h - step * 2, step, step),
      Paint()
        ..color = accent.withValues(alpha: 0.6 * s)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  static void _drawEditorialBackdrop(
    Canvas canvas,
    double w,
    double h,
    BackgroundId id,
    Color accent,
    Color soft,
    Color secondary,
    Color bgTop,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final c0 = switch (id) {
      BackgroundId.aurora => Color.lerp(const Color(0xFF060B22), bgTop, 0.5)!,
      BackgroundId.prism => Color.lerp(const Color(0xFF120B2E), bgTop, 0.45)!,
      BackgroundId.spotlight => Color.lerp(const Color(0xFF060814), bgTop, 0.4)!,
      _ => Color.lerp(const Color(0xFF071226), bgTop, 0.45)!,
    };
    final c1 = switch (id) {
      BackgroundId.aurora => Color.lerp(const Color(0xFF102642), soft, 0.35)!,
      BackgroundId.prism => Color.lerp(const Color(0xFF16234D), soft, 0.42)!,
      BackgroundId.spotlight => Color.lerp(const Color(0xFF0D1226), soft, 0.28)!,
      _ => Color.lerp(const Color(0xFF0D2345), soft, 0.35)!,
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(wide ? w : w * 0.4, h), [c0, c1]),
    );

    canvas.save();
    if (wide && mirror) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final focus = wide ? w * 0.7 : w * 0.5;
    final cy = h * (wide ? 0.54 : 0.62);

    switch (id) {
      case BackgroundId.aurora:
        _drawGlow(canvas, w, h, focus - w * 0.22, h * 0.68, w * 0.82, secondary, 0.42);
        _drawGlow(canvas, w, h, focus + w * 0.24, h * 0.46, w * 0.85, accent, 0.36);
        _drawGlow(canvas, w, h, focus, cy, w * 0.58, const Color(0xFF8A55F7), 0.24);
        if (detail > 0.01) {
          for (var i = 0; i < 4; i++) {
            final yOff = i * 48.0;
            final c = i.isEven ? secondary : accent;
            final path = Path()
              ..moveTo(-w * 0.05, h * 0.72 + yOff)
              ..cubicTo(w * 0.22, h * 0.42 + yOff, w * 0.65, h * 0.82 + yOff, w * 1.05, h * 0.34 + yOff);
            canvas.drawPath(
              path,
              Paint()
                ..color = Color.lerp(c, Colors.white, 0.45)!.withValues(alpha: 0.26 * detail)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3 + i * 1.5,
            );
          }
        }
      case BackgroundId.spotlight:
        final floorY = h * (wide ? 0.78 : 0.82);
        final cone = Path()
          ..moveTo(focus - w * 0.16, 0)
          ..lineTo(focus + w * 0.16, 0)
          ..lineTo(focus + w * 0.62, floorY)
          ..lineTo(focus - w * 0.62, floorY)
          ..close();
        canvas.drawPath(
          cone,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(focus, 0),
              Offset(focus, floorY),
              [Color.lerp(accent, Colors.white, 0.5)!.withValues(alpha: 0.16), accent.withValues(alpha: 0)],
            ),
        );
        _drawGlow(canvas, w, h, focus, cy, w * 0.68, accent, 0.34);
        canvas.drawRect(Rect.fromLTWH(0, floorY, w, h - floorY), Paint()..color = const Color(0xDD050712));
        canvas.drawRect(
          Rect.fromLTWH(focus - w * 0.48, floorY - 1, w * 0.96, 3),
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(focus - w * 0.48, floorY),
              Offset(focus + w * 0.48, floorY),
              [accent.withValues(alpha: 0), Color.lerp(accent, Colors.white, 0.45)!.withValues(alpha: 0.55), accent.withValues(alpha: 0)],
              const [0.0, 0.5, 1.0],
            ),
        );
        _drawGlow(canvas, w, h, focus, floorY + h * 0.03, w * 0.44, accent, 0.22);
        if (detail > 0.01) {
          for (var i = 0; i < 3; i++) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(focus, floorY + h * 0.04),
                width: w * (0.48 + i * 0.26),
                height: h * (0.056 + i * 0.036),
              ),
              Paint()
                ..color = accent.withValues(alpha: (0.30 - i * 0.08) * detail)
                ..style = PaintingStyle.stroke
                ..strokeWidth = i == 0 ? 2.5 : 1.5,
            );
          }
        }
      case BackgroundId.prism:
        _drawGlow(canvas, w, h, focus, cy, w * 0.72, accent, 0.28);
        _drawGlow(canvas, w, h, focus - w * 0.25, h * 0.78, w * 0.6, secondary, 0.24);
        final panels = [
          (w * 0.14, h, w, h * 0.14, secondary, 0.18),
          (w * 0.32, h, w, h * 0.34, Color.lerp(soft, accent, 0.45)!, 0.22),
          (w * 0.52, h, w, h * 0.54, accent, 0.18),
        ];
        for (final (x1, y1, x2, y2, col, baseA) in panels) {
          final a = baseA * (0.45 + detail * 0.75);
          final path = Path()
            ..moveTo(x1, y1)
            ..lineTo(x2, y2)
            ..lineTo(x2, h)
            ..lineTo(x1, h)
            ..close();
          canvas.drawPath(path, Paint()..color = col.withValues(alpha: a));
          canvas.drawLine(
            Offset(x1, y1),
            Offset(x2, y2),
            Paint()
              ..color = Color.lerp(col, Colors.white, 0.6)!.withValues(alpha: 0.48 * (0.3 + detail * 0.7))
              ..strokeWidth = 2.5,
          );
        }
      case BackgroundId.blueprint:
        _drawGlow(canvas, w, h, focus, cy, w * 0.72, const Color(0xFF2B7CD3), 0.34);
        _drawGlow(canvas, w, h, focus, cy, w * 0.42, accent, 0.18);
        final gridA = 0.25 + detail * 0.75;
        for (var x = 0.0; x <= w; x += 32) {
          final major = x % 160 == 0;
          canvas.drawLine(
            Offset(x, 0),
            Offset(x, h),
            Paint()
              ..color = (major ? const Color(0xFF8FC8FF) : const Color(0xFF6AA8E8)).withValues(alpha: (major ? 0.18 : 0.065) * gridA)
              ..strokeWidth = major ? 1.5 : 1,
          );
        }
        for (var y = 0.0; y <= h; y += 32) {
          final major = y % 160 == 0;
          canvas.drawLine(
            Offset(0, y),
            Offset(w, y),
            Paint()
              ..color = (major ? const Color(0xFF8FC8FF) : const Color(0xFF6AA8E8)).withValues(alpha: (major ? 0.18 : 0.065) * gridA)
              ..strokeWidth = major ? 1.5 : 1,
          );
        }
        if (detail > 0.01) {
          final markPaint = Paint()
            ..color = accent.withValues(alpha: 0.75 * detail)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5;
          final topMark = wide ? 56.0 : h * 0.28;
          final leftMark = wide ? w * 0.44 : 52.0;
          final corners = [
            (leftMark, topMark, 1.0, 1.0),
            (w - 52.0, topMark, -1.0, 1.0),
            (leftMark, h - 52.0, 1.0, -1.0),
            (w - 52.0, h - 52.0, -1.0, -1.0),
          ];
          for (final (x, y, dx, dy) in corners) {
            final p = Path()
              ..moveTo(x, y + dy * 28)
              ..lineTo(x, y)
              ..lineTo(x + dx * 28, y);
            canvas.drawPath(p, markPaint);
          }
        }
      case BackgroundId.scene:
      case BackgroundId.flat:
      case BackgroundId.retro:
      case BackgroundId.synthgrid:
      case BackgroundId.gallery:
        break;
    }
    canvas.restore();

    _drawCopyVignette(canvas, w, h, wide, mirror, c0, 0.78);
  }

  static void _drawFlat(
    Canvas canvas,
    double w,
    double h,
    Color accent,
    Color soft,
    Color secondary,
    Color bgTop,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final top = Color.lerp(soft, bgTop, 0.52)!;
    final mid = Color.lerp(soft, accent, 0.14)!;
    final bottom = Color.lerp(soft, const Color(0xFF090C1E), 0.38)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(wide ? w : 0, h),
          [top, mid, bottom],
          const [0.0, 0.52, 1.0],
        ),
    );
    final cx = wide ? w * (mirror ? 0.3 : 0.7) : w * 0.5;
    final cy = h * (wide ? 0.54 : 0.62);
    _drawGlow(canvas, w, h, cx, cy, w * 0.64, accent, 0.26);
    _drawGlow(canvas, w, h, cx + (wide ? 0 : w * 0.22), cy + h * 0.12, w * 0.52, secondary, 0.16);

    const cell = 16.0;
    final maxR = math.min(w, h) * 0.52;
    final haloStrength = 0.22 + detail * 0.35;
    for (var y = math.max(0.0, ((cy - maxR) / cell).floor() * cell); y < math.min(h, cy + maxR); y += cell) {
      for (var x = math.max(0.0, ((cx - maxR) / cell).floor() * cell); x < math.min(w, cx + maxR); x += cell) {
        final dist = math.sqrt(math.pow(x + cell / 2 - cx, 2) + math.pow(y + cell / 2 - cy, 2));
        if (dist > maxR) continue;
        final t = 1 - dist / maxR;
        final threshold = (_bayer[(y ~/ cell) & 3][(x ~/ cell) & 3] + 0.5) / 16.0;
        if (t * 0.85 > threshold) {
          canvas.drawRect(
            Rect.fromLTWH(x, y, cell, cell),
            Paint()..color = Color.lerp(accent, Colors.white, t * 0.25)!.withValues(alpha: haloStrength * (0.35 + t * 0.65)),
          );
        }
      }
    }
    _drawCopyVignette(canvas, w, h, wide, mirror, top, 0.65);
  }

  static void _drawRetro(Canvas canvas, double w, double h, Color accent, Color secondary, bool wide, bool mirror, double detail) {
    const cell = 16.0;
    final cols = (w / cell).ceil();
    final rows = (h / cell).ceil();
    final sky = [
      const Color(0xFF0A0622),
      const Color(0xFF150B3A),
      const Color(0xFF25125A),
      const Color(0xFF3E1978),
      Color.lerp(const Color(0xFF64228C), accent, 0.16)!,
      Color.lerp(const Color(0xFF962E8E), accent, 0.26)!,
      Color.lerp(const Color(0xFFD4477B), accent, 0.34)!,
    ];
    final horizon = (rows * (wide ? 0.76 : 0.74)).floor();
    final bandRows = math.max(2, (horizon / sky.length).ceil());

    for (var r = 0; r < horizon; r++) {
      final band = math.min(sky.length - 1, r ~/ bandRows);
      final next = math.min(sky.length - 1, band + 1);
      final frac = (r - band * bandRows) / bandRows;
      for (var c = 0; c < cols; c++) {
        final threshold = (_bayer[r & 3][c & 3] + 0.5) / 16.0;
        final dither = frac > 0.58 && (frac - 0.58) / 0.42 > threshold && next > band;
        canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), Paint()..color = dither ? sky[next] : sky[band]);
      }
    }

    // Sliced glowing retro pixel sun
    final sunX = wide ? w * (mirror ? 0.3 : 0.7) : w * 0.5;
    final sunY = horizon * cell - cell * 2;
    final sunR = (math.min(w, h) * (wide ? 0.26 : 0.28) / cell).round() * cell;
    _drawGlow(canvas, w, h, sunX, sunY, sunR * 2.1, accent, 0.28);
    for (var dy = -sunR; dy <= 0; dy += cell) {
      final rowIdx = ((sunR + dy) / cell).round();
      final progress = (sunR + dy) / sunR;
      if (progress > 0.52 && rowIdx % 3 == 0) continue;
      final span = (math.sqrt(math.max(0, sunR * sunR - dy * dy)) / cell).floor() * cell;
      final sunCol = Color.lerp(const Color(0xFFFFF4B8), Color.lerp(accent, const Color(0xFFFF4D8D), 0.45)!, progress)!;
      canvas.drawRect(Rect.fromLTWH(((sunX - span) / cell).round() * cell, ((sunY + dy) / cell).round() * cell, span * 2, cell), Paint()..color = sunCol);
    }

    // Stars
    var seed = 71;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    final starAlpha = 0.32 + detail * 0.6;
    for (var i = 0; i < 60; i++) {
      final x = (rand() * cols).floor() * cell;
      final y = (rand() * horizon * 0.62).floor() * cell;
      final s = i % 7 == 0 ? cell / 2 : cell / 4;
      canvas.drawRect(
        Rect.fromLTWH(x, y, s, s),
        Paint()..color = (i % 3 != 0 ? const Color(0xFFFFF4C8) : secondary).withValues(alpha: starAlpha * (0.4 + rand() * 0.6)),
      );
    }

    // Two parallax mountain silhouettes
    final farPaint = Paint()..color = Color.lerp(const Color(0xFF1A0B3B), secondary, 0.14)!;
    final nearPaint = Paint()..color = const Color(0xFF0A061C);
    final rimPaint = Paint()..color = Color.lerp(accent, Colors.white, 0.25)!.withValues(alpha: 0.85 * (0.4 + detail * 0.6));
    for (var c = 0; c < cols; c++) {
      final topFar = horizon - (4 + 3.2 * math.sin(c * 0.14 + 0.8) + 1.8 * math.cos(c * 0.31)).round();
      canvas.drawRect(Rect.fromLTWH(c * cell, topFar * cell, cell, (rows - topFar) * cell), farPaint);
      final topNear = horizon - (2 + 2.2 * math.sin(c * 0.22 + 2.1) + 1.3 * math.sin(c * 0.51)).round() + 2;
      canvas.drawRect(Rect.fromLTWH(c * cell, topNear * cell, cell, (rows - topNear) * cell), nearPaint);
      canvas.drawRect(Rect.fromLTWH(c * cell, topNear * cell, cell, cell / 3), rimPaint);
    }
    _drawCopyVignette(canvas, w, h, wide, mirror, const Color(0xFF0A0622), 0.68);
  }

  static void _drawSynthGrid(
    Canvas canvas,
    double w,
    double h,
    Color accent,
    Color secondary,
    Color bgTop,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final horizonY = h * (wide ? 0.66 : 0.68);
    final cx = wide ? w * (mirror ? 0.3 : 0.7) : w * 0.5;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, horizonY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, horizonY),
          [
            Color.lerp(const Color(0xFF070718), bgTop, 0.55)!,
            Color.lerp(const Color(0xFF120D2E), bgTop, 0.35)!,
            Color.lerp(const Color(0xFF23124A), accent, 0.16)!,
          ],
          const [0.0, 0.65, 1.0],
        ),
    );
    _drawGlow(canvas, w, h, cx, horizonY, w * 0.65, accent, 0.36);
    _drawGlow(canvas, w, h, cx, horizonY - h * 0.08, w * 0.45, secondary, 0.24);

    if (detail > 0.05) {
      final orbR = math.min(w, h) * 0.22;
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, w, horizonY));
      canvas.drawCircle(
        Offset(cx, horizonY + orbR * 0.08),
        orbR,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(cx, horizonY - orbR),
            Offset(cx, horizonY),
            [accent.withValues(alpha: 0.55 * detail), secondary.withValues(alpha: 0.25 * detail)],
          ),
      );
      final slicePaint = Paint()..color = Color.lerp(const Color(0xFF120D2E), bgTop, 0.4)!;
      for (var i = 1; i <= 4; i++) {
        canvas.drawRect(Rect.fromLTWH(cx - orbR, horizonY - i * (orbR * 0.14), orbR * 2, 2 + i * 1.4), slicePaint);
      }
      canvas.restore();
    }

    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, w, h - horizonY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(0, h),
          const [Color(0xFF120C2B), Color(0xFF060512)],
        ),
    );

    final gridAlpha = 0.22 + detail * 0.58;
    final floorH = h - horizonY;
    for (var i = 1; i <= 11; i++) {
      final t = math.pow(i / 11.0, 1.85).toDouble();
      final y = horizonY + t * floorH;
      canvas.drawLine(
        Offset(0, y),
        Offset(w, y),
        Paint()
          ..color = Color.lerp(secondary, accent, t * 0.4)!.withValues(alpha: (0.18 + t * 0.48) * gridAlpha)
          ..strokeWidth = 1.6,
      );
    }
    for (var i = -14; i <= 14; i++) {
      canvas.drawLine(
        Offset(cx + i * w * 0.055, horizonY),
        Offset(cx + i * w * 0.24, h),
        Paint()
          ..color = (i == 0 ? accent : secondary).withValues(alpha: (i == 0 ? 0.55 : 0.32) * gridAlpha)
          ..strokeWidth = 1.6,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY - 1.5, w, 3),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(w, horizonY),
          [secondary.withValues(alpha: 0.1), Color.lerp(accent, Colors.white, 0.45)!.withValues(alpha: 0.9), secondary.withValues(alpha: 0.1)],
          const [0.0, 0.5, 1.0],
        ),
    );
    _drawCopyVignette(canvas, w, h, wide, mirror, const Color(0xFF070718), 0.72);
  }

  static void _drawGallery(
    Canvas canvas,
    double w,
    double h,
    Color accent,
    Color soft,
    Color secondary,
    Color bgTop,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final top = Color.lerp(const Color(0xFF070A1C), bgTop, 0.55)!;
    final bot = Color.lerp(const Color(0xFF101736), soft, 0.38)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(wide ? w : w * 0.35, h),
          [top, Color.lerp(top, bot, 0.55)!, bot],
          const [0.0, 0.55, 1.0],
        ),
    );
    final cx = wide ? w * (mirror ? 0.3 : 0.7) : w * 0.5;
    final cy = h * (wide ? 0.54 : 0.62);
    const tile = 78.0;
    const gap = 14.0;
    const step = tile + gap;
    final cols = (w / step).ceil() + 1;
    final rows = (h / step).ceil() + 1;
    final startX = (w - (cols * step - gap)) / 2;
    final startY = (h - (rows * step - gap)) / 2;
    var seed = 512;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    final alphaBase = 0.20 + detail * 0.34;
    final maxDist = math.sqrt(math.pow(w * 0.65, 2) + math.pow(h * 0.55, 2));
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final x = startX + col * step;
        final y = startY + row * step;
        final pick = (row * 5 + col * 3 + (rand() * 4).floor()) % _spriteGlyphs.length;
        final dist = math.sqrt(math.pow(x + tile / 2 - cx, 2) + math.pow(y + tile / 2 - cy, 2));
        final nearCenter = math.max(0.0, 1.0 - dist / maxDist);
        final isLit = rand() > (0.82 - nearCenter * 0.24);
        final tileColor = isLit ? (rand() > 0.45 ? accent : secondary) : const Color(0xFF9BB0E6);
        final rect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, tile, tile), const Radius.circular(11));
        canvas.drawRRect(
          rect,
          Paint()..color = (isLit ? tileColor : const Color(0xFF162044)).withValues(alpha: (isLit ? 0.14 : 0.24) * (0.35 + detail * 0.65)),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..color = (isLit ? tileColor : const Color(0xFF8CA4DE)).withValues(alpha: (isLit ? 0.44 : 0.10) * (0.35 + detail * 0.65))
            ..style = PaintingStyle.stroke
            ..strokeWidth = isLit ? 1.8 : 1.0,
        );
        const u = 6.0;
        final gx = (x + (tile - u * 8) / 2).roundToDouble();
        final gy = (y + (tile - u * 8) / 2).roundToDouble();
        final glyph = _spriteGlyphs[pick];
        final glyphAlpha = isLit ? math.min(0.92, alphaBase * 1.65) : alphaBase * (0.48 + nearCenter * 0.32);
        for (var gyi = 0; gyi < 8; gyi++) {
          for (var gxi = 0; gxi < 8; gxi++) {
            final c = glyph[gyi][gxi];
            if (c == '.') continue;
            final fill = c == 'o' ? Colors.white : (c == 'a' ? (isLit ? secondary : accent) : tileColor);
            canvas.drawRect(
              Rect.fromLTWH(gx + gxi * u, gy + gyi * u, u, u),
              Paint()..color = fill.withValues(alpha: glyphAlpha),
            );
          }
        }
      }
    }
    _drawGlow(canvas, w, h, cx, cy, w * 0.64, accent, 0.30);
    _drawGlow(canvas, w, h, cx + (wide ? 0 : w * 0.18), cy + h * 0.12, w * 0.48, secondary, 0.16);
    _drawCopyVignette(canvas, w, h, wide, mirror, top, 0.88);
  }

  static void _drawPixelGridOverlay(Canvas canvas, double w, double h, double alpha) {
    const step = 32.0;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= w; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), paint);
    }
    for (var y = 0.0; y <= h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }
  }

  static void _drawCopyVignette(Canvas canvas, double w, double h, bool wide, bool mirror, Color tint, double strength) {
    final shader = wide
        ? ui.Gradient.linear(
            Offset(mirror ? w : 0, 0),
            Offset(mirror ? w * 0.40 : w * 0.60, 0),
            [
              tint.withValues(alpha: strength),
              tint.withValues(alpha: strength * 0.48),
              tint.withValues(alpha: 0),
            ],
            const [0.0, 0.55, 1.0],
          )
        : ui.Gradient.linear(
            Offset.zero,
            Offset(0, h * 0.44),
            [
              tint.withValues(alpha: strength),
              tint.withValues(alpha: strength * 0.48),
              tint.withValues(alpha: 0),
            ],
            const [0.0, 0.55, 1.0],
          );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..shader = shader);
  }
}
