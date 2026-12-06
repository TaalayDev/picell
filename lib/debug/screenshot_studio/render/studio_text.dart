import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum TextBoxRole { headline, subtitle, badge }

class TextBoxReport {
  const TextBoxReport({
    required this.role,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.fontSize,
    required this.color,
    this.overflowed = false,
  });

  final TextBoxRole role;
  final double x;
  final double y;
  final double w;
  final double h;
  final double fontSize;
  final Color color;
  final bool overflowed;
}

class ShotReport {
  ShotReport();
  final List<TextBoxReport> text = [];
}

class AccentSegment {
  const AccentSegment(this.text, this.accent);
  final String text;
  final bool accent;
}

bool hasUnbalancedMarkup(String text) {
  var count = 0;
  for (var i = 0; i < text.length; i++) {
    if (text.codeUnitAt(i) == 42) count++;
  }
  return count.isOdd;
}

String stripMarkup(String text) => text.replaceAll('*', '');

/// Parses `*accented*` spans. If there are no asterisks, the last non-empty line
/// becomes the accent span (matching studio/markup.ts).
List<List<AccentSegment>> parseHeadlineLines(String raw) {
  final hasStars = raw.contains('*');
  final lines = raw.split('\n');
  if (!hasStars) {
    var lastNonEmpty = -1;
    for (var i = lines.length - 1; i >= 0; i--) {
      if (lines[i].trim().isNotEmpty) {
        lastNonEmpty = i;
        break;
      }
    }
    return [
      for (var i = 0; i < lines.length; i++) [AccentSegment(lines[i], i == lastNonEmpty && lines.length > 1)],
    ];
  }

  var accented = false;
  final result = <List<AccentSegment>>[];
  for (final line in lines) {
    final segs = <AccentSegment>[];
    final buf = StringBuffer();
    for (var i = 0; i < line.length; i++) {
      if (line[i] == '*') {
        if (buf.isNotEmpty) {
          segs.add(AccentSegment(buf.toString(), accented));
          buf.clear();
        }
        accented = !accented;
      } else {
        buf.write(line[i]);
      }
    }
    if (buf.isNotEmpty) {
      segs.add(AccentSegment(buf.toString(), accented));
    }
    result.add(segs);
  }
  return result;
}

/// Draws auto-fitted headline text with `*accent*` markup and returns its report.
TextBoxReport drawFittedHeadline({
  required Canvas canvas,
  required String text,
  required Rect bounds,
  required Color baseColor,
  required Color accentColor,
  required TextAlign align,
  required bool rtl,
  double maxFontSize = 94,
  double minFontSize = 28,
}) {
  if (text.trim().isEmpty) {
    return TextBoxReport(
      role: TextBoxRole.headline,
      x: bounds.left,
      y: bounds.top,
      w: 0,
      h: 0,
      fontSize: maxFontSize,
      color: baseColor,
    );
  }

  final parsedLines = parseHeadlineLines(text);
  double fontSize = maxFontSize;
  late TextPainter painter;
  var overflowed = false;

  while (fontSize >= minFontSize) {
    final spans = <InlineSpan>[];
    for (var l = 0; l < parsedLines.length; l++) {
      if (l > 0) spans.add(const TextSpan(text: '\n'));
      for (final seg in parsedLines[l]) {
        spans.add(
          TextSpan(
            text: seg.text,
            style: TextStyle(
              color: seg.accent ? accentColor : baseColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              height: 1.08,
              letterSpacing: -0.6,
            ),
          ),
        );
      }
    }
    painter = TextPainter(
      text: TextSpan(children: spans),
      textAlign: align,
      textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
    )..layout(maxWidth: bounds.width);

    if (painter.height <= bounds.height && painter.width <= bounds.width + 1) {
      break;
    }
    fontSize -= 3;
  }

  if (painter.height > bounds.height) {
    overflowed = true;
  }

  final dx = switch (align) {
    TextAlign.center => bounds.left + (bounds.width - painter.width) / 2,
    TextAlign.right || TextAlign.end => bounds.right - painter.width,
    _ => bounds.left,
  };
  final dy = bounds.top;

  // Subtle dark shadow for crisp legibility over rich pixel art.
  canvas.save();
  painter.paint(canvas, Offset(dx, dy));
  canvas.restore();

  return TextBoxReport(
    role: TextBoxRole.headline,
    x: dx,
    y: dy,
    w: painter.width,
    h: painter.height,
    fontSize: fontSize,
    color: baseColor,
    overflowed: overflowed,
  );
}

