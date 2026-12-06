import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/studio_models.dart';

/// Draws all 7 studio backgrounds (`scene`, `aurora`, `spotlight`, `prism`,
/// `flat`, `retro`, `blueprint`) plus `minimal` pixel-grid overlay.
class StudioBackdrops {
  static void draw({
    required Canvas canvas,
    required double w,
    required double h,
    required StudioSceneId scene,
    required Color accent,
    required Color soft,
    required StudioTheme theme,
    required bool wide,
    required bool mirror,
    required double detail,
    required BackgroundId background,
  }) {
    if (background == BackgroundId.scene) {
      _drawScenePixelWorld(
        canvas: canvas,
        w: w,
        h: h,
        scene: scene,
        accent: accent,
        soft: soft,
        theme: theme,
        wide: wide,
        mirror: mirror,
        detail: detail,
      );
      return;
    }

    switch (background) {
      case BackgroundId.flat:
        _drawFlat(canvas, w, h, accent, soft, wide, mirror, detail);
      case BackgroundId.retro:
        _drawRetro(canvas, w, h, accent, wide, detail);
      case BackgroundId.aurora:
      case BackgroundId.spotlight:
      case BackgroundId.prism:
      case BackgroundId.blueprint:
        _drawEditorialBackdrop(canvas, w, h, background, accent, wide, mirror, detail);
      case BackgroundId.scene:
        break;
    }

    if (theme == StudioTheme.minimal) {
      _drawPixelGridOverlay(canvas, w, h, 0.08 + detail * 0.1);
    }
  }

