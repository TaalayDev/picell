import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// Studio Dark flagship card.
/// Machined, pro-design-tool aesthetic: neutral graphite surface, anodized top
/// specular hairline, 4-corner hover reticle lock, offline-safe tabular
/// monospace metadata, and a single luminous signal-blue accent.
class StudioDarkProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const StudioDarkProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _bg = Color(0xFF131316);
  static const _surfaceWell = Color(0xFF1C1C20);
  static const _border = Color(0xFF232327);
  static const _reticleIdle = Color(0xFF3A3A44);
  static const _accent = Color(0xFF4C9AFF);
  static const _text = Color(0xFFEDEDF0);
  static const _textMuted = Color(0xFF9A9AA6);

  // WCAG AA+ badge tokens (>= 7.5:1 contrast)
  static const syncPillBg = Color(0xFF17263D);
  static const syncPillInk = Color(0xFF8ABFFF);
  static const framesPillBg = Color(0xFF1A2230);
  static const framesPillInk = Color(0xFF7CB3FF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 140);

    // Offline-safe monospace style derived from the active theme's mono labelLarge.
    final monoBase = (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => hovered.value = true,
      onExit: (_) {
        hovered.value = false;
        pressed.value = false;
      },
      child: AnimatedContainer(
        duration: animDuration,
        curve: Curves.easeOutCubic,
        transform: (!reducedMotion && isPressed)
            ? Matrix4.translationValues(0.0, 1.0, 0.0)
            : (!reducedMotion && isHovered)
                ? Matrix4.translationValues(0.0, -1.5, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isHovered ? _accent.withValues(alpha: 0.72) : _border,
            width: 1,
          ),
          boxShadow: [
            if (isHovered)
              BoxShadow(
                color: _accent.withValues(alpha: 0.16),
                blurRadius: 14,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Stack(
            children: [
              // Subtle anodized top-edge specular hairline
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: isHovered ? 0.10 : 0.05),
                  ),
                ),
              ),
              // 4-corner precision viewfinder reticle lock (lights up on hover)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ReticleCornersPainter(
                      color: isHovered ? _accent : _reticleIdle,
                      alpha: isHovered ? 0.85 : 0.55,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(7),
                  splashColor: _accent.withValues(alpha: 0.14),
                  highlightColor: _accent.withValues(alpha: 0.06),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AnimatedContainer(
                              duration: animDuration,
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _accent,
                                shape: BoxShape.circle,
                                boxShadow: isHovered
                                    ? [
                                        BoxShadow(
                                          color: _accent.withValues(alpha: 0.65),
                                          blurRadius: 6,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.1,
                                  color: _text,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                margin: const EdgeInsets.only(right: 4),
                                decoration: BoxDecoration(
                                  color: syncPillBg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _accent.withValues(alpha: 0.45),
                                    width: 0.8,
                                  ),
                                ),
                                child: Text(
                                  'SYNC',
                                  style: monoBase.copyWith(
                                    color: syncPillInk,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            _StudioPopupMenu(
                              project: project,
                              onTapProject: onTapProject,
                              onDeleteProject: onDeleteProject,
                              onEditProject: onEditProject,
                              onUploadProject: onUploadProject,
                              onUpdateProject: onUpdateProject,
                              onDeleteCloudProject: onDeleteCloudProject,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: _surfaceWell,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: isHovered
                                  ? _accent.withValues(alpha: 0.38)
                                  : _border,
                              width: 1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(1),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${project.width}×${project.height}',
                                style: monoBase.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: _textMuted,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _formatLastEdited(context, project.editedAt),
                                style: monoBase.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  color: _textMuted,
                                  letterSpacing: 0.1,
                                ),
                              ),
                              if (project.frames.length > 1) ...[
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: framesPillBg,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: _accent.withValues(alpha: 0.35),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    '${project.frames.length}F',
                                    style: monoBase.copyWith(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      color: framesPillInk,
                                      letterSpacing: 0.25,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

class _ReticleCornersPainter extends CustomPainter {
  final Color color;
  final double alpha;

  const _ReticleCornersPainter({required this.color, required this.alpha});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..color = color.withValues(alpha: alpha);

    const len = 7.0;
    const inset = 5.0;

    // Top-left
    canvas.drawLine(const Offset(inset, inset), const Offset(inset + len, inset), paint);
    canvas.drawLine(const Offset(inset, inset), const Offset(inset, inset + len), paint);

    // Top-right
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(size.width - inset - len, inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(size.width - inset, inset + len),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(inset, size.height - inset),
      Offset(inset + len, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(inset, size.height - inset),
      Offset(inset, size.height - inset - len),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - inset, size.height - inset),
      Offset(size.width - inset - len, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, size.height - inset),
      Offset(size.width - inset, size.height - inset - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ReticleCornersPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.alpha != alpha;
}

class _StudioPopupMenu extends StatelessWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _StudioPopupMenu({
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(
        Feather.more_vertical,
        size: 17,
        color: StudioDarkProjectCard._textMuted,
      ),
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(24, 24),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'rename',
          child: Row(
            children: [
              const Icon(Feather.edit_2, size: 16),
              const SizedBox(width: 8),
              Text(Strings.of(context).rename),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(Feather.edit, size: 16),
              const SizedBox(width: 8),
              Text(Strings.of(context).edit),
            ],
          ),
        ),
        if (project.isCloudSynced)
          const PopupMenuItem(
            value: 'update',
            child: Row(
              children: [
                Icon(Feather.upload_cloud, size: 16),
                SizedBox(width: 8),
                Text('Resync'),
              ],
            ),
          )
        else if (project.remoteId == null)
          const PopupMenuItem(
            value: 'upload',
            child: Row(
              children: [
                Icon(Feather.upload, size: 16),
                SizedBox(width: 8),
                Text('Sync to cloud'),
              ],
            ),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Feather.trash_2, size: 16, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 8),
              Text(
                Strings.of(context).delete,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ),
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'edit':
            onTapProject?.call(project);
          case 'rename':
            showDialog(
              context: context,
              builder: (_) => RenameProjectDialog(
                onRename: (name) => onEditProject?.call(
                  project.copyWith(name: name),
                ),
              ),
            );
          case 'upload':
            onUploadProject?.call(project);
          case 'update':
            onUpdateProject?.call(project);
          case 'delete':
            onDeleteProject?.call(project);
        }
      },
    );
  }
}
