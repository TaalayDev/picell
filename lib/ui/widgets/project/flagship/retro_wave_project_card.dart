import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// RetroWave flagship project card.
///
/// Features a refined midnight-indigo synthwave chassis, crisp pearl-lavender
/// monospace header, whisper-light CRT scanline bezel with L-shaped brackets,
/// animated frame-count / sync badges, and a hover-reactive neon chrome border
/// sweep (battery-friendly: animates smoothly on hover rather than 60fps idle).
class RetroWaveProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const RetroWaveProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _magenta = Color(0xFFFF2A85);
  static const _violet = Color(0xFF9D5CFF);
  static const _cyan = Color(0xFF2CF6FF);
  static const _surfaceTop = Color(0xFF120F24);
  static const _surfaceBottom = Color(0xFF1A1434);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final sweepAnim = useAnimationController(
      duration: const Duration(milliseconds: 2400),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        sweepAnim.repeat();
      } else {
        sweepAnim.stop();
        sweepAnim.value = 0;
      }
      return null;
    }, [hovered.value, reducedMotion]);

    return MouseRegion(
      onEnter: (_) => hovered.value = true,
      onExit: (_) => hovered.value = false,
      child: AnimatedBuilder(
        animation: sweepAnim,
        builder: (context, child) {
          final isHovered = hovered.value;
          final angle = sweepAnim.value * 2 * math.pi;

          // Seamless circular gradient rotation on hover; calm synth bezel at rest.
          final borderGradient = isHovered
              ? LinearGradient(
                  begin: Alignment(math.cos(angle), math.sin(angle)),
                  end: Alignment(-math.cos(angle), -math.sin(angle)),
                  colors: const [_magenta, _violet, _cyan],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    _magenta.withValues(alpha: 0.55),
                    _violet.withValues(alpha: 0.42),
                    _cyan.withValues(alpha: 0.48),
                  ],
                );

          return AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: borderGradient,
              boxShadow: [
                BoxShadow(
                  color: (isHovered ? _magenta : _violet).withValues(alpha: isHovered ? 0.34 : 0.14),
                  blurRadius: isHovered ? 18 : 10,
                  spreadRadius: isHovered ? 1 : 0,
                  offset: Offset(0, isHovered ? 3 : 2),
                ),
                if (isHovered)
                  BoxShadow(
                    color: _cyan.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, -1),
                  ),
              ],
            ),
            child: Container(
              margin: const EdgeInsets.all(1.35),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.65),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_surfaceTop, _surfaceBottom],
                ),
              ),
              child: child,
            ),
          );
        },
        child: _CardContent(
          project: project,
          hovered: hovered.value,
          onTapProject: onTapProject,
          onDeleteProject: onDeleteProject,
          onEditProject: onEditProject,
          onUploadProject: onUploadProject,
          onUpdateProject: onUpdateProject,
          onDeleteCloudProject: onDeleteCloudProject,
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final Project project;
  final bool hovered;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _CardContent({
    required this.project,
    required this.hovered,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _magenta = Color(0xFFFF2A85);
  static const _cyan = Color(0xFF2CF6FF);
  static const _textPrimary = Color(0xFFF4EEFF);
  static const _textMuted = Color(0xFFB3A6D4);
  static const _bezelBorder = Color(0xFF2E2654);

  @override
  Widget build(BuildContext context) {
    final bracketColor = hovered ? _cyan : _cyan.withValues(alpha: 0.72);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(6.65),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(6.65),
        splashColor: _magenta.withValues(alpha: 0.16),
        highlightColor: _cyan.withValues(alpha: 0.06),
        onTap: () => onTapProject?.call(project),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────────────
              Row(
                children: [
                  Text(
                    '>_ ',
                    style: TextStyle(
                      color: hovered ? _cyan : _magenta,
                      fontSize: 11,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      project.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                          11.0,
                          {ScreenSize.md: 12.5, ScreenSize.lg: 13.5},
                        ),
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        shadows: hovered
                            ? [Shadow(color: _magenta.withValues(alpha: 0.45), blurRadius: 8)]
                            : null,
                      ),
                    ),
                  ),
                  if (project.isCloudSynced)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: _cyan.withValues(alpha: 0.12),
                        border: Border.all(color: _cyan.withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SYNC',
                        style: TextStyle(
                          color: _cyan,
                          fontSize: 8,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  _PopupMenu(
                    project: project,
                    iconColor: _textMuted,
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

              // ── Thumbnail with subtle CRT bezel + corner brackets ─────────
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: hovered ? _cyan.withValues(alpha: 0.45) : _bezelBorder),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: project.width / project.height,
                      child: ProjectThumbnailWidget(project: project),
                    ),
                    // Whisper-light scanlines preserve true pixel art colors.
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _ScanlinesPainter()),
                      ),
                    ),
                    Positioned(top: 4, left: 4, child: _CornerAccent(color: bracketColor)),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Transform.flip(flipX: true, child: _CornerAccent(color: bracketColor)),
                    ),
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Transform.flip(flipY: true, child: _CornerAccent(color: bracketColor)),
                    ),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Transform.flip(
                        flipX: true,
                        flipY: true,
                        child: _CornerAccent(color: bracketColor),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ── Metadata chips ───────────────────────────────────────────
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TerminalChip(
                      label: '${project.width}×${project.height}',
                      icon: Feather.grid,
                      accent: _cyan,
                    ),
                    const SizedBox(width: 6),
                    _TerminalChip(
                      label: _formatLastEdited(context, project.editedAt),
                      icon: Feather.clock,
                      accent: _textMuted,
                    ),
                    if (project.frames.length > 1) ...[
                      const SizedBox(width: 6),
                      _TerminalChip(
                        label: '${project.frames.length}F',
                        icon: Feather.film,
                        accent: _magenta,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 2),
            ],
          ),
        ),
      ),
    );
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return Strings.of(context).justNow;
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────────────────

