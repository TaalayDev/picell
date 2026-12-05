import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../config/constants.dart';
import '../../../core/utils/feature_flags.dart';
import '../../../data/storage/local_storage.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';

/// A one-tap starting point: a square canvas, or a tileset.
@immutable
class HomePreset {
  const HomePreset.square(int this.size);
  const HomePreset.tileset() : size = null;

  /// Null for the tileset preset.
  final int? size;

  /// The tileset takes the last slot while the generator is switched on.
  static const all = [
    HomePreset.square(16),
    HomePreset.square(32),
    HomePreset.square(64),
    kTilesetGeneratorEnabled ? HomePreset.tileset() : HomePreset.square(128),
  ];

  /// Whether the plan allows less than this canvas.
  bool lockedAt(int maxCanvasSize) => !kIsDemo && (size ?? 0) > maxCanvasSize;

  String label(Strings s) => size == null ? s.homeTileset : '$size×$size';

  String note(Strings s) => switch (size) {
        16 => s.homePresetIcons,
        32 => s.homePresetCharacters,
        64 => s.homePresetDetailed,
        null => s.homePresetTileset,
        _ => s.homePresetScenes,
      };
}

/// Remembers the last square canvas made, to highlight it next time.
abstract final class HomeLastSize {
  static const _key = 'home_last_canvas_size';

  static int? read(LocalStorage storage) => storage.getInt(_key);
  static void write(LocalStorage storage, int size) => storage.setInt(_key, size);
}

class HomePresetTile extends StatelessWidget {
  const HomePresetTile({
    super.key,
    required this.preset,
    required this.onTap,
    this.highlighted = false,
    this.locked = false,
    this.height = 72,
  });

  final HomePreset preset;
  final VoidCallback onTap;
  final bool highlighted;

  /// Above the plan's canvas limit; the tap leads to the plans.
  final bool locked;
  final double height;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return PvPressable(
      onTap: onTap,
      builder: (context, hovered) => Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: PvSpace.sm),
        decoration: BoxDecoration(
          color: highlighted ? Color.alphaBlend(pv.accentMuted, pv.surface) : pv.surface,
          borderRadius: BorderRadius.circular(PvRadius.thumb),
          border: Border.all(color: hovered || highlighted ? pv.primary : pv.divider),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(preset.label(strings), maxLines: 1, style: pv.pixelAccent(size: 18)),
                ),
                if (locked) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.lock_outline, size: 14, color: pv.textSecondary, semanticLabel: strings.getPro),
                ],
              ],
            ),
            Text(
              preset.note(strings),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: pv.body(size: 13, color: pv.textSecondary, weight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}

/// The four presets in a two-column grid.
class HomePresetGrid extends StatelessWidget {
  const HomePresetGrid({super.key, required this.onPick, required this.maxCanvasSize, this.lastSize});

  final ValueChanged<HomePreset> onPick;
  final int maxCanvasSize;
  final int? lastSize;

  @override
  Widget build(BuildContext context) {
    Widget tile(HomePreset preset) => Expanded(
          child: HomePresetTile(
            key: ValueKey('home-preset-${preset.size ?? 'tileset'}'),
            preset: preset,
            highlighted: preset.size != null && preset.size == lastSize,
            locked: preset.lockedAt(maxCanvasSize),
            onTap: () => onPick(preset),
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < HomePreset.all.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(children: [tile(HomePreset.all[i]), const SizedBox(width: 10), tile(HomePreset.all[i + 1])]),
        ],
      ],
    );
  }
}

/// A full-width bordered row: import, custom size, examples.
class HomeActionRow extends StatelessWidget {
  const HomeActionRow({super.key, required this.icon, required this.title, required this.onTap, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Material(
      color: pv.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PvRadius.thumb),
        side: BorderSide(color: pv.divider),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: PvSpace.sm),
            child: Row(
              children: [
                Icon(icon, size: 20, color: pv.accentText),
                const SizedBox(width: PvSpace.md),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: pv.body(size: 14)),
                      if (subtitle != null)
                        Text(subtitle!, style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: pv.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