  static void _drawScenePixelWorld({
    required Canvas canvas,
    required double w,
    required double h,
    required StudioSceneId scene,
    required Color accent,
    required Color soft,
    required StudioTheme theme,
    required bool wide,
    required bool mirror,
    required double detail,
  }) {
    final top = Color.lerp(soft, const Color(0xFF070B1E), 0.55)!;
    final bottom = Color.lerp(soft, const Color(0xFF151C3D), 0.25)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          [top, bottom],
        ),
    );

    final strength = (theme == StudioTheme.minimal ? 0.32 : 1.0) * detail;
    if (strength > 0.01) {
      canvas.save();
      if (wide && mirror) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }

      // Feature-specific pixel motif
      switch (scene) {
        case StudioSceneId.drawing:
          _drawRidgesMotif(canvas, w, h, accent, soft, strength);
        case StudioSceneId.rig:
          _drawSkeletonMotif(canvas, w, h, accent, strength);
        case StudioSceneId.effects:
          _drawEmbersMotif(canvas, w, h, accent, strength);
        case StudioSceneId.animation:
          _drawFilmStripMotif(canvas, w, h, accent, strength);
        case StudioSceneId.filters:
          _drawDitherBandsMotif(canvas, w, h, accent, soft, strength);
        case StudioSceneId.materials:
          _drawMaterialsBlocksMotif(canvas, w, h, accent, strength);
        case StudioSceneId.export:
          _drawSpriteGridMotif(canvas, w, h, accent, strength);
      }
      canvas.restore();
    }

    if (theme == StudioTheme.minimal) {
      _drawPixelGridOverlay(canvas, w, h, 0.12);
    }

    // Calm dark gradient behind the headline area for readability.
    _drawCopyShade(canvas, w, h, wide, mirror);
  }

  static void _drawRidgesMotif(Canvas canvas, double w, double h, Color accent, Color soft, double s) {
    const cell = 20.0;
    final cols = (w / cell).ceil();
    for (var layer = 0; layer < 3; layer++) {
      final baseY = h * (0.66 + layer * 0.1);
      final color = Color.lerp(soft, accent, 0.14 + layer * 0.12)!.withValues(alpha: (0.28 + layer * 0.16) * s);
      final paint = Paint()..color = color;
      for (var c = 0; c < cols; c++) {
        final wave = math.sin(c * (0.16 + layer * 0.05) + layer * 1.7) * (34 - layer * 8) +
            math.cos(c * 0.39 + layer) * 14;
        final topY = ((baseY + wave) / cell).round() * cell;
        canvas.drawRect(Rect.fromLTWH(c * cell, topY, cell, h - topY), paint);
      }
    }
  }

  static void _drawSkeletonMotif(Canvas canvas, double w, double h, Color accent, double s) {
    final bonePaint = Paint()
      ..color = accent.withValues(alpha: 0.22 * s)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.square;
    final jointPaint = Paint()..color = accent.withValues(alpha: 0.45 * s);
    final ringPaint = Paint()
      ..color = accent.withValues(alpha: 0.3 * s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    final pts = [
      Offset(w * 0.16, h * 0.56),
      Offset(w * 0.24, h * 0.68),
      Offset(w * 0.18, h * 0.82),
      Offset(w * 0.84, h * 0.52),
      Offset(w * 0.78, h * 0.67),
      Offset(w * 0.88, h * 0.78),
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

  static void _drawEmbersMotif(Canvas canvas, double w, double h, Color accent, double s) {
    var seed = 42;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    for (var i = 0; i < 64; i++) {
      final x = rand() * w;
      final y = h * 0.22 + rand() * h * 0.76;
      final sz = (i % 4 == 0) ? 14.0 : 8.0;
      final col = i % 3 == 0 ? accent : const Color(0xFFFF7A59);
      canvas.drawRect(
        Rect.fromLTWH(x, y, sz, sz),
        Paint()..color = col.withValues(alpha: (0.18 + rand() * 0.42) * s),
      );
    }
  }

  static void _drawFilmStripMotif(Canvas canvas, double w, double h, Color accent, double s) {
    final stripPaint = Paint()..color = accent.withValues(alpha: 0.16 * s);
    final holePaint = Paint()..color = const Color(0xFF0A0D20).withValues(alpha: 0.45 * s);
    for (final x in [28.0, w - 76.0]) {
      canvas.drawRect(Rect.fromLTWH(x, h * 0.26, 48, h * 0.7), stripPaint);
      for (var y = h * 0.28; y < h * 0.94; y += 44) {
        canvas.drawRect(Rect.fromLTWH(x + 12, y, 24, 22), holePaint);
      }
    }
  }

  static void _drawDitherBandsMotif(Canvas canvas, double w, double h, Color accent, Color soft, double s) {
    const cell = 18.0;
    final cols = (w / cell).ceil();
    final rows = (h / cell).ceil();
    final paint = Paint()..color = accent.withValues(alpha: 0.16 * s);
    for (var r = (rows * 0.45).floor(); r < rows; r++) {
      final t = (r - rows * 0.45) / (rows * 0.55);
      for (var c = 0; c < cols; c++) {
        if (((c + r) % 2 == 0 && t > 0.35) || ((c * 3 + r) % 4 == 0 && t > 0.15)) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), paint);
        }
      }
    }
  }

  static void _drawMaterialsBlocksMotif(Canvas canvas, double w, double h, Color accent, double s) {
    const bw = 64.0;
    const bh = 32.0;
    final stroke = Paint()
      ..color = accent.withValues(alpha: 0.18 * s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var row = 0; row < 12; row++) {
      final y = h * 0.55 + row * bh;
      final offset = row.isOdd ? bw / 2 : 0.0;
      for (var x = -bw + offset; x < w; x += bw) {
        canvas.drawRect(Rect.fromLTWH(x, y, bw, bh), stroke);
      }
    }
  }

  static void _drawSpriteGridMotif(Canvas canvas, double w, double h, Color accent, double s) {
    const step = 48.0;
    final paint = Paint()
      ..color = accent.withValues(alpha: 0.15 * s)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var x = 0.0; x < w; x += step) {
      canvas.drawLine(Offset(x, h * 0.35), Offset(x, h), paint);
    }
    for (var y = h * 0.35; y < h; y += step) {
      canvas.drawLine(Offset(0, y), Offset(w, y), paint);
    }
  }

  static void _drawEditorialBackdrop(
    Canvas canvas,
    double w,
    double h,
    BackgroundId id,
    Color accent,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final c0 = switch (id) {
      BackgroundId.aurora => const Color(0xFF080F2B),
      BackgroundId.prism => const Color(0xFF211542),
      _ => const Color(0xFF090F20),
    };
    final c1 = switch (id) {
      BackgroundId.aurora => const Color(0xFF15384A),
      BackgroundId.prism => const Color(0xFF172E51),
      _ => const Color(0xFF161D34),
    };
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(w, h), [c0, c1]),
    );

    canvas.save();
    if (wide && mirror) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final focus = wide ? w * 0.7 : w * 0.5;
    final cy = h * (wide ? 0.55 : 0.64);

    void drawGlow(double x, double y, double radius, Color color, double opacity) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(x, y),
            radius,
            [color.withValues(alpha: opacity), color.withValues(alpha: 0)],
          ),
      );
    }

    switch (id) {
      case BackgroundId.aurora:
        drawGlow(focus - w * 0.25, h * 0.66, w * 0.8, const Color(0xFF27DDC2), 0.44);
        drawGlow(focus + w * 0.25, h * 0.48, w * 0.85, const Color(0xFF8A55F7), 0.55);
        for (var i = 0; i < 7; i++) {
          final path = Path()
            ..moveTo(w * 0.12 + i * 24, h)
            ..cubicTo(-w * 0.25 + i * 24, h * 0.5, w * 1.1, h * 0.8, w * 0.86 + i * 24, h * 0.24);
          canvas.drawPath(
            path,
            Paint()
              ..color = (i.isOdd ? const Color(0xFF8FFFF1) : const Color(0xFFBCA3FF)).withValues(alpha: detail * 0.22)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 + i * 2.0,
          );
        }
      case BackgroundId.spotlight:
        drawGlow(focus, cy, w * 0.66, accent, 0.25);
        const alphas = [0.16, 0.10, 0.05];
        for (var i = 0; i < 3; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(focus, h * 0.88),
              width: w * (0.56 + i * 0.24),
              height: h * (0.08 + i * 0.04),
            ),
            Paint()
              ..color = accent.withValues(alpha: alphas[i] * detail)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
      case BackgroundId.prism:
        final cols = [const Color(0xFF4541A5), const Color(0xFF227B9A), accent];
        for (var i = 0; i < 3; i++) {
          final alpha = (0.12 + detail * 0.24) / (i + 1);
          final path = Path()
            ..moveTo(w, h * (0.22 + i * 0.18))
            ..lineTo(w, h)
            ..lineTo(w * (0.08 + i * 0.19), h)
            ..close();
          canvas.drawPath(path, Paint()..color = cols[i].withValues(alpha: alpha));
          canvas.drawPath(
            path,
            Paint()
              ..color = const Color(0xFFC8D8FF).withValues(alpha: alpha)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
        drawGlow(focus, cy, w * 0.65, accent, 0.10);
      case BackgroundId.blueprint:
        drawGlow(focus, cy, w * 0.75, const Color(0xFF2568AD), 0.30);
        for (var x = 0.0; x <= w; x += 40) {
          canvas.drawLine(
            Offset(x, 0),
            Offset(x, h),
            Paint()
              ..color = const Color(0xFF91BDEA).withValues(alpha: (x % 200 == 0 ? 0.14 : 0.05) * detail)
              ..strokeWidth = 1,
          );
        }
        for (var y = 0.0; y <= h; y += 40) {
          canvas.drawLine(
            Offset(0, y),
            Offset(w, y),
            Paint()
              ..color = const Color(0xFF91BDEA).withValues(alpha: (y % 200 == 0 ? 0.14 : 0.05) * detail)
              ..strokeWidth = 1,
          );
        }
        final markPaint = Paint()
          ..color = accent.withValues(alpha: 0.55 * detail)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        final corners = [
          (60.0, h * 0.3, 1.0, 1.0),
          (w - 60.0, h * 0.3, -1.0, 1.0),
          (60.0, h - 60.0, 1.0, -1.0),
          (w - 60.0, h - 60.0, -1.0, -1.0),
        ];
        for (final (x, y, dx, dy) in corners) {
          final p = Path()
            ..moveTo(x, y + dy * 24)
            ..lineTo(x, y)
            ..lineTo(x + dx * 24, y);
          canvas.drawPath(p, markPaint);
        }
      case BackgroundId.scene:
      case BackgroundId.flat:
      case BackgroundId.retro:
        break;
    }
    canvas.restore();

    _drawCopyShade(canvas, w, h, wide, mirror);
  }

  static void _drawFlat(
    Canvas canvas,
    double w,
    double h,
    Color accent,
    Color soft,
    bool wide,
    bool mirror,
    double detail,
  ) {
    final top = Color.lerp(soft, Colors.white, 0.18)!;
    final bottom = Color.lerp(soft, const Color(0xFF0B0F26), 0.25)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), [top, bottom]),
    );
    const step = 32.0;
    final cx = wide ? w * (mirror ? 0.3 : 0.7) : w * 0.5;
    final cy = h * (wide ? 0.55 : 0.62);
    final mixed = Color.lerp(soft, accent, 0.55)!;
    for (var band = 7; band >= 0; band--) {
      final radius = 160.0 + band * 70.0;
      final alpha = (band.isOdd ? 0.08 : 0.14) * (0.4 + detail * 0.6);
      final paint = Paint()..color = mixed.withValues(alpha: alpha);
      for (var y = -radius; y <= radius; y += step) {
        final span = (math.sqrt(math.max(0, radius * radius - y * y)) / step).floor() * step;
        canvas.drawRect(Rect.fromLTWH(cx - span, cy + y, span * 2, step), paint);
      }
    }
  }

  static void _drawRetro(Canvas canvas, double w, double h, Color accent, bool wide, double detail) {
    const cell = 16.0;
    final cols = (w / cell).ceil();
    final rows = (h / cell).ceil();
    final baseSky = [
      const Color(0xFF150C38),
      const Color(0xFF241255),
      const Color(0xFF3A1A6E),
      const Color(0xFF58247F),
      const Color(0xFF7B3088),
    ];
    final sky = [for (var i = 0; i < baseSky.length; i++) Color.lerp(baseSky[i], accent, i * 0.07)!];
    final horizon = (rows * (wide ? 0.8 : 0.78)).floor();
    final bandRows = (horizon / (sky.length + 1)).ceil().clamp(1, rows);

    for (var r = 0; r < horizon; r++) {
      final band = math.min(sky.length - 1, r ~/ bandRows);
      final next = math.min(sky.length, band + 1);
      final into = r - band * bandRows;
      for (var c = 0; c < cols; c++) {
        final dither = into >= bandRows - 2 && (c + r) % 2 == (into % 2) && next < sky.length;
        canvas.drawRect(
          Rect.fromLTWH(c * cell, r * cell, cell, cell),
          Paint()..color = dither ? sky[next] : sky[band],
        );
      }
    }
    canvas.drawRect(
      Rect.fromLTWH(0, horizon * cell, w, (rows - horizon) * cell),
      Paint()..color = Color.lerp(const Color(0xFF7B3088), accent, 0.55)!,
    );

    var seed = 7;
    double rand() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    final starAlpha = 0.35 + detail * 0.6;
    for (var i = 0; i < 70; i++) {
      final x = (rand() * cols).floor() * cell;
      final y = (rand() * horizon * 0.8).floor() * cell;
      final s = i % 5 == 0 ? cell : cell / 2;
      final p = Paint()..color = (i % 3 != 0 ? const Color(0xFFFFF4C8) : const Color(0xFF9FE8FF)).withValues(alpha: starAlpha);
      canvas.drawRect(Rect.fromLTWH(x, y, s, s), p);
    }

    final hillPaint = Paint()..color = const Color(0xFF0D0724);
    final rimPaint = Paint()..color = Color.lerp(accent, Colors.white, 0.15)!;
    for (var c = 0; c < cols; c++) {
      final hill = (3 + 2.2 * math.sin(c * 0.21) + 1.4 * math.sin(c * 0.53 + 1)).round();
      final top = rows - hill - 2;
      canvas.drawRect(Rect.fromLTWH(c * cell, top * cell, cell, (rows - top) * cell), hillPaint);
      canvas.drawRect(Rect.fromLTWH(c * cell, top * cell, cell, cell / 2), rimPaint);
    }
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

  static void _drawCopyShade(Canvas canvas, double w, double h, bool wide, bool mirror) {
    final shader = wide
        ? ui.Gradient.linear(
            Offset(mirror ? w : 0, 0),
            Offset(mirror ? w * 0.35 : w * 0.65, 0),
            [
              const Color(0xEB070B1D),
              const Color(0x99070B1D),
              const Color(0x00070B1D),
            ],
            [0.0, 0.6, 1.0],
          )
        : ui.Gradient.linear(
            Offset.zero,
            Offset(0, h * 0.48),
            [
              const Color(0xEB070B1D),
              const Color(0x99070B1D),
              const Color(0x00070B1D),
            ],
            [0.0, 0.6, 1.0],
          );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..shader = shader);
  }
}
