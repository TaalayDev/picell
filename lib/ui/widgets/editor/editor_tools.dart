import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/tools.dart';
import '../../../pixel/tools/texture_brush_tool.dart';
import '../../../providers/editor_tool_memory_provider.dart';
import '../panel/texture_brush_panel.dart';
import 'editor_atoms.dart';

/// One pickable tool: its icon, name, shortcut and whether it needs Pro.
@immutable
class EditorToolInfo {
  const EditorToolInfo(this.tool, this.icon, this.label, {this.shortcut, this.pro = false});

  final PixelTool tool;
  final IconData icon;
  final String Function(Strings strings) label;
  final String? shortcut;
  final bool pro;
}

/// Tools that share one rail tile or dock slot. The tile shows the active
/// member (or the last one used) and opens the rest on long press, right
/// click, or a tap on the tile while it is already active.
@immutable
class EditorToolGroup {
  const EditorToolGroup(this.id, this.tools, {this.dividerAfter = false});

  final String id;
  final List<EditorToolInfo> tools;

  /// Hairline after this group on the rail.
  final bool dividerAfter;

  bool get hasFlyout => tools.length > 1;

  bool contains(PixelTool tool) => tools.any((info) => info.tool == tool);

  EditorToolInfo infoFor(PixelTool tool) => tools.firstWhere((info) => info.tool == tool, orElse: () => tools.first);
}

/// Texture brush and texture fill need a texture picked first, so choosing
/// them goes through [openTextureTool] instead of a plain tool switch.
bool isTextureTool(PixelTool tool) => tool == PixelTool.textureBrush || tool == PixelTool.textureFill;

abstract final class EditorTools {
  static final pencil = EditorToolInfo(PixelTool.pencil, Icons.edit_outlined, (s) => s.pencil, shortcut: 'B');
  static final spray = EditorToolInfo(PixelTool.sprayPaint, Icons.blur_on_rounded, (s) => s.sprayPaint, shortcut: 'S');
  static final textureBrush = EditorToolInfo(PixelTool.textureBrush, Icons.texture_rounded, (s) => s.textureBrush);
  static final eraser =
      EditorToolInfo(PixelTool.eraser, Icons.auto_fix_normal_outlined, (s) => s.eraser, shortcut: 'E');
  static final fill = EditorToolInfo(PixelTool.fill, Icons.format_color_fill_rounded, (s) => s.fill, shortcut: 'G');
  static final gradient =
      EditorToolInfo(PixelTool.gradient, Icons.gradient_rounded, (s) => s.gradient, shortcut: 'Shift + G');
  static final textureFill = EditorToolInfo(PixelTool.textureFill, Icons.wallpaper_rounded, (s) => s.editorTextureFill);
  static final line = EditorToolInfo(PixelTool.line, Icons.show_chart_rounded, (s) => s.lineTool, shortcut: 'L');
  static final curve = EditorToolInfo(PixelTool.curve, Icons.gesture_rounded, (s) => s.curve, pro: true);
  static final pen = EditorToolInfo(PixelTool.pen, Icons.polyline_outlined, (s) => s.pen, shortcut: 'P', pro: true);
  static final rectangle =
      EditorToolInfo(PixelTool.rectangle, Icons.crop_square_rounded, (s) => s.rectangleTool, shortcut: 'U');
  static final circle =
      EditorToolInfo(PixelTool.circle, Icons.radio_button_unchecked_rounded, (s) => s.circleTool, shortcut: 'O');
  static final extraShapes = [
    EditorToolInfo(PixelTool.triangle, Icons.change_history_rounded, (s) => s.triangle),
    EditorToolInfo(PixelTool.diamond, Icons.diamond_outlined, (s) => s.diamond),
    EditorToolInfo(PixelTool.hexagon, Icons.hexagon_outlined, (s) => s.hexagon),
    EditorToolInfo(PixelTool.heart, Icons.favorite_border_rounded, (s) => s.heart),
    EditorToolInfo(PixelTool.arrow, Icons.arrow_forward_rounded, (s) => s.arrow),
    EditorToolInfo(PixelTool.lightning, Icons.flash_on_rounded, (s) => s.lightning),
    EditorToolInfo(PixelTool.cross, Icons.add_rounded, (s) => s.cross),
    EditorToolInfo(PixelTool.spiral, Icons.sync_rounded, (s) => s.spiral),
    EditorToolInfo(PixelTool.cloud, Icons.cloud_outlined, (s) => s.cloudShape),
  ];
  static final rectSelect =
      EditorToolInfo(PixelTool.select, Icons.highlight_alt_rounded, (s) => s.rectangleSelect, shortcut: 'M');
  static final ellipseSelect =
      EditorToolInfo(PixelTool.ellipseSelect, Icons.circle_outlined, (s) => s.ellipseSelection);
  static final lasso = EditorToolInfo(PixelTool.lasso, Icons.gesture_outlined, (s) => s.lasso);
  static final wand = EditorToolInfo(PixelTool.smartSelect, Icons.auto_fix_high_outlined, (s) => s.magicWand);
  static final move = EditorToolInfo(PixelTool.drag, Icons.open_with_rounded, (s) => s.move, shortcut: 'H', pro: true);
  static final eyedropper =
      EditorToolInfo(PixelTool.eyedropper, Icons.colorize_outlined, (s) => s.eyedropper, shortcut: 'I');

