import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// Origami flagship card.
/// Features: architectural washi paper hairline border, hover dog-ear corner peel,
/// subtle ink-wash ripple, matted thumbnail with corner registration ticks,
/// and a valley-fold dashed divider with a centered diamond crease mark.
class OrigamiProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const OrigamiProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _paper = Color(0xFFFAFAF8);
  static const _paperRecess = Color(0xFFEDE7DC);
  static const _paperFlap = Color(0xFFF2ECE1);
  static const _hairline = Color(0xFFDDD4C9);
  static const _accent = Color(0xFF4A7362);
  static const _shadowInk = Color(0xFF322E2A);

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final isHovered = useState(false);
    final isPressed = useState(false);

    final foldController = useAnimationController(
      duration: const Duration(milliseconds: 220),
    );
    final foldProgress = useAnimation(
      CurvedAnimation(parent: foldController, curve: Curves.easeOutCubic),
    );

    useEffect(() {
      if (reducedMotion) {
        foldController.value = isHovered.value ? 1.0 : 0.0;
      } else if (isHovered.value) {
        foldController.forward();
      } else {
        foldController.reverse();
      }
      return null;
    }, [isHovered.value, reducedMotion]);

    final hovered = isHovered.value;
    final pressed = isPressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 180);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => isHovered.value = true,
      onExit: (_) {
        isHovered.value = false;
        isPressed.value = false;
      },
      child: AnimatedContainer(
        duration: animDuration,
        curve: Curves.easeOutCubic,
        transform: (!reducedMotion && pressed)
            ? Matrix4.translationValues(0.0, 1.0, 0.0)
            : (!reducedMotion && hovered)
                ? Matrix4.translationValues(0.0, -2.0, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          color: _paper,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: hovered ? _accent : _hairline,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _shadowInk.withValues(
                alpha: pressed
                    ? 0.05
                    : hovered
                        ? 0.12
                        : 0.06,
              ),
              blurRadius: pressed
                  ? 3
                  : hovered
                      ? 12
                      : 5,
              offset: Offset(0, pressed ? 1 : (hovered ? 5 : 2)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(1.5),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onTapProject?.call(project),
              onHighlightChanged: (active) => isPressed.value = active,
              splashColor: _accent.withValues(alpha: 0.12),
              highlightColor: _accent.withValues(alpha: 0.05),
              hoverColor: Colors.transparent,
              child: Stack(
                children: [
                  _CardContent(
                    project: project,
                    isHovered: hovered,
                    onTapProject: onTapProject,
                    onEditProject: onEditProject,
                    onDeleteProject: onDeleteProject,
                    onUploadProject: onUploadProject,
                    onUpdateProject: onUpdateProject,
                    onDeleteCloudProject: onDeleteCloudProject,
                  ),
                  // Tactile two-tone dog-ear corner fold (bottom-right)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _OrigamiDogEarPainter(
                          foldSize: 15.0 + foldProgress * 6.0,
                          recessColor: _paperRecess,
                          flapColor: Color.lerp(
                            _paperFlap,
                            const Color(0xFFE3ECE6),
                            foldProgress * 0.65,
                          )!,
                          creaseColor: hovered ? _accent : _hairline,
                          shadowColor: _shadowInk,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  final Project project;
  final bool isHovered;
  final Function(Project)? onTapProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const _CardContent({
    required this.project,
    required this.isHovered,
    this.onTapProject,
    this.onEditProject,
    this.onDeleteProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _ink = Color(0xFF322E2A);
  static const _inkLight = Color(0xFF615B55);
  static const _accent = Color(0xFF4A7362);
  static const _accentDeep = Color(0xFF395B4D);
  static const _coral = Color(0xFFB84C6E);
  static const _matBg = Color(0xFFF7F4EE);
  static const _hairline = Color(0xFFDDD4C9);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _ink,
                    fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                      12.0,
                      {ScreenSize.md: 14.0, ScreenSize.lg: 15.0},
                    ),
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (project.isCloudSynced)
                Container(
                  margin: const EdgeInsets.only(left: 6, right: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Feather.cloud, size: 10, color: Colors.white),
                      SizedBox(width: 3),
                      Text(
                        'SYNC',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              PopupMenuButton<String>(
                icon: const Icon(Feather.more_vertical, size: 16, color: _inkLight),
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(22, 22),
                ),
                itemBuilder: (_) => _buildMenuItems(context),
                onSelected: (v) => _handle(context, v),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Matted Thumbnail with Architectural Registration Ticks ──────
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: _matBg,
              borderRadius: BorderRadius.circular(1),
              border: Border.all(
                color: isHovered
                    ? _accent.withValues(alpha: 0.55)
                    : _hairline,
                width: 1.0,
              ),
            ),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: project.width / project.height,
                  child: ProjectThumbnailWidget(project: project),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CornerTicksPainter(
                        color: isHovered
                            ? _accent.withValues(alpha: 0.7)
                            : _inkLight.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Valley-Fold Dashed Divider with Center Diamond Mark ─────────
          const SizedBox(height: 10),
          SizedBox(
            height: 7,
            width: double.infinity,
            child: CustomPaint(
              painter: _ValleyFoldDividerPainter(
                lineColor: _inkLight.withValues(alpha: 0.34),
                diamondColor: isHovered ? _accent : _inkLight.withValues(alpha: 0.55),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // ── Metadata Row (padded clear of the bottom-right dog-ear) ─────
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${project.width}×${project.height}',
                    style: const TextStyle(
                      color: _accentDeep,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.25,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _formatLastEdited(context, project.editedAt),
                    style: const TextStyle(
                      color: _inkLight,
                      fontSize: 10.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  if (project.frames.length > 1) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _coral.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: _coral.withValues(alpha: 0.45),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        '${project.frames.length}F',
                        style: const TextStyle(
                          color: _coral,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return [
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
    ];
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

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return Strings.of(context).justNow;
  }
}

// ── Painters ─────────────────────────────────────────────────────────────────

/// Paints a realistic two-tone folded paper dog-ear corner in the bottom-right:
/// 1) Recessed washi triangle where the corner lifted away.
/// 2) Soft cast shadow underneath the folded-back flap.
/// 3) Folded-back paper flap triangle with crisp crease edges.
class _OrigamiDogEarPainter extends CustomPainter {
  final double foldSize;
  final Color recessColor;
  final Color flapColor;
  final Color creaseColor;
  final Color shadowColor;

  const _OrigamiDogEarPainter({
    required this.foldSize,
    required this.recessColor,
    required this.flapColor,
    required this.creaseColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final f = foldSize.clamp(8.0, size.shortestSide * 0.28);
    final w = size.width;
    final h = size.height;

    // 1. Exposed recessed corner triangle behind the lifted paper corner.
    final recessPath = Path()
      ..moveTo(w - f, h)
      ..lineTo(w, h - f)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(recessPath, Paint()..color = recessColor);

    // 2. Subtle cast shadow cast onto the card surface by the turned-back flap.
    final flapShadowPath = Path()
      ..moveTo(w - f - 2.0, h)
      ..lineTo(w - f - 2.0, h - f - 1.5)
      ..lineTo(w, h - f - 1.5)
      ..close();
    canvas.drawPath(
      flapShadowPath,
      Paint()..color = shadowColor.withValues(alpha: 0.08),
    );

    // 3. Turned-back paper underside flap triangle.
    final flapPath = Path()
      ..moveTo(w - f, h)
      ..lineTo(w - f, h - f)
      ..lineTo(w, h - f)
      ..close();
    canvas.drawPath(flapPath, Paint()..color = flapColor);

    // Crisp hairline crease along the fold and flap edges.
    final creasePaint = Paint()
      ..color = creaseColor.withValues(alpha: 0.85)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;
    canvas.drawPath(flapPath, creasePaint);
  }

  @override
  bool shouldRepaint(covariant _OrigamiDogEarPainter oldDelegate) {
    return oldDelegate.foldSize != foldSize ||
        oldDelegate.recessColor != recessColor ||
        oldDelegate.flapColor != flapColor ||
        oldDelegate.creaseColor != creaseColor;
  }
}

class _CornerTicksPainter extends CustomPainter {
  final Color color;

  const _CornerTicksPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const tick = 5.0;
    const inset = 2.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Top-left
    canvas.drawLine(
      const Offset(inset, inset + tick),
      const Offset(inset, inset),
      paint,
    );
    canvas.drawLine(
      const Offset(inset, inset),
      const Offset(inset + tick, inset),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - inset - tick, inset),
      Offset(size.width - inset, inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(size.width - inset, inset + tick),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(inset, size.height - inset - tick),
      Offset(inset, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(inset, size.height - inset),
      Offset(inset + tick, size.height - inset),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - inset - tick, size.height - inset),
      Offset(size.width - inset, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, size.height - inset - tick),
      Offset(size.width - inset, size.height - inset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerTicksPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ValleyFoldDividerPainter extends CustomPainter {
  final Color lineColor;
  final Color diamondColor;

  const _ValleyFoldDividerPainter({
    required this.lineColor,
    required this.diamondColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    final cx = size.width * 0.5;
    const diamondHalf = 3.0;
    const centerGap = 8.0;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    const dashWidth = 5.0;
    const gap = 4.0;

    // Left dashed wing
    double x = 0;
    final leftEnd = (cx - centerGap).clamp(0.0, size.width);
    while (x < leftEnd) {
      final end = (x + dashWidth).clamp(0.0, leftEnd);
      canvas.drawLine(Offset(x, cy), Offset(end, cy), linePaint);
      x += dashWidth + gap;
    }

    // Right dashed wing
    x = (cx + centerGap).clamp(0.0, size.width);
    while (x < size.width) {
      final end = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, cy), Offset(end, cy), linePaint);
      x += dashWidth + gap;
    }

    // Centered fold crease diamond
    final diamond = Path()
      ..moveTo(cx, cy - diamondHalf)
      ..lineTo(cx + diamondHalf, cy)
      ..lineTo(cx, cy + diamondHalf)
      ..lineTo(cx - diamondHalf, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = diamondColor
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ValleyFoldDividerPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.diamondColor != diamondColor;
}
