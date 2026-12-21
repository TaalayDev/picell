import 'package:picell/app/theme/atelier.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';

import '../../pixel/animation_frame_controller.dart';
import '../../pixel/image_painter.dart';
import '../../pixel/rig/rig_bake.dart';
import '../../data.dart';
import '../../l10n/strings.dart';
import '../../app/theme/theme.dart';
import '../utils/multi_selection.dart';
import '../widgets.dart';
import 'app_expandable.dart';
import 'panel_select_all_region.dart';

class AnimationTimeline extends HookWidget {
  const AnimationTimeline({
    super.key,
    required this.width,
    required this.height,
    required this.onSelectFrame,
    required this.onAddFrame,
    required this.onDeleteFrame,
    required this.onDurationChanged,
    required this.onFrameReordered,
    required this.onPlayPause,
    required this.onStop,
    required this.onNextFrame,
    required this.onPreviousFrame,
    required this.states,
    required this.frames,
    required this.selectedStateId,
    required this.selectedFrameId,
    required this.isPlaying,
    required this.settings,
    required this.onSettingsChanged,
    this.isExpanded = false,
    required this.onExpandChanged,
    required this.copyFrame,
    required this.onAddState,
    required this.onRenameState,
    required this.onDeleteState,
    required this.onDuplicateState,
    required this.onCopyState,
    required this.onSelectedStateChanged,
    this.onOpenRig,
    this.rigLocked = false,
    this.selectedFrameIds,
    this.onSelectFrames,
    this.onSelectAllFrames,
    this.onInteract,
    this.onRenameFrame,
    this.onReverseFrames,
    this.onMoveFramesToState,
    this.respectBottomSafeArea = false,
    this.headerHeight = 36,
    this.bodyHeight = 100,
    this.onionSkinEnabled = false,
    this.onToggleOnionSkin,
    this.rigBadge,
  });

  final int width;
  final int height;
  final Function(int) onSelectFrame;
  final VoidCallback onAddFrame;
  final Function(Set<int>) onDeleteFrame;
  final Function(Set<int>, int) onDurationChanged;
  final Function(Set<int>, int) onFrameReordered;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final VoidCallback onNextFrame;
  final VoidCallback onPreviousFrame;
  final List<AnimationStateModel> states;
  final List<AnimationFrame> frames;
  final int selectedStateId;
  final int selectedFrameId;
  final bool isPlaying;
  final AnimationSettings settings;
  final Function(AnimationSettings) onSettingsChanged;
  final bool isExpanded;
  final VoidCallback onExpandChanged;
  final Function(Set<int>) copyFrame;
  final Function(String) onAddState;
  final Function(int, String) onRenameState;
  final Function(int) onDeleteState;
  final Function(int) onDuplicateState;
  final Function(int) onCopyState;
  final Function(int) onSelectedStateChanged;

  /// Opens the bone rig editor for the selected animation; the button is
  /// hidden when null.
  final VoidCallback? onOpenRig;

  /// Marks the rig button as a Pro feature (a dot when there is no [rigBadge]).
  final bool rigLocked;

  /// Frames selected for bulk actions. Defaults to only [selectedFrameId].
  final Set<int>? selectedFrameIds;

  /// Handles a frame click with its modifiers (Ctrl/Cmd-click or long-press
  /// toggles, Shift-click extends a range). Without it the timeline only
  /// single-selects through [onSelectFrame].
  final void Function(int frameId, {required bool toggle, required bool extendRange})? onSelectFrames;

  /// Ctrl/Cmd+A inside the timeline.
  final VoidCallback? onSelectAllFrames;

  /// Any pointer down inside the timeline.
  final VoidCallback? onInteract;

  // Frame context menu actions; each item is hidden when its callback is null.
  final void Function(int frameId, String name)? onRenameFrame;
  final void Function(Set<int> frameIds)? onReverseFrames;

  /// Moves the frames to the animation, or copies them there when `copy`.
  final void Function(Set<int> frameIds, int stateId, bool copy)? onMoveFramesToState;

  /// Adds bottom safe-area clearance underneath the timeline when it sits at
  /// the bottom edge of the screen (e.g. desktop/tablet layouts without a
  /// bottom tools bar).
  final bool respectBottomSafeArea;

  /// The always-visible bar: 36 on wide windows (the collapsed height), 40 in
  /// the phone sheet.
  final double headerHeight;

