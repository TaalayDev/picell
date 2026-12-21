import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/layer.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/effects/effects.dart';
import '../../../pixel/pixel_canvas_state.dart';
import '../../../pixel/providers/editor_selection_provider.dart';
import '../../../pixel/providers/pixel_canvas_provider.dart';
import '../../screens/editor/editor_layout.dart';
import '../dialogs/layer_template_dialog.dart';
import '../effects/effect_animation_generator_dialog.dart';
import '../effects/effects_side_panel.dart';
import '../layers_panel.dart';
import '../notifications/app_notification.dart';
import '../panel/color_palette_panel.dart';
import '../pv/pv.dart';
import 'editor_atoms.dart';
import 'editor_color_panel.dart';

/// The inspector's top-level tabs.
enum EditorInspectorTab {
  layers(Icons.layers_outlined),
  effects(Icons.auto_awesome_outlined),
  color(Icons.palette_outlined);

  const EditorInspectorTab(this.icon);

  final IconData icon;

  String label(Strings strings) => switch (this) {
        layers => strings.layers,
        effects => strings.effects,
        color => strings.editorColor,
      };
}

/// What the inspector needs from the editor. Built once per frame by the
/// screen and shared by the desktop panel and the phone sheet.
class EditorInspectorData {
  const EditorInspectorData({
    required this.width,
    required this.height,
    required this.state,
    required this.notifier,
    required this.isEyedropperSelected,
    required this.onSelectEyedropper,
    this.onLayerSelectionChanged,
  });

  final int width;
  final int height;
  final PixelCanvasState state;
  final PixelCanvasNotifier notifier;
  final bool isEyedropperSelected;
  final VoidCallback onSelectEyedropper;
  final ValueChanged<List<int>>? onLayerSelectionChanged;

  Layer? get currentLayer {
    if (state.layers.isEmpty) return null;
    return state.layers[state.currentLayerIndex.clamp(0, state.layers.length - 1)];
  }

  /// Filters, textures and lighting always; generators and animation only
  /// when a layer in this frame uses them.
  List<EffectWorkspace> get workspaces {
    final used = <EffectWorkspace>{
      for (final layer in state.currentFrame.layers)
        for (final effect in layer.effects) EffectCatalog.forType(effect.type).workspace,
    };
    return [
      EffectWorkspace.filters,
      EffectWorkspace.textures,
      EffectWorkspace.lighting,
      if (used.contains(EffectWorkspace.generators)) EffectWorkspace.generators,
      if (used.contains(EffectWorkspace.animation)) EffectWorkspace.animation,
    ];
  }
}

/// Layers, Effects and Color in one place.
///
/// [EditorInspectorPanel] docks it at 280 on wide windows, with the palette
/// always under the tabs, so there it has only Layers and Effects.
/// [EditorInspectorSheet] shows all three tabs as a half-sheet on phones.
class EditorInspector extends StatefulWidget {
  const EditorInspector({
    super.key,
    required this.data,
    required this.tabs,
    required this.tab,
    required this.onTabChanged,
    this.header,
  });

  final EditorInspectorData data;
  final List<EditorInspectorTab> tabs;
  final EditorInspectorTab tab;
  final ValueChanged<EditorInspectorTab> onTabChanged;

  /// Placed left of the tabs' trailing edge, e.g. a collapse or close button.
  final Widget? header;

  @override
  State<EditorInspector> createState() => _EditorInspectorState();
}

class _EditorInspectorState extends State<EditorInspector> {
  EffectWorkspace _workspace = EffectWorkspace.filters;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final workspaces = data.workspaces;
    if (!workspaces.contains(_workspace)) _workspace = EffectWorkspace.filters;

