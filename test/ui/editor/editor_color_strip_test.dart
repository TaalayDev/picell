import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/core/colors.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/imported_palette_provider.dart';
import 'package:picell/ui/screens/editor/editor_layout.dart';
import 'package:picell/ui/widgets/editor/editor_color_strip.dart';

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);

  Future<List<String>> pump(WidgetTester tester, {List<Color>? imported, Color current = Colors.black}) async {
    final calls = <String>[];
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [if (imported != null) importedPaletteProvider.overrideWith(() => _Fixed(imported))],
        child: MaterialApp(
          theme: AppTheme.fromType(ThemeType.darkMode).themeData,
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ColorQuickStrip(
                editorClass: EditorClass.phone,
                currentColor: current,
                secondaryColor: Colors.white,
                onColorSelected: (c) => calls.add('color ${c.toARGB32().toRadixString(16)}'),
                onOpenPalette: () => calls.add('palette'),
                onSwapColors: () => calls.add('swap'),
                isEyedropperSelected: false,
                onSelectEyedropper: () => calls.add('eyedropper'),
              ),
            ),
          ),
        ),
      ),
    );
    return calls;
  }

  testWidgets('is 52 tall on phones, with 44 px swatch targets', (tester) async {
    await pump(tester);
    expect(tester.getSize(find.byKey(const ValueKey('editor-color-strip'))).height, 52);
    expect(tester.getSize(find.byKey(const ValueKey('editor-swatch-0'))).width, 44);
    expect(tester.getSize(find.byKey(const ValueKey('editor-swatch-0'))).height, greaterThanOrEqualTo(44));
  });

  testWidgets('active color opens the palette, long press swaps, swatches pick', (tester) async {
    final calls = await pump(tester);
    await tester.tap(find.byKey(const ValueKey('editor-active-color')));
    await tester.longPress(find.byKey(const ValueKey('editor-active-color')));
    await tester.tap(find.byKey(const ValueKey('editor-strip-eyedropper')));
    await tester.tap(find.byKey(const ValueKey('editor-swatch-1')));
    expect(calls, ['palette', 'swap', 'eyedropper', 'color ${kBasicColors[1].toARGB32().toRadixString(16)}']);
  });

  testWidgets('an imported palette replaces the basic colors', (tester) async {
    await pump(tester, imported: const [Color(0xFF112233), Color(0xFF445566)]);
    expect(find.byKey(const ValueKey('editor-swatch-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('editor-swatch-2')), findsNothing);
  });
}

class _Fixed extends ImportedPalette {
  _Fixed(this.colors);

  final List<Color> colors;

  @override
  List<Color> build() => colors;
}
