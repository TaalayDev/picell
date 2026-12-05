import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../data/models/project_api_models.dart';
import '../../../l10n/strings.dart';
import '../../../providers/community_projects_providers.dart';
import '../../../providers/discovery_slides_provider.dart';
import '../../../providers/home_tab_provider.dart';
import '../pv/pv.dart';
import 'home_gallery_card.dart';
import 'home_section_header.dart';

typedef CommunityOpen = void Function(
  ApiProject project, {
  required List<ApiProject> siblings,
  required String heroTag,
  required bool featured,
});

/// The Community tab: search, sort and tags over a gallery of public art.
class HomeCommunity extends HookConsumerWidget {
  const HomeCommunity({
    super.key,
    required this.layout,
    required this.onOpen,
    this.campaigns,
    this.art,
  });

  final PvHomeLayout layout;
  final CommunityOpen onOpen;

  /// The server's discovery carousel. It takes the featured slot while there
  /// are promos or news to show; otherwise one featured project does.
  final Widget? campaigns;
  final CommunityArtBuilder? art;

  static const _sorts = ['recent', 'popular', 'views', 'likes', 'title'];

  static String _sortLabel(Strings s, String sort) => switch (sort) {
        'popular' => s.mostPopular,
        'views' => s.mostViewed,
        'likes' => s.mostLiked,
        'title' => s.titleAZ,
        _ => s.mostRecent,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pv = context.pv;
    final strings = Strings.of(context);
    final state = ref.watch(communityProjectsProvider);
    final notifier = ref.read(communityProjectsProvider.notifier);
    final filters = state.filters;
    final search = useTextEditingController(text: filters.search);
    useListenable(search);

    final side = switch (layout) {
      PvHomeLayout.phone => PvSpace.lgPlus,
      PvHomeLayout.compact => PvSpace.lg,
      PvHomeLayout.rail => PvSpace.huge,
    };

    SliverPadding box(Widget child, {double top = 0}) => SliverPadding(
          padding: EdgeInsets.fromLTRB(side, top, side, 0),
          sliver: SliverToBoxAdapter(child: child),
        );

    void clearAll() {
      search.clear();
      notifier.clearFilters();
    }

    HomeGalleryCard card(ApiProject project, List<ApiProject> siblings, {bool featured = false}) {
      final heroTag = '${featured ? 'featured' : 'grid'}-${project.id}';
      return HomeGalleryCard(
        key: ValueKey(heroTag),
        project: project,
        featured: featured,
        heroTag: heroTag,
        onOpen: () => onOpen(project, siblings: siblings, heroTag: heroTag, featured: featured),
        onLike: () => notifier.toggleLike(project),
        onAuthor: notifier.filterByUser,
        art: art ?? HomeGalleryCard.networkArt,
      );
    }

    // The featured slot belongs to plain browsing, not to search results.
    final browsing = (filters.search ?? '').isEmpty && filters.tags.isEmpty && filters.username == null;
    final hasCampaigns = campaigns != null &&
        (ref.watch(discoverySlidesProvider).valueOrNull?.any((slide) => slide is! FeaturedProjectSlide) ?? false);
    final picks = ref.watch(featuredProjectsProvider).valueOrNull ?? const <ApiProject>[];

    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(PvRadius.control),
          borderSide: BorderSide(color: color),
        );

    final searchField = SizedBox(
      height: 44,
      child: TextField(
        key: const ValueKey('community-search'),
        controller: search,
        focusNode: ref.watch(homeSearchFocusProvider)[HomeTab.community],
        style: pv.body(size: 15),
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        onSubmitted: notifier.searchProjects,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: pv.surface,
          hintText: strings.homeSearchCommunity,
          hintStyle: pv.body(size: 15, color: pv.textSecondary, weight: FontWeight.w400),
          prefixIcon: Icon(Icons.search, size: 18, color: pv.textSecondary),
          suffixIcon: search.text.isEmpty
              ? null
              : IconButton(
                  key: const ValueKey('community-search-clear'),
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () {
                    search.clear();
                    notifier.searchProjects('');
                  },
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: border(pv.divider),
          focusedBorder: border(pv.primary),
        ),
      ),
    );

