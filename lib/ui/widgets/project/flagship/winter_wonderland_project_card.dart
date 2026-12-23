import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Winter Wonderland flagship card — Alpine Frost & Fresh Snowfall Glass.
/// Features: snow-white to ice-mist plate, delicate crystalline frost corner
/// tracery brightening on hover, rotating 6-point crystal snowflake header
/// emblem, unobscured frosted-ice thumbnail, crystal hairline divider, and
/// WCAG AA+ alpine frost chips.
class WinterWonderlandProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const WinterWonderlandProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _snowTop = Color(0xFFFCFEFF);
  static const _snowBottom = Color(0xFFECF4FC);
  static const _glacier = Color(0xFF1B5E91);
  static const _iceSky = Color(0xFF69AEE0);
  static const _berry = Color(0xFFA62B43);
  static const _navyInk = Color(0xFF152D42);
  static const _slateMuted = Color(0xFF3E5A73);
  static const _rimRest = Color(0xFFC2D7EC);

  // WCAG AA+ Alpine Frost chip & sync pill tokens (>= 7.0:1)
  static const syncPillBg = Color(0xFFDCECF9);
  static const syncPillInk = Color(0xFF124874);
  static const chipIceBg = Color(0xFFDCECF9);
  static const chipIceInk = Color(0xFF124874);
  static const chipSnowBg = Color(0xFFE7EFF7);
  static const chipSnowInk = Color(0xFF284259);
  static const chipBerryBg = Color(0xFFFAE4E8);
  static const chipBerryInk = Color(0xFF8A1E34);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final flakeController = useAnimationController(
      duration: const Duration(seconds: 6),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        flakeController.repeat();
      } else {
        flakeController.stop();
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
                ? Matrix4.translationValues(0.0, -2.5, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_snowTop, _snowBottom],
          ),
          border: Border.all(
            color: isHovered ? _glacier : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _glacier.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.20
                        : 0.08,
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
                color: _iceSky.withValues(alpha: 0.16),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.8),
          child: Stack(
            children: [
              // Delicate crystalline frost corner tracery & glacial glow
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _FrostCornerFiligreePainter(
                      isHovered: isHovered,
                      iceSky: _iceSky,
                      glacier: _glacier,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.8),
                  splashColor: _iceSky.withValues(alpha: 0.18),
                  highlightColor: _glacier.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Alpine Frost Header ─────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: flakeController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CrystalSnowflakeEmblemPainter(
                                    progress: flakeController.value,
                                    isHovered: isHovered,
                                    glacier: _glacier,
                                    iceSky: _iceSky,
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
                                  color: _navyInk,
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
                                    color: _glacier.withValues(alpha: 0.40),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '❄ SYNC',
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
                              iconColor: _slateMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Frosted-Ice Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6FAFF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _iceSky.withValues(alpha: 0.90)
                                  : _rimRest,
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

                        // ── Crystalline Frost Hairline Divider ──────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _FrostDividerPainter(
                              isHovered: isHovered,
                              glacier: _glacier,
                              iceSky: _iceSky,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Alpine Frost Metadata Chips ─────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _FrostChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipIceBg,
                              foreground: chipIceInk,
                              borderColor: _glacier.withValues(alpha: 0.30),
                            ),
                            _FrostChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipSnowBg,
                              foreground: chipSnowInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _FrostChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipBerryBg,
                                foreground: chipBerryInk,
                                borderColor: _berry.withValues(alpha: 0.34),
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

class _FrostChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _FrostChip({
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

class _FrostCornerFiligreePainter extends CustomPainter {
  final bool isHovered;
  final Color iceSky;
  final Color glacier;

  const _FrostCornerFiligreePainter({
    required this.isHovered,
    required this.iceSky,
    required this.glacier,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft glacial corner washes
    final trWash = Paint()
      ..shader = RadialGradient(
        colors: [
          iceSky.withValues(alpha: isHovered ? 0.20 : 0.10),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 56));
    canvas.drawCircle(Offset(size.width, 0), 56, trWash);

    final blWash = Paint()
      ..shader = RadialGradient(
        colors: [
          iceSky.withValues(alpha: isHovered ? 0.16 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 52));
    canvas.drawCircle(Offset(0, size.height), 52, blWash);

    // Delicate crystalline frost needle tracery in top-right & bottom-left corners
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 0.9
      ..color = glacier.withValues(alpha: isHovered ? 0.36 : 0.18);

    void drawFrostCorner(Offset origin, double sx, double sy) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.scale(sx, sy);
      canvas.drawLine(const Offset(5, 5), const Offset(17, 17), stroke);
      canvas.drawLine(const Offset(11, 11), const Offset(17, 8), stroke);
      canvas.drawLine(const Offset(11, 11), const Offset(8, 17), stroke);
      canvas.restore();
    }

    drawFrostCorner(Offset(size.width, 0), -1, 1);
    drawFrostCorner(Offset(0, size.height), 1, -1);
  }

  @override
  bool shouldRepaint(covariant _FrostCornerFiligreePainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CrystalSnowflakeEmblemPainter extends CustomPainter {
  final double progress;
  final bool isHovered;
  final Color glacier;
  final Color iceSky;

  const _CrystalSnowflakeEmblemPainter({
    required this.progress,
    required this.isHovered,
    required this.glacier,
    required this.iceSky,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.shortestSide * 0.44;
    final rot = progress * math.pi * 2.0;

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.2
      ..color = isHovered ? glacier : glacier.withValues(alpha: 0.85);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rot);

    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      final tip = Offset(math.cos(a) * r, math.sin(a) * r);
      canvas.drawLine(Offset.zero, tip, stroke);

      final mid = tip * 0.58;
      final branchLen = r * 0.32;
      canvas.drawLine(
        mid,
        mid + Offset(math.cos(a + 0.72) * branchLen, math.sin(a + 0.72) * branchLen),
        stroke..strokeWidth = 0.85,
      );
      canvas.drawLine(
        mid,
        mid + Offset(math.cos(a - 0.72) * branchLen, math.sin(a - 0.72) * branchLen),
        stroke,
      );
      stroke.strokeWidth = 1.2;
    }

    canvas.drawCircle(Offset.zero, 1.4, Paint()..color = iceSky);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CrystalSnowflakeEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isHovered != isHovered;
}

class _FrostDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color glacier;
  final Color iceSky;

  const _FrostDividerPainter({
    required this.isHovered,
    required this.glacier,
    required this.iceSky,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.75 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          iceSky.withValues(alpha: alpha),
          glacier.withValues(alpha: alpha),
          iceSky.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 7, cy), line);
    canvas.drawLine(Offset(cx + 7, cy), Offset(size.width, cy), line);

    // Tiny central 6-point crystal star
    final starPaint = Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = glacier.withValues(alpha: isHovered ? 0.90 : 0.62);
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      final dx = math.cos(a) * 3.0;
      final dy = math.sin(a) * 3.0;
      canvas.drawLine(Offset(cx - dx, cy - dy), Offset(cx + dx, cy + dy), starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FrostDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