class _TerminalChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;

  const _TerminalChip({
    required this.label,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: accent.withValues(alpha: 0.9)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontFamily: 'monospace',
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerAccent extends StatelessWidget {
  final Color color;
  const _CornerAccent({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(10, 10),
      painter: _CornerPainter(color: color),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  _CornerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}

class _ScanlinesPainter extends CustomPainter {
  const _ScanlinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_ScanlinesPainter _) => false;
}

// ── Popup menu ───────────────────────────────────────────────────────────────

class _PopupMenu extends StatelessWidget {
  final Project project;
  final Color iconColor;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _PopupMenu({
    required this.project,
    required this.iconColor,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return PopupMenuButton<String>(
      icon: Icon(Feather.more_vertical, size: 17, color: iconColor),
      style: IconButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(24, 24),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'rename',
          child: Row(children: [
            const Icon(Feather.edit_2, size: 16),
            const SizedBox(width: 8),
            Text(Strings.of(context).rename),
          ]),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(children: [
            const Icon(Feather.edit, size: 16),
            const SizedBox(width: 8),
            Text(Strings.of(context).edit),
          ]),
        ),
        if (project.isCloudSynced)
          const PopupMenuItem(
            value: 'update',
            child: Row(children: [
              Icon(Feather.upload_cloud, size: 16),
              SizedBox(width: 8),
              Text('Resync'),
            ]),
          )
        else if (project.remoteId == null)
          const PopupMenuItem(
            value: 'upload',
            child: Row(children: [
              Icon(Feather.upload, size: 16),
              SizedBox(width: 8),
              Text('Sync to cloud'),
            ]),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'delete',
          child: Row(children: [
            Icon(Feather.trash_2, size: 16, color: errorColor),
            const SizedBox(width: 8),
            Text(Strings.of(context).delete, style: TextStyle(color: errorColor)),
          ]),
        ),
      ],
      onSelected: (value) => _handle(context, value),
    );
  }

  void _handle(BuildContext context, String value) {
    switch (value) {
      case 'edit':
        onTapProject?.call(project);
      case 'rename':
        showDialog(
          context: context,
          builder: (_) => RenameProjectDialog(
            onRename: (name) => onEditProject?.call(project.copyWith(name: name)),
          ),
        );
      case 'delete':
        onDeleteProject?.call(project);
      case 'upload':
        onUploadProject?.call(project);
      case 'update':
        onUpdateProject?.call(project);
    }
  }
}
