import 'package:flutter/foundation.dart';
import '../../../core/services/analytics_features.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../pixel/tools.dart';
import '../../../providers/editor_settings_provider.dart';
import '../../../providers/shortcut_bindings_provider.dart';
import '../../../l10n/strings.dart';

class EditorSettingsDialog extends ConsumerWidget {
  const EditorSettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    trackFeature(context, AnalyticsFeature.editorSettings);
    final isMobile =
        !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android);

    if (isMobile) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const _EditorSettingsSheet(),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (context) => const EditorSettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(editorSettingsNotifierProvider);
    final notifier = ref.read(editorSettingsNotifierProvider.notifier);
    final theme = Theme.of(context);
    final s = Strings.of(context);

    final showStylusOption =
        !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.tune_rounded, size: 18, color: theme.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          Text(s.editorSettings, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.restore_rounded, size: 20),
            tooltip: s.resetToDefaults,
            visualDensity: VisualDensity.compact,
            onPressed: notifier.resetToDefaults,
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: (MediaQuery.sizeOf(context).height * 0.78).clamp(420.0, 720.0),
        ),
        child: SizedBox(
          width: 560,
          child: _SettingsBody(
            settings: settings,
            notifier: notifier,
            showStylusOption: showStylusOption,
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.done),
        ),
      ],
    );
  }
}

// ── Mobile bottom sheet ──────────────────────────────────────────────────────

class _EditorSettingsSheet extends ConsumerWidget {
  const _EditorSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(editorSettingsNotifierProvider);
    final notifier = ref.read(editorSettingsNotifierProvider.notifier);
    final theme = Theme.of(context);
    final s = Strings.of(context);

