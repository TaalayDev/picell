import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/file_utils.dart';
import '../../../data/models/layer.dart';
import '../../../data/models/rig/rig.dart';
import '../../../l10n/strings.dart';
import '../../../pixel/rig/rig_gif.dart';

enum _PreviewBackdrop { checker, dark, light }

/// Shows a rendered GIF of the rig's animation, looping, with live scale
/// selection (1×/2×/4×/8×), backdrop preview, and optional PNG sprite-sheet
/// export. Its pixels are always shown with crisp nearest-neighbour scaling.
class RigGifPreviewDialog extends StatefulWidget {
  const RigGifPreviewDialog({
    super.key,
    required this.bytes,
    required this.fileName,
    this.onBeforeSave,
    this.rig,
    this.restLayers,
    this.width,
    this.height,
  });

  final Uint8List bytes;
  final String fileName;

  /// Asked before saving GIF or sprite sheet; false cancels the save.
  final Future<bool> Function()? onBeforeSave;

  /// Optional rig context enabling interactive scale re-rendering and PNG
  /// sprite sheet export directly from the modal.
  final Rig? rig;
  final List<Layer>? restLayers;
  final int? width;
  final int? height;

  static Future<void> show(
    BuildContext context, {
    required Uint8List bytes,
    required String fileName,
    Future<bool> Function()? onBeforeSave,
    Rig? rig,
    List<Layer>? restLayers,
    int? width,
    int? height,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => RigGifPreviewDialog(
        bytes: bytes,
        fileName: fileName,
        onBeforeSave: onBeforeSave,
        rig: rig,
        restLayers: restLayers,
        width: width,
        height: height,
      ),
    );
  }

  @override
  State<RigGifPreviewDialog> createState() => _RigGifPreviewDialogState();
}

class _RigGifPreviewDialogState extends State<RigGifPreviewDialog> {
  late Uint8List _bytes = widget.bytes;
  late int _scale = widget.width != null && widget.height != null
      ? RigGif.scaleFor(widget.width!, widget.height!)
      : 1;
  _PreviewBackdrop _backdrop = _PreviewBackdrop.checker;
  bool _rebuilding = false;
  bool _exportingSheet = false;

  bool get _canReencode =>
      widget.rig != null && widget.restLayers != null && widget.width != null && widget.height != null;

  Future<void> _setScale(int scale) async {
    if (!_canReencode || scale == _scale || _rebuilding) return;
    setState(() {
      _scale = scale;
      _rebuilding = true;
    });
    try {
      final rendered = await RigGif.render(
        rig: widget.rig!,
        restLayers: widget.restLayers!,
        width: widget.width!,
        height: widget.height!,
        scale: scale,
      );
      if (mounted) setState(() => _bytes = rendered);
    } finally {
      if (mounted) setState(() => _rebuilding = false);
    }
  }

  Future<void> _saveSpriteSheet(BuildContext context) async {
    if (!_canReencode || _exportingSheet) return;
    final gate = widget.onBeforeSave;
    if (gate != null && !await gate()) return;
    if (!mounted || !context.mounted) return;
    setState(() => _exportingSheet = true);
    try {
      final sheetBytes = await RigGif.renderSpriteSheet(
        rig: widget.rig!,
        restLayers: widget.restLayers!,
        width: widget.width!,
        height: widget.height!,
        scale: _scale,
      );
      if (!mounted || !context.mounted) return;
      final base = widget.fileName.replaceAll(RegExp(r'\.gif$', caseSensitive: false), '');
      FileUtils(context).saveImage(sheetBytes, '$base-sheet.png');
    } finally {
      if (mounted) setState(() => _exportingSheet = false);
    }
  }

  String _formatKb(int length) {
    final kb = length / 1024;
    return kb < 10 ? '${kb.toStringAsFixed(1)} KB' : '${kb.round()} KB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pv = context.pv;
    final clip = widget.rig?.activeClip;
    final scales = <int>{1, 2, 4, 8, if (_canReencode) _scale}.toList()..sort();

    final Color bgColor = switch (_backdrop) {
      _PreviewBackdrop.checker => theme.colorScheme.surfaceContainerHighest,
      _PreviewBackdrop.dark => Colors.black87,
      _PreviewBackdrop.light => Colors.white,
    };

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(Strings.of(context).rigPreviewTitle)),
          if (_rebuilding || _exportingSheet)
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        ],
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 280),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: pv.divider),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Image.memory(
                      _bytes,
                      key: const ValueKey('rig-gif-preview'),
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Metadata readout pill (frames, FPS, output size, estimated file size)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (clip != null)
                    Text(
                      '${clip.length}f · ${clip.fps} FPS · ${clip.loop ? 'Loop' : 'Once'}',
                      style: pv.mono(size: 11, color: pv.textSecondary),
                    ),
                  if (widget.width != null && widget.height != null)
                    Text(
                      '${widget.width! * _scale}×${widget.height! * _scale}px',
                      style: pv.mono(size: 11, color: pv.textSecondary),
                    ),
                  Text(
                    _formatKb(_bytes.length),
                    style: pv.mono(size: 11, color: pv.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('Backdrop', style: theme.textTheme.labelSmall),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final entry in const [
                          (_PreviewBackdrop.checker, 'Auto'),
                          (_PreviewBackdrop.dark, 'Dark'),
                          (_PreviewBackdrop.light, 'Light'),
                        ])
                          ChoiceChip(
                            label: Text(entry.$2),
                            selected: _backdrop == entry.$1,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => setState(() => _backdrop = entry.$1),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_canReencode) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text('Scale', style: theme.textTheme.labelSmall),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        children: [
                          for (final s in scales.where((s) => s <= 8 || s == _scale))
                            ChoiceChip(
                              key: ValueKey('rig-gif-scale-$s'),
                              label: Text('$s×'),
                              selected: _scale == s,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) => _setScale(s),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(Strings.of(context).close)),
        if (_canReencode)
          OutlinedButton.icon(
            key: const ValueKey('save-rig-sheet'),
            icon: const Icon(Icons.grid_on_outlined, size: 16),
            label: const Text('Sprite sheet'),
            onPressed: _exportingSheet ? null : () => _saveSpriteSheet(context),
          ),
        FilledButton.icon(
          key: const ValueKey('save-rig-gif'),
          icon: const Icon(Icons.download, size: 16),
          label: Text(Strings.of(context).rigSaveGif),
          onPressed: _rebuilding
              ? null
              : () async {
                  final gate = widget.onBeforeSave;
                  if (gate != null && !await gate()) return;
                  if (context.mounted) FileUtils(context).saveImage(_bytes, widget.fileName);
                },
        ),
      ],
    );
  }
}
