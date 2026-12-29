import 'rig_curve_editor.dart';
import 'rig_panels.dart' show rigEasingName;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

import '../../../l10n/strings.dart';
import '../../../data/models/rig/rig.dart';
import '../../../pixel/rig/rig_editor_controller.dart';

/// Animate mode's bottom panel: a unified studio header, optional contextual
/// keyframe strip, inline curve editor drawer, and dope sheet (collapsing to a
/// compact one-thumb scrubber on mobile screens).
class RigTimeline extends StatefulWidget {
  const RigTimeline({
    super.key,
    required this.controller,
    required this.isPlaying,
    required this.onPlayPause,
    this.onPreviewGif,
    this.onPresets,
    this.onClearAnimations,
    this.onBeforeEdit,
  });

  final RigEditorController controller;
  final bool isPlaying;
  final VoidCallback onPlayPause;

  /// Renders the animation as a GIF to look at; the button is hidden when null.
  final VoidCallback? onPreviewGif;

  /// Opens the ready-made animations; the button is hidden when null.
  final VoidCallback? onPresets;
  final VoidCallback? onClearAnimations;
  final VoidCallback? onBeforeEdit;

  static const double _cell = 28;
  static const double _rowHeight = 24;
  static const double _labelWidth = 112;

  @override
  State<RigTimeline> createState() => _RigTimelineState();
}

class _RigTimelineState extends State<RigTimeline> {
  bool _showCurveDrawer = false;
  bool _mobileExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < 760;
    final controller = widget.controller;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final clip = controller.activeClip;
        final rows = controller.tree;
        final chains = controller.rig.ikChains;
        final rowsHeight = (rows.length + chains.length + 1) * RigTimeline._rowHeight;
        final showContextStrip = controller.hasFrameSelection || controller.hasPendingPose;