  /// The frame strip under the bar while expanded: 100 on wide windows (136
  /// in all), 124 in the phone sheet (164).
  final double bodyHeight;

  /// Onion skin toggle in the bar; hidden when [onToggleOnionSkin] is null.
  final bool onionSkinEnabled;
  final VoidCallback? onToggleOnionSkin;

  /// A word beside the rig button, e.g. Trial or Pro, when the rig is locked.
  final String? rigBadge;

  @override
  Widget build(BuildContext context) {
    final activeFrame = frames.firstWhere((f) => f.id == selectedFrameId);
    final stateFrameIds =
        frames.where((frame) => frame.stateId == activeFrame.stateId).map((frame) => frame.id).toSet();
    var effectiveSelection = (selectedFrameIds ?? const {}).intersection(stateFrameIds);
    if (!effectiveSelection.contains(selectedFrameId)) {
      effectiveSelection = {selectedFrameId};
    }

    // [forceToggle] is the touch equivalent of Ctrl/Cmd-click (long-press).
    // Modifiers only apply within the active animation; a frame of another
    // animation is always selected alone.
    void selectFrame(int frameId, {bool forceToggle = false}) {
      final onSelectFrames = this.onSelectFrames;
      if (onSelectFrames == null) {
        onSelectFrame(frameId);
        return;
      }
      final clickedFrame = frames.firstWhere((frame) => frame.id == frameId);
      final sameState = clickedFrame.stateId == activeFrame.stateId;
      onSelectFrames(
        frameId,
        toggle: sameState && (forceToggle || isMultiSelectTogglePressed),
        extendRange: sameState && isRangeSelectPressed,
      );
    }

    final textController = useTextEditingController(
      text: activeFrame.duration.toString(),
    );
    final durationFocus = useFocusNode();
    // Show the active frame's duration unless the user is typing one.
    useEffect(() {
      if (!durationFocus.hasFocus) textController.text = '${activeFrame.duration}';
      return null;
    }, [activeFrame.id, activeFrame.duration]);

    // The duration applies to every selected frame on Enter or when the field
    // loses focus, as one undo step; invalid input reverts.
    void commitDuration() {
      final duration = int.tryParse(textController.text);
      if (duration == null || duration <= 0) {
        textController.text = '${activeFrame.duration}';
        return;
      }
      onDurationChanged(effectiveSelection, duration);
    }

    final commitRef = useRef(commitDuration)..value = commitDuration;
    useEffect(() {
      void onFocusChange() {
        if (!durationFocus.hasFocus) commitRef.value();
      }

      durationFocus.addListener(onFocusChange);
      return () => durationFocus.removeListener(onFocusChange);
    }, [durationFocus]);

    final bottomInset = respectBottomSafeArea ? MediaQuery.paddingOf(context).bottom : 0.0;
    final pv = context.pv;
    final stateFrames = [
      for (final frame in frames)
        if (frame.stateId == activeFrame.stateId) frame,
    ];

    return PanelSelectAllRegion(
      onSelectAll: () => onSelectAllFrames?.call(),
      onPointerDown: onInteract,
      child: Material(
        key: const ValueKey('editor-timeline'),
        color: pv.surface,
        child: DecoratedBox(
          decoration: context.atelier
              ? Atelier.plate(radius: 0)
              : BoxDecoration(border: Border(top: BorderSide(color: pv.divider))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMainControlBar(
                context,
                textController,
                durationFocus,
                commitDuration,
                effectiveSelection,
                activeFrame,
                stateFrames,
              ),
              AppExpandable(
                expand: isExpanded,
                duration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220),
                child: SizedBox(
                  key: const ValueKey('timeline-frames'),
                  height: bodyHeight,
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: _FramesGrid(
                      frames: stateFrames,
                      selectedFrameId: selectedFrameId,
                      selectedFrameIds: effectiveSelection,
                      onSelectFrame: selectFrame,
                      onReorderFrame: onFrameReordered,
                      onAddFrame: onAddFrame,
                      menu: _FrameMenuActions(
                        states: states,
                        onDuplicate: copyFrame,
                        onDelete: onDeleteFrame,
                        onDurationChanged: onDurationChanged,
                        onToggle: onSelectFrames == null ? null : (frameId) => selectFrame(frameId, forceToggle: true),
                        onRename: onRenameFrame,
                        onReverse: onReverseFrames,
                        onMoveToState: onMoveFramesToState,
                      ),
                      width: width,
                      height: height,
                    ),
                  ),
                ),
              ),
              if (bottomInset > 0) SizedBox(height: bottomInset),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainControlBar(
    BuildContext context,
    TextEditingController textController,
    FocusNode durationFocus,
    VoidCallback commitDuration,
    Set<int> selectedFrameIds,
    AnimationFrame activeFrame,
    List<AnimationFrame> stateFrames,
  ) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final activeState = states.where((s) => s.id == activeFrame.stateId).firstOrNull;

    return SizedBox(
      key: const ValueKey('timeline-header'),
      height: headerHeight,
      child: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final compact = maxWidth < 440;
            final ultraCompact = maxWidth < 380;
            final gap = compact ? 2.0 : 6.0;
            final horizontalPad = compact ? 2.0 : 6.0;
            final buttonSize = ultraCompact ? 30.0 : (compact ? 34.0 : 36.0);
            final durationWidth = ultraCompact ? 52.0 : (compact ? 56.0 : 64.0);
            final buttonHeight = math.min(36.0, headerHeight);
            final buttonConstraints = BoxConstraints.tightFor(width: buttonSize, height: buttonHeight);
            final frameIndex = stateFrames.indexWhere((f) => f.id == activeFrame.id);

            return IconButtonTheme(
              data: IconButtonThemeData(
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size(buttonSize, buttonHeight),
                  maximumSize: Size(buttonSize, buttonHeight),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: pv.textMuted,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          // Expand/collapse first, at the edge the eye starts from.
                          IconButton(
                            key: const ValueKey('timeline-expand'),
                            constraints: buttonConstraints,
                            padding: EdgeInsets.zero,
                            icon: Icon(isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up, size: 18),
                            onPressed: onExpandChanged,
                            tooltip: isExpanded ? strings.collapse : strings.expand,
                          ),
                          if (activeState != null)
                            Flexible(
                              child: _StatePill(
                                states: states,
                                active: activeState,
                                frameCount: stateFrames.length,
                                onSelect: onSelectedStateChanged,
                                onAdd: () => _showAddStateDialog(context),
                                onCopy: () => onCopyState(activeState.id),
                                onDelete: states.length > 1 ? () => onDeleteState(activeState.id) : null,
                              ),
                            ),
                          SizedBox(width: gap),
                          _PlaybackControls(
                            isPlaying: isPlaying,
                            showStepControls: maxWidth > 600,
                            buttonConstraints: buttonConstraints,
                            onPlayPause: onPlayPause,
                            onStop: onStop,
                            onNextFrame: onNextFrame,
                            onPreviousFrame: onPreviousFrame,
                          ),
                          if (!compact && frameIndex >= 0)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: gap),
                              child: Text(
                                '${frameIndex + 1}/${stateFrames.length}',
                                key: const ValueKey('timeline-frame-counter'),
                                style: pv.mono(size: 12, color: pv.textMuted),
                              ),
                            ),
                          if (onToggleOnionSkin != null && !ultraCompact)
                            IconButton(
                              key: const ValueKey('timeline-onion-skin'),
                              constraints: buttonConstraints,
                              padding: EdgeInsets.zero,
                              isSelected: onionSkinEnabled,
                              color: onionSkinEnabled ? pv.accentText : null,
                              style: IconButton.styleFrom(backgroundColor: onionSkinEnabled ? pv.accentMuted : null),
                              icon: const Icon(Icons.layers_outlined, size: 17),
                              onPressed: onToggleOnionSkin,
                              tooltip: strings.onionSkinTooltip,
                            ),
                          if (onOpenRig != null)
                            IconButton(
                              tooltip: strings.editorBoneRig,
                              key: const ValueKey('open-rig-editor'),
                              constraints: BoxConstraints.tightFor(
                                width: rigBadge != null && !compact ? buttonSize + 34 : buttonSize,
                                height: buttonHeight,
                              ),
                              padding: EdgeInsets.zero,
                              icon: rigBadge != null && !compact
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.accessibility_new, size: 17),
                                        const SizedBox(width: 3),
                                        _TinyBadge(label: rigBadge!),
                                      ],
                                    )
                                  : Badge(
                                      isLabelVisible: rigLocked || rigBadge != null,
                                      smallSize: 6,
                                      backgroundColor: pv.primary,
                                      child: const Icon(Icons.accessibility_new, size: 17),
                                    ),
                              onPressed: onOpenRig,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: gap),
                    if (selectedFrameIds.length > 1) ...[
                      Tooltip(
                        message: '${selectedFrameIds.length} frames selected',
                        child: Container(
                          key: const ValueKey('selected-frame-count'),
                          padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: pv.accentMuted,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.checklist, size: 13, color: pv.accentText),
                              const SizedBox(width: 3),
                              Text('${selectedFrameIds.length}', style: pv.mono(size: 11, color: pv.accentText)),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: gap),
                    ],
                    // Frame duration
                    SizedBox(
                      width: durationWidth,
                      child: TextFormField(
                        key: const ValueKey('frame-duration-field'),
                        controller: textController,
                        focusNode: durationFocus,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8, vertical: 0),
                          isDense: true,
                          suffix: Text('ms', style: pv.mono(size: 10, color: pv.textMuted)),
                        ),
                        style: pv.mono(size: 12, color: pv.textPrimary),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onFieldSubmitted: (_) => commitDuration(),
                      ),
                    ),
                    SizedBox(width: gap),
                    IconButton(
                      constraints: buttonConstraints,
                      padding: EdgeInsets.zero,
                      icon: const Icon(Feather.copy, size: 15),
                      onPressed: isExpanded ? () => copyFrame(selectedFrameIds) : null,
                      tooltip: strings.copyFrame,
                    ),
                    IconButton(
                      constraints: buttonConstraints,
                      padding: EdgeInsets.zero,
                      icon: const Icon(Feather.plus, size: 15),
                      onPressed: isExpanded ? onAddFrame : null,
                      tooltip: strings.addFrame,
                    ),
                    IconButton(
                      constraints: buttonConstraints,
                      padding: EdgeInsets.zero,
                      icon: Icon(Feather.trash, size: 15, color: isExpanded ? pv.err : null),
                      onPressed: isExpanded ? () => onDeleteFrame(selectedFrameIds) : null,
                      tooltip: strings.deleteFrame,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddStateDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.of(context).addAnimationState),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: Strings.of(context).stateName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(Strings.of(context).cancel),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                onAddState(controller.text);
                Navigator.of(context).pop();
              }
            },
            child: Text(Strings.of(context).add),
          ),
        ],
      ),
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  const _PlaybackControls({
    required this.isPlaying,
    required this.showStepControls,
    required this.buttonConstraints,
    required this.onPlayPause,
    required this.onStop,
    required this.onNextFrame,
    required this.onPreviousFrame,
  });

  final bool isPlaying;
  final bool showStepControls;
  final BoxConstraints buttonConstraints;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final VoidCallback onNextFrame;
  final VoidCallback onPreviousFrame;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showStepControls)
          IconButton(
            constraints: buttonConstraints,
            padding: EdgeInsets.zero,
            icon: const Icon(Feather.skip_back, size: 15),
            onPressed: onPreviousFrame,
            tooltip: Strings.of(context).previousFrame,
          ),
        IconButton(
          key: const ValueKey('timeline-play'),
          style: context.atelier
              ? IconButton.styleFrom(
                  backgroundColor: Atelier.brass,
                  foregroundColor: Atelier.iron,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)))
              : null,
          constraints: buttonConstraints,
          padding: EdgeInsets.zero,
          icon: Icon(isPlaying ? Feather.pause : Feather.play, size: 15),
          onPressed: onPlayPause,
          tooltip: isPlaying ? Strings.of(context).pause : Strings.of(context).play,
        ),
        if (showStepControls)
          IconButton(
            constraints: buttonConstraints,
            padding: EdgeInsets.zero,
            icon: const Icon(Feather.skip_forward, size: 15),
            onPressed: onNextFrame,
            tooltip: Strings.of(context).nextFrame,
          ),
      ],
    );
  }
}

