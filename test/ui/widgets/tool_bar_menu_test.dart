import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/data/models/challenge_models.dart';
import 'package:picell/providers/challenges_provider.dart';
import 'package:picell/data/models/selection_region.dart';
import 'package:picell/data/models/subscription_model.dart';
import 'package:picell/data/storage/local_storage.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/pixel/tools.dart';
import 'package:picell/ui/widgets/tool_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.init();
  });

  testWidgets('options row keeps the Add menu; File and View moved to More', (tester) async {
    var effectsCalls = 0;

    final project = Project(
      id: 1,
      name: 'Toolbar test',
      width: 16,
      height: 16,
      createdAt: DateTime(2026),
      editedAt: DateTime(2026),
    );
    final currentTool = ValueNotifier(PixelTool.pencil);
    final currentModifier = ValueNotifier(PixelModifier.none);
    final brushSize = ValueNotifier(1);
    final sprayIntensity = ValueNotifier(1);
    final selectionMode = ValueNotifier(SelectionMode.replace);

    addTearDown(() {
      currentTool.dispose();
      currentModifier.dispose();
      brushSize.dispose();
      sprayIntensity.dispose();
      selectionMode.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentChallengesProvider.overrideWith(_NoChallenges.new)],
        child: MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: ToolBar(
              currentTool: currentTool,
              currentModifier: currentModifier,
              brushSize: brushSize,
              sprayIntensity: sprayIntensity,
              onSelectTool: (tool) => currentTool.value = tool,
              onSelectModifier: (modifier) => currentModifier.value = modifier,
              onUndo: () {},
              onRedo: () {},
              currentColor: Colors.black,
              onColorPicker: () {},
              subscription: const UserSubscription.free(),
              project: project,
              selectionMode: selectionMode,
              onEffects: () => effectsCalls++,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('toolbar-file-menu')), findsNothing);
    expect(find.byKey(const ValueKey('toolbar-view-menu')), findsNothing);
    expect(find.byKey(const ValueKey('toolbar-add-menu')), findsOneWidget);
    expect(effectsCalls, 0);

    await tester.tap(find.byKey(const ValueKey('toolbar-add-menu')));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Textures'), findsOneWidget);
    expect(find.text('Generators'), findsOneWidget);
    expect(find.text('Animation'), findsOneWidget);
    expect(find.text('Lighting'), findsOneWidget);
    expect(find.text('Distortions'), findsNothing);
    expect(find.text('Layer Effects'), findsNothing);
    expect(find.text('Template Gallery'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('toolbar-add-filters')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('toolbar-add-filter-effects')),
      findsOneWidget,
    );
    expect(find.text('Distortions'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('toolbar-add-distortions')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select Distortion'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('toolbar-add-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Textures'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select Material'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('toolbar-add-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Animation'));
    await tester.pumpAndSettle();
    expect(find.text('Transformers'), findsOneWidget);
    expect(find.text('Special effects'), findsOneWidget);
    await tester.tap(find.text('Transformers'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Select Transformer'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('Add menu displays icons and keyboard shortcuts', (tester) async {
    final project = Project(
      id: 2,
      name: 'Toolbar icon test',
      width: 16,
      height: 16,
      createdAt: DateTime(2026),
      editedAt: DateTime(2026),
    );
    final currentTool = ValueNotifier(PixelTool.pencil);
    final currentModifier = ValueNotifier(PixelModifier.none);
    final brushSize = ValueNotifier(1);
    final sprayIntensity = ValueNotifier(1);
    final selectionMode = ValueNotifier(SelectionMode.replace);

    addTearDown(() {
      currentTool.dispose();
      currentModifier.dispose();
      brushSize.dispose();
      sprayIntensity.dispose();
      selectionMode.dispose();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentChallengesProvider.overrideWith(_NoChallenges.new)],
        child: MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: ToolBar(
              currentTool: currentTool,
              currentModifier: currentModifier,
              brushSize: brushSize,
              sprayIntensity: sprayIntensity,
              onSelectTool: (tool) => currentTool.value = tool,
              onSelectModifier: (modifier) => currentModifier.value = modifier,
              onUndo: () {},
              onRedo: () {},
              currentColor: Colors.black,
              onColorPicker: () {},
              subscription: const UserSubscription.free(),
              project: project,
              selectionMode: selectionMode,
              tileModeEnabled: true,
              showPrevFrames: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 3. Verify Add menu icons and shortcuts
    await tester.tap(find.byKey(const ValueKey('toolbar-add-menu')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.filter_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.texture_outlined), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_outlined), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_motion_outlined), findsOneWidget);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    // Open Filters submenu
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.waves_outlined), findsOneWidget);

    // Open Animation submenu
    await tester.tap(find.text('Animation'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.transform), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    expect(find.text('Alt + 4'), findsOneWidget);
    expect(find.text('Alt + 5'), findsOneWidget);
  });

  Future<void> pumpMore(
      WidgetTester tester, EditorMoreMenu Function(Widget Function(BuildContext, VoidCallback)) build) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: build((context, open) => IconButton(
                    key: const ValueKey('more'),
                    onPressed: open,
                    icon: const Icon(Icons.more_horiz),
                  )),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('more')));
    await tester.pumpAndSettle();
  }

  testWidgets('More holds the file actions and view options', (tester) async {
    var historyCalls = 0;
    var tileModeCalls = 0;
    await pumpMore(
      tester,
      (child) => EditorMoreMenu(
        onShowHistory: () => historyCalls++,
        onToggleTileMode: () => tileModeCalls++,
        tileModeEnabled: true,
        showPrevFrames: true,
        onToggleOnionSkin: () {},
        onZoomIn: () {},
        onZoomOut: () {},
        onZoomFit: () {},
        onZoom100: () {},
        child: child,
      ),
    );

    expect(find.text('History'), findsOneWidget);
    expect(find.text('Keyboard Shortcuts'), findsOneWidget);
    expect(find.text('Editor Settings'), findsOneWidget);
    expect(find.text('Tile Mode - preview seamless tiling'), findsOneWidget);
    expect(find.text('Show Grid'), findsOneWidget);
    expect(find.text('Onion Skin (long-press to set opacity)'), findsOneWidget);
    expect(find.text('Shift + T'), findsOneWidget);
    expect(find.text('Shift + O'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
    for (final shortcut in ['+', '-', '0', '1']) {
      expect(find.text(shortcut), findsOneWidget);
    }

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(historyCalls, 1);

    await tester.tap(find.byKey(const ValueKey('more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tile Mode - preview seamless tiling'));
    await tester.pumpAndSettle();
    expect(tileModeCalls, 1);
  });

  testWidgets('wide windows leave history and view toggles out of More', (tester) async {
    await pumpMore(
      tester,
      (child) => EditorMoreMenu(
        includeHistory: false,
        includeViewToggles: false,
        onShowHistory: () {},
        child: child,
      ),
    );
    expect(find.text('History'), findsNothing);
    expect(find.text('Show Grid'), findsNothing);
    expect(find.text('Tile Mode - preview seamless tiling'), findsNothing);
    expect(find.text('Keyboard Shortcuts'), findsOneWidget);
    expect(find.text('Onion skin opacity'), findsOneWidget);
  });
}

class _NoChallenges extends CurrentChallengesNotifier {
  @override
  Future<CurrentChallenges?> build() async => null;
}
