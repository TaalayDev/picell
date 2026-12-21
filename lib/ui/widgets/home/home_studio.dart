import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/project_library.dart';
import '../../../data/models/project_model.dart';
import '../../../l10n/strings.dart';
import '../../../providers/home_tab_provider.dart';
import '../project/project_menu_button.dart';
import '../pv/pv.dart';
import 'home_library_controls.dart';
import 'home_project_card.dart';
import 'home_project_grid.dart';
import 'home_resume_card.dart';
import 'home_section_header.dart';
import 'home_skeleton.dart';

/// The Studio tab: resume, challenges, then every project.
class HomeStudio extends HookConsumerWidget {
  const HomeStudio({
    super.key,
    required this.projects,
    required this.layout,
    required this.actions,
    required this.firstRun,
    required this.onImport,
    required this.onRetry,
    required this.challenges,
    this.quickCreate,
    this.libraryOnly = false,
  });

  /// The wide layout's All projects page: the grid without the hero rows.
  final bool libraryOnly;

  final AsyncValue<List<Project>> projects;
  final PvHomeLayout layout;
  final HomeProjectActions actions;

  /// Shown instead of everything else while there are no projects.
  final Widget firstRun;
  final VoidCallback onImport;
  final VoidCallback onRetry;

  /// Strip on narrow layouts, panel on the wide one.
  final Widget challenges;
  final Widget? quickCreate;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final search = useTextEditingController();
    final query = useValueListenable(search).text;
    final filter = ref.watch(homeProjectFilterProvider);
    final sort = ref.watch(homeProjectSortProvider);

    final wide = layout == PvHomeLayout.rail;
    final searchFocus = ref.watch(homeSearchFocusProvider)[libraryOnly ? HomeTab.allProjects : HomeTab.studio];
    final side = switch (layout) {
      PvHomeLayout.phone => PvSpace.lgPlus,
      PvHomeLayout.compact => PvSpace.lg,
      PvHomeLayout.rail => PvSpace.huge,
    };

    Widget box(Widget child, {double top = 0}) => SliverPadding(
          padding: EdgeInsets.fromLTRB(side, top, side, 0),
          sliver: SliverToBoxAdapter(child: child),
        );

    final importLabel = Text(strings.importFile, maxLines: 1, overflow: TextOverflow.ellipsis);
    final Widget importButton = layout == PvHomeLayout.compact
        ? IconButton(
            key: const ValueKey('home-import'),
            tooltip: strings.importFile,
            onPressed: onImport,
            icon: Icon(Icons.file_upload_outlined, color: pv.accentText),
          )
        : TextButton.icon(
            key: const ValueKey('home-import'),
            onPressed: onImport,
            style: TextButton.styleFrom(foregroundColor: pv.accentText),
            icon: const Icon(Icons.file_upload_outlined, size: 18),
            label: importLabel,
          );

    List<Widget> library(List<Project> all) {
      final shown = arrangeProjects(all, filter: filter, sort: sort, query: query);
      return [
        if (layout == PvHomeLayout.phone) ...[
          box(
            HomeSectionHeader(title: strings.myProjects, count: all.length, trailing: importButton),
            top: PvSpace.lg,
          ),
          box(
            Row(
              children: [
                Expanded(child: HomeSearchField(controller: search, focusNode: searchFocus)),
                const SizedBox(width: PvSpace.sm),
                const HomeFilterSortButton(),
              ],
            ),
            top: PvSpace.xxs,
          ),
        ] else if (layout == PvHomeLayout.compact)
          box(
            Row(
              children: [
                Expanded(child: HomeSectionHeader(title: strings.myProjects, count: all.length)),
                SizedBox(width: 160, child: HomeSearchField(controller: search, focusNode: searchFocus)),
                importButton,
                const HomeFilterSortButton(),
              ],
            ),
            top: PvSpace.md,
          )
        else
          box(
            HomeSectionHeader(
              title: libraryOnly ? strings.homeAllProjects : strings.myProjects,
              count: all.length,
              trailing: const HomeFilterBar(),
            ),
            top: libraryOnly ? PvSpace.lg : PvSpace.xl,
          ),
        if (shown.isEmpty)
          box(
            Column(
              children: [
                if (context.atelier) Atelier.sprite("mechanical_cat", 80),
                Text(strings.noProjectsFound, style: pv.body(size: 14, color: pv.textSecondary)),
                TextButton(
                  key: const ValueKey('home-clear-filters'),
                  onPressed: () {
                    search.clear();
                    ref.read(homeProjectFilterProvider.notifier).state = ProjectFilter.all;
                  },
                  child: Text(strings.all),
                ),
              ],
            ),
            top: PvSpace.xxl,
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, PvSpace.lg, side, 0),
            sliver: HomeProjectGrid(projects: shown, actions: actions, layout: layout),
          ),
      ];
    }

    final slivers = projects.when(
      loading: () => [SliverToBoxAdapter(child: HomeSkeleton(layout: layout))],
      error: (_, __) => [
        box(
          Column(
            children: [
              Text(strings.anErrorOccurred, style: pv.body(size: 14, color: pv.textSecondary)),
              TextButton(onPressed: onRetry, child: Text(strings.tryAgain)),
            ],
          ),
          top: PvSpace.xxl,
        ),
      ],
      data: (all) {
        if (all.isEmpty) return [box(firstRun)];
        final latest = all.reduce((a, b) => b.editedAt.isAfter(a.editedAt) ? b : a);
        final resume = HomeResumeCard(project: latest, layout: layout, onResume: () => actions.open(latest));
        return [
          if (libraryOnly)
            box(
              Row(
                children: [
                  Expanded(child: HomeSearchField(controller: search, focusNode: searchFocus)),
                  const SizedBox(width: PvSpace.xl),
                  importButton,
                ],
              ),
            )
          else if (wide) ...[
            box(
              Row(
                children: [
                  Expanded(child: HomeSearchField(controller: search, focusNode: searchFocus)),
                  const SizedBox(width: PvSpace.xl),
                  importButton,
                ],
              ),
            ),
            box(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: resume),
                  const SizedBox(width: PvSpace.lgPlus),
                  Expanded(flex: 2, child: challenges),
                ],
              ),
              top: PvSpace.lgPlus,
            ),
          ] else ...[
            box(resume, top: PvSpace.sm),
            box(challenges),
          ],
          if (!libraryOnly && quickCreate != null) box(quickCreate!, top: PvSpace.lgPlus),
          ...library(all),
        ];
      },
    );

    return ProjectDuplicateScope(
      onDuplicate: actions.duplicate,
      child: CustomScrollView(
        key: PageStorageKey(libraryOnly ? 'home-all-projects' : 'home-studio'),
        slivers: [
          SliverPadding(padding: EdgeInsets.only(top: wide ? PvSpace.xl : 0)),
          ...slivers,
          const SliverPadding(padding: EdgeInsets.only(bottom: PvSpace.xl)),
        ],
      ),
    );
  }
}
