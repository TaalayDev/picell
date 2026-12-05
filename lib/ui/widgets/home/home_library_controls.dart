import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/project_library.dart';
import '../../../l10n/strings.dart';
import '../../../providers/home_tab_provider.dart';
import '../pv/pv.dart';
import 'home_rail.dart';

String _filterLabel(Strings s, ProjectFilter filter) => switch (filter) {
      ProjectFilter.all => s.all,
      ProjectFilter.cloud => s.cloud,
      ProjectFilter.local => s.local,
    };

String _sortLabel(Strings s, ProjectSort sort) => switch (sort) {
      ProjectSort.recent => s.mostRecent,
      ProjectSort.name => s.homeSortName,
      ProjectSort.size => s.homeSortSize,
    };

InputDecoration _fieldDecoration(BuildContext context, String hint) {
  final pv = context.pv;
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(PvRadius.control),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: pv.surface,
    hintText: hint,
    hintStyle: pv.body(size: 15, color: pv.textSecondary, weight: FontWeight.w400),
    prefixIcon: Icon(Icons.search, size: 18, color: pv.textSecondary),
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    enabledBorder: border(pv.divider),
    focusedBorder: border(pv.primary),
  );
}

class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key, required this.controller, this.focusNode});

  final FocusNode? focusNode;

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: TextField(
        key: const ValueKey('home-search'),
        focusNode: focusNode,
        controller: controller,
        style: context.pv.body(size: 15),
        textAlignVertical: TextAlignVertical.center,
        decoration: _fieldDecoration(context, Strings.of(context).searchProjects),
      ),
    );
  }
}

/// Narrow layouts: filter and sort in one menu.
class HomeFilterSortButton extends ConsumerWidget {
  const HomeFilterSortButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final pv = context.pv;
    final filter = ref.watch(homeProjectFilterProvider);
    final sort = ref.watch(homeProjectSortProvider);
    return PopupMenuButton<Object>(
      key: const ValueKey('home-filter-sort'),
      tooltip: strings.homeFilterSort,
      icon: Icon(Icons.tune, color: filter == ProjectFilter.all ? pv.textSecondary : pv.accentText),
      onSelected: (value) {
        if (value is ProjectFilter) ref.read(homeProjectFilterProvider.notifier).state = value;
        if (value is ProjectSort) ref.read(homeProjectSortProvider.notifier).state = value;
      },
      itemBuilder: (context) => [
        for (final value in ProjectFilter.values)
          CheckedPopupMenuItem<Object>(
            value: value,
            checked: value == filter,
            child: Text(_filterLabel(strings, value)),
          ),
        const PopupMenuDivider(),
        for (final value in ProjectSort.values)
          CheckedPopupMenuItem<Object>(value: value, checked: value == sort, child: Text(_sortLabel(strings, value))),
      ],
    );
  }
}

/// Wide layout: the filter and sort order are always visible.
class HomeFilterBar extends ConsumerWidget {
  const HomeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final pv = context.pv;
    final filter = ref.watch(homeProjectFilterProvider);
    final sort = ref.watch(homeProjectSortProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final value in ProjectFilter.values)
          Padding(
            padding: const EdgeInsets.only(right: PvSpace.xs),
            child: ChoiceChip(
              key: ValueKey('home-filter-${value.name}'),
              label: Text(_filterLabel(strings, value)),
              labelStyle: pv.body(size: 13, color: value == filter ? pv.accentText : pv.textPrimary),
              selected: value == filter,
              selectedColor: pv.accentMuted,
              showCheckmark: false,
              side: BorderSide(color: value == filter ? pv.accentMuted : pv.divider),
              onSelected: (_) => ref.read(homeProjectFilterProvider.notifier).state = value,
            ),
          ),
        const SizedBox(width: PvSpace.sm),
        PopupMenuButton<ProjectSort>(
          tooltip: strings.sortBy,
          onSelected: (value) => ref.read(homeProjectSortProvider.notifier).state = value,
          itemBuilder: (context) => [
            for (final value in ProjectSort.values)
              CheckedPopupMenuItem(value: value, checked: value == sort, child: Text(_sortLabel(strings, value))),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PvSpace.sm, vertical: PvSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_sortLabel(strings, sort), style: pv.body(size: 13)),
                Icon(Icons.expand_more, size: 18, color: pv.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The rail's Library rows: jump to the Studio, filtered.
class HomeLibraryRows extends ConsumerWidget {
  const HomeLibraryRows({super.key, required this.cloud, required this.local});

  final int cloud;
  final int local;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = Strings.of(context);
    final pv = context.pv;
    final filter = ref.watch(homeProjectFilterProvider);
    final onAll = ref.watch(homeTabProvider) == HomeTab.allProjects;
    Widget row(ProjectFilter value, IconData icon, String label, int total) => HomeRailRow(
          key: ValueKey('home-library-${value.name}'),
          icon: icon,
          label: label,
          total: total,
          selected: onAll && filter == value,
          onTap: () {
            // A second tap on the active row clears the filter.
            ref.read(homeProjectFilterProvider.notifier).state = onAll && filter == value ? ProjectFilter.all : value;
            ref.read(homeTabProvider.notifier).state = HomeTab.allProjects;
          },
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, PvSpace.lg, 10, PvSpace.xs),
          child: Text(strings.homeLibrary, style: pv.pixelAccent(color: pv.textSecondary)),
        ),
        row(ProjectFilter.cloud, Icons.cloud_outlined, strings.homeCloudSynced, cloud),
        row(ProjectFilter.local, Icons.smartphone, strings.homeOnDevice, local),
      ],
    );
  }
}
