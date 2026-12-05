import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../pixel/services/canvas_ops_service.dart';

/// Dialog for direct pixel-level color adjustments on the active layer:
/// HSL shift, Brightness/Contrast, Invert, and 1 px Outline.
class ColorAdjustmentsDialog extends StatefulWidget {
  const ColorAdjustmentsDialog({
    super.key,
    required this.pixels,
    required this.width,
    required this.height,
    required this.outlineColor,
    required this.onApply,
  });

  final Uint32List pixels;
  final int width;
  final int height;
  final Color outlineColor;
  final ValueChanged<Uint32List> onApply;

  static Future<void> show(
    BuildContext context, {
    required Uint32List pixels,
    required int width,
    required int height,
    required Color outlineColor,
    required ValueChanged<Uint32List> onApply,
  }) {
    return showDialog<void>(
      context: context,
      builder: (context) => ColorAdjustmentsDialog(
        pixels: pixels,
        width: width,
        height: height,
        outlineColor: outlineColor,
        onApply: onApply,
      ),
    );
  }

  @override
  State<ColorAdjustmentsDialog> createState() => _ColorAdjustmentsDialogState();
}

class _ColorAdjustmentsDialogState extends State<ColorAdjustmentsDialog> {
  double _hue = 0;
  double _saturation = 0;
  double _lightness = 0;
  double _brightness = 0;
  double _contrast = 0;
  bool _invert = false;
  bool _addOutline = false;

  Uint32List _computeResult() {
    var result = Uint32List.fromList(widget.pixels);
    if (_hue != 0 || _saturation != 0 || _lightness != 0) {
      result = CanvasOpsService.adjustHsl(
        result,
        hueDelta: _hue,
        saturationDelta: _saturation,
        lightnessDelta: _lightness,
      );
    }
    if (_brightness != 0 || _contrast != 0) {
      result = CanvasOpsService.adjustBrightnessContrast(
        result,
        brightness: _brightness,
        contrast: _contrast,
      );
    }
    if (_invert) {
      result = CanvasOpsService.invertColors(result);
    }
    if (_addOutline) {
      result = CanvasOpsService.outlineLayer(
        result,
        width: widget.width,
        height: widget.height,
        outlineArgb: widget.outlineColor.toARGB32(),
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return AlertDialog(
      title: const Text('Color Adjustments'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _slider('Hue', '${_hue.round()}°', _hue, -180, 180, (v) => setState(() => _hue = v)),
              _slider('Saturation', '${(_saturation * 100).round()}%', _saturation, -1, 1,
                  (v) => setState(() => _saturation = v)),
              _slider('Lightness', '${(_lightness * 100).round()}%', _lightness, -1, 1,
                  (v) => setState(() => _lightness = v)),
              const Divider(),
              _slider('Brightness', '${(_brightness * 100).round()}%', _brightness, -1, 1,
                  (v) => setState(() => _brightness = v)),
              _slider('Contrast', '${(_contrast * 100).round()}%', _contrast, -0.9, 0.9,
                  (v) => setState(() => _contrast = v)),
              const Divider(),
              SwitchListTile.adaptive(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('Invert Colors'),
                value: _invert,
                onChanged: (v) => setState(() => _invert = v),
              ),
              SwitchListTile.adaptive(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: const Text('Add 1px Outline'),
                value: _addOutline,
                onChanged: (v) => setState(() => _addOutline = v),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            widget.onApply(_computeResult());
            Navigator.of(context).pop();
          },
          child: Text(s.apply),
        ),
      ],
    );
  }

  Widget _slider(
    String label,
    String valueLabel,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text(valueLabel)],
        ),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
