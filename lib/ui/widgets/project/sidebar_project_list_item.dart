import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core.dart';
import '../../../data.dart';
import 'project_menu_button.dart';
import 'project_thumbnail.dart';

/// Compact ~56px-tall list row for a project — used by the desktop sidebar
/// and the mobile "My Projects" section so both share one list-card style
/// instead of the full grid card ([ProjectCard]) at those narrow widths.
class SidebarProjectListItem extends HookWidget {
  final Project project;
  final VoidCallback? onTap;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const SidebarProjectListItem({
    super.key,
    required this.project,
    this.onTap,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final hovered = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isHovered = hovered.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 140);

    return ProjectContextMenuRegion(
      project: project,
      onTapProject: onTap == null ? null : (_) => onTap!(),
      onDeleteProject: onDeleteProject,
      onEditProject: onEditProject,
      onUploadProject: onUploadProject,
      onUpdateProject: onUpdateProject,
      onDeleteCloudProject: onDeleteCloudProject,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => hovered.value = true,
        onExit: (_) => hovered.value = false,
        child: AnimatedContainer(
          duration: animDuration,
          decoration: BoxDecoration(
            color: isHovered ? pv.surfaceHigh.withValues(alpha: 0.72) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isHovered ? pv.primary.withValues(alpha: 0.45) : Colors.transparent,
              width: 0.9,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
              splashColor: pv.primary.withValues(alpha: 0.12),
              highlightColor: pv.primary.withValues(alpha: 0.05),
              hoverColor: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: isHovered ? pv.primary.withValues(alpha: 0.65) : pv.divider,
                          width: 0.9,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(1),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: ProjectThumbnailWidget(project: project, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  project.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: pv.body(size: 13.5, weight: FontWeight.w600),
                                ),
                              ),
                              if (project.isCloudSynced) ...[
                                const SizedBox(width: 4),
                                Icon(Icons.cloud_done_outlined, size: 13.5, color: pv.ok),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            project.frames.length > 1
                                ? '${project.width}×${project.height} · ${project.frames.length}F · ${formatLastEdited(context, project.editedAt)}'
                                : '${project.width}×${project.height} · ${formatLastEdited(context, project.editedAt)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pv.body(size: 11.5, color: pv.textSecondary, weight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: ProjectMenuButton(
                        project: project,
                        onTapProject: onTap == null ? null : (_) => onTap!(),
                        onDeleteProject: onDeleteProject,
                        onEditProject: onEditProject,
                        onUploadProject: onUploadProject,
                        onUpdateProject: onUpdateProject,
                        onDeleteCloudProject: onDeleteCloudProject,
                        iconSize: 16,
                        buttonSize: 28,
                        iconColor: pv.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
