import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';
import 'home_presets.dart';

/// Wide layout: presets and a drop target in one row.
class HomeQuickCreate extends StatelessWidget {
  const HomeQuickCreate({
    super.key,
    required this.onPick,
    required this.onImport,
    required this.maxCanvasSize,
    this.lastSize,
  });

  final ValueChanged<HomePreset> onPick;
  final VoidCallback onImport;
  final int maxCanvasSize;
  final int? lastSize;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);

    final tiles = [
      for (final preset in HomePreset.all)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 10),
            child: HomePresetTile(
              key: ValueKey('home-preset-${preset.size ?? 'tileset'}'),
              preset: preset,
              height: 64,
              highlighted: preset.size != null && preset.size == lastSize,
              locked: preset.lockedAt(maxCanvasSize),
              onTap: () => onPick(preset),
            ),
          ),
        ),
    ];

    // Clicking imports; dropping is handled by the window-wide drop target.
    final drop = InkWell(
      key: const ValueKey('home-drop-zone'),
      onTap: onImport,
      borderRadius: BorderRadius.circular(PvRadius.thumb),
      child: CustomPaint(
        painter: _DashedBorder(pv.textSecondary.withValues(alpha: 0.5)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PvSpace.md, vertical: PvSpace.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.file_upload_outlined, size: 18, color: pv.textSecondary),
                const SizedBox(width: PvSpace.sm),
                Flexible(
                  child: Text(
                    strings.homeDropFiles,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: pv.body(size: 13, color: pv.textSecondary, weight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(strings.homeQuickCreate, style: pv.pixelAccent(color: pv.textSecondary)),
        const SizedBox(height: PvSpace.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 760) {
              return Row(
                  children: [...tiles.map((t) => Expanded(flex: 2, child: t.child)), Expanded(flex: 3, child: drop)]);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [Row(children: tiles), const SizedBox(height: 10), drop],
            );
          },
        ),
      ],
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(PvRadius.thumb)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 10) {
        canvas.drawPath(metric.extractPath(start, start + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
