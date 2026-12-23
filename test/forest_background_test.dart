import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/forest.dart';
import 'package:picell/app/theme/theme.dart';

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  tearDownAll(() => PvTokens.useDesignFonts = true);

  testWidgets('Forest resizes and honors reduced motion', (tester) async {
    final theme = buildForestTheme();
    final key = GlobalKey();
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> render(bool reduced) => tester.pumpWidget(MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: RepaintBoundary(key: key, child: ForestBackground(theme: theme, intensity: 1, enableAnimation: true)),
        ));

    Future<Uint8List> frame() async {
      final layer = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final bytes = await tester.runAsync(() async {
        final image = await layer.toImage(pixelRatio: 0.25);
        try {
          return (await image.toByteData())!.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      });
      return bytes!;
    }

    for (final size in [const Size(390, 800), const Size(900, 500)]) {
      await tester.binding.setSurfaceSize(size);
      await render(false);
      expect(tester.getSize(find.byKey(key)), size);
      final start = await frame();
      await tester.pump(const Duration(seconds: 1));
      expect(await frame(), isNot(orderedEquals(start)));
      await render(true);
      final still = await frame();
      await tester.pump(const Duration(seconds: 1));
      expect(await frame(), orderedEquals(still));
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });
}
