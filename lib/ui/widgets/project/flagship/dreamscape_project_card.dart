import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Dreamscape flagship card — Pearl Cloud-Mist & Celestial Iris Tile.
/// Features: pure pearl-to-lavender plate, iridescent iris & dream-rose corner
/// halos, custom-painted rocking crescent-moon & star header emblem, unobscured
/// cloud-bezel thumbnail, silk-ribbon star divider, and WCAG AAA dream chips.
class DreamscapeProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const DreamscapeProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _cloudTop = Color(0xFFFFFFFF);
  static const _cloudBottom = Color(0xFFF7F1FF);
  static const _irisViolet = Color(0xFF6E3BA8);
  static const _dreamRose = Color(0xFFB4275E);
  static const _twilightPlum = Color(0xFF2B1F3D);
  static const _duskLavender = Color(0xFF58466E);
  static const _rimRest = Color(0xFFDFCEF2);

  // WCAG AAA Dreamscape chip & sync pill tokens on pearl cloud
  static const syncPillBg = Color(0xFFFCE9F1);
  static const syncPillInk = Color(0xFF8C1B49);
  static const chipIrisBg = Color(0xFFF1E8FC);
  static const chipIrisInk = Color(0xFF562B87);
  static const chipCloudBg = Color(0xFFEFEAF7);
  static const chipCloudInk = Color(0xFF3F3154);
  static const chipSkyBg = Color(0xFFE5F1FA);
  static const chipSkyInk = Color(0xFF1E4E75);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final moonController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        moonController.repeat(reverse: true);
      } else {
        moonController.stop();
        moonController.value = 0.0;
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
            colors: [_cloudTop, _cloudBottom],
          ),
          border: Border.all(
            color: isHovered ? _irisViolet : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _irisViolet.withValues(
                alpha: isPressed
                    ? 0.05
                    : isHovered
                        ? 0.16
                        : 0.06,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 7,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _dreamRose.withValues(alpha: 0.10),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.85),
          child: Stack(
            children: [
              // Iridescent iris & rose corner cloud mist + tiny starlight glints
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _DreamscapeCornerMistPainter(
                      isHovered: isHovered,
                      irisViolet: _irisViolet,
                      dreamRose: _dreamRose,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.85),
                  splashColor: _irisViolet.withValues(alpha: 0.12),
                  highlightColor: _dreamRose.withValues(alpha: 0.07),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Celestial Header ────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: moonController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CrescentStarEmblemPainter(
                                    sway: moonController.value,
                                    isHovered: isHovered,
                                    irisViolet: _irisViolet,
                                    dreamRose: _dreamRose,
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
                                  color: _twilightPlum,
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
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _dreamRose.withValues(alpha: 0.35),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '✦ SYNC',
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
                              iconColor: _duskLavender,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Cloud-Bezel Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _dreamRose.withValues(alpha: 0.55)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Silk Ribbon Star Hairline Divider ───────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _DreamSilkDividerPainter(
                              isHovered: isHovered,
                              irisViolet: _irisViolet,
                              dreamRose: _dreamRose,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Dreamscape Metadata Chips ───────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _DreamChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipIrisBg,
                              foreground: chipIrisInk,
                              borderColor: _irisViolet.withValues(alpha: 0.28),
                            ),
                            _DreamChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipCloudBg,
                              foreground: chipCloudInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _DreamChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipSkyBg,
                                foreground: chipSkyInk,
                                borderColor: chipSkyInk.withValues(alpha: 0.24),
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

class _DreamChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _DreamChip({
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

class _DreamscapeCornerMistPainter extends CustomPainter {
  final bool isHovered;
  final Color irisViolet;
  final Color dreamRose;

  const _DreamscapeCornerMistPainter({
    required this.isHovered,
    required this.irisViolet,
    required this.dreamRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Iridescent iris mist top-left & dream-rose blush bottom-right
    final tlMist = Paint()
      ..shader = RadialGradient(
        colors: [
          irisViolet.withValues(alpha: isHovered ? 0.11 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 60));
    canvas.drawCircle(Offset.zero, 60, tlMist);

    final brRose = Paint()
      ..shader = RadialGradient(
        colors: [
          dreamRose.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brRose);

    // Delicate four-point sparkle in top-right outer corner
    final star = Paint()
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = dreamRose.withValues(alpha: isHovered ? 0.42 : 0.18);
    final c = Offset(size.width - 10, 9);
    canvas.drawLine(c + const Offset(-3.2, 0), c + const Offset(3.2, 0), star);
    canvas.drawLine(c + const Offset(0, -3.2), c + const Offset(0, 3.2), star);
  }

  @override
  bool shouldRepaint(covariant _DreamscapeCornerMistPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CrescentStarEmblemPainter extends CustomPainter {
  final double sway;
  final bool isHovered;
  final Color irisViolet;
  final Color dreamRose;

  const _CrescentStarEmblemPainter({
    required this.sway,
    required this.isHovered,
    required this.irisViolet,
    required this.dreamRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.46, size.height * 0.52);
    final tilt = isHovered ? math.sin(sway * math.pi) * 0.20 : 0.0;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(tilt);

    // Crescent moon arc via path difference
    final outer = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 5.8));
    final cutout = Path()..addOval(Rect.fromCircle(center: const Offset(2.8, -1.6), radius: 4.8));
    final crescent = Path.combine(PathOperation.difference, outer, cutout);

    canvas.drawPath(
      crescent,
      Paint()..color = isHovered ? dreamRose : irisViolet,
    );

    // Tiny companion sparkle beside crescent tips
    const starCenter = Offset(4.4, -2.6);
    final starPaint = Paint()
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? irisViolet : dreamRose;
    canvas.drawLine(starCenter + const Offset(-1.8, 0), starCenter + const Offset(1.8, 0), starPaint);
    canvas.drawLine(starCenter + const Offset(0, -1.8), starCenter + const Offset(0, 1.8), starPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrescentStarEmblemPainter oldDelegate) =>
      oldDelegate.sway != sway || oldDelegate.isHovered != isHovered;
}

class _DreamSilkDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color irisViolet;
  final Color dreamRose;

  const _DreamSilkDividerPainter({
    required this.isHovered,
    required this.irisViolet,
    required this.dreamRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.68 : 0.36;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          irisViolet.withValues(alpha: alpha),
          dreamRose.withValues(alpha: alpha),
          irisViolet.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered four-point dream star
    final star = Path()
      ..moveTo(cx, cy - 3.2)
      ..quadraticBezierTo(cx + 0.8, cy - 0.8, cx + 3.6, cy)
      ..quadraticBezierTo(cx + 0.8, cy + 0.8, cx, cy + 3.2)
      ..quadraticBezierTo(cx - 0.8, cy + 0.8, cx - 3.6, cy)
      ..quadraticBezierTo(cx - 0.8, cy - 0.8, cx, cy - 3.2)
      ..close();
    canvas.drawPath(
      star,
      Paint()..color = (isHovered ? dreamRose : irisViolet).withValues(alpha: isHovered ? 0.90 : 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _DreamSilkDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
