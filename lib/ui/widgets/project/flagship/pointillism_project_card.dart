import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Pointillism flagship card — Neo-Impressionist Seurat Gallery Canvas.
/// Features: primed linen canvas surface, custom-painted Seurat corner pigment
/// stipples that brighten on hover, rotating 7-dot optical palette rosette,
/// unobscured linen-mat thumbnail, stippled pigment bead divider, and WCAG AA+ chips.
class PointillismProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const PointillismProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _linenTop = Color(0xFFFCF9F3);
  static const _linenBottom = Color(0xFFF4EDE0);
  static const _cobalt = Color(0xFF2E548E);
  static const _vermilion = Color(0xFFAE4614);
  static const _ink = Color(0xFF241E14);
  static const _inkMuted = Color(0xFF53493B);
  static const _frameRest = Color(0xFFD6CCB9);

  static const List<Color> _pigments = [
    Color(0xFF2E548E), // Ultramarine
    Color(0xFF4B84C4), // Cerulean
    Color(0xFF4D8A5A), // Viridian
    Color(0xFFE0B43E), // Chrome Gold
    Color(0xFFD86730), // Vermilion
    Color(0xFFC45A72), // Rose Madder
    Color(0xFF7C62A6), // Iris Violet
  ];

  // WCAG AA+ Gallery chip & sync pill tokens (>= 6.5:1)
  static const syncPillBg = Color(0xFFE1EDF8);
  static const syncPillInk = Color(0xFF1D4378);
  static const chipCobaltBg = Color(0xFFE3ECF8);
  static const chipCobaltInk = Color(0xFF1D4378);
  static const chipLinenBg = Color(0xFFEFE8DA);
  static const chipLinenInk = Color(0xFF3F3424);
  static const chipOchreBg = Color(0xFFF9E7DC);
  static const chipOchreInk = Color(0xFF8C340B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final rosetteController = useAnimationController(
      duration: const Duration(seconds: 6),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        rosetteController.repeat();
      } else {
        rosetteController.stop();
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 180);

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
                ? Matrix4.translationValues(0.0, -2.0, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_linenTop, _linenBottom],
          ),
          border: Border.all(
            color: isHovered ? _cobalt : _frameRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _cobalt.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.18
                        : 0.08,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 7,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.8),
          child: Stack(
            children: [
              // Subtle Seurat stippled corner pigment accents
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SeuratCornerStipplePainter(
                      isHovered: isHovered,
                      pigments: _pigments,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.8),
                  splashColor: _cobalt.withValues(alpha: 0.10),
                  highlightColor: _vermilion.withValues(alpha: 0.06),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Gallery Atelier Header ──────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: rosetteController,
                                builder: (_, __) => CustomPaint(
                                  painter: _PaletteRosettePainter(
                                    progress: rosetteController.value,
                                    isHovered: isHovered,
                                    pigments: _pigments,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.25,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced)
                              Container(
                                margin: const EdgeInsets.only(left: 3, right: 1),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: syncPillBg,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _cobalt.withValues(alpha: 0.42),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '● SYNC',
                                  style: TextStyle(
                                    color: syncPillInk,
                                    fontSize: 8.0,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ProjectMenuButton(
                              project: project,
                              onTapProject: onTapProject,
                              onDeleteProject: onDeleteProject,
                              onEditProject: onEditProject,
                              onUploadProject: onUploadProject,
                              onUpdateProject: onUpdateProject,
                              onDeleteCloudProject: onDeleteCloudProject,
                              iconSize: 16,
                              buttonSize: 22,
                              iconColor: _inkMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Linen-Mat Canvas Thumbnail ───────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF7F0),
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: isHovered
                                  ? _cobalt.withValues(alpha: 0.65)
                                  : _frameRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2.5),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Stippled Pigment Bead Divider ───────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 5,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _StippleBeadDividerPainter(
                              isHovered: isHovered,
                              pigments: _pigments,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Gallery Metadata Chips ──────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GalleryChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCobaltBg,
                              foreground: chipCobaltInk,
                              borderColor: _cobalt.withValues(alpha: 0.30),
                            ),
                            _GalleryChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipLinenBg,
                              foreground: chipLinenInk,
                              borderColor: _frameRest,
                            ),
                            if (project.frames.length > 1)
                              _GalleryChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipOchreBg,
                                foreground: chipOchreInk,
                                borderColor: _vermilion.withValues(alpha: 0.34),
                              ),
                          ],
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

class _GalleryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _GalleryChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor, width: 0.85),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints subtle Neo-Impressionist pigment dot accents in the outer card corners
/// like Seurat's painted stipple borders, keeping the content area completely clear.
class _SeuratCornerStipplePainter extends CustomPainter {
  final bool isHovered;
  final List<Color> pigments;

  const _SeuratCornerStipplePainter({
    required this.isHovered,
    required this.pigments,
  });

  static const _cornerOffsets = [
    Offset(5.5, 5.5),
    Offset(11.0, 4.5),
    Offset(4.5, 11.0),
    Offset(16.5, 4.5),
    Offset(4.5, 16.5),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = isHovered ? 0.65 : 0.34;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < _cornerOffsets.length; i++) {
      final o = _cornerOffsets[i];
      final r = i == 0 ? 1.7 : 1.25;

      // Top-left & bottom-right cobalt/viridian/gold cluster
      paint.color = pigments[i % pigments.length].withValues(alpha: alpha);
      canvas.drawCircle(o, r, paint);
      canvas.drawCircle(Offset(size.width - o.dx, size.height - o.dy), r, paint);

      // Top-right & bottom-left vermilion/rose/cerulean cluster
      paint.color = pigments[(i + 3) % pigments.length].withValues(alpha: alpha * 0.85);
      canvas.drawCircle(Offset(size.width - o.dx, o.dy), r, paint);
      canvas.drawCircle(Offset(o.dx, size.height - o.dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SeuratCornerStipplePainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _PaletteRosettePainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final List<Color> pigments;

  const _PaletteRosettePainter({
    required this.progress,
    required this.isHovered,
    required this.pigments,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final orbit = size.shortestSide * 0.31;
    final rot = progress * math.pi * 2.0;
    final paint = Paint()..style = PaintingStyle.fill;

    // 6 surrounding pigment dabs + 1 central cobalt dab
    for (var i = 0; i < 6; i++) {
      final a = rot + (i / 6) * math.pi * 2.0;
      paint.color = pigments[(i + 1) % pigments.length].withValues(alpha: isHovered ? 0.95 : 0.82);
      canvas.drawCircle(
        center + Offset(math.cos(a) * orbit, math.sin(a) * orbit),
        1.75,
        paint,
      );
    }
    paint.color = pigments[0];
    canvas.drawCircle(center, 1.9, paint);
  }

  @override
  bool shouldRepaint(covariant _PaletteRosettePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _StippleBeadDividerPainter extends CustomPainter {
  final bool isHovered;
  final List<Color> pigments;

  const _StippleBeadDividerPainter({
    required this.isHovered,
    required this.pigments,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.78 : 0.45;
    final paint = Paint()..style = PaintingStyle.fill;
    const step = 7.5;
    var idx = 0;
    for (var x = 2.5; x < size.width - 2.0; x += step) {
      paint.color = pigments[idx % pigments.length].withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, cy), idx.isEven ? 1.45 : 1.15, paint);
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant _StippleBeadDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
