import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';

/// The pixel mark and wordmark.
class HomeBrand extends StatelessWidget {
  const HomeBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(size: const Size.square(20), painter: _MarkPainter(pv.primary)),
        const SizedBox(width: 10),
        Text('picell', style: pv.pixelAccent(size: 20)),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 3;
    final solid = Paint()..color = color;
    final soft = Paint()..color = color.withValues(alpha: 0.55);
    void square(int x, int y, Paint paint) => canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
    square(1, 0, solid);
    square(1, 1, solid);
    square(0, 1, soft);
    square(2, 1, soft);
    square(1, 2, soft);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}