        if (compact && !_mobileExpanded) {
          return _MobileScrubberBar(
            controller: controller,
            isPlaying: widget.isPlaying,
            onPlayPause: widget.onPlayPause,
            onBeforeEdit: widget.onBeforeEdit,
            onPresets: widget.onPresets,
            onPreviewGif: widget.onPreviewGif,
            onExpand: () => setState(() => _mobileExpanded = true),
          );
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _UnifiedHeader(
                controller: controller,
                isPlaying: widget.isPlaying,
                showCurveDrawer: _showCurveDrawer,
                onToggleCurveDrawer: () => setState(() => _showCurveDrawer = !_showCurveDrawer),
                onCollapseMobile: compact ? () => setState(() => _mobileExpanded = false) : null,
                onPlayPause: widget.onPlayPause,
                onPreviewGif: widget.onPreviewGif,
                onPresets: widget.onPresets,
                onClearAnimations: widget.onClearAnimations ?? controller.clearAnimations,
                onBeforeEdit: widget.onBeforeEdit,
              ),
              if (showContextStrip)
                _KeyEditBar(controller: controller, onBeforeEdit: widget.onBeforeEdit),
              if (_showCurveDrawer)
                _InlineCurveDrawer(controller: controller, onBeforeEdit: widget.onBeforeEdit),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: rowsHeight.clamp(RigTimeline._rowHeight * 2, 180).toDouble()),
                child: rows.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          Strings.of(context).rigAddBonesHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: RigTimeline._labelWidth,
                              child: Column(
                                children: [
                                  const SizedBox(height: RigTimeline._rowHeight),
                                  for (final row in rows)
                                    _Label(controller: controller, bone: row.bone, depth: row.depth),
                                  for (final chain in chains) _IkLabel(controller: controller, chain: chain),
                                ],
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Column(
                                  children: [
                                    _Ruler(
                                      controller: controller,
                                      frames: clip.length,
                                      onBeforeEdit: widget.onBeforeEdit,
                                    ),
                                    for (final row in rows)
                                      _BoneTrack(
                                          controller: controller,
                                          bone: row.bone,
                                          frames: clip.length,
                                          onBeforeEdit: widget.onBeforeEdit),
                                    for (final chain in chains)
                                      _IkTrack(
                                          controller: controller,
                                          chain: chain,
                                          frames: clip.length,
                                          onBeforeEdit: widget.onBeforeEdit),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Compact one-thumb scrubber shown on narrow mobile viewports when the full
/// dope sheet is collapsed.
class _MobileScrubberBar extends StatelessWidget {
  const _MobileScrubberBar({
    required this.controller,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onExpand,
    this.onBeforeEdit,
    this.onPresets,
    this.onPreviewGif,
  });

  final RigEditorController controller;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onExpand;
  final VoidCallback? onBeforeEdit;
  final VoidCallback? onPresets;
  final VoidCallback? onPreviewGif;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clip = controller.activeClip;
    return DecoratedBox(
      key: const ValueKey('rig-mobile-scrubber'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: isPlaying ? Strings.of(context).pause : Strings.of(context).play,
                  icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 20),
                  onPressed: onPlayPause,
                ),
                Expanded(
                  child: Slider(
                    value: controller.time.toDouble().clamp(0, (clip.length - 1).clamp(1, 240).toDouble()),
                    min: 0,
                    max: (clip.length - 1).clamp(1, 240).toDouble(),
                    divisions: (clip.length - 1).clamp(1, 240),
                    onChanged: clip.length > 1
                        ? (v) {
                            onBeforeEdit?.call();
                            controller.setTime(v.round());
                          }
                        : null,
                  ),
                ),
                Text(
                  '${controller.time + 1}/${clip.length}',
                  style: theme.textTheme.labelSmall?.copyWith(fontFamily: 'monospace'),
                ),
                if (controller.selectedBoneId != null)
                  IconButton(
                    tooltip: Strings.of(context).rigAddKey,
                    icon: const Icon(Icons.diamond_outlined, size: 18),
                    onPressed: () {
                      onBeforeEdit?.call();
                      controller.keyBone(controller.selectedBoneId!);
                    },
                  ),
                if (onPresets != null)
                  IconButton(
                    key: const ValueKey('motion-presets-button'),
                    tooltip: Strings.of(context).rigAnimationsTitle,
                    icon: const Icon(Icons.movie_filter_outlined, size: 18),
                    onPressed: onPresets,
                  ),
                IconButton(
                  key: const ValueKey('rig-timeline-expand'),
                  tooltip: 'Expand timeline',
                  icon: const Icon(Icons.expand_less, size: 20),
                  onPressed: onExpand,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline bezier curve editor docked directly inside the timeline so animators
/// can shape easing with live canvas feedback.
class _InlineCurveDrawer extends StatelessWidget {
  const _InlineCurveDrawer({required this.controller, this.onBeforeEdit});

  final RigEditorController controller;
  final VoidCallback? onBeforeEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = Strings.of(context);
    final boneId = controller.selectedBoneId;
    final chain = controller.selectedIkChain;
    final boneKey = boneId == null ? null : controller.keyAt(boneId, controller.time);
    final ikKey = chain == null ? null : controller.ikKeyAt(chain.id, controller.time);

    final activeCurve = boneKey != null
        ? (boneKey.curve ?? curveOfEasing(boneKey.easing))
        : ikKey != null
            ? (ikKey.curve ?? curveOfEasing(ikKey.easing))
            : null;

    void apply(EasingCurve curve) {
      onBeforeEdit?.call();
      if (boneKey != null && boneId != null) {
        controller.setKeyCurve(boneId, controller.time, curve);
      } else if (ikKey != null && chain != null) {
        controller.setIkKeyCurve(chain.id, controller.time, curve);
      }
    }

    final presets = <(String, EasingCurve)>[
      (strings.rigEasingLinear, EasingCurve.linear),
      (strings.rigEasingIn, EasingCurve.easeIn),
      (strings.rigEasingOut, EasingCurve.easeOut),
      (strings.rigEasingInOut, EasingCurve.easeInOut),
      (strings.rigCurveOvershoot, EasingCurve(.34, 1.56, .64, 1)),
      (strings.rigCurveAnticipate, EasingCurve(.36, 0, .66, -.56)),
    ];

    return Container(
      key: const ValueKey('rig-inline-curve-drawer'),
      height: 136,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
      ),
      child: activeCurve == null
          ? Center(
              child: Text(
                'Select a keyed frame on a bone or IK chain to edit its easing curve.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          : Row(
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: RigCurveGraph(curve: activeCurve, onChanged: apply),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'cubic-bezier(${activeCurve.x1.toStringAsFixed(2)}, ${activeCurve.y1.toStringAsFixed(2)}, '
                        '${activeCurve.x2.toStringAsFixed(2)}, ${activeCurve.y2.toStringAsFixed(2)})',
                        style: theme.textTheme.labelSmall?.copyWith(fontFamily: 'monospace'),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final (name, preset) in presets)
                            ActionChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(name, style: theme.textTheme.labelSmall),
                              onPressed: () => apply(preset),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _UnifiedHeader extends StatelessWidget {
  const _UnifiedHeader({
    required this.controller,
    required this.isPlaying,
    required this.showCurveDrawer,
    required this.onToggleCurveDrawer,
    required this.onPlayPause,
    required this.onPreviewGif,
    required this.onPresets,
    required this.onClearAnimations,
    this.onCollapseMobile,
    this.onBeforeEdit,
  });

  final RigEditorController controller;
  final bool isPlaying;
  final bool showCurveDrawer;
  final VoidCallback onToggleCurveDrawer;
  final VoidCallback onPlayPause;
  final VoidCallback? onPreviewGif;
  final VoidCallback? onPresets;
  final VoidCallback onClearAnimations;
  final VoidCallback? onCollapseMobile;
  final VoidCallback? onBeforeEdit;

  Future<void> _nameClip(BuildContext context, {required bool creating}) async {
    onBeforeEdit?.call();
    var value = creating ? 'Animation' : controller.activeClip.name;
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(creating ? Strings.of(context).rigNewClip : Strings.of(context).rigRenameClip),
        content: TextFormField(
          key: const ValueKey('rig-clip-name'),
          initialValue: value,
          autofocus: true,
          decoration: InputDecoration(labelText: Strings.of(context).rigClipName),
          onChanged: (text) => value = text,
          onFieldSubmitted: (text) {
            if (text.trim().isNotEmpty) Navigator.pop(context, text.trim());
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(Strings.of(context).cancel)),
          FilledButton(
            onPressed: () {
              if (value.trim().isNotEmpty) Navigator.pop(context, value.trim());
            },
            child: Text(creating ? Strings.of(context).create : Strings.of(context).save),
          ),
        ],
      ),
    );
    if (name == null || !context.mounted) return;
    if (creating) {
      controller.createClip(name);
    } else {
      controller.renameClip(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clip = controller.activeClip;
    final clips = controller.rig.clips.isEmpty ? [clip] : controller.rig.clips;
    final selected = controller.selectedBoneId;
    final frozen = selected != null && controller.hasJointFreeze(selected);
    final mono = theme.textTheme.labelSmall?.copyWith(fontFamily: 'monospace');
    final btnStyle = IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const Size(28, 28),
      fixedSize: const Size(28, 28),
      padding: EdgeInsets.zero,
    );

    return Container(
      height: 40,
      color: theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          if (onCollapseMobile != null) ...[
            const SizedBox(width: 4),
            IconButton(
              key: const ValueKey('rig-timeline-collapse'),
              style: btnStyle,
              tooltip: 'Collapse timeline',
              icon: const Icon(Icons.expand_more, size: 19),
              onPressed: onCollapseMobile,
            ),
            const _Sep(),
          ],
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
            const SizedBox(width: 6),
            // Clip selector + actions
            Icon(Icons.video_library_outlined, size: 15, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                key: const ValueKey('rig-clip-picker'),
                value: clip.id,
                isDense: true,
                dropdownColor: theme.colorScheme.surface,
                style: theme.textTheme.bodySmall,
                // The button does not pass a width limit on to its label, so
                // the label is capped here to let long names ellipsize.
                selectedItemBuilder: (_) => [
                  for (final c in clips)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 100),
                      child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ],
                items: [
                  for (final c in clips)
                    DropdownMenuItem(value: c.id, child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (id) {
                  if (id != null) {
                    onBeforeEdit?.call();
                    controller.selectClip(id);
                  }
                },
              ),
            ),
            IconButton(
              key: const ValueKey('rig-new-clip'),
              style: btnStyle,
              tooltip: Strings.of(context).rigNewClip,
              icon: const Icon(Icons.add, size: 16),
              onPressed: () => _nameClip(context, creating: true),
            ),
            SizedBox(
              width: 26,
              height: 28,
              child: PopupMenuButton<String>(
                key: const ValueKey('rig-clip-actions'),
                padding: EdgeInsets.zero,
                tooltip: Strings.of(context).rigClipActions,
                icon: const Icon(Icons.more_horiz, size: 16),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'duplicate', child: Text(Strings.of(context).rigDuplicateClip)),
                  PopupMenuItem(value: 'rename', child: Text(Strings.of(context).rigRenameClipItem)),
                  PopupMenuItem(
                    value: 'delete',
                    enabled: controller.rig.clips.isNotEmpty,
                    child: Text(Strings.of(context).rigDeleteClip),
                  ),
                ],
                onSelected: (action) {
                  onBeforeEdit?.call();
                  if (action == 'duplicate') controller.duplicateClip();
                  if (action == 'rename') _nameClip(context, creating: false);
                  if (action == 'delete') controller.deleteClip();
                },
              ),
            ),
            const _Sep(),
            // Playback controls
            IconButton(
              style: btnStyle,
              tooltip: isPlaying ? Strings.of(context).pause : Strings.of(context).play,
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, size: 18),
              onPressed: onPlayPause,
            ),
            IconButton(
              key: const ValueKey('rig-auto-key'),
              style: btnStyle,
              tooltip: controller.autoKey ? Strings.of(context).rigAutoKeyOn : Strings.of(context).rigAutoKeyOff,
              isSelected: controller.autoKey,
              color: controller.autoKey ? theme.colorScheme.error : null,
              icon: Icon(controller.autoKey ? Icons.fiber_manual_record : Icons.fiber_manual_record_outlined, size: 17),
              onPressed: () => controller.autoKey = !controller.autoKey,
            ),
            IconButton(
              style: btnStyle,
              tooltip: Strings.of(context).rigPrevFrame,
              icon: const Icon(Icons.skip_previous, size: 17),
              onPressed: controller.time > 0 ? () => controller.setTime(controller.time - 1) : null,
            ),
            SizedBox(
              width: 56,
              child: Text('${controller.time + 1} / ${clip.length}', textAlign: TextAlign.center, style: mono),
            ),
            IconButton(
              style: btnStyle,
              tooltip: Strings.of(context).rigNextFrame,
              icon: const Icon(Icons.skip_next, size: 17),
              onPressed: controller.time < clip.length - 1 ? () => controller.setTime(controller.time + 1) : null,
            ),
            const _Sep(),
            _Stepper(
              label: Strings.of(context).rigFrames,
              value: clip.length,
              onChanged: (delta) => controller.setClipLength(clip.length + delta),
            ),
            const SizedBox(width: 4),
            _Stepper(
              label: Strings.of(context).fps,
              value: clip.fps,
              onChanged: (delta) => controller.setFps(clip.fps + delta),
            ),
            IconButton(
              style: btnStyle,
              tooltip: clip.loop ? Strings.of(context).rigLooping : Strings.of(context).rigPlaysOnce,
              isSelected: clip.loop,
              icon: Icon(clip.loop ? Icons.repeat_on : Icons.repeat, size: 17),
              onPressed: () => controller.setLoop(!clip.loop),
            ),
            const _Sep(),
            // Inline Curve Drawer toggle
            IconButton(
              key: const ValueKey('rig-curve-drawer-toggle'),
              style: btnStyle,
              tooltip: 'Curve editor',
              isSelected: showCurveDrawer,
              icon: Icon(Icons.show_chart, size: 17, color: showCurveDrawer ? theme.colorScheme.primary : null),
              onPressed: onToggleCurveDrawer,
            ),
            // Range selection & quick pose actions
            IconButton(
              key: const ValueKey('rig-select-frames'),
              style: btnStyle,
              tooltip: Strings.of(context).rigSelectRange,
              isSelected: controller.rangeSelectionEnabled,
              icon: const Icon(Icons.select_all, size: 17),
              onPressed: controller.toggleFrameSelection,
            ),
            SizedBox(
              width: 26,
              height: 28,
              child: PopupMenuButton<bool>(
                key: const ValueKey('rig-mirror-pose'),
                padding: EdgeInsets.zero,
                tooltip: Strings.of(context).rigMirrorFramePose,
                enabled: controller.canMirrorPose,
                icon: const Icon(Icons.flip, size: 17),
                onSelected: (reflect) {
                  onBeforeEdit?.call();
                  controller.mirrorPose(reflect: reflect);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: false, child: Text(Strings.of(context).rigSwapLeftRight)),
                  PopupMenuItem(value: true, child: Text(Strings.of(context).rigMirrorCentre)),
                ],
              ),
            ),
            if (controller.hasLoopSeamIssue)
              TextButton.icon(
                key: const ValueKey('rig-fix-loop'),
                style: TextButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 28),
                ),
                onPressed: () {
                  onBeforeEdit?.call();
                  controller.fixLoopSeam();
                },
                icon: const Icon(Icons.sync_problem, size: 14),
                label: Text(Strings.of(context).rigFixLoop),
              ),
            IconButton(
              style: btnStyle,
              tooltip: Strings.of(context).rigCopyPose,
              icon: const Icon(Icons.copy_all, size: 17),
              onPressed: controller.copyPose,
            ),
            IconButton(
              style: btnStyle,
              tooltip: Strings.of(context).rigPastePose,
              icon: const Icon(Icons.paste, size: 17),
              onPressed: controller.canPastePose ? controller.pastePose : null,
            ),
            IconButton(
              key: const ValueKey('rig-freeze-joint'),
              style: btnStyle,
              tooltip: frozen ? Strings.of(context).rigUnfreezeRange : Strings.of(context).rigFreezeRange,
              icon: Icon(frozen ? Icons.lock : Icons.lock_open, size: 17),
              onPressed: selected == null
                  ? null
                  : () {
                      onBeforeEdit?.call();
                      frozen ? controller.unfreezeJoint(selected) : controller.freezeJoint(selected);
                    },
            ),
            IconButton(
              key: const ValueKey('rig-plant-foot'),
              style: btnStyle,
              tooltip: Strings.of(context).rigPlantFoot,
              icon: const Icon(Icons.push_pin_outlined, size: 17),
              onPressed: controller.canPlantFoot
                  ? () {
                      onBeforeEdit?.call();
                      controller.plantFoot();
                    }
                  : null,
            ),
            IconButton(
              key: const ValueKey('rig-release-foot'),
              style: btnStyle,
              tooltip: Strings.of(context).rigReleaseFoot,
              icon: const Icon(Icons.pin_end_outlined, size: 17),
              onPressed: controller.hasFootPlant
                  ? () {
                      onBeforeEdit?.call();
                      controller.releaseFootPlant();
                    }
                  : null,
            ),
            IconButton(
              key: const ValueKey('clear-rig-animations'),
              style: btnStyle,
              tooltip: Strings.of(context).rigClearAll,
              icon: const Icon(Icons.delete_sweep_outlined, size: 17),
              onPressed: controller.canClearAnimations ? onClearAnimations : null,
            ),
            const _Sep(),
            if (onPresets != null)
              IconButton(
                key: const ValueKey('motion-presets-button'),
                style: btnStyle,
                tooltip: Strings.of(context).rigAnimationsTitle,
                icon: const Icon(Icons.movie_filter_outlined, size: 17),
                onPressed: onPresets,
              ),
            if (onPreviewGif != null)
              IconButton(
                style: btnStyle,
                tooltip: Strings.of(context).rigPreviewGif,
                icon: const Icon(Icons.gif_box_outlined, size: 17),
                onPressed: onPreviewGif,
              ),
            const SizedBox(width: 4),
          ],
        ),
      ),
          ),
        ],
      ),
    );
  }
}

