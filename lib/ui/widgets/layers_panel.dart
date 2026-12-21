import 'package:picell/app/theme/atelier.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data.dart';
import '../../l10n/strings.dart';
import '../../app/theme/theme.dart';
import '../../pixel/image_painter.dart';
import '../../pixel/services/pixel_transform_service.dart';
import '../../providers/background_image_provider.dart';
import '../utils/multi_selection.dart';
import 'dialogs/color_adjustments_dialog.dart';
import 'fancy_slider.dart';
import 'handle_reorderable_list.dart';
import 'layers_preview.dart';
import 'panel_select_all_region.dart';
import 'pv/pv_checkerboard.dart';

class LayersPanel extends HookConsumerWidget {
  final int width;
  final int height;
  final List<Layer> layers;
  final int activeLayerIndex;
  final Function(String name) onLayerAdded;
  final Function(int) onLayerSelected;
  final Function(List<int>) onLayersDeleted;
  final Function(List<int>, bool) onLayersVisibilityChanged;
  final Function(List<int>, bool) onLayersLockedChanged;
  final Function(List<int>) onLayersDuplicated;
  final Function(int oldIndex, int newIndex) onLayerReordered;
  final Function(List<int>, double) onLayersOpacityChanged;
  final Function(List<int>, PixelTransform)? onLayersTransformed;

  /// Merges the given layers into the lowest of them.
  final Function(List<int>)? onLayersMerged;

  /// Ctrl/Cmd-click on a layer thumbnail: selects that layer's pixels.
  final Function(int)? onSelectLayerPixels;
  final Function(Layer)? onLayerEffectsChanged;
  final Function(Layer) onLayerUpdated;
  final Function(Layer) onLayerToTemplate;
  final VoidCallback? onAutoSelect;
  final ValueChanged<List<int>>? onSelectionChanged;

  /// Any pointer down inside the panel.
  final VoidCallback? onInteract;
  final ScrollController? scrollController;

  const LayersPanel({
    super.key,
    required this.width,
    required this.height,
    required this.layers,
    required this.onLayerAdded,
    required this.activeLayerIndex,
    required this.onLayerSelected,
    required this.onLayersDeleted,
    required this.onLayersVisibilityChanged,
    required this.onLayersLockedChanged,
    required this.onLayersDuplicated,
    required this.onLayerReordered,
    required this.onLayersOpacityChanged,
    this.onLayersTransformed,
    this.onLayersMerged,
    this.onSelectLayerPixels,
    required this.onLayerUpdated,
    required this.onLayerToTemplate,
    this.onAutoSelect,
    this.onSelectionChanged,
    this.onInteract,
    this.onLayerEffectsChanged,
    this.scrollController,
  });