    return Column(
      key: const ValueKey('editor-inspector'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(PvSpace.sm, PvSpace.sm, PvSpace.xs, PvSpace.sm),
          child: Row(
            children: [
              Expanded(
                child: _Segmented<EditorInspectorTab>(
                  values: widget.tabs,
                  selected: widget.tab,
                  keyPrefix: 'editor-inspector-tab',
                  nameOf: (tab) => tab.name,
                  labelOf: (tab) => tab.label(Strings.of(context)),
                  badgeOf: (tab) => tab == EditorInspectorTab.layers && data.state.layers.length > 1
                      ? '${data.state.layers.length}'
                      : null,
                  onSelected: widget.onTabChanged,
                ),
              ),
              if (widget.header != null) widget.header!,
            ],
          ),
        ),
        Divider(height: 1, thickness: 1, color: context.pv.divider),
        Expanded(
          child: switch (widget.tab) {
            EditorInspectorTab.layers => _layers(context),
            EditorInspectorTab.effects => _effects(context, workspaces),
            EditorInspectorTab.color => _palette(),
          },
        ),
      ],
    );
  }

  Widget _layers(BuildContext context) {
    final data = widget.data;
    final notifier = data.notifier;
    final state = data.state;
    return LayersPanel(
      width: data.width,
      height: data.height,
      layers: state.currentFrame.layers,
      activeLayerIndex: state.currentLayerIndex,
      onLayerUpdated: notifier.updateLayer,
      onLayerAdded: notifier.addLayer,
      onLayersVisibilityChanged: notifier.setLayersVisibility,
      onLayerSelected: notifier.selectLayer,
      onLayersDeleted: notifier.removeLayers,
      onLayersLockedChanged: notifier.setLayersLocked,
      onLayerReordered: (oldIndex, newIndex) => notifier.reorderLayers(newIndex, oldIndex),
      onLayersOpacityChanged: notifier.setLayersOpacity,
      onLayersTransformed: notifier.transformLayers,
      onLayersMerged: notifier.mergeLayers,
      onSelectLayerPixels: notifier.selectLayerPixels,
      onLayerEffectsChanged: notifier.updateLayer,
      onLayersDuplicated: notifier.duplicateLayers,
      onLayerToTemplate: (layer) => LayerToTemplateDialog.show(
        context,
        layer: layer,
        layers: state.currentFrame.layers,
        width: data.width,
        height: data.height,
      ),
      onAutoSelect: notifier.autoSelectLayer,
      onSelectionChanged: data.onLayerSelectionChanged,
      onInteract: () => notifier.setSelectionTarget(EditorSelectionTarget.layers),
    );
  }

  Widget _effects(BuildContext context, List<EffectWorkspace> workspaces) {
    final data = widget.data;
    final layer = data.currentLayer;
    final strings = Strings.of(context);
    int countFor(EffectWorkspace workspace) =>
        layer?.effects.where((e) => EffectCatalog.forType(e.type).workspace == workspace).length ?? 0;

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: PvSpace.sm, vertical: 6),
            children: [
              for (final workspace in workspaces)
                Padding(
                  padding: const EdgeInsets.only(right: PvSpace.xs),
                  child: _Chip(
                    key: ValueKey('editor-inspector-workspace-${workspace.name}'),
                    label: _workspaceLabel(strings, workspace),
                    count: countFor(workspace),
                    selected: workspace == _workspace,
                    onTap: () => setState(() => _workspace = workspace),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: layer == null
              ? const SizedBox.shrink()
              : EffectsSidePanel(
                  key: ValueKey('editor-inspector-effects-${_workspace.name}'),
                  layer: layer,
                  width: data.width,
                  height: data.height,
                  workspace: _workspace,
                  selectionRegion: data.state.selectionState?.region,
                  onLayerUpdated: data.notifier.updateLayer,
                  onConvertToPixels: _workspace == EffectWorkspace.generators && data.notifier.currentLayerIsProcedural
                      ? _confirmConvertToPixels
                      : null,
                  onAnimate: (effect, effects, effectIndex) => EffectAnimationGeneratorDialog.showForCanvas(
                    context,
                    notifier: data.notifier,
                    effect: effect,
                    effects: effects,
                    effectIndex: effectIndex,
                    layerWidth: data.width,
                    layerHeight: data.height,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _palette() {
    final data = widget.data;
    return ColorPalettePanel(
      currentColor: data.state.currentColor,
      isEyedropperSelected: data.isEyedropperSelected,
      onSelectEyedropper: data.onSelectEyedropper,
      onColorSelected: (color) => data.notifier.currentColor = color,
    );
  }

  Future<void> _confirmConvertToPixels() async {
    final strings = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.convertProceduralLayerTitle),
        content: Text(strings.convertProceduralLayerMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(strings.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(strings.convertToPixels)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (widget.data.notifier.convertCurrentLayerToPixels()) {
      AppNotification.info(context, strings.proceduralLayerConverted);
    }
  }
}

String _workspaceLabel(Strings strings, EffectWorkspace workspace) => switch (workspace) {
      EffectWorkspace.filters => strings.effectWorkspaceFilters,
      EffectWorkspace.textures => strings.effectWorkspaceTextures,
      EffectWorkspace.generators => strings.effectWorkspaceGenerators,
      EffectWorkspace.animation => strings.effectWorkspaceAnimation,
      EffectWorkspace.lighting => strings.effectWorkspaceLighting,
    };

/// The wide layout's inspector: 280 wide, Layers or Effects above a docked
/// palette. Collapses to a 44 icon column over 180 ms.
class EditorInspectorPanel extends StatefulWidget {
  const EditorInspectorPanel({super.key, required this.data});

  final EditorInspectorData data;

  @override
  State<EditorInspectorPanel> createState() => _EditorInspectorPanelState();
}

class _EditorInspectorPanelState extends State<EditorInspectorPanel> {
  static const _tabs = [EditorInspectorTab.layers, EditorInspectorTab.effects];
  static const double _collapsedWidth = 44;

  EditorInspectorTab _tab = EditorInspectorTab.layers;
  bool _collapsed = false;

  void _open(EditorInspectorTab tab) => setState(() {
        _tab = tab;
        _collapsed = false;
      });

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final width = EditorClass.wide.metrics.inspector;

    return AnimatedContainer(
      key: const ValueKey('editor-inspector-panel'),
      duration: Duration(milliseconds: reduceMotion ? 0 : 180),
      curve: Curves.easeOut,
      width: _collapsed ? _collapsedWidth : width,
      decoration: context.atelier
          ? Atelier.plate(radius: 0, vertical: true)
          : BoxDecoration(
              color: pv.surface,
              border: Border(left: BorderSide(color: pv.divider)),
            ),
      clipBehavior: Clip.hardEdge,
      child: _collapsed
          ? Column(
              children: [
                const SizedBox(height: PvSpace.xs),
                EditorIconButton(
                  key: const ValueKey('editor-inspector-expand'),
                  icon: Icons.chevron_left_rounded,
                  label: strings.expand,
                  onPressed: () => setState(() => _collapsed = false),
                  tileSize: 36,
                  iconSize: 18,
                ),
                for (final tab in EditorInspectorTab.values)
                  EditorIconButton(
                    key: ValueKey('editor-inspector-rail-${tab.name}'),
                    icon: tab.icon,
                    label: tab.label(strings),
                    onPressed: () => _open(tab == EditorInspectorTab.color ? EditorInspectorTab.layers : tab),
                    tileSize: 36,
                    iconSize: 18,
                  ),
              ],
            )
          // Lay out at full width while the panel animates open, so the
          // content never squeezes into the narrow column.
          : OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: width,
              maxWidth: width,
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: EditorInspector(
                      data: widget.data,
                      tabs: _tabs,
                      tab: _tab,
                      onTabChanged: (tab) => setState(() => _tab = tab),
                      header: EditorIconButton(
                        key: const ValueKey('editor-inspector-collapse'),
                        icon: Icons.chevron_right_rounded,
                        label: strings.collapse,
                        onPressed: () => setState(() => _collapsed = true),
                        tileSize: 32,
                        iconSize: 18,
                      ),
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: pv.divider),
                  Expanded(
                    flex: 2,
                    child: DesktopColorPanel(
                      key: const ValueKey('editor-inspector-palette'),
                      currentColor: widget.data.state.currentColor,
                      onColorSelected: (color) => widget.data.notifier.currentColor = color,
                      getCurrentLayerPixels: () =>
                          widget.data.currentLayer?.pixels ?? widget.data.notifier.currentLayer.pixels,
                      onReplaceColor: (from, to, {tolerance = 0}) =>
                          widget.data.notifier.replaceColorInCurrentLayer(from, to, tolerance: tolerance),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The phone and compact inspector: a half-sheet that sits in the layout (no
/// scrim), so the canvas above shrinks and stays whole. Drag the handle down
/// or tap close to dismiss.
class EditorInspectorSheet extends StatelessWidget {
  const EditorInspectorSheet({
    super.key,
    required this.data,
    required this.tab,
    required this.onTabChanged,
    required this.onClose,
  });

  /// Preferred height; the scaffold caps it so the canvas keeps some room.
  static const double height = 432;

  final EditorInspectorData data;
  final EditorInspectorTab tab;
  final ValueChanged<EditorInspectorTab> onTabChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return Container(
      key: const ValueKey('editor-inspector-sheet'),
      decoration: context.atelier
          ? Atelier.plate(radius: 8)
          : BoxDecoration(
              color: pv.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(PvRadius.sheet)),
              border: Border(top: BorderSide(color: pv.divider)),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, -4))
              ],
            ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          GestureDetector(
            key: const ValueKey('editor-inspector-handle'),
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            onVerticalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) > 200) onClose();
            },
            child: Semantics(
              button: true,
              label: strings.close,
              child: SizedBox(
                height: 20,
                width: double.infinity,
                child: Center(
                  child: Stack(alignment: Alignment.center, children: [
                    if (context.atelier && context.workshopMoves)
                      TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 240),
                          builder: (_, v, child) =>
                              CustomPaint(size: const Size(60, 18), painter: SteamPainter(progress: v))),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                          color: context.atelier ? Atelier.brass : pv.divider, borderRadius: BorderRadius.circular(2)),
                    )
                  ]),
                ),
              ),
            ),
          ),
          Expanded(
            child: EditorInspector(
              data: data,
              tabs: EditorInspectorTab.values,
              tab: tab,
              onTabChanged: onTabChanged,
              header: EditorIconButton(
                key: const ValueKey('editor-inspector-close'),
                icon: Icons.keyboard_arrow_down_rounded,
                label: strings.close,
                onPressed: onClose,
                tileSize: 36,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of equal pills; the selected one is tonal.
class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.values,
    required this.selected,
    required this.keyPrefix,
    required this.nameOf,
    required this.labelOf,
    required this.onSelected,
    this.badgeOf,
  });

  final List<T> values;
  final T selected;
  final String keyPrefix;
  final String Function(T) nameOf;
  final String Function(T) labelOf;
  final String? Function(T)? badgeOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: pv.surfaceHigh, borderRadius: BorderRadius.circular(PvRadius.tile)),
      child: Row(
        children: [
          for (final value in values)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: InkWell(
                  key: ValueKey('$keyPrefix-${nameOf(value)}'),
                  onTap: () => onSelected(value),
                  borderRadius: BorderRadius.circular(8),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 150),
                    alignment: Alignment.center,
                    decoration: context.atelier
                        ? Atelier.plate(lit: value == selected)
                        : BoxDecoration(
                            color: value == selected ? pv.accentMuted : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            labelOf(value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pv.body(
                              size: 13,
                              color: value == selected ? pv.accentText : pv.textMuted,
                              weight: value == selected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (badgeOf?.call(value) case final badge?) ...[
                          const SizedBox(width: 4),
                          Text(badge, style: pv.mono(size: 11, color: pv.textMuted)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.label, required this.count, required this.selected, required this.onTap});

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? pv.accentMuted : null,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? Colors.transparent : pv.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: pv.body(size: 12, color: selected ? pv.accentText : pv.textMuted)),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Text('$count', style: pv.mono(size: 11, color: selected ? pv.accentText : pv.textMuted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