class _Sep extends StatelessWidget {
  const _Sep();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 18,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
      );
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.onChanged});

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stepStyle = IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: const Size(22, 24),
      fixedSize: const Size(22, 24),
      padding: EdgeInsets.zero,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        IconButton(
          style: stepStyle,
          tooltip: Strings.of(context).rigFewer(label),
          icon: const Icon(Icons.remove, size: 13),
          onPressed: () => onChanged(-1),
        ),
        SizedBox(
          width: 22,
          child: Text('$value',
              textAlign: TextAlign.center, style: theme.textTheme.labelSmall?.copyWith(fontFamily: 'monospace')),
        ),
        IconButton(
          style: stepStyle,
          tooltip: Strings.of(context).rigMore(label),
          icon: const Icon(Icons.add, size: 13),
          onPressed: () => onChanged(1),
        ),
      ],
    );
  }
}

class _Ruler extends StatelessWidget {
  const _Ruler({required this.controller, required this.frames, this.onBeforeEdit});

  final RigEditorController controller;
  final int frames;
  final VoidCallback? onBeforeEdit;

  void _scrub(double localDx) {
    final frame = (localDx / RigTimeline._cell).floor().clamp(0, frames - 1);
    onBeforeEdit?.call();
    controller.setTime(frame);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (d) => _scrub(d.localPosition.dx),
      onHorizontalDragUpdate: (d) => _scrub(d.localPosition.dx),
      child: SizedBox(
        height: RigTimeline._rowHeight,
        child: Row(
          children: [
            for (var i = 0; i < frames; i++)
              InkWell(
                key: ValueKey('frame-$i'),
                onTap: () => controller.selectTimelineFrame(i, extend: HardwareKeyboard.instance.isShiftPressed),
                onLongPress: () {
                  if (!controller.rangeSelectionEnabled) controller.toggleFrameSelection();
                  controller.selectFrameRange(i, i);
                  controller.selectTimelineFrame(i, extend: HardwareKeyboard.instance.isShiftPressed);
                },
                child: Container(
                  width: RigTimeline._cell,
                  alignment: Alignment.center,
                  color: controller.frameInSelection(i) ? theme.colorScheme.primaryContainer : null,
                  child: Container(
                    width: i == controller.time ? 22 : null,
                    height: i == controller.time ? 20 : null,
                    alignment: Alignment.center,
                    decoration: i == controller.time
                        ? BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(10))
                        : null,
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                        color: controller.frameInSelection(i)
                            ? theme.colorScheme.onPrimaryContainer
                            : i == controller.time
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant,
                        fontWeight: i == controller.time ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.controller, required this.bone, required this.depth});

  final RigEditorController controller;
  final Bone bone;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = controller.selectedBoneId == bone.id;
    return InkWell(
      onTap: () => controller.selectBone(bone.id),
      child: Container(
        height: RigTimeline._rowHeight,
        alignment: Alignment.centerLeft,
        padding: EdgeInsets.only(left: 10 + depth * 10.0, right: 4),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary.withValues(alpha: 0.14) : null,
          border: Border(
            left: BorderSide(color: selected ? theme.colorScheme.primary : Colors.transparent, width: 2),
            bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.25), width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.account_tree_outlined,
                size: 12, color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                bone.name,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: selected ? theme.colorScheme.primary : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoneTrack extends StatelessWidget {
  const _BoneTrack({required this.controller, required this.bone, required this.frames, this.onBeforeEdit});
  final VoidCallback? onBeforeEdit;

  final RigEditorController controller;
  final Bone bone;
  final int frames;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = controller.selectedBoneId == bone.id;
    final keys = controller.keyTimes(bone.id);
    final orderKeys = controller.orderKeyTimes(bone.id);
    final swapKeys = controller.swapKeyTimes(bone.id);
    final driven = controller.isIkDriven(bone.id);

    return Container(
      height: RigTimeline._rowHeight,
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.primary.withValues(alpha: 0.08) : null,
        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.25), width: 0.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < frames; i++)
            _KeyDrag(
                controller: controller,
                boneId: bone.id,
                frame: i,
                onBeforeEdit: onBeforeEdit,
                enabled: keys.contains(i) || controller.jointFrozenAt(bone.id, i),
                child: InkWell(
                  key: ValueKey('cell-${bone.id}-$i'),
                  onTap: () {
                    controller.selectBone(bone.id);
                    controller.selectTimelineFrame(i, extend: HardwareKeyboard.instance.isShiftPressed);
                  },
                  child: Container(
                    width: RigTimeline._cell,
                    height: RigTimeline._rowHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: controller.frameInSelection(i)
                          ? theme.colorScheme.primaryContainer
                          : i == controller.time
                              ? theme.colorScheme.primary.withValues(alpha: 0.12)
                              : null,
                      border: Border(
                        left: i == controller.time
                            ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
                            : BorderSide(color: theme.dividerColor.withValues(alpha: 0.35), width: 0.5),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (controller.jointFrozenAt(bone.id, i))
                          Icon(Icons.lock,
                              key: ValueKey('frozen-${bone.id}-$i'),
                              size: 12,
                              color: controller.frameInSelection(i)
                                  ? theme.colorScheme.onPrimaryContainer
                                  : theme.colorScheme.primary)
                        else if (keys.contains(i))
                          Opacity(
                            // An IK chain steering this bone overrides its own keys.
                            opacity: driven ? 0.35 : 1,
                            child: Transform.rotate(
                              angle: 0.785398,
                              child: Container(
                                key: ValueKey('key-${bone.id}-$i'),
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: controller.keyAt(bone.id, i)?.easing == RigEasing.stepped
                                      ? theme.colorScheme.tertiary
                                      : controller.keyAt(bone.id, i)?.curve != null
                                          ? theme.colorScheme.secondary
                                          : theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                      color: i == controller.time ? Colors.white : Colors.black.withValues(alpha: 0.5),
                                      width: i == controller.time ? 1.5 : 0.5),
                                ),
                              ),
                            ),
                          ),
                        if (orderKeys.contains(i) || swapKeys.contains(i))
                          Positioned(
                            bottom: 2,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (orderKeys.contains(i))
                                  Container(
                                    key: ValueKey('orderkey-${bone.id}-$i'),
                                    width: 6,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.secondary,
                                      borderRadius: BorderRadius.circular(1.5),
                                    ),
                                  ),
                                if (orderKeys.contains(i) && swapKeys.contains(i)) const SizedBox(width: 2),
                                if (swapKeys.contains(i))
                                  Container(
                                    key: ValueKey('swapkey-${bone.id}-$i'),
                                    width: 6,
                                    height: 3,
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.tertiary,
                                      borderRadius: BorderRadius.circular(1.5),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _IkLabel extends StatelessWidget {
  const _IkLabel({required this.controller, required this.chain});

  final RigEditorController controller;
  final IkChain chain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = controller.selectedIkChain?.id == chain.id;
    return InkWell(
      onTap: () => controller.selectIkChain(chain.id),
      child: Container(
        height: RigTimeline._rowHeight,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 10, right: 4),
        color: selected ? theme.colorScheme.tertiary.withValues(alpha: 0.14) : null,
        child: Row(
          children: [
            Icon(Icons.gps_fixed, size: 12, color: theme.colorScheme.tertiary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                chain.name,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the chain's target is keyed.
class _IkTrack extends StatelessWidget {
  const _IkTrack({required this.controller, required this.chain, required this.frames, this.onBeforeEdit});
  final VoidCallback? onBeforeEdit;

  final RigEditorController controller;
  final IkChain chain;
  final int frames;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = controller.selectedIkChain?.id == chain.id;
    final keys = controller.ikKeyTimes(chain.id);

    return Container(
      height: RigTimeline._rowHeight,
      color: selected ? theme.colorScheme.tertiary.withValues(alpha: 0.08) : null,
      child: Row(
        children: [
          for (var i = 0; i < frames; i++)
            _KeyDrag(
                controller: controller,
                boneId: chain.tipBoneId,
                chainId: chain.id,
                frame: i,
                onBeforeEdit: onBeforeEdit,
                enabled: keys.contains(i),
                child: InkWell(
                  key: ValueKey('ikcell-${chain.id}-$i'),
                  onTap: () {
                    controller.selectIkChain(chain.id);
                    controller.selectTimelineFrame(i, extend: HardwareKeyboard.instance.isShiftPressed);
                  },
                  child: Container(
                    width: RigTimeline._cell,
                    height: RigTimeline._rowHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: controller.frameInSelection(i)
                          ? theme.colorScheme.primaryContainer
                          : i == controller.time
                              ? theme.colorScheme.primary.withValues(alpha: 0.12)
                              : null,
                      border: Border(
                        left: i == controller.time
                            ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
                            : BorderSide(color: theme.dividerColor.withValues(alpha: 0.35), width: 0.5),
                      ),
                    ),
                    child: keys.contains(i)
                        ? Container(
                            key: ValueKey('ikkey-${chain.id}-$i'),
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              // A round key, to tell targets from bone keys at a glance.
                              shape: BoxShape.circle,
                              color: theme.colorScheme.tertiary,
                              border: Border.all(color: Colors.black.withValues(alpha: 0.5), width: 0.5),
                            ),
                          )
                        : null,
                  ),
                )),
        ],
      ),
    );
  }
}

class _KeyEditBar extends StatelessWidget {
  const _KeyEditBar({required this.controller, this.onBeforeEdit});
  final RigEditorController controller;
  final VoidCallback? onBeforeEdit;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);
    void edit(VoidCallback action) {
      onBeforeEdit?.call();
      action();
    }

    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.4))),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (c.hasPendingPose) ...[
              TextButton.icon(
                key: const ValueKey('rig-key-pending'),
                onPressed: c.keyPending,
                icon: const Icon(Icons.vpn_key, size: 14),
                label: Text(Strings.of(context).rigKeyPose),
              ),
              IconButton(
                key: const ValueKey('rig-discard-pending'),
                tooltip: Strings.of(context).rigDiscardUnkeyed,
                icon: const Icon(Icons.undo, size: 16),
                onPressed: c.discardPending,
              ),
              const _Sep(),
            ],
            if (c.hasFrameSelection) ...[
              _Stepper(
                label: Strings.of(context).rigFrom,
                value: c.rangeStart + 1,
                onChanged: (d) => c.selectFrameRange(c.rangeStart + d, c.rangeEnd),
              ),
              _Stepper(
                label: Strings.of(context).rigTo,
                value: c.rangeEnd + 1,
                onChanged: (d) => c.selectFrameRange(c.rangeStart, c.rangeEnd + d),
              ),
              IconButton(
                tooltip: Strings.of(context).rigMoveKeysLeftReplace,
                icon: const Icon(Icons.keyboard_arrow_left, size: 16),
                onPressed: c.rangeStart > 0 ? () => edit(() => c.moveFrameRange(-1)) : null,
              ),
              IconButton(
                tooltip: Strings.of(context).rigMoveKeysRightReplace,
                icon: const Icon(Icons.keyboard_arrow_right, size: 16),
                onPressed: c.rangeEnd < 239 ? () => edit(() => c.moveFrameRange(1)) : null,
              ),
              IconButton(
                key: const ValueKey('rig-duplicate-range'),
                tooltip: Strings.of(context).rigDuplicateFrames,
                icon: const Icon(Icons.copy, size: 16),
                onPressed: c.activeClip.length + c.rangeEnd - c.rangeStart + 1 <= 240
                    ? () => edit(c.duplicateFrameRange)
                    : null,
              ),
              IconButton(
                key: const ValueKey('rig-delete-range'),
                tooltip: Strings.of(context).rigDeleteFrames,
                icon: const Icon(Icons.delete_outline, size: 16),
                onPressed: () => edit(c.deleteFrameRange),
              ),
              const _Sep(),
            ],
            TextButton(
              key: const ValueKey('rig-track-scope'),
              onPressed: () => c.setTimelineScope(selectedOnly: !c.timelineSelectedTracksOnly),
              child: Text(c.timelineSelectedTracksOnly
                  ? Strings.of(context).rigSelectedTracks
                  : Strings.of(context).rigAllTracks),
            ),
            IconButton(
              tooltip: Strings.of(context).rigCopyKeys,
              icon: const Icon(Icons.copy, size: 16),
              onPressed: c.copyTimelineKeys,
            ),
            IconButton(
              tooltip: Strings.of(context).rigPasteKeys,
              icon: const Icon(Icons.content_paste, size: 16),
              onPressed: c.canPasteTimelineKeys ? () => edit(c.pasteTimelineKeys) : null,
            ),
            IconButton(
              tooltip: Strings.of(context).rigMoveKeysLeft,
              icon: const Icon(Icons.keyboard_arrow_left, size: 16),
              onPressed: () => edit(() => c.editTimelineKeys(delta: -1)),
            ),
            IconButton(
              tooltip: Strings.of(context).rigMoveKeysRight,
              icon: const Icon(Icons.keyboard_arrow_right, size: 16),
              onPressed: () => edit(() => c.editTimelineKeys(delta: 1)),
            ),
            IconButton(
              tooltip: Strings.of(context).rigDeleteKeys,
              icon: const Icon(Icons.delete_outline, size: 16),
              onPressed: () => edit(() => c.editTimelineKeys(delete: true)),
            ),
            PopupMenuButton<int>(
              tooltip: Strings.of(context).rigSetEasing,
              icon: const Icon(Icons.timeline, size: 16),
              itemBuilder: (_) => [
                for (final e in RigEasing.values)
                  PopupMenuItem(value: e.index, child: Text(rigEasingName(Strings.of(context), e))),
                PopupMenuItem(value: -1, child: Text(Strings.of(context).rigEasingCustom)),
              ],
              onSelected: (i) async {
                if (i >= 0) return edit(() => c.editTimelineKeys(easing: RigEasing.values[i]));
                final curve = await showEasingCurveDialog(context, EasingCurve.easeInOut);
                if (curve != null) edit(() => c.editTimelineKeys(curve: curve));
              },
            ),
            TextButton(
              onPressed: () => c.setTimelineScope(ripple: !c.rippleTimeline),
              child: Text(c.rippleTimeline ? Strings.of(context).rigRippleOn : Strings.of(context).rigRippleOff),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyDrag extends StatefulWidget {
  const _KeyDrag(
      {required this.controller,
      required this.boneId,
      this.chainId,
      required this.frame,
      required this.enabled,
      required this.child,
      this.onBeforeEdit});
  final RigEditorController controller;
  final String boneId;
  final String? chainId;
  final int frame;
  final bool enabled;
  final Widget child;
  final VoidCallback? onBeforeEdit;
  @override
  State<_KeyDrag> createState() => _KeyDragState();
}

class _KeyDragState extends State<_KeyDrag> {
  double _distance = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
        dragStartBehavior: DragStartBehavior.down,
        onHorizontalDragStart: !widget.enabled
            ? null
            : (_) {
                widget.onBeforeEdit?.call();
                _distance = 0;
                final c = widget.controller;
                if (widget.chainId != null) {
                  c.selectIkChain(widget.chainId);
                  return;
                }
                if (!c.selectedBoneIds.contains(widget.boneId)) c.selectBone(widget.boneId);
                c.setTimelineScope(selectedOnly: true);
                if (!c.frameInSelection(widget.frame)) c.selectFrameRange(widget.frame, widget.frame);
              },
        onHorizontalDragUpdate: !widget.enabled ? null : (e) => _distance += e.delta.dx,
        onHorizontalDragEnd: !widget.enabled
            ? null
            : (_) {
                final delta = (_distance / RigTimeline._cell).round();
                if (delta == 0) return;
                if (widget.chainId != null) {
                  widget.controller.moveIkKey(widget.chainId!, widget.frame, delta);
                } else {
                  widget.controller.editTimelineKeys(delta: delta);
                }
              },
        child: widget.child,
      );
}
