import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Stained Glass flagship card — Cathedral Rose Window & Leaded Jewel Glass.
/// Features: deep nave slate plate with pewter lead came border, 4 backlit
/// jewel-glass corner panes separated by dark lead lines, mini Rose Window
/// header medallion, unobscured leaded-came thumbnail, jewel-pane mosaic
/// divider, and WCAG AA+ cathedral jewel chips.
class StainedGlassProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const StainedGlassProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _naveTop = Color(0xFF1B1928);
  static const _naveBottom = Color(0xFF12111C);
  static const _ruby = Color(0xFFF0526E);
  static const _gold = Color(0xFFF2C14E);
  static const _sapphire = Color(0xFF3E7BD6);
  static const _emerald = Color(0xFF349D6E);
  static const _amethyst = Color(0xFF9356D1);
  static const _vellum = Color(0xFFF6F1E3);
  static const _mist = Color(0xFFC6C1D4);
  static const _leadCame = Color(0xFF0A090F);
  static const _pewterRest = Color(0xFF3B3854);

  static const List<Color> _jewels = [
    _ruby,
    _sapphire,
    _gold,
    _emerald,
    _amethyst,
  ];

  // WCAG AA+ Cathedral jewel chip & sync pill tokens (>= 8.5:1)
  static const syncPillBg = Color(0xFF142742);
  static const syncPillInk = Color(0xFF88C2FF);
  static const chipRubyBg = Color(0xFF361520);
  static const chipRubyInk = Color(0xFFFFA4B6);
  static const chipGoldBg = Color(0xFF2D2618);
  static const chipGoldInk = Color(0xFFF6DA8B);
  static const chipSapphireBg = Color(0xFF15253E);
  static const chipSapphireInk = Color(0xFF8FC4FF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final glowController = useAnimationController(
      duration: const Duration(milliseconds: 420),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        glowController.forward();
      } else {
        glowController.reverse();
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
            colors: [_naveTop, _naveBottom],
          ),
          border: Border.all(
            color: isHovered ? _gold : _pewterRest,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _ruby.withValues(
                alpha: isPressed
                    ? 0.08
                    : isHovered
                        ? 0.28
                        : 0.10,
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
                color: _gold.withValues(alpha: 0.16),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.5),
          child: Stack(
            children: [
              // 4 leaded jewel-glass corner panes that backlight softly on hover
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: glowController,
                    builder: (_, __) => CustomPaint(
                      painter: _LeadedCornerPanesPainter(
                        backlight: glowController.value,
                        isHovered: isHovered,
                        leadCame: _leadCame,
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.5),
                  splashColor: _ruby.withValues(alpha: 0.16),
                  highlightColor: _gold.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Rose Window Header ──────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: glowController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MiniRoseWindowPainter(
                                    backlight: glowController.value,
                                    jewels: _jewels,
                                    gold: _gold,
                                    leadCame: _leadCame,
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
                                  color: _vellum,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.45,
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
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: _sapphire.withValues(alpha: 0.70),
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
                              iconColor: _mist,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Leaded-Came Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: isHovered
                                  ? _gold.withValues(alpha: 0.75)
                                  : _pewterRest,
                              width: 1.15,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Leaded Jewel-Pane Mosaic Divider ────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 4,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _LeadedMosaicDividerPainter(
                              isHovered: isHovered,
                              jewels: _jewels,
                              leadCame: _leadCame,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Cathedral Jewel Metadata Chips ──────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _CathedralChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipRubyBg,
                              foreground: chipRubyInk,
                              borderColor: _ruby.withValues(alpha: 0.50),
                            ),
                            _CathedralChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipGoldBg,
                              foreground: chipGoldInk,
                              borderColor: _gold.withValues(alpha: 0.45),
                            ),
                            if (project.frames.length > 1)
                              _CathedralChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipSapphireBg,
                                foreground: chipSapphireInk,
                                borderColor: _sapphire.withValues(alpha: 0.55),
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

class _CathedralChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CathedralChip({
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
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeadedCornerPanesPainter extends CustomPainter {
  final double backlight;
  final bool isHovered;
  final Color leadCame;

  const _LeadedCornerPanesPainter({
    required this.backlight,
    required this.isHovered,
    required this.leadCame,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leg = 18.0;
    final alpha = 0.22 + (isHovered ? 0.26 : 0.0) + backlight * 0.14;
    final leadStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = leadCame;

    void cornerPane(Offset origin, double sx, double sy, Color jewel) {
      canvas.save();
      canvas.translate(origin.dx, origin.dy);
      canvas.scale(sx, sy);

      final tri = Path()
        ..moveTo(0, 0)
        ..lineTo(leg, 0)
        ..lineTo(0, leg)
        ..close();
      canvas.drawPath(tri, Paint()..color = jewel.withValues(alpha: alpha.clamp(0.0, 0.65)));
      canvas.drawLine(const Offset(leg, 0), const Offset(0, leg), leadStroke);
      canvas.restore();
    }

    cornerPane(Offset.zero, 1, 1, const Color(0xFFF0526E));
    cornerPane(Offset(size.width, 0), -1, 1, const Color(0xFF3E7BD6));
    cornerPane(Offset(0, size.height), 1, -1, const Color(0xFF349D6E));
    cornerPane(Offset(size.width, size.height), -1, -1, const Color(0xFFF2C14E));
  }

  @override
  bool shouldRepaint(covariant _LeadedCornerPanesPainter oldDelegate) =>
      oldDelegate.backlight != backlight || oldDelegate.isHovered != isHovered;
}

class _MiniRoseWindowPainter extends CustomPainter {
  final double backlight;
  final List<Color> jewels;
  final Color gold;
  final Color leadCame;

  const _MiniRoseWindowPainter({
    required this.backlight,
    required this.jewels,
    required this.gold,
    required this.leadCame,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.shortestSide * 0.45;
    final fill = Paint()..style = PaintingStyle.fill;
    final alpha = 0.72 + backlight * 0.25;

    for (var i = 0; i < 6; i++) {
      final a0 = (i / 6) * math.pi * 2.0 - math.pi / 2;
      const sweep = math.pi * 2.0 / 6;
      fill.color = jewels[i % jewels.length].withValues(alpha: alpha);
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), a0, sweep, true, fill);
    }

    // Crisp lead cames dividing petals + central gold boss
    final came = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = leadCame;
    for (var i = 0; i < 6; i++) {
      final a = (i / 6) * math.pi * 2.0 - math.pi / 2;
      canvas.drawLine(c, c + Offset(math.cos(a) * r, math.sin(a) * r), came);
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = gold.withValues(alpha: 0.85),
    );
    canvas.drawCircle(c, r * 0.26, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _MiniRoseWindowPainter oldDelegate) =>
      oldDelegate.backlight != backlight;
}

class _LeadedMosaicDividerPainter extends CustomPainter {
  final bool isHovered;
  final List<Color> jewels;
  final Color leadCame;

  const _LeadedMosaicDividerPainter({
    required this.isHovered,
    required this.jewels,
    required this.leadCame,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final alpha = isHovered ? 0.82 : 0.48;
    const segW = 14.0;
    const gap = 1.6;
    final fill = Paint()..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0.5, size.width, 3.0), Paint()..color = leadCame);
    var idx = 0;
    for (var x = 0.0; x < size.width; x += segW) {
      final w = (segW - gap).clamp(0.0, size.width - x);
      if (w <= 0) break;
      fill.color = jewels[idx % jewels.length].withValues(alpha: alpha);
      canvas.drawRect(Rect.fromLTWH(x, 1.0, w, 2.0), fill);
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant _LeadedMosaicDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