    final showStylusOption =
        !kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.tune_rounded, size: 18, color: theme.colorScheme.onPrimaryContainer),
                ),
                const SizedBox(width: 12),
                Text(s.editorSettings, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.restore_rounded, size: 20),
                  tooltip: s.resetToDefaults,
                  visualDensity: VisualDensity.compact,
                  onPressed: notifier.resetToDefaults,
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: _SettingsBody(
                settings: settings,
                notifier: notifier,
                showStylusOption: showStylusOption,
                compact: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared settings body ─────────────────────────────────────────────────────

class _SettingsBody extends ConsumerWidget {
  const _SettingsBody({
    required this.settings,
    required this.notifier,
    required this.showStylusOption,
    this.compact = false,
  });

  final EditorSettings settings;
  final EditorSettingsNotifier notifier;
  final bool showStylusOption;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Strings.of(context);
    final shortcutBindings = ref.watch(shortcutBindingsProvider);
    final shortcutNotifier = ref.read(shortcutBindingsProvider.notifier);
    final gap = compact ? 10.0 : 16.0;
    final divGap = compact ? 8.0 : 16.0;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Input (Stylus) ────────────────────────────────────────────────
          if (showStylusOption) ...[
            _SectionChip(icon: Icons.touch_app_rounded, label: s.input),
            SizedBox(height: compact ? 6 : 8),
            _StylusTile(settings: settings, notifier: notifier, compact: compact),
            SizedBox(height: compact ? 4 : 6),
            _ChoiceChipsRow<StylusPressureMode>(
              label: 'Stylus Pressure',
              value: settings.stylusPressureMode,
              options: const [
                (StylusPressureMode.off, 'Off'),
                (StylusPressureMode.size, 'Size'),
                (StylusPressureMode.opacity, 'Opacity'),
              ],
              onChanged: notifier.setStylusPressureMode,
            ),
            SizedBox(height: gap),
            const _ThinDivider(),
            SizedBox(height: divGap),
          ],

          // ── Display ───────────────────────────────────────────────────────
          _SectionChip(icon: Icons.grid_on_rounded, label: s.display),
          SizedBox(height: compact ? 4 : 8),
          _CompactSwitchTile(
            title: s.showGrid,
            subtitle: compact ? null : s.showGridSubtitle,
            icon: Icons.grid_3x3_rounded,
            value: settings.showGrid,
            onChanged: notifier.setShowGrid,
          ),
          _CompactSwitchTile(
            title: s.pixelGridOverlay,
            subtitle: compact ? null : s.pixelGridSubtitle,
            icon: Icons.grain_rounded,
            value: settings.showPixelGrid,
            onChanged: notifier.setShowPixelGrid,
          ),
          if (settings.showPixelGrid) ...[
            SizedBox(height: compact ? 2 : 4),
            _InlineSliderTile(
              label: s.gridOpacity,
              value: settings.pixelGridOpacity,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              onChanged: notifier.setPixelGridOpacity,
            ),
            SizedBox(height: compact ? 2 : 4),
            _ChoiceChipsRow<double>(
              label: 'Pixel Grid Min Zoom',
              value: settings.pixelGridMinZoom,
              options: const [
                (1.0, 'Always'),
                (2.0, '200%'),
                (3.0, '300%'),
                (4.0, '400%'),
              ],
              onChanged: notifier.setPixelGridMinZoom,
            ),
          ],
          SizedBox(height: compact ? 4 : 6),
          _ChoiceChipsRow<int>(
            label: 'Tile Grid',
            value: settings.tileGridSize,
            options: const [
              (0, 'Off'),
              (8, '8×8'),
              (16, '16×16'),
              (32, '32×32'),
            ],
            onChanged: notifier.setTileGridSize,
          ),
          _ChoiceChipsRow<CheckerboardStyle>(
            label: 'Canvas Backdrop',
            value: settings.checkerboardStyle,
            options: const [
              (CheckerboardStyle.solid, 'Solid'),
              (CheckerboardStyle.light, 'Light Checker'),
              (CheckerboardStyle.dark, 'Dark Checker'),
            ],
            onChanged: notifier.setCheckerboardStyle,
          ),
          if (settings.checkerboardStyle != CheckerboardStyle.solid)
            _ChoiceChipsRow<int>(
              label: 'Checker Cell Size',
              value: settings.checkerboardSize,
              options: const [
                (4, '4px'),
                (8, '8px'),
                (16, '16px'),
                (32, '32px'),
              ],
              onChanged: notifier.setCheckerboardSize,
            ),
          _CompactSwitchTile(
            title: 'Live Mini-Preview',
            subtitle: compact ? null : 'Show floating 1×/2×/4× preview window',
            icon: Icons.picture_in_picture_alt_rounded,
            value: settings.showMiniPreview,
            onChanged: notifier.setShowMiniPreview,
          ),
          _CompactSwitchTile(
            title: 'Left-Handed Layout',
            subtitle: compact ? null : 'Swap desktop tool rail and inspector sides',
            icon: Icons.swap_horiz_rounded,
            value: settings.leftHandedMode,
            onChanged: notifier.setLeftHandedMode,
          ),
          _ChoiceChipsRow<PixelAspectRatio>(
            label: 'Pixel Aspect Ratio',
            value: settings.pixelAspectRatio,
            options: const [
              (PixelAspectRatio.square, '1:1'),
              (PixelAspectRatio.wide, '2:1'),
              (PixelAspectRatio.tall, '1:2'),
            ],
            onChanged: notifier.setPixelAspectRatio,
          ),
          _CompactSwitchTile(
            title: 'Brush Footprint Outline',
            subtitle: compact ? null : 'Show exact pixel stamp while hovering',
            icon: Icons.crop_square_rounded,
            value: settings.showBrushOutline,
            onChanged: notifier.setShowBrushOutline,
          ),
          if (!showStylusOption)
            _CompactSwitchTile(
              title: 'Custom Tool Cursors',
              subtitle: compact ? null : 'Use instrument pointer icons on canvas',
              icon: Icons.near_me_outlined,
              value: settings.useCustomCursors,
              onChanged: notifier.setUseCustomCursors,
            ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Drawing ───────────────────────────────────────────────────────
          const _SectionChip(icon: Icons.brush_rounded, label: 'Drawing'),
          SizedBox(height: compact ? 4 : 8),
          _CompactSwitchTile(
            title: 'Pixel-Perfect Pencil',
            subtitle: compact ? null : 'Remove L-shaped doubles on 1px strokes',
            icon: Icons.auto_fix_high_rounded,
            value: settings.pixelPerfect,
            onChanged: notifier.setPixelPerfect,
          ),
          SizedBox(height: compact ? 4 : 6),
          _ChoiceChipsRow<BrushShape>(
            label: 'Brush Shape',
            value: settings.brushShape,
            options: const [
              (BrushShape.square, 'Square'),
              (BrushShape.circle, 'Circle'),
              (BrushShape.diamond, 'Diamond'),
            ],
            onChanged: notifier.setBrushShape,
          ),
          SizedBox(height: compact ? 4 : 6),
          _ChoiceChipsRow<MirrorAxis>(
            label: 'Symmetry Axis',
            value: settings.mirrorAxis,
            options: const [
              (MirrorAxis.vertical, 'Vertical'),
              (MirrorAxis.horizontal, 'Horizontal'),
              (MirrorAxis.both, 'Both'),
            ],
            onChanged: notifier.setMirrorAxis,
          ),
          SizedBox(height: compact ? 2 : 4),
          _InlineSliderTile(
            label: 'Symmetry Axis Position',
            value: settings.mirrorAxisOffset,
            min: 0.1,
            max: 0.9,
            divisions: 8,
            valueFormatter: (v) => '${(v * 100).round()}%',
            onChanged: notifier.setMirrorAxisOffset,
          ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          _SectionChip(
            icon: Icons.rotate_right_rounded,
            label: s.selectionTransforms,
          ),
          SizedBox(height: compact ? 4 : 8),
          _TransformInterpolationTile(
            settings: settings,
            notifier: notifier,
            compact: compact,
          ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Zoom & Navigation ─────────────────────────────────────────────
          _SectionChip(icon: Icons.zoom_in_rounded, label: s.zoomNavigation),
          SizedBox(height: compact ? 4 : 8),
          _InlineSliderTile(
            label: s.zoomSensitivity,
            value: settings.zoomSensitivity,
            min: 0.1,
            max: 1.0,
            divisions: 9,
            onChanged: notifier.setZoomSensitivity,
          ),
          SizedBox(height: compact ? 2 : 6),
          Row(
            children: [
              Expanded(
                child: _MiniSlider(
                  label: s.minZoom,
                  value: settings.minZoom,
                  min: 0.1,
                  max: 1.0,
                  onChanged: (v) => notifier.setZoomLimits(min: v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniSlider(
                  label: s.maxZoom,
                  value: settings.maxZoom,
                  min: 2.0,
                  max: 20.0,
                  onChanged: (v) => notifier.setZoomLimits(max: v),
                ),
              ),
            ],
          ),

          if (!showStylusOption) ...[
            SizedBox(height: compact ? 4 : 8),
            _ChoiceChipsRow<ScrollWheelMode>(
              label: 'Scroll Wheel',
              value: settings.scrollWheelMode,
              options: const [
                (ScrollWheelMode.zoom, 'Zoom'),
                (ScrollWheelMode.pan, 'Pan'),
              ],
              onChanged: notifier.setScrollWheelMode,
            ),
            if (settings.scrollWheelMode == ScrollWheelMode.zoom)
              _CompactSwitchTile(
                title: 'Invert Scroll Zoom',
                icon: Icons.swap_vert_rounded,
                value: settings.invertScrollZoom,
                onChanged: notifier.setInvertScrollZoom,
              ),
            SizedBox(height: compact ? 4 : 6),
            _ChoiceChipsRow<RightClickAction>(
              label: 'Right-Click Action',
              value: settings.rightClickAction,
              options: const [
                (RightClickAction.eyedropper, 'Eyedropper'),
                (RightClickAction.secondaryColor, 'Secondary'),
                (RightClickAction.eraser, 'Eraser'),
              ],
              onChanged: notifier.setRightClickAction,
            ),
          ],

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Gestures ──────────────────────────────────────────────────────
          _SectionChip(icon: Icons.gesture_rounded, label: s.gestures),
          SizedBox(height: compact ? 4 : 8),
          _CompactSwitchTile(
            title: s.twoFingerUndo,
            subtitle: compact ? null : s.twoFingerUndoSubtitle,
            icon: Icons.undo_rounded,
            value: settings.twoFingerUndoEnabled,
            onChanged: notifier.setTwoFingerUndoEnabled,
          ),
          _CompactSwitchTile(
            title: 'Three-Finger Redo',
            subtitle: compact ? null : 'Tap with three fingers to redo',
            icon: Icons.redo_rounded,
            value: settings.threeFingerRedoEnabled,
            onChanged: notifier.setThreeFingerRedoEnabled,
          ),
          if (showStylusOption)
            _CompactSwitchTile(
              title: 'Haptic Feedback',
              subtitle: compact ? null : 'Subtle vibration on tool & undo actions',
              icon: Icons.vibration_rounded,
              value: settings.hapticsEnabled,
              onChanged: notifier.setHapticsEnabled,
            ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Workflow & Performance ────────────────────────────────────────
          const _SectionChip(icon: Icons.speed_rounded, label: 'Workflow'),
          SizedBox(height: compact ? 4 : 8),
          _ChoiceChipsRow<int>(
            label: 'Undo History Limit',
            value: settings.undoHistoryLimit,
            options: const [
              (50, '50'),
              (100, '100'),
              (250, '250'),
            ],
            onChanged: notifier.setUndoHistoryLimit,
          ),
          _ChoiceChipsRow<int>(
            label: 'Default Export Scale',
            value: settings.defaultExportScale,
            options: const [
              (1, '1×'),
              (2, '2×'),
              (4, '4×'),
              (8, '8×'),
            ],
            onChanged: notifier.setDefaultExportScale,
          ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Animation & Onion Skin ────────────────────────────────────────
          const _SectionChip(icon: Icons.movie_creation_outlined, label: 'Animation'),
          SizedBox(height: compact ? 4 : 8),
          _ChoiceChipsRow<PlaybackLoopMode>(
            label: 'Playback Loop',
            value: settings.playbackLoopMode,
            options: const [
              (PlaybackLoopMode.forward, 'Forward'),
              (PlaybackLoopMode.reverse, 'Reverse'),
              (PlaybackLoopMode.pingPong, 'Ping-Pong'),
            ],
            onChanged: notifier.setPlaybackLoopMode,
          ),
          _ChoiceChipsRow<int>(
            label: 'Onion Skin Previous Frames',
            value: settings.onionSkinPrevCount,
            options: const [
              (1, '1'),
              (2, '2'),
              (3, '3'),
            ],
            onChanged: notifier.setOnionSkinPrevCount,
          ),
          _ChoiceChipsRow<int>(
            label: 'Onion Skin Next Frames',
            value: settings.onionSkinNextCount,
            options: const [
              (0, 'Off'),
              (1, '1'),
              (2, '2'),
            ],
            onChanged: notifier.setOnionSkinNextCount,
          ),
          _CompactSwitchTile(
            title: 'Onion Skin Red/Blue Tint',
            subtitle: compact ? null : 'Tint previous frames red and next frames blue',
            icon: Icons.palette_outlined,
            value: settings.onionSkinTintEnabled,
            onChanged: notifier.setOnionSkinTintEnabled,
          ),

          SizedBox(height: gap),
          const _ThinDivider(),
          SizedBox(height: divGap),

          // ── Shortcuts & Accessibility ─────────────────────────────────────
          const _SectionChip(icon: Icons.keyboard_rounded, label: 'Shortcuts & Accessibility'),
          SizedBox(height: compact ? 4 : 8),
          _ChoiceChipsRow<ShortcutProfile>(
            label: 'Shortcut Profile',
            value: shortcutBindings.profile,
            options: const [
              (ShortcutProfile.picell, 'Picell'),
              (ShortcutProfile.aseprite, 'Aseprite'),
              (ShortcutProfile.photoshop, 'Photoshop'),
            ],
            onChanged: shortcutNotifier.setProfile,
          ),
          _CompactSwitchTile(
            title: 'Reduce Motion',
            subtitle: compact ? null : 'Minimize non-essential UI animations',
            icon: Icons.motion_photos_off_rounded,
            value: settings.reduceMotion,
            onChanged: notifier.setReduceMotion,
          ),
        ],
      ),
    );
  }
}

class _ChoiceChipsRow<T> extends StatelessWidget {
  const _ChoiceChipsRow({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (optionValue, optionLabel) in options)
                ChoiceChip(
                  label: Text(optionLabel),
                  selected: optionValue == value,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onChanged(optionValue),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Reusable sub-widgets ─────────────────────────────────────────────────────

class _SectionChip extends StatelessWidget {
  const _SectionChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.primary),
        const SizedBox(width: 5),
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _ThinDivider extends StatelessWidget {
  const _ThinDivider();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5));
}

class _CompactSwitchTile extends StatelessWidget {
  const _CompactSwitchTile({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: value ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 16,
                color: value ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineSliderTile extends StatelessWidget {
  const _InlineSliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    this.valueFormatter,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String Function(double)? valueFormatter;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  valueFormatter?.call(value) ?? value.toStringAsFixed(1),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2.5,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSlider extends StatelessWidget {
  const _MiniSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.labelSmall),
            Text(
              value.toStringAsFixed(1),
              style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _TransformInterpolationTile extends StatelessWidget {
  const _TransformInterpolationTile({
    required this.settings,
    required this.notifier,
    this.compact = false,
  });

  final EditorSettings settings;
  final EditorSettingsNotifier notifier;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = Strings.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 10 : 12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.transformInterpolation,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 4),
            Text(
              s.transformInterpolationSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          SizedBox(height: compact ? 10 : 12),
          SegmentedButton<TransformInterpolation>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment<TransformInterpolation>(
                value: TransformInterpolation.nearest,
                label: Text(s.nearestNeighbor),
              ),
              ButtonSegment<TransformInterpolation>(
                value: TransformInterpolation.bilinear,
                label: Text(s.bilinear),
              ),
              const ButtonSegment<TransformInterpolation>(
                value: TransformInterpolation.rotSprite,
                label: Text('RotSprite'),
                tooltip: 'Nearest for resizing; clean pixel-art rotation',
              ),
            ],
            selected: {settings.transformInterpolation},
            onSelectionChanged: (selection) {
              if (selection.isEmpty) return;
              notifier.setTransformInterpolation(selection.first);
            },
          ),
        ],
      ),
    );
  }
}

class _StylusTile extends StatelessWidget {
  const _StylusTile({
    required this.settings,
    required this.notifier,
    this.compact = false,
  });

  final EditorSettings settings;
  final EditorSettingsNotifier notifier;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isStylusMode = settings.inputMode == InputMode.stylusOnly;
    final s = Strings.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        border: Border.all(
          color: isStylusMode ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
          width: isStylusMode ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
        color: isStylusMode ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3) : null,
      ),
      child: InkWell(
        onTap: notifier.toggleStylusMode,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(compact ? 10 : 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isStylusMode ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.draw_outlined,
                  size: 18,
                  color: isStylusMode ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.stylusMode, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                    Text(
                      isStylusMode ? s.stylusModeSubtitleOn : s.stylusModeSubtitleOff,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isStylusMode ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isStylusMode,
                onChanged: (_) => notifier.toggleStylusMode(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