    final sortPill = PopupMenuButton<String>(
      key: const ValueKey('community-sort'),
      tooltip: strings.sortBy,
      onSelected: (value) => value == 'refresh' ? notifier.refresh() : notifier.setSortOrder(value),
      itemBuilder: (context) => [
        for (final sort in _sorts)
          CheckedPopupMenuItem(value: sort, checked: sort == filters.sort, child: Text(_sortLabel(strings, sort))),
        const PopupMenuDivider(),
        // Pull to refresh covers touch; this is for mouse and keyboard.
        PopupMenuItem(value: 'refresh', child: Text(strings.homeRefresh)),
      ],
      child: Container(
        height: 44,
        constraints: const BoxConstraints(maxWidth: 160),
        padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
        decoration: BoxDecoration(
          color: pv.surface,
          borderRadius: BorderRadius.circular(PvRadius.control),
          border: Border.all(color: pv.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _sortLabel(strings, filters.sort),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: pv.body(size: 14),
              ),
            ),
            const SizedBox(width: PvSpace.xs),
            Icon(Icons.expand_more, size: 16, color: pv.textSecondary),
          ],
        ),
      ),
    );

    Widget chip(String label, bool selected, VoidCallback onTap, {Key? key, IconData? trailing}) => Padding(
          padding: const EdgeInsets.only(right: PvSpace.sm),
          child: Semantics(
            button: true,
            selected: selected,
            child: InkWell(
              key: key,
              onTap: onTap,
              borderRadius: BorderRadius.circular(17),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected ? pv.accentMuted : null,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: selected ? pv.accentMuted : pv.divider),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label, style: pv.body(size: 14, color: selected ? pv.accentText : pv.textPrimary)),
                        if (trailing != null) ...[
                          const SizedBox(width: PvSpace.xs),
                          Icon(trailing, size: 14, color: pv.accentText),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    final chips = SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: side),
        children: [
          chip(strings.all, filters.tags.isEmpty && filters.username == null, clearAll,
              key: const ValueKey('community-tag-all')),
          if (filters.username != null)
            chip(strings.byUserInline(filters.username!), true, clearAll,
                key: const ValueKey('community-user'), trailing: Icons.close),
          for (final tag in state.popularTags)
            chip(
              tag.name,
              filters.tags.contains(tag.slug),
              () => notifier.filterByTags(
                filters.tags.contains(tag.slug)
                    ? [
                        for (final t in filters.tags)
                          if (t != tag.slug) t,
                      ]
                    : [...filters.tags, tag.slug],
              ),
              key: ValueKey('community-tag-${tag.slug}'),
            ),
        ],
      ),
    );

    Widget message(String text, {String? detail, required String action, required VoidCallback onAction}) => box(
          Column(
            children: [
              Text(text, textAlign: TextAlign.center, style: pv.body(size: 14, color: pv.textSecondary)),
              if (detail != null) ...[
                const SizedBox(height: PvSpace.xs),
                Text(
                  detail,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400),
                ),
              ],
              TextButton(onPressed: onAction, child: Text(action)),
            ],
          ),
          top: PvSpace.xxl,
        );

    const spinner = Padding(
      padding: EdgeInsets.all(PvSpace.xl),
      child: Center(child: CircularProgressIndicator()),
    );

    final Widget gallery;
    if (state.projects.isNotEmpty) {
      gallery = SliverPadding(
        padding: EdgeInsets.fromLTRB(side, PvSpace.xs, side, 0),
        sliver: SliverLayoutBuilder(
          builder: (context, constraints) {
            final columns = switch (layout) {
              PvHomeLayout.phone => 2,
              PvHomeLayout.compact => 3,
              PvHomeLayout.rail => (constraints.crossAxisExtent / 210).floor().clamp(3, 6),
            };
            return SliverMasonryGrid.count(
              crossAxisCount: columns,
              mainAxisSpacing: PvSpace.lgPlus,
              crossAxisSpacing: 14,
              childCount: state.projects.length,
              itemBuilder: (context, index) => card(state.projects[index], state.projects),
            );
          },
        ),
      );
    } else if (state.isLoading) {
      gallery = box(spinner);
    } else if (state.error != null) {
      gallery = message(
        strings.errorLoadingProjects,
        detail: state.error,
        action: strings.tryAgain,
        onAction: notifier.refresh,
      );
    } else {
      gallery = message(strings.noProjectsFound, action: strings.all, onAction: clearAll);
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (metrics.axis == Axis.vertical && metrics.extentAfter < 400) notifier.loadMore();
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => notifier.loadProjects(refresh: true),
        child: CustomScrollView(
          key: const PageStorageKey('home-community'),
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            box(
              Row(
                children: [
                  Expanded(child: searchField),
                  const SizedBox(width: PvSpace.sm),
                  sortPill,
                ],
              ),
              top: layout == PvHomeLayout.rail ? PvSpace.xl : PvSpace.sm,
            ),
            SliverPadding(
              padding: const EdgeInsets.only(top: PvSpace.xs),
              sliver: SliverToBoxAdapter(child: chips),
            ),
            if (browsing && hasCampaigns)
              SliverToBoxAdapter(child: campaigns)
            else if (browsing && picks.isNotEmpty) ...[
              box(Text(strings.homeFeaturedPick, style: pv.pixelAccent(color: pv.textSecondary)), top: PvSpace.sm),
              box(
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: card(picks.first, picks, featured: true),
                  ),
                ),
                top: PvSpace.sm,
              ),
            ],
            box(HomeSectionHeader(title: _sortLabel(strings, filters.sort)), top: PvSpace.sm),
            gallery,
            if (state.isLoadingMore) const SliverToBoxAdapter(child: spinner),
            const SliverPadding(padding: EdgeInsets.only(bottom: PvSpace.xl)),
          ],
        ),
      ),
    );
  }
}
