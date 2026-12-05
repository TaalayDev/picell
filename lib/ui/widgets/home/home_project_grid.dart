import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../app/theme/flagship/flagship_extensions.dart';
import '../../../data/models/project_model.dart';
import '../project/theme_aware_project_card.dart';
import '../pv/pv.dart';
import 'home_project_card.dart';

/// The lazy project grid: 2 columns on phones, 3 when compact, and as many
/// 220 pt columns as fit beside the rail. Themes with their own project card
/// keep it.
class HomeProjectGrid extends StatelessWidget {
  const HomeProjectGrid({super.key, required this.projects, required this.actions, required this.layout});

  final List<Project> projects;
  final HomeProjectActions actions;
  final PvHomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final flagship = context.flagship;
    final themed = flagship?.isFlagship == true && flagship?.cardBuilder != null;

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = switch (layout) {
          PvHomeLayout.phone => 2,
          PvHomeLayout.compact => 3,
          PvHomeLayout.rail => (constraints.crossAxisExtent / 220).ceil().clamp(2, 12),
        };
        return SliverMasonryGrid.count(
          crossAxisCount: columns,
          mainAxisSpacing: PvSpace.lgPlus,
          crossAxisSpacing: 14,
          childCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            final key = ValueKey(project.id);
            return themed
                ? _FitWidth(
                    minWidth: 176,
                    child: ThemeAwareProjectCard(
                      key: key,
                      project: project,
                      onTapProject: actions.open,
                      onDeleteProject: actions.delete,
                      onEditProject: actions.rename,
                      onUploadProject: actions.upload,
                      onUpdateProject: actions.update,
                      onDeleteCloudProject: actions.deleteCloud,
                    ),
                  )
                : HomeProjectCard(key: key, project: project, actions: actions);
          },
        );
      },
    );
  }
}

/// Lays [child] out at no less than [minWidth] and scales it down to fit a
/// narrower cell. The themed cards were drawn for wider grids.
class _FitWidth extends StatelessWidget {
  const _FitWidth({required this.minWidth, required this.child});

  final double minWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= minWidth) return child;
        return FittedBox(fit: BoxFit.fitWidth, child: SizedBox(width: minWidth, child: child));
      },
    );
  }
}
