import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../data.dart';
import '../layers_preview.dart';
import '../pv/pv.dart';

/// Floating live mini-preview window for the canvas stage.
/// Renders the sprite at crisp 1×/2×/4× scale and can play the current
/// animation state live while the artist draws zoomed in.
class EditorMiniPreview extends StatefulWidget {
  const EditorMiniPreview({
    super.key,
    required this.frames,
    required this.activeFrameIndex,
    required this.width,
    required this.height,
    required this.onClose,
  });

  final List<AnimationFrame> frames;
  final int activeFrameIndex;
  final int width;
  final int height;
  final VoidCallback onClose;

  @override
  State<EditorMiniPreview> createState() => _EditorMiniPreviewState();
}

class _EditorMiniPreviewState extends State<EditorMiniPreview> {
  int _scale = 2;
  bool _playing = false;
  int _playIndex = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay() {
    if (widget.frames.length <= 1) return;
    setState(() => _playing = !_playing);
    _timer?.cancel();
    if (_playing) {
      _playIndex = widget.activeFrameIndex.clamp(0, widget.frames.length - 1);
      _scheduleNextFrame();
    }
  }

  void _scheduleNextFrame() {
    if (!_playing || !mounted || widget.frames.isEmpty) return;
    final frame = widget.frames[_playIndex % widget.frames.length];
    final ms = frame.duration.clamp(30, 2000);
    _timer = Timer(Duration(milliseconds: ms), () {
      if (!mounted || !_playing) return;
      setState(() {
        _playIndex = (_playIndex + 1) % widget.frames.length;
      });
      _scheduleNextFrame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    if (widget.frames.isEmpty) return const SizedBox.shrink();

    final index = _playing
        ? _playIndex % widget.frames.length
        : widget.activeFrameIndex.clamp(0, widget.frames.length - 1);
    final frame = widget.frames[index];

    final previewW = (widget.width * _scale).toDouble().clamp(48.0, 160.0);
    final previewH = (widget.height * _scale).toDouble().clamp(48.0, 160.0);

    return Material(
      color: pv.surfaceHigh,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PvRadius.control),
        side: BorderSide(color: pv.divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PvSpace.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_scale}×',
                  style: pv.mono(size: 11, weight: FontWeight.w600, color: pv.textMuted),
                ),
                const SizedBox(width: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => setState(() => _scale = _scale == 1 ? 2 : (_scale == 2 ? 4 : 1)),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.zoom_in_rounded, size: 14, color: pv.textMuted),
                  ),
                ),
                if (widget.frames.length > 1)
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: _togglePlay,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 15,
                        color: _playing ? pv.accentText : pv.textMuted,
                      ),
                    ),
                  ),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: widget.onClose,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.close_rounded, size: 14, color: pv.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: previewW,
                height: previewH,
                decoration: BoxDecoration(
                  color: pv.surface,
                  border: Border.all(color: pv.divider),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: LayersPreview(
                  width: widget.width,
                  height: widget.height,
                  layers: frame.layers,
                  builder: (context, image) => image == null
                      ? const SizedBox.shrink()
                      : RawImage(
                          image: image,
                          filterQuality: FilterQuality.none,
                          fit: BoxFit.contain,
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
