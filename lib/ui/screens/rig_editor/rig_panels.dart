import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../../../data/models/layer.dart';
import '../../../data/models/rig/rig.dart';
import '../../../pixel/rig/rig_editor_controller.dart';
import '../../../pixel/rig/rig_solver.dart';
import '../../../pixel/rig/rig_validator.dart';
import 'rig_canvas.dart' show boneInfluenceColor;
import 'rig_curve_editor.dart';
import 'rig_presets_dialogs.dart';
import 'rig_workflow_panel.dart';

/// Right-hand tabbed inspector of the rig editor:
/// - Setup mode: `Bones` | `Layers` | `Rigging`
/// - Animate mode: `Pose` | `IK` | `Poses`
class RigSidePanel extends StatefulWidget {
  const RigSidePanel({super.key, required this.controller});

  final RigEditorController controller;

  @override
  State<RigSidePanel> createState() => _RigSidePanelState();
}

class _RigSidePanelState extends State<RigSidePanel> {
  /// Sections the user folded away; kept for as long as the panel lives.
  final _folded = <String>{};
  int _setupTab = 0;
  int _animateTab = 0;

  RigEditorController get controller => widget.controller;

  /// A header that folds [body] away.
  List<Widget> _section(String id, String title, Widget body, {int? count}) {
    final pv = context.pv;
    return [
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: pv.surface,
          borderRadius: BorderRadius.circular(pv.cardRadius),
          border: Border.all(color: pv.divider),
        ),
        // Tiles in [body] paint on the nearest Material, which the fill above would hide.
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionHeader(
                title,
                count: count,
                folded: _folded.contains(id),
                onTap: () => setState(() => _folded.contains(id) ? _folded.remove(id) : _folded.add(id)),
              ),
              if (!_folded.contains(id)) body,
            ],
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isSetup = controller.mode == RigMode.setup;
        final activeTab = isSetup ? _setupTab : _animateTab;
        final boundCount = {for (final p in controller.rig.parts) p.layerKey}.length;
        final rigToolsCount = controller.rig.ikChains.length + controller.rig.attachments.length;

        final tabs = isSetup
            ? [
                _InspectorTab(
                  key: const ValueKey('rig-tab-bones'),
                  label: strings.rigSectionBones,
                  count: controller.rig.bones.length,
                ),
                _InspectorTab(
                  key: const ValueKey('rig-tab-layers'),
                  label: strings.rigSectionLayers,
                  count: boundCount > 0 ? boundCount : null,
                ),
                _InspectorTab(
                  key: const ValueKey('rig-tab-rigging'),
                  label: 'Rigging',
                  count: rigToolsCount > 0 ? rigToolsCount : null,
                ),
              ]
            : [
                const _InspectorTab(
                  key: ValueKey('rig-tab-pose'),
                  label: 'Pose',
                ),
                _InspectorTab(
                  key: const ValueKey('rig-tab-ik'),
                  label: 'IK',
                  count: controller.rig.ikChains.isNotEmpty ? controller.rig.ikChains.length : null,
                ),
                _InspectorTab(
                  key: const ValueKey('rig-tab-poses'),
                  label: strings.rigSectionPoses,
                  count: controller.savedPoses.isNotEmpty ? controller.savedPoses.length : null,
                ),
              ];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              child: _InspectorTabBar(
                tabs: tabs,
                selectedIndex: activeTab,
                onSelect: (index) => setState(() {
                  if (isSetup) {
                    _setupTab = index;
                  } else {
                    _animateTab = index;
                  }
                }),
              ),
            ),
            Expanded(
              child: ListView(
                key: ValueKey('rig-panel-list-$isSetup-$activeTab'),
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 14),
                children: isSetup
                    ? _buildSetupTab(context, strings, activeTab)
                    : _buildAnimateTab(context, strings, activeTab),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildSetupTab(BuildContext context, Strings strings, int tab) {
    switch (tab) {
      case 0: // Bones
        return [
          ..._section('bones', strings.rigSectionBones, _BoneTree(controller: controller),
              count: controller.rig.bones.length),
          if (controller.selectedBone != null)
            ..._section('bone', strings.rigSectionBone,
                _BoneProperties(key: ValueKey(controller.selectedBoneId), controller: controller)),
          RigSelectionSection(controller: controller),
        ];
      case 1: // Layers
        return [
          ..._section('layers', strings.rigSectionLayers, _PartsList(controller: controller)),
          ..._layerOverridesSection(context, strings),
        ];
      default: // Rigging
        return [
          ..._section('ik', 'IK', _IkTabBody(controller: controller),
              count: controller.rig.ikChains.isNotEmpty ? controller.rig.ikChains.length : null),
          RigAttachmentsSection(controller: controller),
          const SizedBox(height: 8),
          ..._section('rotation', strings.rigSectionRotation, _RotationSettings(controller: controller)),
          if (controller.issues.isNotEmpty)
            ..._section('check', strings.rigSectionCheck, _IssuesList(controller: controller),
                count: controller.issues.length),
        ];
    }
  }

  List<Widget> _buildAnimateTab(BuildContext context, Strings strings, int tab) {
    switch (tab) {
      case 0: // Pose
        return [
          ..._section('bones', strings.rigSectionBones, _BoneTree(controller: controller),
              count: controller.rig.bones.length),
          if (controller.selectedBone != null)
            ..._section('pose', strings.rigSectionPose(controller.time + 1), _PoseSection(controller: controller)),
          RigSelectionSection(controller: controller),
          RigGhostingSection(controller: controller),
        ];
      case 1: // IK
        return [
          ..._section('ik', 'IK', _IkTabBody(controller: controller),
              count: controller.rig.ikChains.isNotEmpty ? controller.rig.ikChains.length : null),
        ];
      default: // Poses
        return [
          ..._section('poses', strings.rigSectionPoses, _PosesSection(controller: controller),
              count: controller.savedPoses.length),
        ];
    }
  }

  List<Widget> _layerOverridesSection(BuildContext context, Strings strings) {
    final bound = {for (final part in controller.rig.parts) part.layerKey};
    final hasBound = controller.restLayers.any((l) => l.stableKey != null && bound.contains(l.stableKey));
    if (!hasBound) return const [];
    return _section(
      'layer-rotation',
      strings.rigLayerRotation,
      _LayerRotationOverrides(controller: controller),
    );
  }
}

class _InspectorTab {
  const _InspectorTab({required this.key, required this.label, this.count});
  final Key key;
  final String label;
  final int? count;
}

