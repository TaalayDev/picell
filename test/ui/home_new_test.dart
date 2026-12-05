import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/ui/widgets/home/home_first_run.dart';
import 'package:picell/ui/widgets/home/home_new_sheet.dart';
import 'package:picell/ui/widgets/home/home_presets.dart';
import 'package:picell/ui/widgets/home/home_quick_create.dart';

Future<BuildContext> _pump(WidgetTester tester, Size size, Widget body, {Locale? locale}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.defaultTheme.themeData,
    locale: locale,
    localizationsDelegates: Strings.localizationsDelegates,
    supportedLocales: Strings.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: body)),
  ));
  await tester.pumpAndSettle();
  return tester.element(find.byType(SingleChildScrollView).first);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  test('only canvases above the plan limit are locked', () {
    expect(const HomePreset.square(64).lockedAt(64), isFalse);
    expect(const HomePreset.square(128).lockedAt(64), isTrue);
    expect(const HomePreset.tileset().lockedAt(64), isFalse);
  });

  for (final width in const [320.0, 390.0, 700.0, 1280.0]) {
    testWidgets('the sheet returns the chosen preset or row at ${width.toInt()}', (tester) async {
      final context = await _pump(tester, Size(width, 800), const SizedBox());

      var result = showHomeNewSheet(context, maxCanvasSize: 64, lastSize: 32);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), width < 800 ? findsOneWidget : findsNothing);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home-preset-32')));
      await tester.pumpAndSettle();
      expect((await result as HomeNewPreset).preset.size, 32);

      result = showHomeNewSheet(context, maxCanvasSize: 1024);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock_outline), findsNothing);
      await tester.tap(find.byKey(const ValueKey('home-new-custom')));
      await tester.pumpAndSettle();
      expect(await result, isA<HomeNewCustom>());
      expect(tester.takeException(), isNull);
    });
  }

  for (final locale in const [Locale('en'), Locale('ru')]) {
    testWidgets('first run and quick create fit narrow and wide (${locale.languageCode})', (tester) async {
      var imports = 0;
      final picked = <int?>[];
      for (final width in const [320.0, 390.0, 1280.0]) {
        await _pump(
          tester,
          Size(width, 1200),
          HomeFirstRun(
              onPick: (p) => picked.add(p.size),
              onImport: () => imports++,
              onOpenBoneRigExample: () {},
              maxCanvasSize: 64),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byKey(const ValueKey('home-preset-16')));
      await tester.tap(find.byKey(const ValueKey('home-import')));

      for (final width in const [488.0, 968.0]) {
        await _pump(
          tester,
          Size(width, 600),
          HomeQuickCreate(onPick: (p) => picked.add(p.size), onImport: () => imports++, maxCanvasSize: 64),
          locale: locale,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('home-preset-64')));
        await tester.tap(find.byKey(const ValueKey('home-drop-zone')));
      }
      expect(picked, [16, 64, 64]);
      expect(imports, 3);
    });
  }
}
