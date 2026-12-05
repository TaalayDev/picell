import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/project_api_models.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/community_projects_providers.dart';
import 'package:picell/providers/discovery_slides_provider.dart';
import 'package:picell/providers/projects_provider.dart';
import 'package:picell/ui/widgets/home/home_community.dart';
import 'package:picell/ui/widgets/pv/pv.dart';

ApiProject _project(int id) => ApiProject(
      id: id,
      userId: 1,
      title: 'A rather long artwork title $id',
      width: 64,
      height: 64,
      username: 'pixelmoth',
      likeCount: 2400,
      viewCount: 15000,
    );

final _calls = <String>[];

class _Community extends CommunityProjects {
  _Community(this.initial);
  final CommunityProjectsState initial;

  @override
  CommunityProjectsState build() => initial;

  @override
  Future<void> updateFilters(ProjectFilters newFilters) async {
    _calls.add('${newFilters.search}|${newFilters.sort}|${newFilters.tags}|${newFilters.username}');
    state = state.copyWith(filters: newFilters);
  }

  @override
  Future<void> loadMore() async {}

  @override
  Future<bool> toggleLike(ApiProject project) async {
    _calls.add('like ${project.id}');
    return true;
  }
}

class _Featured extends FeaturedProjects {
  @override
  Future<List<ApiProject>> build() async => [_project(100)];
}

Future<void> _pump(
  WidgetTester tester,
  Size size, {
  required CommunityProjectsState state,
  List<DiscoverySlide> slides = const [],
  Locale? locale,
  List<String>? opened,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(ProviderScope(
    overrides: [
      communityProjectsProvider.overrideWith(() => _Community(state)),
      featuredProjectsProvider.overrideWith(_Featured.new),
      discoverySlidesProvider.overrideWith((ref) async => slides),
      for (var id = 0; id <= 100; id++) isProjectDownloadedProvider(id).overrideWithValue(false),
    ],
    child: MaterialApp(
      theme: AppTheme.defaultTheme.themeData,
      locale: locale,
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: Scaffold(
        body: HomeCommunity(
          layout: PvHomeLayout.forWidth(size.width),
          campaigns: const Text('campaigns'),
          art: (_) => const SizedBox.expand(),
          onOpen: (project, {required siblings, required heroTag, required featured}) =>
              opened?.add('$heroTag $featured'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => PvTokens.useDesignFonts = false);
  setUp(_calls.clear);

  final loaded = CommunityProjectsState(
    projects: [for (var i = 1; i <= 8; i++) _project(i)],
    popularTags: const [ApiTag(name: 'Characters', slug: 'characters')],
  );

  for (final locale in const [Locale('en'), Locale('ru')]) {
    for (final width in const [320.0, 390.0, 700.0, 1048.0]) {
      testWidgets('lays out at ${width.toInt()} (${locale.languageCode})', (tester) async {
        await _pump(tester, Size(width, 900), state: loaded, locale: locale);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('featured-100')), findsOneWidget);
        expect(find.text('campaigns'), findsNothing);
      });
    }
  }

  testWidgets('open, like, tag, search and menu reach their handlers', (tester) async {
    final opened = <String>[];
    await _pump(tester, const Size(390, 1400), state: loaded, opened: opened);

    await tester.tap(find.byKey(const ValueKey('home-like-1')));
    await tester.tap(find.byKey(const ValueKey('home-gallery-menu-1')));
    await tester.pumpAndSettle();
    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    await tester.tap(find.text('Open Project'));
    await tester.pumpAndSettle();
    expect(opened, ['grid-1 false']);

    // Hovering a card reveals the two shortcuts.
    expect(find.byTooltip('Share'), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byKey(const ValueKey('grid-1'))));
    await tester.pump();
    expect(find.byTooltip('Share'), findsOneWidget);
    await mouse.removePointer();

    await tester.tap(find.byKey(const ValueKey('community-tag-characters')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('featured-100')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('community-tag-all')));
    await tester.enterText(find.byKey(const ValueKey('community-search')), 'cat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(_calls, ['like 1', 'null|recent|[characters]|null', 'null|recent|[]|null', 'cat|recent|[]|null']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('promos or news take the featured slot', (tester) async {
    await _pump(tester, const Size(390, 900), state: loaded, slides: [FeaturedProjectSlide(_project(100))]);
    expect(find.text('campaigns'), findsNothing);
    await _pump(
      tester,
      const Size(390, 900),
      state: loaded.copyWith(filters: const ProjectFilters(username: 'pixelmoth')),
    );
    expect(find.byKey(const ValueKey('community-user')), findsOneWidget);
    expect(find.byKey(const ValueKey('featured-100')), findsNothing);
  });

  testWidgets('empty and error states offer a way out', (tester) async {
    await _pump(tester, const Size(390, 900), state: const CommunityProjectsState());
    expect(find.text('No projects found'), findsOneWidget);
    await _pump(tester, const Size(390, 900), state: const CommunityProjectsState(error: 'offline'));
    expect(find.text('offline'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
