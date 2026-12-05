import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/core/utils/cursor_manager.dart';
import 'package:picell/pixel/tools.dart';

void main() {
  setUp(() {
    CursorManager.instance.reset();
  });

  tearDown(() {
    CursorManager.instance.reset();
  });

  test('every PixelTool has a CursorSpec with valid hotspot bounds', () {
    for (final tool in PixelTool.values) {
      final spec = CursorManager.toolSpecs[tool];
      expect(spec, isNotNull, reason: 'Missing CursorSpec for $tool');
      expect(spec!.assetPath, startsWith('assets/cursors/'));
      expect(spec.assetPath, endsWith('.svg'));
      expect(spec.logicalSize, greaterThan(0));
      expect(spec.hotX, inInclusiveRange(0, spec.logicalSize - 1), reason: 'Invalid hotX for $tool');
      expect(spec.hotY, inInclusiveRange(0, spec.logicalSize - 1), reason: 'Invalid hotY for $tool');
    }
  });

  test('every referenced cursor SVG asset exists and parses cleanly with flutter_svg', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final uniquePaths = CursorManager.toolSpecs.values.map((spec) => spec.assetPath).toSet();
    expect(uniquePaths, isNotEmpty);

    for (final path in uniquePaths) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: 'Missing cursor SVG file: $path');
      final contents = file.readAsStringSync();
      expect(contents, contains('<svg'));
      expect(contents, contains('viewBox="0 0 24 24"'));
      expect(contents, contains('</svg>'));

      final info = await vg.loadPicture(SvgStringLoader(contents), null);
      expect(info.size.width, 24, reason: 'Unexpected SVG width for $path');
      expect(info.size.height, 24, reason: 'Unexpected SVG height for $path');
      info.picture.dispose();
    }
  });

  test('init deduplicates shared SVG specs and is idempotent', () async {
    final loadedPaths = <String>[];
    final fakeCursorByPath = <String, MouseCursor>{};

    Future<MouseCursor?> fakeLoader(CursorSpec spec) async {
      loadedPaths.add(spec.assetPath);
      return fakeCursorByPath.putIfAbsent(spec.assetPath, () => SystemMouseCursors.precise);
    }

    await CursorManager.instance.init(loader: fakeLoader, forceEnable: true);
    final uniqueSpecCount = CursorManager.toolSpecs.values.toSet().length;
    expect(loadedPaths.length, uniqueSpecCount);

    for (final tool in PixelTool.values) {
      expect(CursorManager.instance.getCursor(tool), isNotNull, reason: 'Cursor not registered for $tool');
    }

    // Second init() call should be a no-op.
    await CursorManager.instance.init(loader: fakeLoader, forceEnable: true);
    expect(loadedPaths.length, uniqueSpecCount);
  });

  test('init isolates individual asset failures and keeps remaining cursors', () async {
    await CursorManager.instance.init(
      forceEnable: true,
      loader: (spec) async {
        if (spec.assetPath.endsWith('cursor_pencil.svg')) {
          throw StateError('Simulated SVG load failure');
        }
        return SystemMouseCursors.click;
      },
    );

    expect(CursorManager.instance.getCursor(PixelTool.pencil), isNull);
    expect(CursorManager.instance.getCursor(PixelTool.eraser), SystemMouseCursors.click);
    expect(CursorManager.instance.getCursor(PixelTool.brush), SystemMouseCursors.click);
  });

  test('init is a no-op when disabled (mobile platforms)', () async {
    var calls = 0;
    await CursorManager.instance.init(
      forceEnable: false,
      loader: (_) async {
        calls++;
        return SystemMouseCursors.click;
      },
    );

    expect(calls, 0);
    expect(CursorManager.instance.getCursor(PixelTool.pencil), isNull);
  });
}
