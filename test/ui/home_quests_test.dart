import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/progression_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/progression_provider.dart';
import 'package:picell/ui/widgets/home/home_quests.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

class _Progression extends ProgressionNotifier {
  @override
  ProgressionState build() => const ProgressionState(coins: 1234);
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  for (final width in const [320.0, 390.0, 700.0, 1048.0]) {
    for (final locale in const [Locale('en'), Locale('ru')]) {
      testWidgets('header fits and opens the store at ${width.toInt()} (${locale.languageCode})', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 800);
        addTearDown(tester.view.reset);
        var opened = 0;
        await tester.pumpWidget(ProviderScope(
          overrides: [progressionProvider.overrideWith(_Progression.new)],
          child: MaterialApp(
            theme: AppTheme.defaultTheme.themeData,
            locale: locale,
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: Scaffold(
              body: HomeQuests(
                layout: PvHomeLayout.forWidth(width),
                onEffectStore: () => opened++,
                body: const SizedBox(),
              ),
            ),
          ),
        ));
        await tester.tap(find.byKey(const ValueKey('wallet-chip')));
        expect(opened, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