  static final shapeTools = [line, curve, pen, rectangle, circle, ...extraShapes];
  static final selectTools = [rectSelect, ellipseSelect, lasso, wand];

  /// The desktop rail, top to bottom.
  static final rail = [
    EditorToolGroup('draw', [pencil, spray, textureBrush]),
    EditorToolGroup('erase', [eraser]),
    EditorToolGroup('fill', [fill, gradient, textureFill], dividerAfter: true),
    EditorToolGroup('shapes', shapeTools, dividerAfter: true),
    EditorToolGroup('select', selectTools),
    EditorToolGroup('move', [move], dividerAfter: true),
    EditorToolGroup('sample', [eyedropper]),
  ];

  /// The phone dock's tool slots. Selection, shapes and Move share one slot;
  /// the eyedropper lives in the color strip.
  static final dock = [
    EditorToolGroup('draw', [pencil, spray, textureBrush]),
    EditorToolGroup('erase', [eraser]),
    EditorToolGroup('fill', [fill, gradient, textureFill]),
    EditorToolGroup('select', [...selectTools, move, ...shapeTools]),
  ];
}

/// Picks the tool a group's tile stands for: the active tool if it belongs to
/// the group, else the one remembered for that group, else its first tool.
PixelTool representativeTool(EditorToolGroup group, PixelTool current, EditorToolMemory memory) {
  if (group.contains(current)) return current;
  for (final remembered in [memory.selection, memory.shape]) {
    if (group.contains(remembered)) return remembered;
  }
  return group.tools.first.tool;
}

/// Switches to a texture tool, asking for a texture first when none has been
/// used yet. [onTextureSelected] sets the tool and pushes the pattern.
void openTextureTool(
  BuildContext context,
  WidgetRef ref, {
  required bool isFill,
  required void Function(TexturePattern texture, BlendMode blendMode, bool isFill) onTextureSelected,
  bool forcePicker = false,
}) {
  final memory = ref.read(editorToolMemoryProvider);
  void apply(TexturePattern texture, BlendMode blendMode, bool fill) {
    ref.read(editorToolMemoryProvider.notifier).rememberTexture(texture, blendMode, fill);
    onTextureSelected(texture, blendMode, fill);
  }

  final texture = memory.texture;
  if (texture != null && !forcePicker) {
    apply(texture, memory.blendMode, isFill);
    return;
  }
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
        child: TextureBrushPanel(
          selectedTextureId: memory.texture?.id,
          blendMode: memory.blendMode,
          isFill: isFill,
          onBlendModeChanged: (_) {},
          onTextureSelected: (texture, blendMode, fill) {
            if (texture == null) return;
            Navigator.of(dialogContext).pop();
            apply(texture, blendMode, fill);
          },
        ),
      ),
    ),
  );
}

