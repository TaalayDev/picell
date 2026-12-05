import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../data/models/project_model.dart';
import '../../../l10n/strings.dart';
import '../project/project_menu_button.dart';
import '../pv/pv.dart';
import 'home_sync_indicator.dart';
import 'home_thumbnail.dart';

/// What a project card can do.
class HomeProjectActions {
  const HomeProjectActions({
    required this.open,
    required this.delete,
    required this.rename,
    required this.upload,
    required this.update,
    required this.deleteCloud,
    required this.duplicate,
  });

  final void Function(Project) open;
  final void Function(Project) delete;
  final void Function(Project) rename;
  final void Function(Project) upload;
  final void Function(Project) update;
  final void Function(Project) deleteCloud;
  final void Function(Project) duplicate;
}

/// A grid card: the art, then name, size, age and sync state.
class HomeProjectCard extends StatelessWidget {
  const HomeProjectCard({super.key, required this.project, required this.actions});

  final Project project;
  final HomeProjectActions actions;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final strings = Strings.of(context);
    return ProjectContextMenuRegion(
      project: project,
      onTapProject: actions.open,
      onDeleteProject: actions.delete,
      onEditProject: actions.rename,
      onUploadProject: actions.upload,
      onUpdateProject: actions.update,
      onDeleteCloudProject: actions.deleteCloud,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PvPressable(
            onTap: () => actions.open(project),
            semanticLabel: project.name,
            builder: (context, hovered) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PvRadius.thumb),
                border: Border.all(color: hovered ? pv.primary : pv.primary.withValues(alpha: 0)),
              ),
              child: HomeThumbnail(project: project),
            ),
          ),
          const SizedBox(height: PvSpace.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pv.body(size: 14, weight: FontWeight.w600),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${project.width}×${project.height}',
                                  style: pv.pixelAccent(color: pv.textSecondary),
                                ),
                                TextSpan(text: ' · ${formatLastEdited(context, project.editedAt)}'),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pv.body(size: 12, color: pv.textSecondary, weight: FontWeight.w400),
                          ),
                        ),
                        const SizedBox(width: PvSpace.xs),
                        HomeSyncIndicator(
                          synced: project.isCloudSynced,
                          label: project.isCloudSynced ? strings.homeCloudSynced : strings.homeOnDevice,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox.square(
                dimension: 44,
                child: ProjectMenuButton(
                  project: project,
                  onTapProject: actions.open,
                  onDeleteProject: actions.delete,
                  onEditProject: actions.rename,
                  onUploadProject: actions.upload,
                  onUpdateProject: actions.update,
                  onDeleteCloudProject: actions.deleteCloud,
                  buttonSize: 44,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
