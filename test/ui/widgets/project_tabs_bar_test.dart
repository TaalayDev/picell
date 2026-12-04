import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/core/utils/ios_duo_layout.dart';
import 'package:picell/data/models/project_model.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/providers/editor_workspace_provider.dart';
import 'package:picell/ui/widgets/project_tabs_bar.dart';

void main() {
  Project project(int id, String name) => Project(
        id: id,
        name: name,
        width: 16,
        height: 16,
        createdAt: DateTime(2026),
        editedAt: DateTime(2026),
      );

  testWidgets('shows open projects and dispatches tab actions', (tester) async {
    int? selected;
    int? closed;
    var opened = 0;
    var showedProjects = 0;
    (int, int)? reordered;
    final state = EditorWorkspaceState(
      tabs: [
        ProjectEditorTab(project: project(1, 'Forest')),
        ProjectEditorTab(
          project: project(2, 'Castle'),
          hasUnsavedChanges: true,
        ),
      ],
      activeProjectId: 2,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: ProjectTabsBar(
            state: state,
            loadingProjectId: 1,
            onProjectSelected: (value) => selected = value,
            onProjectClosed: (value) => closed = value,
            onProjectReordered: (oldIndex, newIndex) =>
                reordered = (oldIndex, newIndex),
            onOpenProject: () => opened += 1,
            onShowProjects: () => showedProjects += 1,
          ),
        ),
      ),
    );

    expect(find.text('Forest'), findsOneWidget);
    expect(find.text('Castle'), findsOneWidget);
    expect(find.byKey(const ValueKey('project-tab-loading')), findsOneWidget);
    expect(find.byKey(const ValueKey('project-tab-unsaved')), findsOneWidget);

    await tester.tap(find.text('Forest'));
    expect(selected, 1);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('project-tab-2')),
        matching: find.byIcon(Icons.close),
      ),
    );
    expect(closed, 2);

    await tester.tap(find.byKey(const ValueKey('project-tabs-add')));
    await tester.tap(find.byKey(const ValueKey('project-tabs-home')));
    expect(opened, 1);
    expect(showedProjects, 1);

    await tester.drag(
      find.byKey(const ValueKey('project-tab-1')),
      const Offset(180, 0),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(reordered, isNotNull);
  });

  testWidgets('extends surface edge-to-edge while keeping controls inside safe area', (tester) async {
    tester.view.physicalSize = const Size(466, 678);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = EditorWorkspaceState(
      tabs: [ProjectEditorTab(project: project(1, 'Girl'))],
      activeProjectId: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(466, 678),
            padding: EdgeInsets.only(top: 59, right: 84),
          ),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: ProjectTabsBar(
                state: state,
                onProjectSelected: (_) {},
                onProjectClosed: (_) {},
                onProjectReordered: (_, __) {},
                onOpenProject: () {},
                onShowProjects: () {},
              ),
            ),
          ),
        ),
      ),
    );

    final outerRect = tester.getRect(find.byType(ProjectTabsBar));
    final innerBarRect = tester.getRect(find.byKey(const ValueKey('project-tabs-bar')));

    expect(outerRect.width, 466);
    expect(outerRect.top, 0);
    expect(outerRect.height, 59 + 32);
    expect(innerBarRect.top, 59);
    expect(innerBarRect.right, 466 - 84);
  });

  testWidgets('IosDuoMediaQueryAdapter trims oversized Duo top inset and aligns ProjectTabsBar inline', (tester) async {
    final state = EditorWorkspaceState(
      tabs: [ProjectEditorTab(project: project(1, 'Girl'))],
      activeProjectId: 1,
    );

    // 1. iPhone Duo outer portrait (466x678, top: 82)
    tester.view.physicalSize = const Size(466, 678);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    double? normalizedTop;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(466, 678),
          padding: EdgeInsets.only(top: 82, bottom: 34),
          viewPadding: EdgeInsets.only(top: 82, bottom: 34),
        ),
        child: IosDuoMediaQueryAdapter(
          platformOverride: TargetPlatform.iOS,
          child: MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: Builder(
              builder: (context) {
                normalizedTop = MediaQuery.paddingOf(context).top;
                return Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: ProjectTabsBar(
                      state: state,
                      onProjectSelected: (_) {},
                      onProjectClosed: (_) {},
                      onProjectReordered: (_, __) {},
                      onOpenProject: () {},
                      onShowProjects: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(normalizedTop, 62);
    final outerPortraitRect = tester.getRect(find.byType(ProjectTabsBar));
    final innerPortraitRect = tester.getRect(find.byKey(const ValueKey('project-tabs-bar')));
    expect(outerPortraitRect.height, 26 + 32 + 6);
    expect(innerPortraitRect.top, 26);
    expect(innerPortraitRect.right, 466 - 182);

    // 2. iPhone Duo inner landscape (890x626, top: 72)
    tester.view.physicalSize = const Size(890, 626);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(890, 626),
          padding: EdgeInsets.only(top: 72, bottom: 20),
          viewPadding: EdgeInsets.only(top: 72, bottom: 20),
        ),
        child: IosDuoMediaQueryAdapter(
          platformOverride: TargetPlatform.iOS,
          child: MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: Builder(
              builder: (context) {
                normalizedTop = MediaQuery.paddingOf(context).top;
                return Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: ProjectTabsBar(
                      state: state,
                      onProjectSelected: (_) {},
                      onProjectClosed: (_) {},
                      onProjectReordered: (_, __) {},
                      onOpenProject: () {},
                      onShowProjects: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(normalizedTop, 58);
    final outerLandscapeRect = tester.getRect(find.byType(ProjectTabsBar));
    final innerLandscapeRect = tester.getRect(find.byKey(const ValueKey('project-tabs-bar')));
    expect(outerLandscapeRect.height, 22 + 32 + 4);
    expect(innerLandscapeRect.top, 22);
    expect(innerLandscapeRect.right, 890 - 120);

    // 3. Standard iPhone 18 Pro (402x874, top: 62) remains untouched
    tester.view.physicalSize = const Size(402, 874);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(402, 874),
          padding: EdgeInsets.only(top: 62, bottom: 34),
          viewPadding: EdgeInsets.only(top: 62, bottom: 34),
        ),
        child: IosDuoMediaQueryAdapter(
          platformOverride: TargetPlatform.iOS,
          child: MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: Builder(
              builder: (context) {
                normalizedTop = MediaQuery.paddingOf(context).top;
                return Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: ProjectTabsBar(
                      state: state,
                      onProjectSelected: (_) {},
                      onProjectClosed: (_) {},
                      onProjectReordered: (_, __) {},
                      onOpenProject: () {},
                      onShowProjects: () {},
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    expect(normalizedTop, 62);
    final standardRect = tester.getRect(find.byKey(const ValueKey('project-tabs-bar')));
    expect(standardRect.top, 62);
    expect(standardRect.right, 402);
  });
}
