import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../l10n/strings.dart';
import '../../../pixel/canvas/pixel_viewport_controller.dart';

/// Kept outside the artwork transform so the controls stay upright.
class PixelRotationControls extends StatelessWidget {
  const PixelRotationControls({super.key, required this.controller});

  final PixelViewportController controller;

  @override
  Widget build(BuildContext context) {
    final labels = Strings.of(context);
    return ValueListenableBuilder<(double, bool)>(
      valueListenable: controller.rotationReadout,
      builder: (context, value, _) {
        final (angle, locked) = value;
        final degrees = (angle * 180 / math.pi).round();
        return Material(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: .94),
          elevation: 2,
          borderRadius: BorderRadius.circular(20),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            MenuAnchor(
              menuChildren: [
                SizedBox(
                  width: 232,
                  child: Slider(
                    min: -math.pi,
                    max: math.pi,
                    value: math.atan2(math.sin(angle), math.cos(angle)),
                    label: '$degrees°',
                    onChanged: controller.rotateTo,
                  ),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.rotate_left),
                  onPressed: () => controller.rotateTo(angle - math.pi / 2),
                  child: const Text('−90°'),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.rotate_right),
                  onPressed: () => controller.rotateTo(angle + math.pi / 2),
                  child: const Text('+90°'),
                ),
                MenuItemButton(
                  leadingIcon: Icon(locked ? Icons.lock_open : Icons.lock_outline),
                  onPressed: controller.toggleRotationLock,
                  child: Text('${locked ? labels.unlockAction : labels.editorLock} · ${labels.rigRotation}'),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.center_focus_strong),
                  onPressed: controller.reset,
                  child: Text('${labels.reset} · ${labels.zoomToFit}'),
                ),
              ],
              builder: (context, menu, _) => IconButton(
                key: const ValueKey('canvas-view-rotation'),
                tooltip: labels.rigRotation,
                iconSize: 20,
                icon: Icon(locked ? Icons.screen_lock_rotation : Icons.screen_rotation_outlined),
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
              ),
            ),
            if (angle.abs() > 0.00001)
              TextButton(
                key: const ValueKey('canvas-reset-angle'),
                onPressed: () => controller.rotateTo(0),
                child: Text('$degrees°'),
              ),
          ]),
        );
      },
    );
  }
}