/// The active animation as a pill: its name and frame count. Opens a menu to
/// switch animation, add one, copy it or delete it.
class _StatePill extends StatelessWidget {
  const _StatePill({
    required this.states,
    required this.active,
    required this.frameCount,
    required this.onSelect,
    required this.onAdd,
    required this.onCopy,
    this.onDelete,
  });

  final List<AnimationStateModel> states;
  final AnimationStateModel active;
  final int frameCount;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;
  final VoidCallback onCopy;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      // Too narrow for a readable name: leave the room to the transport.
      if (constraints.maxWidth < 44) return const SizedBox.shrink();
      return PopupMenuButton<VoidCallback>(
        key: const ValueKey('timeline-state-pill'),
        tooltip: active.name,
        position: PopupMenuPosition.over,
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          for (final state in states)
            PopupMenuItem<VoidCallback>(
              key: ValueKey('timeline-state-${state.id}'),
              value: () => onSelect(state.id),
              height: 36,
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: state.id == active.id ? Icon(Icons.check_rounded, size: 16, color: pv.accentText) : null,
                  ),
                  const SizedBox(width: 6),
                  Flexible(child: Text(state.name, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          const PopupMenuDivider(),
          PopupMenuItem<VoidCallback>(
            key: const ValueKey('timeline-state-add'),
            value: onAdd,
            height: 36,
            child: Row(children: [const Icon(Icons.add, size: 16), const SizedBox(width: 10), Text(strings.addState)]),
          ),
          PopupMenuItem<VoidCallback>(
            key: const ValueKey('timeline-state-copy'),
            value: onCopy,
            height: 36,
            child:
                Row(children: [const Icon(Feather.copy, size: 14), const SizedBox(width: 10), Text(strings.copyState)]),
          ),
          if (onDelete != null)
            PopupMenuItem<VoidCallback>(
              key: const ValueKey('timeline-state-delete'),
              value: onDelete,
              height: 36,
              child: Row(
                children: [const Icon(Feather.trash, size: 14), const SizedBox(width: 10), Text(strings.delete)],
              ),
            ),
        ],
        child: Container(
          height: 28,
          padding: const EdgeInsets.only(left: 10, right: 4),
          decoration: BoxDecoration(
            color: pv.surfaceHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: pv.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  active.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: pv.body(size: 12, color: pv.textPrimary, weight: FontWeight.w600),
                ),
              ),
              if (constraints.maxWidth >= 96) ...[
                const SizedBox(width: 6),
                Text('$frameCount', style: pv.pixelAccent(size: 12, color: pv.textMuted)),
              ],
              Icon(Icons.arrow_drop_down_rounded, size: 18, color: pv.textMuted),
            ],
          ),
        ),
      );
    });
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Container(
      key: const ValueKey('timeline-rig-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: pv.accentMuted, borderRadius: BorderRadius.circular(4)),
      child: Text(label.toUpperCase(), style: pv.mono(size: 9, color: pv.accentText)),
    );
  }
}

