import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../core/utils/project_library.dart';

/// The destinations of the home screen. [allProjects] exists only on the wide
/// layout; narrow ones show the Studio in its place.
enum HomeTab { studio, community, quests, allProjects }

final homeTabProvider = StateProvider<HomeTab>((ref) => HomeTab.studio);

/// Studio grid filter; the rail's Library rows set it too.
final homeProjectFilterProvider = StateProvider<ProjectFilter>((ref) => ProjectFilter.all);

final homeProjectSortProvider = StateProvider<ProjectSort>((ref) => ProjectSort.recent);

/// The search field of each destination that has one, for Ctrl K.
final homeSearchFocusProvider = Provider<Map<HomeTab, FocusNode>>((ref) {
  final nodes = {
    for (final tab in [HomeTab.studio, HomeTab.community, HomeTab.allProjects]) tab: FocusNode(),
  };
  ref.onDispose(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });
  return nodes;
});
