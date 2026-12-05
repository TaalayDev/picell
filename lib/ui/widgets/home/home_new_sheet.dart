import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';
import 'home_presets.dart';
import 'home_rail.dart';

/// What was chosen in the New sheet.
sealed class HomeNewChoice {
  const HomeNewChoice();
}

class HomeNewPreset extends HomeNewChoice {
  const HomeNewPreset(this.preset);
  final HomePreset preset;
}

class HomeNewCustom extends HomeNewChoice {
  const HomeNewCustom();
}

class HomeNewImport extends HomeNewChoice {
  const HomeNewImport();
}

/// A bottom sheet on narrow windows, a card beside the rail's button on wide
/// ones. Resolves to null when dismissed.
Future<HomeNewChoice?> showHomeNewSheet(BuildContext context, {required int maxCanvasSize, int? lastSize}) {
  final width = MediaQuery.sizeOf(context).width;
  final body = _NewSheet(maxCanvasSize: maxCanvasSize, lastSize: lastSize);
  final surface = context.pv.surface;

  if (PvHomeLayout.forWidth(width) != PvHomeLayout.rail) {
    return showModalBottomSheet<HomeNewChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 220), curve: Curves.easeOut),
      showDragHandle: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(PvRadius.sheet)),
      ),
      builder: (_) => body,
    );
  }
  return showDialog<HomeNewChoice>(
    context: context,
    builder: (_) => Dialog(
      alignment: Alignment.topLeft,
      insetPadding: const EdgeInsets.fromLTRB(HomeRail.width + PvSpace.sm, 60, PvSpace.lg, PvSpace.lg),
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PvRadius.card)),
      child: SizedBox(width: 360, child: Padding(padding: const EdgeInsets.only(top: PvSpace.lg), child: body)),
    ),
  );
}

class _NewSheet extends StatelessWidget {
  const _NewSheet({required this.maxCanvasSize, this.lastSize});

  final int maxCanvasSize;
  final int? lastSize;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    void choose(HomeNewChoice choice) => Navigator.of(context).pop(choice);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(PvSpace.lgPlus, 0, PvSpace.lgPlus, PvSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.newProject, style: pv.body(size: 17, weight: FontWeight.w600)),
          const SizedBox(height: PvSpace.lg),
          HomePresetGrid(
            maxCanvasSize: maxCanvasSize,
            lastSize: lastSize,
            onPick: (preset) => choose(HomeNewPreset(preset)),
          ),
          const SizedBox(height: PvSpace.lg),
          HomeActionRow(
            key: const ValueKey('home-new-custom'),
            icon: Icons.aspect_ratio,
            title: strings.homeCustomSize,
            onTap: () => choose(const HomeNewCustom()),
          ),
          const SizedBox(height: 10),
          HomeActionRow(
            key: const ValueKey('home-new-import'),
            icon: Icons.file_upload_outlined,
            title: strings.importFile,
            subtitle: strings.homeImportFormats,
            onTap: () => choose(const HomeNewImport()),
          ),
        ],
      ),
    );
  }
}