/// What the frame context menu can do. A null callback hides its item.
class _FrameMenuActions {
  const _FrameMenuActions({
    required this.states,
    required this.onDuplicate,
    required this.onDelete,
    required this.onDurationChanged,
    this.onToggle,
    this.onRename,
    this.onReverse,
    this.onMoveToState,
  });

  final List<AnimationStateModel> states;
  final void Function(Set<int> frameIds) onDuplicate;
  final void Function(Set<int> frameIds) onDelete;
  final void Function(Set<int> frameIds, int duration) onDurationChanged;
  final void Function(int frameId)? onToggle;
  final void Function(int frameId, String name)? onRename;
  final void Function(Set<int> frameIds)? onReverse;
  final void Function(Set<int> frameIds, int stateId, bool copy)? onMoveToState;
}

class _FramesGrid extends StatefulWidget {
  const _FramesGrid({
    required this.frames,
    required this.selectedFrameId,
    required this.selectedFrameIds,
    required this.onSelectFrame,
    required this.onReorderFrame,
    required this.menu,
    required this.width,
    required this.height,
    this.onAddFrame,
  });

  /// Shows a dashed add card after the last frame.
  final VoidCallback? onAddFrame;

  final List<AnimationFrame> frames;
  final int selectedFrameId;
  final Set<int> selectedFrameIds;
  final void Function(int frameId, {bool forceToggle}) onSelectFrame;
  final void Function(Set<int> draggedIds, int targetId) onReorderFrame;
  final _FrameMenuActions menu;
  final int width;
  final int height;