/// Draws an optional supporting subtitle below the headline.
TextBoxReport drawFittedSubtitle({
  required Canvas canvas,
  required String text,
  required Rect bounds,
  required Color color,
  required TextAlign align,
  required bool rtl,
  double maxFontSize = 36,
  double minFontSize = 18,
}) {
  if (text.trim().isEmpty || bounds.height <= 4) {
    return TextBoxReport(
      role: TextBoxRole.subtitle,
      x: bounds.left,
      y: bounds.top,
      w: 0,
      h: 0,
      fontSize: maxFontSize,
      color: color,
    );
  }

  double fontSize = maxFontSize;
  late TextPainter painter;
  var overflowed = false;

  while (fontSize >= minFontSize) {
    painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          height: 1.32,
        ),
      ),
      textAlign: align,
      textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
    )..layout(maxWidth: bounds.width);

    if (painter.height <= bounds.height) break;
    fontSize -= 2;
  }

  if (painter.height > bounds.height) {
    overflowed = true;
  }

  final dx = switch (align) {
    TextAlign.center => bounds.left + (bounds.width - painter.width) / 2,
    TextAlign.right || TextAlign.end => bounds.right - painter.width,
    _ => bounds.left,
  };
  painter.paint(canvas, Offset(dx, bounds.top));

  return TextBoxReport(
    role: TextBoxRole.subtitle,
    x: dx,
    y: bounds.top,
    w: painter.width,
    h: painter.height,
    fontSize: fontSize,
    color: color,
    overflowed: overflowed,
  );
}

/// Draws an optional pixel-art sticker badge.
TextBoxReport drawPixelBadge({
  required Canvas canvas,
  required String badge,
  required Offset anchor,
  required Color accentColor,
  required bool rtl,
}) {
  final trimmed = badge.trim();
  if (trimmed.isEmpty) {
    return TextBoxReport(
      role: TextBoxRole.badge,
      x: anchor.dx,
      y: anchor.dy,
      w: 0,
      h: 0,
      fontSize: 28,
      color: accentColor,
    );
  }

  final darkText = accentColor.computeLuminance() > 0.45 ? const Color(0xFF0B1024) : Colors.white;
  final painter = TextPainter(
    text: TextSpan(
      text: trimmed.toUpperCase(),
      style: TextStyle(
        color: darkText,
        fontSize: 26,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.8,
      ),
    ),
    textDirection: rtl ? ui.TextDirection.rtl : ui.TextDirection.ltr,
  )..layout(maxWidth: 340);

  const padX = 22.0;
  const padY = 12.0;
  final rect = RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: anchor,
      width: painter.width + padX * 2,
      height: painter.height + padY * 2,
    ),
    const Radius.circular(14),
  );

  canvas.save();
  canvas.translate(anchor.dx, anchor.dy);
  canvas.rotate(rtl ? 0.06 : -0.06);
  canvas.translate(-anchor.dx, -anchor.dy);

  // Hard pixel-style offset shadow
  canvas.drawRRect(
    rect.shift(const Offset(5, 6)),
    Paint()..color = const Color(0x99050816),
  );
  canvas.drawRRect(rect, Paint()..color = accentColor);
  canvas.drawRRect(
    rect,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3,
  );
  painter.paint(
    canvas,
    Offset(anchor.dx - painter.width / 2, anchor.dy - painter.height / 2),
  );
  canvas.restore();

  return TextBoxReport(
    role: TextBoxRole.badge,
    x: rect.left,
    y: rect.top,
    w: rect.width,
    h: rect.height,
    fontSize: 26,
    color: darkText,
  );
}
