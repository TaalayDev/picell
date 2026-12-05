import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/ui/widgets/editor/editor_action_pill.dart';
import 'package:picell/ui/widgets/editor/editor_atoms.dart';

Future<void> _pump(WidgetTester tester, Widget pill, {Size size = const Size(390, 844)}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.fromType(ThemeType.darkMode).themeData,
      home: Scaffold(body: Align(alignment: Alignment.bottomCenter, child: pill)),
    ),
  );
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  testWidgets('Cancel, quick actions and Apply each fire', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      EditorActionPill(
        status: 'Selection 20×26',
        cancelLabel: 'Deselect',
        onCancel: () => calls.add('cancel'),
        applyLabel: 'Done',
        onApply: () => calls.add('apply'),
        quickActions: [
          (key: const ValueKey('flip'), icon: Icons.flip, label: 'Flip', onPressed: () => calls.add('flip')),
        ],
      ),
    );

    expect(find.text('Selection 20×26'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('editor-pill-cancel')));
    await tester.tap(find.byKey(const ValueKey('flip')));
    await tester.tap(find.byKey(const ValueKey('editor-pill-apply')));
    expect(calls, ['cancel', 'flip', 'apply']);
  });

  testWidgets('a session without quick actions is just Cancel and Apply', (tester) async {
    await _pump(
      tester,
      EditorActionPill(status: 'Pen path', cancelLabel: 'Cancel', onCancel: () {}, applyLabel: 'Done', onApply: () {}),
    );
    expect(find.byType(EditorIconButton), findsOneWidget);
    expect(find.bySemanticsLabel('Done'), findsOneWidget);
  });

  testWidgets('many quick actions scroll instead of overflowing on a 320 phone', (tester) async {
    await _pump(
      tester,
      EditorActionPill(
        status: 'Selection 8×8',
        cancelLabel: 'Deselect',
        onCancel: () {},
        applyLabel: 'Done',
        onApply: () {},
        quickActions: [
          for (var i = 0; i < 8; i++) (key: ValueKey('q$i'), icon: Icons.star, label: 'Action $i', onPressed: () {}),
        ],
      ),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byKey(const ValueKey('editor-pill-apply'))).right, lessThanOrEqualTo(320));
  });
}