  @override
  State<_FramesGrid> createState() => _FramesGridState();
}

class _FramesGridState extends State<_FramesGrid> {
  // Frames being dragged; all of them fade, not only the one under the
  // pointer.
  Set<int> _dragging = const {};

  void _setDragging(Set<int> ids) {
    if (mounted) setState(() => _dragging = ids);
  }

  @override
  Widget build(BuildContext context) {
    final frames = widget.frames;
    if (frames.isEmpty) {
      return const SizedBox.shrink();
    }

    final aspectRatio = (widget.width > 0 && widget.height > 0) ? (widget.width / widget.height).clamp(0.5, 2.0) : 1.0;
    final frameIds = {for (final frame in frames) frame.id};
    final primary = Theme.of(context).colorScheme.primary;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      itemCount: frames.length + (widget.onAddFrame != null ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        if (index == frames.length) return _AddFrameCard(onPressed: widget.onAddFrame!);
        final frame = frames[index];
        final isSelected = widget.selectedFrameIds.contains(frame.id);
        final isActive = frame.id == widget.selectedFrameId;

        Widget card() => _FrameCard(
              frame: frame,
              index: index,
              isSelected: isSelected,
              isActive: isActive,
              width: widget.width,
              height: widget.height,
              aspectRatio: aspectRatio,
            );
        final thumbnail = Opacity(opacity: _dragging.contains(frame.id) ? 0.3 : 1, child: card());

        return SizedBox(
          width: _FrameCard.cardWidth,
          child: DragTarget<Set<int>>(
            key: ValueKey(frame.id),
            // Only frames of this animation can be dropped here.
            onWillAcceptWithDetails: (details) =>
                !details.data.contains(frame.id) && details.data.every(frameIds.contains),
            onAcceptWithDetails: (details) => widget.onReorderFrame(details.data, frame.id),
            builder: (context, candidates, _) {
              final draggedIds = isSelected ? widget.selectedFrameIds : {frame.id};
              // The block lands after this frame when it comes from before it,
              // otherwise before it (see reorderFramesByIds).
              final hovering = candidates.whereType<Set<int>>().firstOrNull;
              bool? insertAfter;
              if (hovering != null) {
                final first = frames.indexWhere((f) => hovering.contains(f.id));
                insertAfter = first >= 0 && first < index;
              }
              return Draggable<Set<int>>(
                data: draggedIds,
                onDragStarted: () {
                  if (!isSelected) widget.onSelectFrame(frame.id);
                  _setDragging(draggedIds);
                },
                onDragEnd: (_) => _setDragging(const {}),
                feedback: SizedBox(
                  width: (36 * aspectRatio).clamp(24.0, 72.0),
                  height: 36,
                  child: Material(
                    color: Colors.transparent,
                    child: Badge(
                      key: const ValueKey('dragged-frame-count'),
                      isLabelVisible: draggedIds.length > 1,
                      label: Text('${draggedIds.length}'),
                      child: _FrameThumbnail(
                        frame: frame,
                        isSelected: true,
                        isActive: true,
                        width: widget.width,
                        height: widget.height,
                      ),
                    ),
                  ),
                ),
                childWhenDragging: Opacity(opacity: 0.3, child: card()),
                child: Tooltip(
                  message: '${frame.name.isNotEmpty ? frame.name : 'Frame ${index + 1}'} (${frame.duration}ms)',
                  waitDuration: const Duration(milliseconds: 600),
                  child: Builder(
                    builder: (itemContext) => GestureDetector(
                      onSecondaryTapUp: (details) => _openMenu(itemContext, frame, details.globalPosition),
                      child: InkWell(
                        onTap: () => widget.onSelectFrame(frame.id),
                        // Touch has no right-click: long-press opens the menu,
                        // which also offers adding the frame to the selection.
                        onLongPress: () {
                          final box = itemContext.findRenderObject() as RenderBox;
                          _openMenu(itemContext, frame, box.localToGlobal(box.size.center(Offset.zero)));
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          clipBehavior: Clip.none,
                          fit: StackFit.expand,
                          children: [
                            thumbnail,
                            if (insertAfter != null)
                              Positioned(
                                key: const ValueKey('frame-insert-marker'),
                                top: 0,
                                bottom: 0,
                                left: insertAfter ? null : -4.5,
                                right: insertAfter ? -4.5 : null,
                                width: 3,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  /// Shows the frame menu at [position]. Actions apply to the selection when
  /// [frame] is part of it, otherwise to [frame] alone.
  Future<void> _openMenu(BuildContext context, AnimationFrame frame, Offset position) async {
    final menu = widget.menu;
    final isSelected = widget.selectedFrameIds.contains(frame.id);
    final ids = isSelected ? widget.selectedFrameIds : {frame.id};
    final count = ids.length;
    final s = Strings.of(context);
    // Frames of another animation can't join this selection.
    final inActiveAnimation = widget.frames.any((f) => f.id == widget.selectedFrameId);
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;

    PopupMenuItem<VoidCallback> item(String key, IconData icon, String label, VoidCallback action) {
      return PopupMenuItem<VoidCallback>(
        key: ValueKey('frame-menu-$key'),
        value: action,
        height: 36,
        child: Row(
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 10),
            // Animation names can be long; the menu is at most 280px wide.
            Flexible(
              child: Text(label, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );
    }

    final otherStates = menu.states.where((state) => state.id != frame.stateId).toList();
    final action = await showMenu<VoidCallback>(
      context: context,
      position: RelativeRect.fromRect(position & const Size(1, 1), Offset.zero & overlay.size),
      items: [
        if (menu.onToggle != null && inActiveAnimation && !isSelected)
          item('select', Icons.add_box_outlined, 'Add to selection', () => menu.onToggle!(frame.id)),
        if (menu.onToggle != null && isSelected && count > 1)
          item('deselect', Icons.indeterminate_check_box_outlined, 'Remove from selection',
              () => menu.onToggle!(frame.id)),
        item('duplicate', Feather.copy, count > 1 ? 'Duplicate $count frames' : s.copyFrame,
            () => menu.onDuplicate(ids)),
        item('duration', Icons.timer_outlined, 'Set duration…', () async {
          final value = await _promptText(
            context,
            title: count > 1 ? 'Duration of $count frames (ms)' : 'Duration (ms)',
            initial: '${frame.duration}',
            numeric: true,
          );
          final duration = int.tryParse(value ?? '');
          if (duration != null && duration > 0) menu.onDurationChanged(ids, duration);
        }),
        if (menu.onRename != null && count == 1)
          item('rename', Icons.edit_outlined, 'Rename…', () async {
            final name = await _promptText(context, title: 'Rename frame', initial: frame.name);
            if (name != null && name.trim().isNotEmpty) menu.onRename!(frame.id, name.trim());
          }),
        if (menu.onReverse != null && count > 1)
          item('reverse', Icons.swap_horiz, 'Reverse order', () => menu.onReverse!(ids)),
        if (menu.onMoveToState != null)
          for (final state in otherStates) ...[
            item('move-${state.id}', Icons.drive_file_move_outline, 'Move to ${state.name}',
                () => menu.onMoveToState!(ids, state.id, false)),
            item('copy-${state.id}', Icons.copy_all_outlined, 'Copy to ${state.name}',
                () => menu.onMoveToState!(ids, state.id, true)),
          ],
        const PopupMenuDivider(),
        item('delete', Feather.trash, count > 1 ? 'Delete $count frames' : s.deleteFrame, () => menu.onDelete(ids)),
      ],
    );
    action?.call();
  }

  Future<String?> _promptText(
    BuildContext context, {
    required String title,
    required String initial,
    bool numeric = false,
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => _TextPromptDialog(title: title, initial: initial, numeric: numeric),
    );
  }
}

/// A one-field dialog for the frame menu. It owns its controller so the
/// controller outlives the dialog's closing animation.
class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({required this.title, required this.initial, required this.numeric});

  final String title;
  final String initial;
  final bool numeric;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, style: const TextStyle(fontSize: 16)),
      content: TextField(
        key: const ValueKey('frame-menu-input'),
        controller: _controller,
        autofocus: true,
        keyboardType: widget.numeric ? TextInputType.number : TextInputType.text,
        inputFormatters: widget.numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(Strings.of(context).cancel),
        ),
        TextButton(
          key: const ValueKey('frame-menu-confirm'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// A 64 wide frame card: the thumbnail, then its number and duration.
class _FrameCard extends StatelessWidget {
  const _FrameCard({
    required this.frame,
    required this.index,
    required this.isSelected,
    required this.isActive,
    required this.width,
    required this.height,
    required this.aspectRatio,
  });

  static const double cardWidth = 64;

  final AnimationFrame frame;
  final int index;
  final bool isSelected;
  final bool isActive;
  final int width;
  final int height;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final labelColor = isActive ? pv.accentText : pv.textMuted;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: _FrameThumbnail(
                frame: frame,
                isSelected: isSelected,
                isActive: isActive,
                width: width,
                height: height,
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 14,
          child: Row(
            children: [
              Text('${index + 1}', style: pv.pixelAccent(size: 10, color: labelColor)),
              const Spacer(),
              Flexible(
                child: Text(
                  '${frame.duration}ms',
                  key: ValueKey('frame-duration-label-${frame.id}'),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: pv.mono(size: 10, color: labelColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddFrameCard extends StatelessWidget {
  const _AddFrameCard({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final label = Strings.of(context).addFrame;
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Tooltip(
        message: label,
        child: Semantics(
          button: true,
          label: label,
          child: InkWell(
            key: const ValueKey('timeline-add-card'),
            onTap: onPressed,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              width: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: pv.divider, width: 1.5),
              ),
              child: Icon(Icons.add_rounded, size: 20, color: pv.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}

class _FrameThumbnail extends StatelessWidget {
  const _FrameThumbnail({
    required this.frame,
    required this.isSelected,
    required this.isActive,
    required this.width,
    required this.height,
  });

  final AnimationFrame frame;
  final bool isSelected;
  final bool isActive;
  final int width;
  final int height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Semantics(
      key: ValueKey(
        'frame-${frame.id}-${isSelected ? 'selected' : 'unselected'}',
      ),
      selected: isSelected,
      focused: isActive,
      label: frame.name,
      child: CustomPaint(
          foregroundPainter: context.atelier ? const FilmEdge() : null,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: isActive ? 0.38 : 0.2),
                        blurRadius: isActive ? 5 : 3,
                        spreadRadius: isActive ? 1 : 0,
                      ),
                    ]
                  : null,
            ),
            // Draw the selection ring above the preview. A background decoration's
            // border is hidden by the edge-to-edge thumbnail image.
            foregroundDecoration: BoxDecoration(
              border: Border.all(
                color: isActive
                    ? primaryColor
                    : isSelected
                        ? primaryColor.withValues(alpha: 0.9)
                        : context.pv.divider,
                width: isActive || isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: PvCheckerboard(
                    cell: 6,
                    child: LayersPreview(
                      width: width,
                      height: height,
                      layers: frame.layers,
                      builder: (context, image) =>
                          image != null ? CustomPaint(painter: ImagePainter(image)) : const SizedBox.expand(),
                    ),
                  ),
                ),
                if (RigBakePlanner.isRigFrame(frame))
                  Positioned(
                    top: 2,
                    left: 2,
                    child: Container(
                      key: ValueKey('rig-badge-${frame.id}'),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.accessibility_new, size: 10, color: Colors.white),
                    ),
                  ),
              ],
            ),
          )),
    );
  }
}

// Future<void> showAnimationPreviewDialog(
//   BuildContext context, {
//   required List<AnimationFrame> frames,
//   required int width,
//   required int height,
// }) {
//   return showDialog(
//     context: context,
//     builder: (context) {
//       return AlertDialog(
//         content: Stack(
//           children: [
//             AnimationPreview(
//               frames: frames,
//               width: width,
//               height: height,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text(Strings.of(context).close),
//           ),
//         ],
//       );
//     },
//   );
// }

class AnimationPreview extends StatefulWidget {
  const AnimationPreview({
    super.key,
    required this.width,
    required this.height,
    required this.frames,
  });

  final List<AnimationFrame> frames;
  final int width;
  final int height;

  @override
  State<AnimationPreview> createState() => _AnimationPreviewState();
}

class _AnimationPreviewState extends State<AnimationPreview> {
  int _currentFrameIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _next();
  }

  void _next() {
    final frame = widget.frames[_currentFrameIndex];
    _timer?.cancel();
    _timer = Timer(
      Duration(milliseconds: frame.duration),
      () {
        setState(() {
          _currentFrameIndex = (_currentFrameIndex + 1) % widget.frames.length;
          _next();
        });
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _currentFrameIndex,
      children: [
        for (var frame in widget.frames)
          Container(
            width: (widget.width * 10).clamp(0, 400).toDouble(),
            height: (widget.height * 10).clamp(0, 400).toDouble(),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              color: Colors.white.withValues(alpha: 0.8),
            ),
            child: LayersPreview(
              width: widget.width,
              height: widget.height,
              layers: frame.layers,
              builder: (context, image) {
                return image != null
                    ? CustomPaint(painter: ImagePainter(image))
                    : const ColoredBox(color: Colors.white);
              },
            ),
          ),
      ],
    );
  }
}
