import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Gothic flagship card — Moonlit Cathedral Obsidian Slate & Rose Window Tile.
/// Features: carved obsidian plate, pointed-arch corner filigree, candlelight
/// gold & velvet crimson hover glow, custom-painted Gothic rose-window header
/// emblem, unobscured lancet-bezel thumbnail, heraldic quatrefoil divider,
/// and WCAG AA/AAA cathedral chips.
class GothicProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const GothicProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _obsidianTop = Color(0xFF191622);
  static const _obsidianBottom = Color(0xFF110F18);
  static const _crimson = Color(0xFFE8687B);
  static const _gold = Color(0xFFE0C263);
  static const _parchment = Color(0xFFEDE8DF);
  static const _silverStone = Color(0xFFBEB7AE);
  static const _rimRest = Color(0xFF352F42);

  // WCAG AA/AAA Gothic chip & sync pill tokens
  static const syncPillBg = Color(0xFF2E2511);
  static const syncPillInk = Color(0xFFF4DC8B);
  static const chipCrimsonBg = Color(0xFF33161E);
  static const chipCrimsonInk = Color(0xFFF6A2AE);
  static const chipStoneBg = Color(0xFF211E2B);
  static const chipStoneInk = Color(0xFFDBD5CC);
  static const chipGoldBg = Color(0xFF2E2511);
  static const chipGoldInk = Color(0xFFF4DC8B);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final roseController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        roseController.repeat(reverse: true);
      } else {
        roseController.stop();
        roseController.value = 0.0;
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 220);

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
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_obsidianTop, _obsidianBottom],
          ),
          border: Border.all(
            color: isHovered ? _gold : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _crimson.withValues(
                alpha: isPressed
                    ? 0.08
                    : isHovered
                        ? 0.26
                        : 0.09,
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
                color: _gold.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.75),
          child: Stack(
            children: [
              // Pointed-arch corner filigree & warm candlelight aura
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GothicArchFiligreePainter(
                      isHovered: isHovered,
                      crimson: _crimson,
                      gold: _gold,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6.75),
                  splashColor: _crimson.withValues(alpha: 0.18),
                  highlightColor: _gold.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Cathedral Header ────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: roseController,
                                builder: (_, __) => CustomPaint(
                                  painter: _GothicRoseWindowEmblemPainter(
                                    pulse: roseController.value,
                                    isHovered: isHovered,
                                    crimson: _crimson,
                                    gold: _gold,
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
                                  color: _parchment,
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
                                    color: _gold.withValues(alpha: 0.60),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '❖ SYNC',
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
                              iconColor: _silverStone,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Lancet-Bezel Thumbnail ───────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isHovered
                                  ? _crimson.withValues(alpha: 0.78)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Heraldic Lancet-Diamond Hairline Divider ────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _GothicHeraldicDividerPainter(
                              isHovered: isHovered,
                              crimson: _crimson,
                              gold: _gold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Cathedral Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GothicChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCrimsonBg,
                              foreground: chipCrimsonInk,
                              borderColor: _crimson.withValues(alpha: 0.48),
                            ),
                            _GothicChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipStoneBg,
                              foreground: chipStoneInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _GothicChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipGoldBg,
                                foreground: chipGoldInk,
                                borderColor: _gold.withValues(alpha: 0.52),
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

class _GothicChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _GothicChip({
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
        borderRadius: BorderRadius.circular(5),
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

class _GothicArchFiligreePainter extends CustomPainter {
  final bool isHovered;
  final Color crimson;
  final Color gold;

  const _GothicArchFiligreePainter({
    required this.isHovered,
    required this.crimson,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle candlelight top-left & velvet crimson bottom-right aura
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          gold.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 56));
    canvas.drawCircle(Offset.zero, 56, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          crimson.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 58));
    canvas.drawCircle(Offset(size.width, size.height), 58, brGlow);

    // Delicate carved Gothic corner brackets (top-right & bottom-left)
    final filigree = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..color = gold.withValues(alpha: isHovered ? 0.42 : 0.18);

    final tr = Path()
      ..moveTo(size.width - 14, 4)
      ..quadraticBezierTo(size.width - 4, 4, size.width - 4, 14);
    canvas.drawPath(tr, filigree);

    final bl = Path()
      ..moveTo(4, size.height - 14)
      ..quadraticBezierTo(4, size.height - 4, 14, size.height - 4);
    canvas.drawPath(bl, filigree);
  }

  @override
  bool shouldRepaint(covariant _GothicArchFiligreePainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _GothicRoseWindowEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color crimson;
  final Color gold;

  const _GothicRoseWindowEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.crimson,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    final r = size.shortestSide * 0.44;
    final glowBoost = isHovered ? (0.72 + 0.28 * pulse) : 0.45;

    // Alternating crimson & gold stained petals
    final petalPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final a = i * (math.pi * 2.0 / 6);
      final pCenter = c + Offset(math.cos(a) * r * 0.46, math.sin(a) * r * 0.46);
      petalPaint.color = (i.isEven ? crimson : gold).withValues(alpha: glowBoost);
      canvas.drawCircle(pCenter, r * 0.28, petalPaint);
    }

    // Outer stone tracery ring & spokes
    final tracery = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = isHovered ? gold : gold.withValues(alpha: 0.78);
    canvas.drawCircle(c, r, tracery);
    canvas.drawCircle(c, r * 0.28, Paint()..color = isHovered ? gold : crimson);
  }

  @override
  bool shouldRepaint(covariant _GothicRoseWindowEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _GothicHeraldicDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color crimson;
  final Color gold;

  const _GothicHeraldicDividerPainter({
    required this.isHovered,
    required this.crimson,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.80 : 0.44;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          crimson.withValues(alpha: alpha),
          gold.withValues(alpha: alpha),
          crimson.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Heraldic lancet diamond center
    final diamond = Path()
      ..moveTo(cx, cy - 3.0)
      ..lineTo(cx + 4.0, cy)
      ..lineTo(cx, cy + 3.0)
      ..lineTo(cx - 4.0, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? gold : crimson).withValues(alpha: isHovered ? 0.92 : 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _GothicHeraldicDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