  Future<void> _showRenameDialog(BuildContext context, Layer layer) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => _EditLayerDialog(layer: layer),
    );
    if (newName != null && newName.isNotEmpty) {
      onLayerUpdated(layer.copyWith(name: newName));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundImage = ref.watch(backgroundImageProvider);
    final activeId = layers[activeLayerIndex.clamp(0, layers.length - 1)].id;
    final selectedIds = useState<Set<String>>({activeId});
    final anchor = useRef<String?>(activeId);
    final availableIds = layers.map((layer) => layer.id).toSet();
    var effectiveSelection = selectedIds.value.intersection(availableIds);
    if (!effectiveSelection.contains(activeId)) effectiveSelection = {activeId};
    final selectedIndices = [
      for (final (index, layer) in layers.indexed)
        if (effectiveSelection.contains(layer.id)) index,
    ];

    useEffect(() {
      onSelectionChanged?.call(selectedIndices);
      return null;
    }, [layers, activeLayerIndex, selectedIds.value]);

    void selectLayer(int index) {
      final clicked = layers[index].id;
      final result = updateMultiSelection(
        orderedItems: layers.reversed.map((layer) => layer.id).toList(),
        selected: effectiveSelection,
        active: activeId,
        clicked: clicked,
        anchor: anchor.value,
        toggle: isMultiSelectTogglePressed,
        extendRange: isRangeSelectPressed,
      );
      selectedIds.value = result.selected;
      anchor.value = result.anchor;
      onSelectionChanged?.call([
        for (final (layerIndex, layer) in layers.indexed)
          if (result.selected.contains(layer.id)) layerIndex,
      ]);
      onLayerSelected(layers.indexWhere((layer) => layer.id == result.active));
    }

    final reversedLayers = layers.reversed.toList();

    return PanelSelectAllRegion(
      onSelectAll: () {
        selectedIds.value = availableIds;
        anchor.value = activeId;
        onSelectionChanged?.call([
          for (var index = 0; index < layers.length; index++) index,
        ]);
      },
      onPointerDown: onInteract,
      child: Column(
        children: [
          const SizedBox(height: 4),
          _ActionButtonsBar(
            width: width,
            height: height,
            layers: layers,
            activeLayerIndex: activeLayerIndex,
            selectedLayerIndices: selectedIndices,
            onLayerAdded: onLayerAdded,
            onLayersDeleted: onLayersDeleted,
            onLayersDuplicated: onLayersDuplicated,
            onLayersOpacityChanged: onLayersOpacityChanged,
            onLayersTransformed: onLayersTransformed,
            onLayersMerged: onLayersMerged,
            onLayerUpdated: onLayerUpdated,
            onLayerToTemplate: onLayerToTemplate,
            onAutoSelect: onAutoSelect,
          ),
          const SizedBox(height: 4),
          const SizedBox(height: 4),
          Expanded(
            child: HandleReorderableList<Layer>(
              // Display order (top layer first).
              items: reversedLayers,
              controller: scrollController,
              keyOf: (layer) => ValueKey(layer.id),
              onReorder: (oldIndex, newIndex) {
                final last = layers.length - 1;
                onLayerReordered(last - newIndex, last - oldIndex);
              },
              itemBuilder: (context, index, layer, dragHandle) {
                final actualIndex = layers.length - 1 - index;
                return _LayerTile(
                  layer: layer,
                  index: actualIndex,
                  dragHandle: dragHandle,
                  isSelected: effectiveSelection.contains(layer.id),
                  isActive: actualIndex == activeLayerIndex,
                  onLayerSelected: selectLayer,
                  onLayerVisibilityChanged: (index) {
                    final targets = effectiveSelection.contains(layer.id) ? selectedIndices : [index];
                    onLayersVisibilityChanged(targets, !layer.isVisible);
                  },
                  onLayerLockedChanged: (index) {
                    final targets = effectiveSelection.contains(layer.id) ? selectedIndices : [index];
                    onLayersLockedChanged(targets, !layer.isLocked);
                  },
                  onDoubleTap: () => _showRenameDialog(context, layer),
                  onSelectPixels: onSelectLayerPixels,
                  canvasWidth: width,
                  canvasHeight: height,
                );
              },
            ),
          ),
          if (backgroundImage.image != null)
            _BackgroundImageTile(
              width: width,
              height: height,
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ActionButtonsBar extends StatelessWidget {
  final int width;
  final int height;
  final List<Layer> layers;
  final int activeLayerIndex;
  final Function(String) onLayerAdded;
  final List<int> selectedLayerIndices;
  final Function(List<int>) onLayersDeleted;
  final Function(List<int>) onLayersDuplicated;
  final Function(List<int>, double) onLayersOpacityChanged;
  final Function(List<int>, PixelTransform)? onLayersTransformed;
  final Function(List<int>)? onLayersMerged;
  final Function(Layer) onLayerUpdated;
  final Function(Layer) onLayerToTemplate;
  final VoidCallback? onAutoSelect;

  const _ActionButtonsBar({
    required this.width,
    required this.height,
    required this.layers,
    required this.activeLayerIndex,
    required this.selectedLayerIndices,
    required this.onLayerAdded,
    required this.onLayersDeleted,
    required this.onLayersDuplicated,
    required this.onLayersOpacityChanged,
    this.onLayersTransformed,
    this.onLayersMerged,
    required this.onLayerUpdated,
    required this.onLayerToTemplate,
    this.onAutoSelect,
  });

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final hasSelectedLayer = activeLayerIndex >= 0 && activeLayerIndex < layers.length;
    final selectedLayer = hasSelectedLayer ? layers[activeLayerIndex] : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _ActionButton(
            icon: Icons.add,
            label: s.add,
            color: context.pv.ok,
            onPressed: () => onLayerAdded(s.defaultLayerName(layers.length + 1)),
          ),
          const SizedBox(width: 8),
          _ActionButton(
            icon: Icons.copy,
            label: s.copy,
            color: context.pv.primary,
            onPressed: hasSelectedLayer ? () => onLayersDuplicated(selectedLayerIndices) : null,
          ),
          const SizedBox(width: 8),
          _ActionButton(
            icon: Icons.edit,
            label: s.edit,
            color: context.pv.warn,
            onPressed: hasSelectedLayer ? () => _showEditLayerDialog(context, selectedLayer!) : null,
          ),
          const SizedBox(width: 8),
          _ActionButton(
            icon: Icons.delete_outline,
            label: s.remove,
            color: context.pv.err,
            onPressed: hasSelectedLayer && layers.length > 1 ? () => _showDeleteConfirmation(context) : null,
          ),
          const SizedBox(width: 8),
          _ActionButton(
            icon: Icons.select_all,
            label: s.select,
            color: context.pv.accent,
            onPressed: hasSelectedLayer ? onAutoSelect : null,
          ),
          const SizedBox(width: 8),
          _ActionButton(
            icon: Icons.more_vert,
            label: s.menu,
            color: context.pv.primary,
            onPressed: hasSelectedLayer
                ? () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.effectsPanelMoreActionsTitle,
                              style: TextStyle(fontWeight: FontWeight.bold, color: context.pv.err),
                            ),
                            const Divider(),
                            ListTile(
                              leading: Icon(Icons.lock_outline_rounded, color: context.pv.primary, size: 18),
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                selectedLayer!.alphaLock ? 'Alpha Lock: On' : 'Alpha Lock: Off',
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                onLayerUpdated(selectedLayer.copyWith(alphaLock: !selectedLayer.alphaLock));
                              },
                            ),
                            ListTile(
                              leading:
                                  Icon(Icons.subdirectory_arrow_right_rounded, color: context.pv.primary, size: 18),
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                selectedLayer.clippingMask ? 'Clipping Mask: On' : 'Clipping Mask: Off',
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                onLayerUpdated(selectedLayer.copyWith(clippingMask: !selectedLayer.clippingMask));
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.layers_outlined, color: context.pv.primary, size: 18),
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Blend Mode: ${selectedLayer.blendMode.label}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                showDialog<void>(
                                  context: context,
                                  builder: (ctx) => SimpleDialog(
                                    title: const Text('Blend Mode'),
                                    children: [
                                      for (final mode in LayerBlendMode.values)
                                        SimpleDialogOption(
                                          onPressed: () {
                                            Navigator.of(ctx).pop();
                                            onLayerUpdated(selectedLayer.copyWith(blendMode: mode));
                                          },
                                          child: Row(
                                            children: [
                                              Expanded(child: Text(mode.label)),
                                              if (mode == selectedLayer.blendMode)
                                                Icon(Icons.check_rounded, size: 16, color: ctx.pv.primary),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.tune_rounded, color: context.pv.primary, size: 18),
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Color Adjustments…', style: TextStyle(fontSize: 14)),
                              onTap: () {
                                Navigator.of(context).pop();
                                ColorAdjustmentsDialog.show(
                                  context,
                                  pixels: selectedLayer.pixels,
                                  width: width,
                                  height: height,
                                  outlineColor: context.pv.ink,
                                  onApply: (updated) => onLayerUpdated(selectedLayer.copyWith(pixels: updated)),
                                );
                              },
                            ),
                            ListTile(
                              leading: Icon(Icons.opacity, color: context.pv.primary, size: 18),
                              contentPadding: EdgeInsets.zero,
                              title: Text(s.adjustOpacity, style: const TextStyle(fontSize: 14)),
                              onTap: () {
                                Navigator.of(context).pop();
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    double opacity = selectedLayer.opacity;
                                    return AlertDialog(
                                      title: Text(
                                        s.adjustLayerOpacity,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.onSurface,
                                          fontSize: 16,
                                        ),
                                      ),
                                      content: StatefulBuilder(
                                        builder: (context, setState) {
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              CustomSlider(
                                                value: opacity,
                                                min: 0.0,
                                                max: 1.0,
                                                onChanged: (value) {
                                                  setState(() {
                                                    opacity = value;
                                                  });
                                                },
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(),
                                          child: Text(s.cancel),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            onLayersOpacityChanged(selectedLayerIndices, opacity);
                                          },
                                          child: Text(s.apply),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                            if (onLayersTransformed != null)
                              for (final (icon, label, transform) in [
                                (Icons.flip, s.flipHorizontal, PixelTransform.flipHorizontal),
                                (Icons.flip, s.flipVertical, PixelTransform.flipVertical),
                                (Icons.rotate_90_degrees_cw, s.rotate90, PixelTransform.rotate90Clockwise),
                                (Icons.rotate_left, s.rotate180, PixelTransform.rotate180),
                              ])
                                ListTile(
                                  leading: transform == PixelTransform.flipVertical
                                      ? RotatedBox(
                                          quarterTurns: 1,
                                          child: Icon(icon, color: context.pv.accent, size: 18),
                                        )
                                      : Icon(icon, color: context.pv.accent, size: 18),
                                  title: Text(label, style: const TextStyle(fontSize: 14)),
                                  contentPadding: EdgeInsets.zero,
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    onLayersTransformed!(selectedLayerIndices, transform);
                                  },
                                ),
                            if (onLayersMerged != null && selectedLayerIndices.length > 1)
                              ListTile(
                                key: const ValueKey('merge-selected-layers'),
                                leading: Icon(Icons.layers, color: context.pv.accent, size: 18),
                                title: Text(
                                  'Merge ${selectedLayerIndices.length} layers',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                contentPadding: EdgeInsets.zero,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  onLayersMerged!(selectedLayerIndices);
                                },
                              )
                            else if (onLayersMerged != null && activeLayerIndex > 0)
                              ListTile(
                                key: const ValueKey('merge-layer-down'),
                                leading: Icon(Icons.vertical_align_bottom, color: context.pv.accent, size: 18),
                                title: const Text('Merge down', style: TextStyle(fontSize: 14)),
                                contentPadding: EdgeInsets.zero,
                                onTap: () {
                                  Navigator.of(context).pop();
                                  onLayersMerged!([activeLayerIndex - 1, activeLayerIndex]);
                                },
                              ),
                            ListTile(
                              leading: Icon(Icons.checklist_outlined, color: context.pv.ok, size: 18),
                              title: Text(s.addToTemplate, style: const TextStyle(fontSize: 14)),
                              contentPadding: EdgeInsets.zero,
                              onTap: () {
                                Navigator.of(context).pop();
                                onLayerToTemplate(selectedLayer);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                : null,
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(Strings.of(context).deleteLayer),
          content: Text(Strings.of(context).areYouSureWantToDeleteLayer),
          actions: <Widget>[
            TextButton(
              child: Text(Strings.of(context).cancel),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: context.pv.err),
              child: Text(Strings.of(context).delete),
              onPressed: () {
                Navigator.of(context).pop();
                onLayersDeleted(selectedLayerIndices);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditLayerDialog(BuildContext context, Layer layer) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => _EditLayerDialog(layer: layer),
    );

    if (newName != null && newName.isNotEmpty) {
      onLayerUpdated(layer.copyWith(name: newName));
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final pv = context.pv;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isEnabled ? color.withValues(alpha: 0.3) : pv.textSecondary.withValues(alpha: 0.2),
                  width: 1,
                ),
                color: isEnabled ? color.withValues(alpha: 0.1) : pv.textSecondary.withValues(alpha: 0.05),
              ),
              child: Icon(icon, size: 16, color: isEnabled ? color : pv.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayerThumbnail extends StatefulWidget {
  const _LayerThumbnail({
    required this.layer,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.onTap,
  });

  final Layer layer;
  final int canvasWidth;
  final int canvasHeight;

  /// Whether Ctrl/Cmd was held when the tap started.
  final void Function(bool withToggleKey) onTap;

  @override
  State<_LayerThumbnail> createState() => _LayerThumbnailState();
}

class _LayerThumbnailState extends State<_LayerThumbnail> {
  static const double _height = 36;

  // Read at pointer-down: the row's double-tap (rename) delays the tap
  // callbacks, onTapDown included, until after the key may be released.
  bool _toggleKeyAtDown = false;

  @override
  Widget build(BuildContext context) {
    final layer = widget.layer;
    final canvasWidth = widget.canvasWidth;
    final canvasHeight = widget.canvasHeight;
    final aspect = canvasWidth > 0 && canvasHeight > 0 ? (canvasWidth / canvasHeight).clamp(0.5, 2.0) : 1.0;
    return Tooltip(
      message: 'Ctrl/Cmd-click to select pixels',
      waitDuration: const Duration(milliseconds: 800),
      child: Listener(
        onPointerDown: (_) => _toggleKeyAtDown = isMultiSelectTogglePressed,
        child: GestureDetector(
          key: ValueKey('layer-thumbnail-${layer.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onTap(_toggleKeyAtDown),
          child: SizedBox(
            width: _height * aspect,
            height: _height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: context.pv.divider),
                borderRadius: BorderRadius.circular(6),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: PvCheckerboard(
                  cell: 6,
                  child: LayersPreview(
                    width: canvasWidth,
                    height: canvasHeight,
                    layers: [layer],
                    builder: (context, image) =>
                        image != null ? CustomPaint(painter: ImagePainter(image)) : const SizedBox(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayerTile extends StatelessWidget {
  final Layer layer;
  final int index;
  final Widget dragHandle;
  final bool isSelected;
  final bool isActive;
  final Function(int) onLayerSelected;
  final Function(int) onLayerVisibilityChanged;
  final Function(int) onLayerLockedChanged;
  final VoidCallback? onDoubleTap;
  final Function(int)? onSelectPixels;
  final int canvasWidth;
  final int canvasHeight;

  const _LayerTile({
    required this.layer,
    required this.index,
    required this.dragHandle,
    required this.isSelected,
    required this.isActive,
    required this.onLayerSelected,
    required this.onLayerVisibilityChanged,
    required this.onLayerLockedChanged,
    this.onDoubleTap,
    this.onSelectPixels,
    required this.canvasWidth,
    required this.canvasHeight,
  });

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final contentColor = isActive ? pv.accentText : pv.textPrimary;
    final mutedColor = isActive ? pv.accentText : pv.textMuted;

    Widget toggle(
        {required bool on,
        required IconData onIcon,
        required IconData offIcon,
        required String label,
        required VoidCallback onTap}) {
      return Tooltip(
        message: label,
        child: Semantics(
          button: true,
          toggled: on,
          label: label,
          child: InkResponse(
            onTap: onTap,
            radius: 16,
            child: SizedBox.square(
              dimension: 32,
              child: Icon(on ? onIcon : offIcon, size: 16, color: on ? mutedColor : mutedColor.withValues(alpha: 0.45)),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Material(
          color: context.atelier
              ? (isActive ? const Color(0xff16423c) : Atelier.wood)
              : isActive
                  ? pv.accentMuted
                  : isSelected
                      ? pv.primary.withValues(alpha: 0.10)
                      : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: context.atelier
                ? BorderSide(color: isActive || isSelected ? Atelier.teal : Atelier.rim)
                : isSelected && !isActive
                    ? BorderSide(color: pv.primary.withValues(alpha: 0.6))
                    : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onLayerSelected(index),
            onDoubleTap: onDoubleTap,
            hoverColor: pv.hover,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: IconTheme(
                    data: IconThemeData(color: mutedColor, size: 18),
                    child: dragHandle,
                  ),
                ),
                _LayerThumbnail(
                  layer: layer,
                  canvasWidth: canvasWidth,
                  canvasHeight: canvasHeight,
                  // Ctrl/Cmd-click selects the layer's pixels (as in other
                  // editors); a plain click acts like the rest of the row.
                  onTap: (withToggleKey) {
                    final selectPixels = onSelectPixels;
                    if (selectPixels != null && withToggleKey) {
                      selectPixels(index);
                    } else {
                      onLayerSelected(index);
                    }
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        layer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: pv.body(
                            size: 13, color: contentColor, weight: isActive ? FontWeight.w600 : FontWeight.w400),
                      ),
                      const SizedBox(height: 5),
                      // Opacity at a glance: a 3 px bar, full width at 100%.
                      ClipRRect(
                        key: ValueKey('layer-opacity-${layer.id}'),
                        borderRadius: BorderRadius.circular(2),
                        child: SizedBox(
                          height: 3,
                          child: LinearProgressIndicator(
                            value: layer.opacity.clamp(0.0, 1.0),
                            backgroundColor: pv.divider,
                            color: isActive ? pv.accentText : pv.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                toggle(
                  on: layer.isVisible,
                  onIcon: Icons.visibility_outlined,
                  offIcon: Icons.visibility_off_outlined,
                  label: strings.visibility,
                  onTap: () => onLayerVisibilityChanged(index),
                ),
                toggle(
                  on: layer.isLocked,
                  onIcon: Icons.lock_outline,
                  offIcon: Icons.lock_open_outlined,
                  label: strings.editorLock,
                  onTap: () => onLayerLockedChanged(index),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ActionIconButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget icon;

  const ActionIconButton({super.key, required this.onPressed, required this.icon});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: icon,
      ),
    );
  }
}

class _EditLayerDialog extends StatefulWidget {
  final Layer layer;

  const _EditLayerDialog({required this.layer});

  @override
  State<_EditLayerDialog> createState() => _EditLayerDialogState();
}

class _EditLayerDialogState extends State<_EditLayerDialog> {
  late final TextEditingController _nameController;
  final _nameFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.layer.name);
    // Automatically focus the text field when the dialog appears
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        Strings.of(context).editLayer,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
      content: TextField(
        controller: _nameController,
        decoration: InputDecoration(
          labelText: Strings.of(context).layerName,
          border: const OutlineInputBorder(),
        ),
        focusNode: _nameFocusNode,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(Strings.of(context).cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_nameController.text),
          child: Text(Strings.of(context).save),
        ),
      ],
    );
  }
}

class _BackgroundImageTile extends ConsumerWidget {
  final int width;
  final int height;

  const _BackgroundImageTile({required this.width, required this.height});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundImage = ref.watch(backgroundImageProvider);
    if (backgroundImage.image == null) {
      return const SizedBox.shrink();
    }
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: context.pv.warn.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: context.pv.divider),
                      color: Colors.white,
                    ),
                    child: Image.memory(
                      backgroundImage.image!,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            Strings.of(context).backgroundShort,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: context.pv.warn.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              Strings.of(context).reference,
                              style: TextStyle(fontSize: 10, color: context.pv.warn),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          InkWell(
                            onTap: () => ref.read(backgroundImageProvider.notifier).resetTransform(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.pv.textSecondary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Strings.of(context).reset,
                                style: TextStyle(fontSize: 9, color: context.pv.textSecondary),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => ref
                                .read(backgroundImageProvider.notifier)
                                .fitToCanvas(width.toDouble(), height.toDouble()),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: context.pv.textSecondary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Strings.of(context).fit,
                                style: TextStyle(fontSize: 9, color: context.pv.textSecondary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 15, color: context.pv.err),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => _showBackgroundDeleteConfirmation(context, ref),
                  tooltip: Strings.of(context).removeBackgroundImage,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildSliderRow(
              context,
              icon: Icons.opacity,
              value: backgroundImage.opacity,
              onChanged: (value) =>
                  ref.read(backgroundImageProvider.notifier).update((state) => state.copyWith(opacity: value)),
              activeColor: context.pv.warn,
              label: '${(backgroundImage.opacity * 100).toInt()}%',
            ),
            _buildSliderRow(
              context,
              icon: Icons.zoom_in,
              value: backgroundImage.scale,
              min: 0.1,
              max: 1,
              onChanged: (value) => ref.read(backgroundImageProvider.notifier).setScale(value),
              activeColor: context.pv.primary,
              label: '${(backgroundImage.scale * 100).toInt()}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderRow(
    BuildContext context, {
    required IconData icon,
    required double value,
    required ValueChanged<double> onChanged,
    required Color activeColor,
    required String label,
    double min = 0.0,
    double max = 1.0,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: context.pv.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: activeColor.withValues(alpha: 0.7),
              inactiveTrackColor: context.pv.divider,
              thumbColor: activeColor.withValues(alpha: 0.9),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(label, style: TextStyle(fontSize: 10, color: context.pv.textSecondary)),
        ),
      ],
    );
  }

  void _showBackgroundDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(Strings.of(context).removeBackgroundImage),
          content: Text(Strings.of(context).removeBackgroundImageMessage),
          actions: <Widget>[
            TextButton(
              child: Text(Strings.of(context).cancel),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: context.pv.err,
              ),
              child: Text(Strings.of(context).remove),
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(backgroundImageProvider.notifier).update((state) => state.copyWith(image: null));
              },
            ),
          ],
        );
      },
    );
  }
}
