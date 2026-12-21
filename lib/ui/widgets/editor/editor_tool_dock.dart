import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/project_model.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/tools.dart';
import '../../../pixel/tools/texture_brush_tool.dart';
import '../../screens/editor/editor_layout.dart';
import '../tool_bar.dart';
import 'editor_atoms.dart';
import 'editor_tools.dart';

/// The phone and compact tool dock: Pencil, Eraser, Fill, Select and shapes,
/// then Layers (with a count; opens the inspector sheet), Timeline and More
/// (effects and templates).
class EditorToolDock extends StatelessWidget {
  const EditorToolDock({
    super.key,
    required this.editorClass,
    required this.project,
    required this.currentTool,
    required this.onSelectTool,
    required this.onTextureSelected,
    required this.layerCount,
    required this.inspectorOpen,
    required this.onToggleInspector,
    required this.timelineOpen,
    required this.onToggleTimeline,
    this.proUnlocked = true,
    this.onTemplates,
    this.onTilesetGenerator,
  });

  final EditorClass editorClass;
  final Project project;
  final ValueNotifier<PixelTool> currentTool;
  final ValueChanged<PixelTool> onSelectTool;
  final void Function(TexturePattern texture, BlendMode blendMode, bool isFill) onTextureSelected;
  final int layerCount;

  /// Whether the inspector sheet (Layers, Effects, Color) is open.
  final bool inspectorOpen;
  final VoidCallback onToggleInspector;
  final bool timelineOpen;
  final VoidCallback onToggleTimeline;
  final bool proUnlocked;
  final VoidCallback? onTemplates;
  final VoidCallback? onTilesetGenerator;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final metrics = editorClass.metrics;
    final tileSize = editorClass == EditorClass.phone ? 48.0 : 46.0;

    Widget slot(Widget child) => Expanded(child: Center(child: child));

    return Material(
      color: pv.surface,
      child: DecoratedBox(
        decoration: context.atelier
            ? Atelier.plate(radius: 0, vertical: false)
            : BoxDecoration(border: Border(top: BorderSide(color: pv.divider))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            key: const ValueKey('editor-tool-dock'),
            height: metrics.toolDock,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: ValueListenableBuilder<PixelTool>(
                valueListenable: currentTool,
                builder: (context, tool, _) => Row(
                  children: [
                    for (final group in EditorTools.dock)
                      slot(EditorToolGroupButton(
                        group: group,
                        currentTool: tool,
                        onSelectTool: onSelectTool,
                        onTextureSelected: onTextureSelected,
                        proUnlocked: proUnlocked,
                        tileSize: tileSize,
                        iconSize: 22,
                        radius: 12,
                      )),
                    Container(width: 1, height: 28, color: pv.divider),
                    slot(EditorIconButton(
                      key: const ValueKey('editor-dock-layers'),
                      icon: Icons.layers_outlined,
                      label: strings.layers,
                      badge: '$layerCount',
                      selected: inspectorOpen,
                      tileSize: tileSize,
                      iconSize: 22,
                      radius: 12,
                      onPressed: onToggleInspector,
                    )),
                    slot(EditorIconButton(
                      key: const ValueKey('editor-dock-timeline'),
                      icon: Icons.view_timeline_outlined,
                      label: strings.editorTimeline,
                      selected: timelineOpen,
                      tileSize: tileSize,
                      iconSize: 22,
                      radius: 12,
                      onPressed: onToggleTimeline,
                    )),
                    slot(EditorAddMenu(
                      project: project,
                      onTemplates: onTemplates,
                      onTilesetGenerator: onTilesetGenerator,
                      child: (context, open) => EditorIconButton(
                        key: const ValueKey('editor-dock-more'),
                        icon: Icons.auto_awesome_outlined,
                        label: strings.effects,
                        tileSize: tileSize,
                        iconSize: 22,
                        radius: 12,
                        onPressed: open,
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