/// A rail tile or dock slot for one [EditorToolGroup].
class EditorToolGroupButton extends ConsumerStatefulWidget {
  const EditorToolGroupButton({
    super.key,
    required this.group,
    required this.currentTool,
    required this.onSelectTool,
    required this.onTextureSelected,
    this.proUnlocked = true,
    this.tileSize = 40,
    this.iconSize = 20,
    this.radius = 10,
    this.menuOffset = Offset.zero,
  });

  final EditorToolGroup group;
  final PixelTool currentTool;
  final ValueChanged<PixelTool> onSelectTool;
  final void Function(TexturePattern texture, BlendMode blendMode, bool isFill) onTextureSelected;

  /// Pro tools are shown but disabled without it.
  final bool proUnlocked;
  final double tileSize;
  final double iconSize;
  final double radius;

  /// Where the flyout opens relative to the tile (right of the rail, above
  /// the dock).
  final Offset menuOffset;

  @override
  ConsumerState<EditorToolGroupButton> createState() => _EditorToolGroupButtonState();
}

class _EditorToolGroupButtonState extends ConsumerState<EditorToolGroupButton> {
  final _menuKey = GlobalKey<PopupMenuButtonState<PixelTool>>();

  bool _available(EditorToolInfo info) => !info.pro || widget.proUnlocked;

  void _choose(PixelTool tool, {bool forcePicker = false}) {
    ref.read(editorToolMemoryProvider.notifier).rememberTool(tool);
    if (isTextureTool(tool)) {
      openTextureTool(
        context,
        ref,
        isFill: tool == PixelTool.textureFill,
        onTextureSelected: widget.onTextureSelected,
        forcePicker: forcePicker,
      );
      return;
    }
    widget.onSelectTool(tool);
  }

  void _openMenu() => _menuKey.currentState?.showButtonMenu();

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final group = widget.group;
    final memory = ref.watch(editorToolMemoryProvider);
    final shown = group.infoFor(representativeTool(group, widget.currentTool, memory));
    final active = group.contains(widget.currentTool);

    final button = EditorIconButton(
      key: ValueKey('editor-tool-${group.id}'),
      icon: shown.icon,
      label: shown.label(strings),
      shortcut: shown.shortcut,
      selected: active,
      hasFlyout: group.hasFlyout,
      tileSize: widget.tileSize,
      iconSize: widget.iconSize,
      radius: widget.radius,
      onLongPress: group.hasFlyout ? _openMenu : null,
      onPressed: !_available(shown)
          ? null
          : () {
              if (active && group.hasFlyout) {
                _openMenu();
              } else {
                _choose(shown.tool);
              }
            },
    );

    if (!group.hasFlyout) return button;

    return PopupMenuButton<PixelTool>(
      key: _menuKey,
      tooltip: '',
      // The tile opens the menu itself (key); a disabled wrapper adds no
      // second, unlabelled tap target for screen readers.
      enabled: false,
      offset: widget.menuOffset,
      initialValue: shown.tool,
      onSelected: (tool) => _choose(tool, forcePicker: isTextureTool(tool) && tool == widget.currentTool),
      itemBuilder: (context) => [
        for (final info in group.tools)
          PopupMenuItem<PixelTool>(
            key: ValueKey('editor-tool-option-${info.tool.name}'),
            value: info.tool,
            enabled: _available(info),
            height: 40,
            child: Row(
              children: [
                Icon(info.icon, size: 18, color: info.tool == widget.currentTool ? pv.accentText : null),
                const SizedBox(width: 12),
                Expanded(child: Text(info.label(strings))),
                if (info.pro && !widget.proUnlocked)
                  Text('PRO', style: pv.pixelAccent(size: 10, color: pv.accentText))
                else if (info.shortcut != null)
                  Text(info.shortcut!, style: pv.mono(size: 12, color: pv.textMuted)),
              ],
            ),
          ),
      ],
      child: button,
    );
  }
}
