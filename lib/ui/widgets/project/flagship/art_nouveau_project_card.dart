import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Art Nouveau flagship card — Alphonse Mucha Belle Époque Salon Poster.
/// Features: warm gilded parchment plate, 4 sinuous whiplash corner tendrils,
/// blooming Mucha iris emblem on hover, unobscured gold-trimmed thumbnail,
/// symmetrical botanical S-scroll divider, and WCAG AA+ Belle Époque chips.
class ArtNouveauProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ArtNouveauProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _parchmentTop = Color(0xFFFDF9EE);
  static const _parchmentBottom = Color(0xFFF4EBD6);
  static const _peacock = Color(0xFF1F5B63);
  static const _leafGold = Color(0xFFC9A24B);
  static const _bronze = Color(0xFF825B14);
  static const _dustyRose = Color(0xFFA65261);
  static const _sepia = Color(0xFF2A2118);
  static const _sepiaMuted = Color(0xFF564738);
  static const _frameRest = Color(0xFFD6C7A3);

  // WCAG AA+ Belle Époque chip & sync pill tokens (>= 7.0:1)
  static const syncPillBg = Color(0xFFDCEEEF);
  static const syncPillInk = Color(0xFF144A52);
  static const chipTealBg = Color(0xFFDCEEEF);
  static const chipTealInk = Color(0xFF144A52);
  static const chipParchmentBg = Color(0xFFEFE5CE);
  static const chipParchmentInk = Color(0xFF3D3122);
  static const chipRoseBg = Color(0xFFF5E3E6);
  static const chipRoseInk = Color(0xFF7D2938);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final bloomController = useAnimationController(
      duration: const Duration(milliseconds: 420),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        bloomController.forward();
      } else {
        bloomController.reverse();
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 200);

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
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_parchmentTop, _parchmentBottom],
          ),
          border: Border.all(
            color: isHovered ? _peacock : _frameRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _peacock.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.18
                        : 0.07,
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
          borderRadius: BorderRadius.circular(14.75),
          child: Stack(
            children: [
              // 4 sinuous Mucha whiplash corner tendrils + delicate gilded inner hairline
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: bloomController,
                    builder: (_, __) => CustomPaint(
                      painter: _WhiplashCornerPainter(
                        bloom: bloomController.value,
                        isHovered: isHovered,
                        peacock: _peacock,
                        gold: _leafGold,
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.75),
                  splashColor: _peacock.withValues(alpha: 0.10),
                  highlightColor: _leafGold.withValues(alpha: 0.10),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Belle Époque Poster Header ──────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: bloomController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MuchaIrisEmblemPainter(
                                    bloom: bloomController.value,
                                    peacock: _peacock,
                                    rose: _dustyRose,
                                    gold: _leafGold,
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
                                  color: _sepia,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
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
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _peacock.withValues(alpha: 0.42),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '❦ SYNC',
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
                              iconColor: _sepiaMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Gilded-Mat Thumbnail ─────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF4E4),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _peacock.withValues(alpha: 0.65)
                                  : _leafGold.withValues(alpha: 0.65),
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2.5),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Symmetrical Whiplash Botanical Divider ──────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 8,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _WhiplashDividerPainter(
                              lineColor: isHovered
                                  ? _peacock.withValues(alpha: 0.72)
                                  : _bronze.withValues(alpha: 0.42),
                              budColor: isHovered ? _dustyRose : _leafGold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Belle Époque Metadata Chips ─────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _NouveauChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipTealBg,
                              foreground: chipTealInk,
                              borderColor: _peacock.withValues(alpha: 0.30),
                            ),
                            _NouveauChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipParchmentBg,
                              foreground: chipParchmentInk,
                              borderColor: _frameRest,
                            ),
                            if (project.frames.length > 1)
                              _NouveauChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipRoseBg,
                                foreground: chipRoseInk,
                                borderColor: _dustyRose.withValues(alpha: 0.38),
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

class _NouveauChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _NouveauChip({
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
        borderRadius: BorderRadius.circular(8),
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

/// Paints 4 delicate Art Nouveau whiplash corner tendrils tucked inside the card corners.
class _WhiplashCornerPainter extends CustomPainter {
  final double bloom;
  final bool isHovered;
  final Color peacock;
  final Color gold;

  const _WhiplashCornerPainter({
    required this.bloom,
    required this.isHovered,
    required this.peacock,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.05
      ..color = Color.lerp(gold, peacock, bloom)!.withValues(alpha: isHovered ? 0.58 : 0.34);

    const len = 18.0;

    void drawTendril(Offset origin, double sx, double sy) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.scale(sx, sy);
      final p = Path()
        ..moveTo(4, len)
        ..cubicTo(4, 9, 9, 4, len, 4)
        ..moveTo(4, len * 0.65)
        ..quadraticBezierTo(10, 10, len * 0.65, 4);
      canvas.drawPath(p, stroke);
      canvas.restore();
    }

    drawTendril(Offset.zero, 1, 1);
    drawTendril(Offset(size.width, 0), -1, 1);
    drawTendril(Offset(0, size.height), 1, -1);
    drawTendril(Offset(size.width, size.height), -1, -1);
  }

  @override
  bool shouldRepaint(covariant _WhiplashCornerPainter oldDelegate) =>
      oldDelegate.bloom != bloom || oldDelegate.isHovered != isHovered;
}

class _MuchaIrisEmblemPainter extends CustomPainter {
  final double bloom;
  final Color peacock;
  final Color rose;
  final Color gold;

  const _MuchaIrisEmblemPainter({
    required this.bloom,
    required this.peacock,
    required this.rose,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final bottom = size.height * 0.88;
    final spread = 4.6 + bloom * 1.4;

    // Left & right peacock outer leaves
    final leafPaint = Paint()..color = peacock.withValues(alpha: 0.88);
    final leftLeaf = Path()
      ..moveTo(cx, bottom)
      ..quadraticBezierTo(cx - spread * 1.15, size.height * 0.45, cx - spread * 0.72, size.height * 0.24)
      ..quadraticBezierTo(cx - spread * 0.15, size.height * 0.52, cx, bottom)
      ..close();
    final rightLeaf = Path()
      ..moveTo(cx, bottom)
      ..quadraticBezierTo(cx + spread * 1.15, size.height * 0.45, cx + spread * 0.72, size.height * 0.24)
      ..quadraticBezierTo(cx + spread * 0.15, size.height * 0.52, cx, bottom)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);
    canvas.drawPath(rightLeaf, leafPaint);

    // Central dusty-rose iris petal
    final centerPetal = Path()
      ..moveTo(cx, bottom - 1)
      ..quadraticBezierTo(cx - 3.6, size.height * 0.42, cx, size.height * 0.12)
      ..quadraticBezierTo(cx + 3.6, size.height * 0.42, cx, bottom - 1)
      ..close();
    canvas.drawPath(centerPetal, Paint()..color = rose.withValues(alpha: 0.90));

    // Gold bead stamen
    canvas.drawCircle(Offset(cx, size.height * 0.48), 1.45, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _MuchaIrisEmblemPainter oldDelegate) =>
      oldDelegate.bloom != bloom;
}

class _WhiplashDividerPainter extends CustomPainter {
  final Color lineColor;
  final Color budColor;

  const _WhiplashDividerPainter({
    required this.lineColor,
    required this.budColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..color = lineColor;

    final left = Path()
      ..moveTo(4, cy)
      ..cubicTo(size.width * 0.18, cy - 3.0, size.width * 0.34, cy + 3.0, cx - 6, cy);
    final right = Path()
      ..moveTo(cx + 6, cy)
      ..cubicTo(size.width * 0.66, cy + 3.0, size.width * 0.82, cy - 3.0, size.width - 4, cy);
    canvas.drawPath(left, stroke);
    canvas.drawPath(right, stroke);

    // Central stylized leaf bud
    final bud = Path()
      ..moveTo(cx, cy - 3.0)
      ..quadraticBezierTo(cx + 3.5, cy, cx, cy + 3.0)
      ..quadraticBezierTo(cx - 3.5, cy, cx, cy - 3.0)
      ..close();
    canvas.drawPath(bud, Paint()..color = budColor);
  }

  @override
  bool shouldRepaint(covariant _WhiplashDividerPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.budColor != budColor;
}
