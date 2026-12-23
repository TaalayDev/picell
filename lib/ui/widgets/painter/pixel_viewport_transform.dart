import 'package:flutter/widgets.dart';

import '../../../pixel/canvas/pixel_viewport_controller.dart';

class PixelViewportTransform extends StatelessWidget {
  const PixelViewportTransform({super.key, required this.controller, required this.child});

  final PixelViewportController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        child: child,
        builder: (_, artwork) => Transform(
          transform: Matrix4.identity()
            ..translateByDouble(controller.offset.dx, controller.offset.dy, 0.0, 1.0)
            ..rotateZ(controller.rotation)
            ..scaleByDouble(controller.scale, controller.scale, 1.0, 1.0),
          transformHitTests: true,
          child: artwork,
        ),
      );
}
