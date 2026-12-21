import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';
import 'home_presets.dart';

/// The Studio before there is any project: pick a size, import, or look at
/// the rig example.
class HomeFirstRun extends StatelessWidget {
  const HomeFirstRun({
    super.key,
    required this.onPick,
    required this.onImport,
    required this.onOpenBoneRigExample,
    required this.maxCanvasSize,
    this.lastSize,
  });

  final ValueChanged<HomePreset> onPick;
  final VoidCallback onImport;
  final VoidCallback onOpenBoneRigExample;
  final int maxCanvasSize;
  final int? lastSize;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: PvSpace.lg),
            if (context.atelier)
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Atelier.sprite('mechanical_cat', 72), Atelier.sprite('clockwork_owl', 96)])
            else
              const ExcludeSemantics(child: _Sprites()),
            const SizedBox(height: PvSpace.xl),
            Text(
              strings.homeFirstTitle,
              textAlign: TextAlign.center,
              style: pv.body(size: 24, weight: FontWeight.w600),
            ),
            const SizedBox(height: PvSpace.sm),
            Text(
              strings.homeFirstBody,
              textAlign: TextAlign.center,
              style: pv.body(size: 15, color: pv.textSecondary, weight: FontWeight.w400),
            ),
            const SizedBox(height: PvSpace.xl),
            Text(strings.homeStartCanvas, style: pv.pixelAccent(color: pv.textSecondary)),
            const SizedBox(height: PvSpace.sm),
            HomePresetGrid(onPick: onPick, maxCanvasSize: maxCanvasSize, lastSize: lastSize),
            const SizedBox(height: PvSpace.lg),
            HomeActionRow(
              key: const ValueKey('home-import'),
              icon: Icons.file_upload_outlined,
              title: strings.importFile,
              subtitle: strings.homeImportFormats,
              onTap: onImport,
            ),
            const SizedBox(height: 10),
            HomeActionRow(
              key: const ValueKey('home-rig-example'),
              icon: Icons.account_tree_outlined,
              title: strings.homeRigExampleTitle,
              subtitle: strings.homeRigExampleBody,
              onTap: onOpenBoneRigExample,
            ),
          ],
        ),
      ),
    );
  }
}

/// Three small sprites on checker tiles, in the theme's own colors.
class _Sprites extends StatelessWidget {
  const _Sprites();

  static const _slime = ['..####..', '.######.', '##.##.##', '########', '########', '.######.'];
  static const _heart = ['.##..##.', '########', '########', '.######.', '..####..', '...##...'];
  static const _gem = ['..####..', '.##..##.', '########', '.######.', '..####..', '...##...'];

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    Widget tile(List<String> rows, Color color, double size) => ClipRRect(
          borderRadius: BorderRadius.circular(PvRadius.thumb),
          child: SizedBox.square(
            dimension: size,
            child: PvCheckerboard(
              cell: 12,
              child: Padding(
                padding: EdgeInsets.all(size * 0.18),
                child: CustomPaint(painter: _SpritePainter(rows, color)),
              ),
            ),
          ),
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        tile(_slime, pv.ok, 72),
        const SizedBox(width: PvSpace.md),
        tile(_heart, pv.primary, 96),
        const SizedBox(width: PvSpace.md),
        tile(_gem, pv.accent, 72),
      ],
    );
  }
}

class _SpritePainter extends CustomPainter {
  _SpritePainter(this.rows, this.color);

  final List<String> rows;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / rows.first.length;
    final top = (size.height - rows.length * cell) / 2;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (final (y, row) in rows.indexed) {
      for (var x = 0; x < row.length; x++) {
        if (row[x] == '#') canvas.drawRect(Rect.fromLTWH(x * cell, top + y * cell, cell, cell), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SpritePainter old) => old.color != color || old.rows != rows;
}