class _InspectorTabBar extends StatelessWidget {
  const _InspectorTabBar({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<_InspectorTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: pv.surfaceHigh,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: pv.divider),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: GestureDetector(
                key: tabs[i].key,
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? pv.tint(primary, 0.2) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: i == selectedIndex ? Border.all(color: primary.withValues(alpha: 0.45)) : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          tabs[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: pv.body(
                            size: 12,
                            weight: i == selectedIndex ? FontWeight.w700 : FontWeight.w500,
                            color: i == selectedIndex ? primary : pv.textSecondary,
                          ),
                        ),
                      ),
                      if (tabs[i].count != null) ...[
                        const SizedBox(width: 4),
                        Text(
                          '${tabs[i].count}',
                          style: pv.mono(
                            size: 10,
                            weight: FontWeight.w700,
                            color: i == selectedIndex ? primary : pv.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, {this.count, this.folded = false, this.onTap});

  final String title;
  final int? count;
  final bool folded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    final muted = theme.colorScheme.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.only(left: 10, right: 12),
            child: Row(
              children: [
                Icon(folded ? Icons.chevron_right : Icons.expand_more, size: 20, color: muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: pv.body(size: 14, weight: FontWeight.w700),
                  ),
                ),
                if (count != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$count', style: pv.mono(size: 11, color: muted)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pixel rotation ──────────────────────────────────────────────────────────

String _degreesLabel(Strings s, double degrees) =>
    s.rigSnapDegrees(degrees == degrees.roundToDouble() ? degrees.round().toString() : degrees.toString());

/// A drop-down of angle-snap steps. [value] null means "follow the default",
/// offered only when [inheritLabel] is given.
class _SnapDropdown extends StatelessWidget {
  const _SnapDropdown({super.key, required this.value, required this.onChanged, this.inheritLabel});

  final double? value;
  final ValueChanged<double?> onChanged;

  /// Text of the "follow the default" entry; null leaves that entry out.
  final String? inheritLabel;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final choices = {...RigEditorController.snapChoices, if (value != null && value! > 0) value!}.toList()..sort();
    return DropdownButton<double?>(
      isDense: true,
      value: value,
      items: [
        if (inheritLabel != null) DropdownMenuItem<double?>(value: null, child: Text(inheritLabel!)),
        DropdownMenuItem<double?>(value: 0, child: Text(s.rigSnapOff)),
        for (final d in choices) DropdownMenuItem<double?>(value: d, child: Text(_degreesLabel(s, d))),
      ],
      onChanged: onChanged,
    );
  }
}

/// How rotated parts are drawn, pixel quality options, and the default angle snap.
class _RotationSettings extends StatelessWidget {
  const _RotationSettings({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final theme = Theme.of(context);
    final settings = controller.rig.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const ValueKey('rig-rotsprite'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text(s.rigRotSprite, style: theme.textTheme.bodySmall),
          subtitle: Text(s.rigRotSpriteHint, style: theme.textTheme.labelSmall),
          value: settings.rotationMode == RigRotationMode.rotsprite,
          onChanged: (on) => controller.setRotationMode(on ? RigRotationMode.rotsprite : RigRotationMode.nearest),
        ),
        SwitchListTile(
          key: const ValueKey('rig-bridge-gaps'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text('Bridge joint gaps', style: theme.textTheme.bodySmall),
          subtitle: Text('Fill 1px cracks along split pixel seams', style: theme.textTheme.labelSmall),
          value: settings.bridgeJointGaps,
          onChanged: controller.setBridgeJointGaps,
        ),
        SwitchListTile(
          key: const ValueKey('rig-snap-grid'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text('Snap joints to pixel grid', style: theme.textTheme.bodySmall),
          subtitle: Text('Keep part pivots aligned to whole pixels', style: theme.textTheme.labelSmall),
          value: settings.snapJointsToPixelGrid,
          onChanged: controller.setSnapJointsToPixelGrid,
        ),
        SwitchListTile(
          key: const ValueKey('rig-clean-orphans'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text('Clean orphan pixels', style: theme.textTheme.bodySmall),
          subtitle: Text('Remove isolated 1px speckles after rotation', style: theme.textTheme.labelSmall),
          value: settings.cleanOrphanPixels,
          onChanged: controller.setCleanOrphanPixels,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
          child: Row(
            children: [
              Expanded(child: Text(s.rigSnapDefault, style: theme.textTheme.bodySmall)),
              _SnapDropdown(
                key: const ValueKey('rig-default-snap'),
                value: settings.snapAngleDegrees,
                onChanged: (v) => controller.setRigSnap(v ?? 0),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Per-layer rotation mode overrides displayed under the Layers tab.
class _LayerRotationOverrides extends StatelessWidget {
  const _LayerRotationOverrides({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final theme = Theme.of(context);
    final settings = controller.rig.settings;
    final bound = {for (final part in controller.rig.parts) part.layerKey};
    final layers = [
      for (final layer in controller.restLayers)
        if (layer.stableKey != null && bound.contains(layer.stableKey)) layer,
    ];
    if (layers.isEmpty) return const SizedBox.shrink();
    String label(RigRotationMode mode) =>
        mode == RigRotationMode.rotsprite ? s.rigRotationRotSprite : s.rigRotationNearest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final layer in layers)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Row(children: [
              Expanded(
                flex: 2,
                child: Text(layer.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButton<RigRotationMode?>(
                  key: ValueKey('rig-layer-rotation-${layer.stableKey}'),
                  isExpanded: true,
                  isDense: true,
                  value: settings.layerRotationModes[layer.stableKey],
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        '${s.rigRotationAsRig} (${label(settings.rotationMode)})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final mode in RigRotationMode.values)
                      DropdownMenuItem(
                        value: mode,
                        child: Text(label(mode), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (mode) => controller.setLayerRotationMode(layer.stableKey!, mode),
                ),
              ),
            ]),
          ),
        const SizedBox(height: 6),
      ],
    );
  }
}

// ── Checks ──────────────────────────────────────────────────────────────────

class _IssuesList extends StatelessWidget {
  const _IssuesList({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    Color colorOf(RigIssueSeverity s) => switch (s) {
          RigIssueSeverity.error => theme.colorScheme.error,
          RigIssueSeverity.warning => pv.warn,
          RigIssueSeverity.info => theme.colorScheme.onSurfaceVariant,
        };
    IconData iconOf(RigIssueSeverity s) => switch (s) {
          RigIssueSeverity.error => Icons.error_outline,
          RigIssueSeverity.warning => Icons.warning_amber_rounded,
          RigIssueSeverity.info => Icons.info_outline,
        };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final issue in controller.issues)
          InkWell(
            onTap: () => controller.focusIssue(issue),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(iconOf(issue.severity), size: 14, color: colorOf(issue.severity)),
                  const SizedBox(width: 6),
                  Expanded(child: Text(issue.message, style: theme.textTheme.bodySmall)),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
          child: TextButton.icon(
            key: const ValueKey('rig-panel-autofix'),
            icon: const Icon(Icons.auto_fix_high_outlined, size: 15),
            label: const Text('Auto-fix safe issues'),
            onPressed: controller.fixValidationIssues,
          ),
        ),
      ],
    );
  }
}

// ── Bones ───────────────────────────────────────────────────────────────────

class _BoneTree extends StatelessWidget {
  const _BoneTree({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final rows = controller.tree;
    if (rows.isEmpty) {
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.of(context).rigEmptyHint,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (controller.mode == RigMode.setup)
              TextButton.icon(
                key: const ValueKey('empty-skeleton-presets'),
                onPressed: () => addSkeletonPreset(context, controller),
                icon: const Icon(Icons.dashboard_customize_outlined, size: 16),
                label: Text(Strings.of(context).rigOrAddSkeleton),
              ),
          ],
        ),
      );
    }
    // Rows under a folded bone are skipped until the depth comes back up.
    final shown = <({Bone bone, int depth})>[];
    int? foldedAt;
    for (final row in rows) {
      if (foldedAt != null) {
        if (row.depth > foldedAt) continue;
        foldedAt = null;
      }
      shown.add(row);
      if (controller.isCollapsed(row.bone.id) && controller.childrenOf(row.bone.id).isNotEmpty) foldedAt = row.depth;
    }
    final colorIndex = {for (final (i, b) in controller.rig.bones.indexed) b.id: i};
    final hasHidden = controller.rig.bones.any((b) => controller.isBoneHidden(b.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (controller.mode == RigMode.setup || hasHidden)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (controller.mode == RigMode.setup)
                  ActionChip(
                    key: const ValueKey('rig-mirror-selected-bones'),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    avatar: const Icon(Icons.flip, size: 14),
                    label: const Text('Mirror'),
                    onPressed: controller.selectedBoneIds.isEmpty ? null : () => controller.mirrorSelectedBones(),
                  ),
                if (hasHidden)
                  ActionChip(
                    key: const ValueKey('rig-unhide-all-bones'),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    avatar: const Icon(Icons.visibility_outlined, size: 14),
                    label: const Text('Show all'),
                    onPressed: controller.unhideAllBones,
                  ),
              ],
            ),
          ),
        for (final row in shown)
          _BoneRow(
            key: ValueKey(row.bone.id),
            controller: controller,
            bone: row.bone,
            depth: row.depth,
            color: boneInfluenceColor(colorIndex[row.bone.id] ?? 0),
          ),
      ],
    );
  }
}

class _BoneRow extends StatelessWidget {
  const _BoneRow({
    super.key,
    required this.controller,
    required this.bone,
    required this.depth,
    required this.color,
  });

  final RigEditorController controller;
  final Bone bone;
  final int depth;

  /// The colour this bone's pixels are tinted with while painting.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = controller.selectedBoneIds.contains(bone.id);
    final hasChildren = controller.childrenOf(bone.id).isNotEmpty;
    final row = _rowBody(context, theme, selected, hasChildren);
    if (controller.mode != RigMode.setup) return row;

    // Long-press and drag a bone onto another to make it that bone's child.
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != bone.id && !_wouldLoop(d.data),
      onAcceptWithDetails: (d) => controller.reparent(d.data, bone.id),
      builder: (context, candidates, _) => LongPressDraggable<String>(
        data: bone.id,
        feedback: Material(
          elevation: 3,
          borderRadius: BorderRadius.circular(6),
          child: Padding(padding: const EdgeInsets.all(8), child: Text(bone.name)),
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: candidates.isEmpty ? null : Border.all(color: theme.colorScheme.primary, width: 1.5),
          ),
          child: row,
        ),
      ),
    );
  }

  bool _wouldLoop(String draggedId) {
    // Dropping a bone onto its own descendant would make a cycle.
    var current = bone.parentId;
    final seen = <String>{};
    while (current != null && seen.add(current)) {
      if (current == draggedId) return true;
      current = controller.bone(current)?.parentId;
    }
    return false;
  }

  Widget _rowBody(BuildContext context, ThemeData theme, bool selected, bool hasChildren) {
    final hidden = controller.isBoneHidden(bone.id);
    final locked = controller.isBoneLocked(bone.id);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Material(
      color: selected ? theme.colorScheme.primary.withValues(alpha: 0.18) : Colors.transparent,
      child: InkWell(
        onTap: () => HardwareKeyboard.instance.isShiftPressed
            ? controller.toggleBoneSelection(bone.id)
            : controller.selectBone(bone.id),
        child: SizedBox(
          height: 30,
          child: Padding(
            padding: const EdgeInsets.only(left: 4, right: 2),
            child: Row(
              children: [
                Icon(Icons.drag_indicator, size: 14, color: muted.withValues(alpha: 0.5)),
                // One guide line per level of nesting.
                for (var i = 0; i < depth; i++)
                  Container(
                    width: 10,
                    height: 30,
                    decoration: BoxDecoration(
                      border: Border(left: BorderSide(color: theme.dividerColor.withValues(alpha: 0.7))),
                    ),
                  ),
                SizedBox(
                  width: 16,
                  height: 28,
                  child: hasChildren
                      ? InkWell(
                          key: ValueKey('fold-bone-${bone.id}'),
                          onTap: () => controller.toggleCollapsed(bone.id),
                          child: Icon(
                            controller.isCollapsed(bone.id) ? Icons.chevron_right : Icons.expand_more,
                            size: 16,
                          ),
                        )
                      : null,
                ),
                if (controller.mode == RigMode.setup)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: hidden ? color.withValues(alpha: 0.35) : color,
                      shape: BoxShape.circle,
                    ),
                  ),
                Icon(
                  depth == 0
                      ? Icons.account_tree_outlined
                      : (bone.connection == BoneConnection.implicit ? Icons.link : Icons.subdirectory_arrow_right),
                  size: 13,
                  color: selected ? theme.colorScheme.primary : muted.withValues(alpha: hidden ? 0.45 : 1),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    bone.name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: selected
                          ? theme.colorScheme.primary
                          : (hidden ? muted.withValues(alpha: 0.5) : null),
                      decoration: hidden ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                if (controller.mode == RigMode.animate)
                  SizedBox(
                    width: 24,
                    height: 26,
                    child: IconButton(
                      key: ValueKey('freeze-joint-${bone.id}'),
                      padding: EdgeInsets.zero,
                      tooltip: controller.hasJointFreeze(bone.id)
                          ? Strings.of(context).rigUnfreezeBone(bone.name)
                          : Strings.of(context).rigFreezeBone(bone.name),
                      icon: Icon(
                        controller.hasJointFreeze(bone.id) ? Icons.push_pin : Icons.push_pin_outlined,
                        size: 13,
                        color: controller.hasJointFreeze(bone.id) ? theme.colorScheme.primary : muted,
                      ),
                      onPressed: () => controller.hasJointFreeze(bone.id)
                          ? controller.unfreezeJoint(bone.id)
                          : controller.freezeJoint(bone.id),
                    ),
                  ),
                Tooltip(
                  message: hidden ? 'Show bone' : 'Hide bone',
                  child: InkWell(
                    key: ValueKey('hide-bone-${bone.id}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => controller.toggleBoneHidden(bone.id),
                    child: SizedBox(
                      width: 22,
                      height: 26,
                      child: Icon(
                        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 13,
                        color: hidden ? theme.colorScheme.primary : muted.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                Tooltip(
                  message: locked ? 'Unlock bone' : 'Lock bone',
                  child: InkWell(
                    key: ValueKey('lock-bone-${bone.id}'),
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => controller.toggleBoneLocked(bone.id),
                    child: SizedBox(
                      width: 22,
                      height: 26,
                      child: Icon(
                        locked ? Icons.lock : Icons.lock_open_outlined,
                        size: 13,
                        color: locked ? theme.colorScheme.primary : muted.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<_BoneAction>(
                  tooltip: Strings.of(context).rigBoneActions,
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  icon: const Icon(Icons.more_vert),
                  onSelected: (action) => _run(context, action),
                  itemBuilder: (_) => [
                    if (controller.mode == RigMode.animate)
                      PopupMenuItem(
                          value: _BoneAction.freeze,
                          child: Text(controller.hasJointFreeze(bone.id)
                              ? Strings.of(context).rigUnfreezeJoint
                              : Strings.of(context).rigFreezeJoint)),
                    PopupMenuItem(value: _BoneAction.rename, child: Text(Strings.of(context).rename)),
                    PopupMenuItem(value: _BoneAction.setParent, child: Text(Strings.of(context).rigConnectJoints)),
                    PopupMenuItem(value: _BoneAction.implicitParent, child: Text(Strings.of(context).rigInheritMotion)),
                    if (bone.parentId != null) ...[
                      PopupMenuItem<_BoneAction>(
                        enabled: false,
                        child: Text(bone.connection == BoneConnection.implicit
                            ? Strings.of(context).rigImplicitNote
                            : Strings.of(context).rigExplicitNote),
                      ),
                      PopupMenuItem(value: _BoneAction.unparent, child: Text(Strings.of(context).rigDisconnect)),
                    ],
                    PopupMenuItem(value: _BoneAction.delete, child: Text(Strings.of(context).delete)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _run(BuildContext context, _BoneAction action) async {
    switch (action) {
      case _BoneAction.freeze:
        controller.hasJointFreeze(bone.id) ? controller.unfreezeJoint(bone.id) : controller.freezeJoint(bone.id);
      case _BoneAction.rename:
        final name = await showRenameBoneDialog(context, bone.name);
        if (name != null) controller.renameBone(bone.id, name);
      case _BoneAction.setParent:
        final parent = await _pickParent(context);
        if (parent != null) controller.connectToBone(bone.id, parent.id);
      case _BoneAction.implicitParent:
        final parent = await _pickParent(context);
        if (parent != null) controller.reparent(bone.id, parent.id, connection: BoneConnection.implicit);
      case _BoneAction.unparent:
        controller.reparent(bone.id, null);
      case _BoneAction.delete:
        controller.deleteBone(bone.id);
    }
  }

  Future<Bone?> _pickParent(BuildContext context) {
    final blocked = {bone.id, ..._descendantIds()};
    final options = [
      for (final b in controller.rig.bones)
        if (!blocked.contains(b.id)) b,
    ];
    return showDialog<Bone>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(Strings.of(context).rigConnectTo(bone.name)),
        children: [
          if (options.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(Strings.of(context).rigNoOtherBones)),
          for (final b in options) SimpleDialogOption(onPressed: () => Navigator.pop(context, b), child: Text(b.name)),
        ],
      ),
    );
  }

  Set<String> _descendantIds() {
    final out = <String>{};
    void walk(String id) {
      for (final c in controller.childrenOf(id)) {
        if (out.add(c.id)) walk(c.id);
      }
    }

    walk(bone.id);
    return out;
  }
}

enum _BoneAction { freeze, rename, setParent, implicitParent, unparent, delete }

Future<String?> showRenameBoneDialog(BuildContext context, String current) => showNameDialog(context,
    title: Strings.of(context).rigRenameBone, initial: current, action: Strings.of(context).rename);

/// Asks for a short name. Returns null if cancelled.
Future<String?> showNameDialog(
  BuildContext context, {
  required String title,
  required String initial,
  required String action,
}) {
  final text = TextEditingController(text: initial);
  text.selection = TextSelection(baseOffset: 0, extentOffset: initial.length);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: text,
        autofocus: true,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(Strings.of(context).cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, text.text), child: Text(action)),
      ],
    ),
  );
}

// ── Layer assignment ────────────────────────────────────────────────────────

class _PartsList extends StatelessWidget {
  const _PartsList({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    // Top layer first, like the layers panel.
    final layers = controller.restLayers.reversed.where((l) => l.stableKey != null).toList();
    if (layers.isEmpty) {
      return Padding(padding: const EdgeInsets.all(12), child: Text(Strings.of(context).rigNoLayers));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              ActionChip(
                key: const ValueKey('rig-layers-autoweight'),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                avatar: const Icon(Icons.auto_fix_high_outlined, size: 14),
                label: const Text('Auto-weight'),
                onPressed: controller.rig.bones.isEmpty
                    ? null
                    : () => controller.autoWeightLayers(layerKey: controller.activeLayerKey),
              ),
              FilterChip(
                key: const ValueKey('rig-layers-heatmap'),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                avatar: const Icon(Icons.gradient_outlined, size: 14),
                label: const Text('Heatmap'),
                selected: controller.showInfluenceOverlay,
                onSelected: (v) => controller.showInfluenceOverlay = v,
              ),
            ],
          ),
        ),
        for (final layer in layers) _PartRow(key: ValueKey(layer.stableKey), controller: controller, layer: layer),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({super.key, required this.controller, required this.layer});

  final RigEditorController controller;
  final Layer layer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    final key = layer.stableKey!;
    final layerParts = controller.partsOfLayer(key);
    final bone = controller.boneOfLayer(key);
    final hasMask = layerParts.any((p) => p.mask != null);
    final label = layerParts.length > 1
        ? Strings.of(context).rigBoneCount(layerParts.length)
        : (bone?.name ?? Strings.of(context).rigStaysStill);
    final armed = controller.activeLayerKey == key;
    final muted = theme.colorScheme.onSurfaceVariant;

    // Tapping the row arms the layer: the next bone drawn is bound to it.
    return Material(
      color: armed ? theme.colorScheme.primary.withValues(alpha: 0.14) : Colors.transparent,
      child: InkWell(
        onTap: () => controller.selectLayer(key),
        child: SizedBox(
          height: 36,
          child: Padding(
            padding: const EdgeInsets.only(left: 10, right: 6),
            child: Row(
              children: [
                Icon(
                  armed ? Icons.bolt : (layer.isVisible ? Icons.layers_outlined : Icons.layers_clear_outlined),
                  size: 14,
                  color: armed ? theme.colorScheme.primary : muted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    layer.name,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: armed ? theme.colorScheme.primary : null),
                  ),
                ),
                if (layerParts.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(right: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: hasMask ? pv.tint(PvTokens.rigIk, 0.18) : pv.surfaceHigh,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: hasMask ? PvTokens.rigIk.withValues(alpha: 0.45) : pv.divider,
                      ),
                    ),
                    child: Text(
                      hasMask ? 'Weights' : 'Rigid',
                      style: pv.body(
                        size: 9,
                        weight: FontWeight.w700,
                        color: hasMask ? PvTokens.rigIk : pv.textMuted,
                      ),
                    ),
                  ),
                PopupMenuButton<String?>(
                  tooltip: Strings.of(context).rigChooseBoneFor(layer.name),
                  padding: EdgeInsets.zero,
                  onSelected: (boneId) => controller.assignLayer(key, boneId),
                  itemBuilder: (_) => [
                    PopupMenuItem<String?>(value: null, child: Text(Strings.of(context).rigStaysStill)),
                    for (final b in controller.rig.bones) PopupMenuItem<String?>(value: b.id, child: Text(b.name)),
                  ],
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 92),
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color:
                          layerParts.isEmpty ? Colors.transparent : theme.colorScheme.primary.withValues(alpha: 0.14),
                      border: Border.all(color: layerParts.isEmpty ? theme.dividerColor : theme.colorScheme.primary),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: layerParts.isEmpty ? muted : theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 14, color: muted),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Steps a bone's artwork in front of or behind other layers from this frame
/// on, e.g. an arm swinging across the body.
class _DrawOrderRow extends StatelessWidget {
  const _DrawOrderRow({required this.controller, required this.boneId});

  final RigEditorController controller;
  final String boneId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offset = controller.drawOrderOf(boneId);
    final keyed = controller.orderKeyAt(boneId, controller.time) != null;
    final label = offset == 0
        ? Strings.of(context).rigOrderNormal
        : (offset > 0 ? Strings.of(context).rigOrderFront(offset) : Strings.of(context).rigOrderBehind(-offset));
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 0),
      child: Row(
        children: [
          Icon(keyed ? Icons.layers : Icons.layers_outlined,
              size: 14, color: keyed ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(child: Text(Strings.of(context).rigOrderLabel(label), style: theme.textTheme.bodySmall)),
          IconButton(
            key: const ValueKey('order-back'),
            tooltip: Strings.of(context).rigSendBehind,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.flip_to_back, size: 16),
            onPressed: () => controller.shiftDrawOrder(boneId, -1),
          ),
          IconButton(
            key: const ValueKey('order-front'),
            tooltip: Strings.of(context).rigBringFront,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.flip_to_front, size: 16),
            onPressed: () => controller.shiftDrawOrder(boneId, 1),
          ),
          if (keyed)
            IconButton(
              key: const ValueKey('order-clear'),
              tooltip: Strings.of(context).rigRemoveOrderKey,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 16),
              onPressed: () => controller.deleteOrderKey(boneId, controller.time),
            ),
        ],
      ),
    );
  }
}

// ── Selected bone ───────────────────────────────────────────────────────────

class _BoneProperties extends StatelessWidget {
  const _BoneProperties({super.key, required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final bone = controller.selectedBone;
    if (bone == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final limited = bone.minAngle != null || bone.maxAngle != null;
    final min = bone.minAngle ?? -90;
    final max = bone.maxAngle ?? 90;

    Widget stat(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const Spacer(),
              Text(value, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        SwitchListTile(
            dense: true,
            title: Text(Strings.of(context).rigMoveConnected),
            value: controller.moveConnectedChain,
            onChanged: controller.setConnectedGeometry),
        Padding(
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: _BoneNumber(
                      label: 'X',
                      value: bone.head.dx,
                      onApply: (v) {
                        controller.setBoneGeometry(bone.id, x: v);
                        return controller.bone(bone.id)!.head.dx;
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: _BoneNumber(
                      label: 'Y',
                      value: bone.head.dy,
                      onApply: (v) {
                        controller.setBoneGeometry(bone.id, y: v);
                        return controller.bone(bone.id)!.head.dy;
                      })),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _BoneNumber(
                      label: Strings.of(context).rigLength,
                      value: bone.length,
                      minimum: .5,
                      onApply: (v) {
                        controller.setBoneGeometry(bone.id, length: v);
                        return controller.bone(bone.id)!.length;
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: _BoneNumber(
                      label: Strings.of(context).rigAngle,
                      step: 1,
                      value: bone.restAngle,
                      onApply: (v) {
                        controller.setBoneGeometry(bone.id, angle: v);
                        return controller.bone(bone.id)!.restAngle;
                      })),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _BoneNumber(
                      label: Strings.of(context).rigTailX,
                      value: bone.tail.dx,
                      onApply: (v) {
                        controller.setBoneEndpoint(bone.id, Offset(v, bone.tail.dy));
                        return controller.bone(bone.id)!.tail.dx;
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: _BoneNumber(
                      label: Strings.of(context).rigTailY,
                      value: bone.tail.dy,
                      onApply: (v) {
                        controller.setBoneEndpoint(bone.id, Offset(bone.tail.dx, v));
                        return controller.bone(bone.id)!.tail.dy;
                      })),
            ]),
            const SizedBox(height: 6),
            Text(Strings.of(context).rigEnterHint,
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Expanded(child: Text(Strings.of(context).rigSnapAngle, style: theme.textTheme.bodySmall)),
              _SnapDropdown(
                key: const ValueKey('bone-snap'),
                value: bone.snapAngle,
                inheritLabel: Strings.of(context).rigSnapRigDefault,
                onChanged: (v) => controller.setBoneSnap(bone.id, v),
              ),
            ],
          ),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text(Strings.of(context).rigLimitRotation, style: theme.textTheme.bodySmall),
          value: limited,
          onChanged: (on) =>
              on ? controller.setBoneLimits(bone.id, min: -90, max: 90) : controller.setBoneLimits(bone.id),
        ),
        if (limited) ...[
          stat(Strings.of(context).rigRange, Strings.of(context).rigRangeValue(min.round(), max.round())),
          Row(children: [
            Expanded(
                child: _BoneNumber(
                    label: Strings.of(context).rigMinAngle,
                    step: 1,
                    value: min,
                    onApply: (v) {
                      controller.setBoneLimits(bone.id, min: v, max: max);
                      return controller.bone(bone.id)!.minAngle!;
                    })),
            Expanded(
                child: _BoneNumber(
                    label: Strings.of(context).rigMaxAngle,
                    step: 1,
                    value: max,
                    onApply: (v) {
                      controller.setBoneLimits(bone.id, min: min, max: v);
                      return controller.bone(bone.id)!.maxAngle!;
                    })),
          ]),
          RangeSlider(
            values: RangeValues(min.clamp(-180, 180).toDouble(), max.clamp(-180, 180).toDouble()),
            min: -180,
            max: 180,
            divisions: 72,
            onChanged: (v) => controller.setBoneLimits(bone.id, min: v.start, max: v.end),
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

class _BoneNumber extends StatefulWidget {
  const _BoneNumber({required this.label, required this.value, required this.onApply, this.minimum, this.step = .5});
  final String label;
  final double value;
  final double? minimum;

  /// How far the arrows nudge the value (degrees for angles, else pixels).
  final double step;
  final double Function(double) onApply;
  @override
  State<_BoneNumber> createState() => _BoneNumberState();
}

class _BoneNumberState extends State<_BoneNumber> {
  late final TextEditingController _text = TextEditingController(text: widget.value.toStringAsFixed(1));
  @override
  void didUpdateWidget(covariant _BoneNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _text.text = widget.value.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Nudges the value by [delta] and shows what the rig actually took.
  void _nudge(double delta) {
    final n = widget.value + delta;
    if (widget.minimum != null && n < widget.minimum!) return;
    _text.text = widget.onApply(n).toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final theme = Theme.of(context);
    // Drag the label sideways to scrub the value, a pixel (or degree) per step.
    final label = MouseRegion(
      cursor: SystemMouseCursors.resizeLeftRight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => _nudge(d.delta.dx * widget.step),
        child: Row(
          children: [
            Icon(Icons.swap_horiz, size: 12, color: pv.textSecondary),
            const SizedBox(width: 4),
            Expanded(
              child: Text(widget.label,
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: pv.body(size: 11, color: pv.textSecondary)),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(pv.cardRadius.clamp(8, 14)),
        border: Border.all(color: pv.divider),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label,
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowUp): () => _nudge(widget.step),
              const SingleActivator(LogicalKeyboardKey.arrowDown): () => _nudge(-widget.step),
            },
            child: TextFormField(
              key: ValueKey('bone-number-${widget.label}'),
              controller: _text,
              style: pv.mono(size: 15, weight: FontWeight.w700),
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (text) {
                final n = double.tryParse(text ?? '');
                return n == null || !n.isFinite || (widget.minimum != null && n < widget.minimum!)
                    ? Strings.of(context).rigInvalidValue
                    : null;
              },
              onFieldSubmitted: (text) {
                final value = double.tryParse(text);
                if (value == null || !value.isFinite || (widget.minimum != null && value < widget.minimum!)) return;
                final actual = widget.onApply(value);
                _text.text = actual.toStringAsFixed(1);
                FocusScope.of(context).unfocus();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Pose (animate mode) ─────────────────────────────────────────────────────

/// The words for an easing curve, in the app's language.
String rigEasingName(Strings strings, RigEasing easing) => switch (easing) {
      RigEasing.linear => strings.rigEasingLinear,
      RigEasing.easeIn => strings.rigEasingIn,
      RigEasing.easeOut => strings.rigEasingOut,
      RigEasing.easeInOut => strings.rigEasingInOut,
      RigEasing.stepped => strings.rigEasingStepped,
    };

/// The selected bone's pose on the current frame, and its key there.
class _PoseSection extends StatefulWidget {
  const _PoseSection({required this.controller});

  final RigEditorController controller;

  @override
  State<_PoseSection> createState() => _PoseSectionState();
}

class _PoseSectionState extends State<_PoseSection> {
  // Typed values change each selected bone by that much instead of setting
  // it; the fields then show the neutral value (0, or 100%).
  bool _relative = false;

  RigEditorController get controller => widget.controller;

  @override
  Widget build(BuildContext context) {
    final bone = controller.selectedBone;
    if (bone == null) return const SizedBox.shrink();
    if (controller.jointFrozenAt(bone.id, controller.time)) {
      return Padding(
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            Text(Strings.of(context).rigJointFrozen, style: Theme.of(context).textTheme.bodySmall),
            TextButton(
                onPressed: () => controller.unfreezeJoint(bone.id), child: Text(Strings.of(context).rigUnfreezeJoint)),
          ]));
    }
    final theme = Theme.of(context);
    final driven = controller.isIkDriven(bone.id);
    // An IK-driven bone's own rotation key is only a starting guess.
    final pose = driven ? controller.shownPoseOf(bone.id) : controller.poseOf(bone.id);
    final key = controller.keyAt(bone.id, controller.time);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget stat(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              const Spacer(),
              Text(value, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        stat(
          Strings.of(context).rigSectionBone,
          controller.selectedBoneIds.length > 1
              ? Strings.of(context).rigBonesSelected(controller.selectedBoneIds.length)
              : bone.name,
        ),
        if (driven)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 4),
            child: Text(
              Strings.of(context).rigSteeredByIk,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary),
            ),
          ),
        Tooltip(
          message: Strings.of(context).rigRelativeHint,
          child: SwitchListTile(
            key: const ValueKey('rig-pose-relative'),
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            title: Text(Strings.of(context).rigRelative, style: theme.textTheme.bodySmall),
            value: _relative,
            onChanged: (on) => setState(() => _relative = on),
          ),
        ),
        // Typed values apply to every selected bone. Absolute fields show the
        // primary bone's pose; scale is a percent of the drawn bone, along it
        // and across it.
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
          child: Column(children: [
            _BoneNumber(
              label: '${Strings.of(context).rigRotation} °',
              value: _relative ? 0 : pose.rotation,
              step: 1,
              onApply: (v) {
                controller.transformSelectedBones(rotation: v, relative: _relative);
                return _relative ? 0 : controller.poseOf(bone.id).rotation;
              },
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: _BoneNumber(
                  label: '${Strings.of(context).rigOffset} X',
                  value: _relative ? 0 : pose.translation.dx,
                  step: 1,
                  onApply: (v) {
                    final t = controller.poseOf(bone.id).translation;
                    controller.transformSelectedBones(
                      translation: _relative ? Offset(v, 0) : Offset(v, t.dy),
                      relative: _relative,
                    );
                    return _relative ? 0 : controller.poseOf(bone.id).translation.dx;
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BoneNumber(
                  label: '${Strings.of(context).rigOffset} Y',
                  value: _relative ? 0 : pose.translation.dy,
                  step: 1,
                  onApply: (v) {
                    final t = controller.poseOf(bone.id).translation;
                    controller.transformSelectedBones(
                      translation: _relative ? Offset(0, v) : Offset(t.dx, v),
                      relative: _relative,
                    );
                    return _relative ? 0 : controller.poseOf(bone.id).translation.dy;
                  },
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: _BoneNumber(
                  label: Strings.of(context).rigScaleLength,
                  value: _relative ? 100 : pose.scaleX * 100,
                  minimum: 1,
                  step: 5,
                  onApply: (v) {
                    controller.transformSelectedBones(scaleX: v / 100, relative: _relative);
                    return _relative ? 100 : controller.poseOf(bone.id).scaleX * 100;
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _BoneNumber(
                  label: Strings.of(context).rigScaleWidth,
                  value: _relative ? 100 : pose.scaleY * 100,
                  minimum: 1,
                  step: 5,
                  onApply: (v) {
                    controller.transformSelectedBones(scaleY: v / 100, relative: _relative);
                    return _relative ? 100 : controller.poseOf(bone.id).scaleY * 100;
                  },
                ),
              ),
            ]),
          ]),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text(Strings.of(context).rigFlipH, style: theme.textTheme.bodySmall),
          value: pose.flipX,
          onChanged: (on) => controller.transformSelectedBones(flipX: on),
        ),
        SwitchListTile(
          key: const ValueKey('rig-pose-flip-v'),
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text(Strings.of(context).rigFlipV, style: theme.textTheme.bodySmall),
          value: pose.flipY,
          onChanged: (on) => controller.transformSelectedBones(flipY: on),
        ),
        _DrawOrderRow(controller: controller, boneId: bone.id),
        _SlotSwapRow(controller: controller, boneId: bone.id),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Row(
            children: [
              Icon(key == null ? Icons.timeline : Icons.diamond,
                  size: 14, color: key == null ? muted : theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  key == null ? Strings.of(context).rigBetweenKeys : Strings.of(context).rigKeyedHere,
                  style: theme.textTheme.bodySmall?.copyWith(color: key == null ? muted : theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Wrap(
            spacing: 4,
            children: [
              if (key == null || controller.isPending(bone.id))
                TextButton(
                  onPressed: () => controller.keyBone(bone.id),
                  child: Text(key == null ? Strings.of(context).rigAddKey : Strings.of(context).rigUpdateKey),
                )
              else
                TextButton(
                  onPressed: () => controller.deleteKey(bone.id, controller.time),
                  child: Text(Strings.of(context).rigRemoveKey),
                ),
              TextButton.icon(
                key: const ValueKey('rig-follow-through'),
                icon: const Icon(Icons.waves, size: 15),
                label: const Text('Follow-through'),
                onPressed: () => _showFollowThroughDialog(context, controller, bone),
              ),
            ],
          ),
        ),
        if (key != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              Expanded(
                child: DropdownButton<int>(
                  isExpanded: true,
                  isDense: true,
                  value: key.curve != null ? -1 : key.easing.index,
                  items: [
                    if (key.curve != null)
                      DropdownMenuItem(
                          value: -1,
                          child: Text(Strings.of(context).rigEasingCustom, style: theme.textTheme.bodySmall)),
                    for (final e in RigEasing.values)
                      DropdownMenuItem(
                          value: e.index,
                          child: Text(rigEasingName(Strings.of(context), e), style: theme.textTheme.bodySmall)),
                  ],
                  onChanged: (i) {
                    if (i != null && i >= 0) controller.setKeyEasing(bone.id, controller.time, RigEasing.values[i]);
                  },
                ),
              ),
              const SizedBox(width: 6),
              Tooltip(
                message: Strings.of(context).rigEditCurve,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () async {
                    final curve = await showEasingCurveDialog(context, key.curve ?? curveOfEasing(key.easing));
                    if (curve != null) controller.setKeyCurve(bone.id, controller.time, curve);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: RigMiniCurvePreview(
                      curve: key.curve ?? curveOfEasing(key.easing),
                      stepped: key.curve == null && key.easing == RigEasing.stepped,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: Strings.of(context).rigEditCurve,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.show_chart, size: 18, color: key.curve != null ? theme.colorScheme.primary : null),
                onPressed: () async {
                  final curve = await showEasingCurveDialog(context, key.curve ?? curveOfEasing(key.easing));
                  if (curve != null) controller.setKeyCurve(bone.id, controller.time, curve);
                },
              ),
            ]),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Keys a sprite/layer swap for [boneId] on the current frame.
class _SlotSwapRow extends StatelessWidget {
  const _SlotSwapRow({required this.controller, required this.boneId});

  final RigEditorController controller;
  final String boneId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final layers = controller.restLayers.where((l) => l.stableKey != null).toList();
    if (layers.isEmpty) return const SizedBox.shrink();
    final activeSwap = controller.slotSwapOf(boneId);
    final keyed = controller.swapKeyAt(boneId, controller.time) != null;
    final validKeys = {for (final l in layers) l.stableKey!};
    final value = activeSwap != null && validKeys.contains(activeSwap) ? activeSwap : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 4, 2),
      child: Row(
        children: [
          Icon(
            keyed ? Icons.swap_horiz : Icons.swap_horiz_outlined,
            size: 14,
            color: keyed ? theme.colorScheme.primary : muted,
          ),
          const SizedBox(width: 6),
          Text('Sprite', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<String?>(
              key: const ValueKey('rig-slot-swap'),
              isExpanded: true,
              isDense: true,
              value: value,
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Default layer', style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ),
                for (final l in layers)
                  DropdownMenuItem<String?>(
                    value: l.stableKey,
                    child: Text(l.name, style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (layerKey) => controller.setSlotSwap(boneId, layerKey),
            ),
          ),
          if (keyed)
            IconButton(
              key: const ValueKey('swap-clear'),
              tooltip: 'Remove sprite swap key',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 16),
              onPressed: () => controller.deleteSwapKey(boneId, controller.time),
            ),
        ],
      ),
    );
  }
}

Future<void> _showFollowThroughDialog(
  BuildContext context,
  RigEditorController controller,
  Bone rootBone,
) async {
  var settings = const FollowThroughSettings();
  final apply = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        Widget slider(String label, double value, double min, double max, String readout, ValueChanged<double> onChanged) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const Spacer(),
                  Text(readout, style: context.pv.mono(size: 11, color: context.pv.textSecondary)),
                ],
              ),
              Slider(value: value, min: min, max: max, onChanged: onChanged),
            ],
          );
        }

        return AlertDialog(
          title: Text('Follow-through · ${rootBone.name}'),
          content: SizedBox(
            width: 300,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Generates damped-spring keyframes for this bone and its children based on parent motion.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.pv.textSecondary),
                  ),
                  const SizedBox(height: 12),
                  slider('Stiffness', settings.stiffness, 0.05, 0.95, settings.stiffness.toStringAsFixed(2),
                      (v) => setState(() => settings = settings.copyWith(stiffness: v))),
                  slider('Damping', settings.damping, 0.2, 0.95, settings.damping.toStringAsFixed(2),
                      (v) => setState(() => settings = settings.copyWith(damping: v))),
                  slider('Drag', settings.drag, 0.0, 2.0, settings.drag.toStringAsFixed(2),
                      (v) => setState(() => settings = settings.copyWith(drag: v))),
                  slider('Wind bias', settings.wind, -45, 45, '${settings.wind.round()}°',
                      (v) => setState(() => settings = settings.copyWith(wind: v))),
                  slider('Max angle', settings.maxAngle, 10, 120, '${settings.maxAngle.round()}°',
                      (v) => setState(() => settings = settings.copyWith(maxAngle: v))),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(Strings.of(context).cancel)),
            FilledButton(
              key: const ValueKey('rig-follow-through-apply'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Generate keys'),
            ),
          ],
        );
      },
    ),
  );
  if (apply == true) {
    controller.applyFollowThrough(rootBone.id, settings: settings);
  }
}

// ── Inverse kinematics ──────────────────────────────────────────────────────

/// Full IK tab body: lists all chains in the rig so any chain is reachable in
/// one tap, followed by the selected bone / chain controls.
class _IkTabBody extends StatelessWidget {
  const _IkTabBody({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final theme = Theme.of(context);
    final chains = controller.rig.ikChains;
    final selectedChainId = controller.selectedIkChain?.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chains.isNotEmpty && (chains.length > 1 || selectedChainId == null)) ...[
          for (final chain in chains)
            InkWell(
              key: ValueKey('ik-chain-row-${chain.id}'),
              onTap: () => controller.selectIkChain(chain.id),
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                color: chain.id == selectedChainId ? pv.tint(theme.colorScheme.tertiary, 0.16) : Colors.transparent,
                child: Row(
                  children: [
                    Icon(
                      Icons.gps_fixed,
                      size: 13,
                      color: chain.id == selectedChainId ? theme.colorScheme.tertiary : pv.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        chain.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: chain.id == selectedChainId ? theme.colorScheme.tertiary : null,
                          fontWeight: chain.id == selectedChainId ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    if (controller.mode == RigMode.animate)
                      Text(
                        '${(controller.ikMix(chain.id) * 100).round()}%',
                        style: pv.mono(size: 10, color: pv.textMuted),
                      ),
                  ],
                ),
              ),
            ),
          Divider(height: 1, color: pv.divider),
        ],
        if (controller.selectedBone != null || controller.selectedIkChain != null)
          _IkSection(controller: controller)
        else
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              chains.isEmpty
                  ? 'Select a bone to add an IK chain.'
                  : 'Select a bone or tap an IK chain above to edit it.',
              style: theme.textTheme.bodySmall?.copyWith(color: pv.textSecondary),
            ),
          ),
      ],
    );
  }
}

/// IK for the selected bone: make it the end of a chain, shape the chain, and
/// (in animate mode) key where its target is.
class _IkSection extends StatelessWidget {
  const _IkSection({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final chain = controller.selectedIkChain;
    if (chain != null) return _ChainControls(controller: controller, chain: chain);

    final bone = controller.selectedBone;
    if (bone == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final hint = theme.textTheme.bodySmall?.copyWith(color: muted);

    final inChains = controller.ikChainsOf(bone.id);
    final most = controller.rig.maxChainLength(bone.id);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (inChains.isNotEmpty) ...[
            Text(Strings.of(context).rigIkPartOf(inChains.first.name), style: hint),
            TextButton(
              onPressed: () => controller.selectIkChain(inChains.first.id),
              child: Text(Strings.of(context).rigEditChain),
            ),
          ] else ...[
            Text(
              most < 2 ? Strings.of(context).rigIkAttachHint : Strings.of(context).rigIkBendHint,
              style: hint,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(
                key: const ValueKey('add-ik-chain'),
                onPressed: () => controller.addIkChain(tipBoneId: bone.id),
                child: Text(most < 2 ? Strings.of(context).rigAddIkToBone : Strings.of(context).rigAddIkChain),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChainControls extends StatelessWidget {
  const _ChainControls({required this.controller, required this.chain});

  final RigEditorController controller;
  final IkChain chain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    final muted = theme.colorScheme.onSurfaceVariant;
    final animating = controller.mode == RigMode.animate;
    final most = controller.rig.maxChainLength(chain.tipBoneId);
    final key = controller.ikKeyAt(chain.id, controller.time);
    final active = controller.ikTarget(chain.id) != null;
    final mix = controller.ikMix(chain.id);

    Widget row(String label, Widget trailing) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: Row(
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
              const Spacer(),
              trailing,
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        row(Strings.of(context).rigChain,
            Text(chain.name, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'))),
        row(
          Strings.of(context).rigSectionBones,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: Strings.of(context).rigFewerBones,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.remove, size: 14),
                onPressed:
                    chain.boneCount > 1 ? () => controller.setIkChain(chain.id, boneCount: chain.boneCount - 1) : null,
              ),
              Text('${controller.rig.chainBones(chain).length}', style: theme.textTheme.bodySmall),
              IconButton(
                tooltip: Strings.of(context).rigMoreBones,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add, size: 14),
                onPressed: chain.boneCount < most
                    ? () => controller.setIkChain(chain.id, boneCount: chain.boneCount + 1)
                    : null,
              ),
            ],
          ),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          title: Text(Strings.of(context).rigFoldOther, style: theme.textTheme.bodySmall),
          value: chain.bend < 0,
          onChanged: (on) => controller.setIkChain(chain.id, bend: on ? -1 : 1),
        ),
        if (animating) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
            child: Row(
              children: [
                Icon(
                  key == null ? Icons.timeline : Icons.diamond,
                  size: 14,
                  color: key == null ? muted : theme.colorScheme.tertiary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    key?.planted == true
                        ? Strings.of(context).rigFootPlanted
                        : !active
                            ? Strings.of(context).rigIkOff
                            : key == null
                                ? Strings.of(context).rigTargetBetween
                                : Strings.of(context).rigTargetKeyed,
                    style: theme.textTheme.bodySmall?.copyWith(color: key == null ? muted : theme.colorScheme.tertiary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Wrap(
              spacing: 4,
              children: [
                if (key == null)
                  TextButton(
                    onPressed: () => controller.keyIkChain(chain.id),
                    child: Text(Strings.of(context).rigKeyTarget),
                  )
                else
                  TextButton(
                    onPressed: () => controller.deleteIkKey(chain.id, controller.time),
                    child: Text(Strings.of(context).rigRemoveTargetKey),
                  ),
                TextButton.icon(
                  key: const ValueKey('rig-bake-ik-fk'),
                  icon: const Icon(Icons.transform, size: 14),
                  label: const Text('Bake IK → FK'),
                  onPressed: active ? () => controller.bakeIkToFk(chain.id) : null,
                ),
              ],
            ),
          ),
          if (key != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
              child: Row(
                children: [
                  Text('FK / IK Mix', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                  const Spacer(),
                  Text('${(key.mix * 100).round()}%', style: pv.mono(size: 11, color: theme.colorScheme.tertiary)),
                ],
              ),
            ),
            Slider(
              key: const ValueKey('rig-ik-mix'),
              value: key.mix,
              min: 0,
              max: 1,
              divisions: 20,
              onChanged: (v) => controller.setIkKeyMix(chain.id, controller.time, v),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    isDense: true,
                    value: key.curve != null ? -1 : key.easing.index,
                    items: [
                      if (key.curve != null)
                        DropdownMenuItem(
                            value: -1,
                            child: Text(Strings.of(context).rigEasingCustom, style: theme.textTheme.bodySmall)),
                      for (final e in RigEasing.values)
                        DropdownMenuItem(
                            value: e.index,
                            child: Text(rigEasingName(Strings.of(context), e), style: theme.textTheme.bodySmall)),
                    ],
                    onChanged: (i) {
                      if (i != null && i >= 0) {
                        controller.setIkKeyEasing(chain.id, controller.time, RigEasing.values[i]);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () async {
                    final curve = await showEasingCurveDialog(context, key.curve ?? curveOfEasing(key.easing));
                    if (curve != null) controller.setIkKeyCurve(chain.id, controller.time, curve);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: RigMiniCurvePreview(
                      curve: key.curve ?? curveOfEasing(key.easing),
                      stepped: key.curve == null && key.easing == RigEasing.stepped,
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: Strings.of(context).rigEditCurve,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.show_chart, size: 18, color: key.curve != null ? theme.colorScheme.primary : null),
                  onPressed: () async {
                    final curve = await showEasingCurveDialog(context, key.curve ?? curveOfEasing(key.easing));
                    if (curve != null) controller.setIkKeyCurve(chain.id, controller.time, curve);
                  },
                ),
              ]),
            ),
          ] else if (active)
            row('FK / IK Mix', Text('${(mix * 100).round()}%', style: pv.mono(size: 11, color: muted))),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('remove-ik-chain'),
              onPressed: () => controller.removeIkChain(chain.id),
              child: Text(Strings.of(context).rigRemoveIk),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Pose library ────────────────────────────────────────────────────────────

enum _PoseAction { rename, delete }

/// Saved poses shown as a visual 2-column stick-figure thumbnail grid: tap one
/// to apply it on the current frame.
class _PosesSection extends StatelessWidget {
  const _PosesSection({required this.controller});

  final RigEditorController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    final muted = theme.colorScheme.onSurfaceVariant;
    final poses = controller.savedPoses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (poses.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
            child: Text(
              Strings.of(context).rigPoseSaveHint,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: poses.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.08,
              ),
              itemBuilder: (context, index) {
                final pose = poses[index];
                return Tooltip(
                  message: Strings.of(context).rigPutPose(pose.name, controller.time + 1),
                  child: Material(
                    color: pv.surfaceHigh,
                    borderRadius: BorderRadius.circular(10),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('pose-${pose.id}'),
                      onTap: () => controller.applyPose(pose.id),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: pv.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: CustomPaint(
                                  painter: _PoseThumbPainter(
                                    rig: controller.rig,
                                    pose: pose,
                                    boneColor: theme.colorScheme.primary,
                                    jointColor: pv.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              height: 26,
                              padding: const EdgeInsets.only(left: 8, right: 2),
                              decoration: BoxDecoration(
                                border: Border(top: BorderSide(color: pv.divider)),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      pose.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall?.copyWith(color: pv.textPrimary),
                                    ),
                                  ),
                                  PopupMenuButton<_PoseAction>(
                                    tooltip: Strings.of(context).rigPoseActions,
                                    padding: EdgeInsets.zero,
                                    iconSize: 14,
                                    icon: Icon(Icons.more_vert, size: 14, color: muted),
                                    onSelected: (action) async {
                                      if (action == _PoseAction.delete) {
                                        controller.deletePose(pose.id);
                                        return;
                                      }
                                      final name = await showNameDialog(
                                        context,
                                        title: Strings.of(context).rigRenamePose,
                                        initial: pose.name,
                                        action: Strings.of(context).rename,
                                      );
                                      if (name != null) controller.renamePose(pose.id, name);
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(value: _PoseAction.rename, child: Text(Strings.of(context).rename)),
                                      PopupMenuItem(value: _PoseAction.delete, child: Text(Strings.of(context).delete)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const ValueKey('save-pose'),
              onPressed: controller.rig.bones.isEmpty
                  ? null
                  : () async {
                      final name = await showNameDialog(
                        context,
                        title: Strings.of(context).rigSavePose,
                        initial: Strings.of(context).rigPoseDefault(poses.length + 1),
                        action: Strings.of(context).save,
                      );
                      if (name != null) controller.savePose(name);
                    },
              icon: const Icon(Icons.bookmark_add_outlined, size: 16),
              label: Text(Strings.of(context).rigSaveFrameAsPose(controller.time + 1)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Miniature stick-figure preview for a saved [RigPose].
class _PoseThumbPainter extends CustomPainter {
  const _PoseThumbPainter({
    required this.rig,
    required this.pose,
    required this.boneColor,
    required this.jointColor,
  });

  final Rig rig;
  final RigPose pose;
  final Color boneColor;
  final Color jointColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (rig.bones.isEmpty || size.isEmpty) return;
    final solved = RigSolver.solveIk(rig, pose.bones, pose.ik);
    final segments = <(Offset, Offset)>[];
    var minX = double.infinity, minY = double.infinity;
    var maxX = double.negativeInfinity, maxY = double.negativeInfinity;

    void include(Offset p) {
      if (p.dx < minX) minX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy > maxY) maxY = p.dy;
    }

    for (final b in rig.bones) {
      final m = solved.world[b.id];
      if (m == null) continue;
      final a = m.apply(b.head);
      final c = m.apply(b.tail);
      segments.add((a, c));
      include(a);
      include(c);
    }
    if (segments.isEmpty) return;

    final spanX = math.max(1.0, maxX - minX);
    final spanY = math.max(1.0, maxY - minY);
    const pad = 6.0;
    final scale = math.min((size.width - pad * 2) / spanX, (size.height - pad * 2) / spanY);
    final cx = (minX + maxX) / 2;
    final cy = (minY + maxY) / 2;
    Offset map(Offset p) => Offset(size.width / 2 + (p.dx - cx) * scale, size.height / 2 + (p.dy - cy) * scale);

    final stroke = Paint()
      ..color = boneColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final jointFill = Paint()..color = jointColor;

    for (final (a, b) in segments) {
      final ma = map(a), mb = map(b);
      canvas.drawLine(ma, mb, stroke);
      canvas.drawCircle(ma, 2.0, jointFill);
    }
  }

  @override
  bool shouldRepaint(_PoseThumbPainter old) =>
      old.rig != rig || old.pose != pose || old.boneColor != boneColor || old.jointColor != jointColor;
}
