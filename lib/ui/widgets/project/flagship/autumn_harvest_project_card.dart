import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Autumn Harvest flagship card — Sunlit Linen Orchard & Spiced Maple Tile.
/// Features: warm cream-linen plate, delicate botanical corner leaf-vein
/// filigree & honey-amber glow on hover, custom-painted swaying maple-leaf
/// header emblem, unobscured maple-bezel thumbnail, autumn-vine hairline
/// divider, and WCAG AAA harvest chips.
class AutumnHarvestProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const AutumnHarvestProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _linenTop = Color(0xFFFFFDF8);
  static const _linenBottom = Color(0xFFF7ECDC);
  static const _mapleRust = Color(0xFFA63B12);
  static const _honeyAmber = Color(0xFFD98A1C);
  static const _espresso = Color(0xFF362018);
  static const _chestnut = Color(0xFF614336);
  static const _rimRest = Color(0xFFDECAB0);

  // WCAG AAA Harvest chip & sync pill tokens on warm light linen
  static const syncPillBg = Color(0xFFFBEBD2);
  static const syncPillInk = Color(0xFF7A4306);
  static const chipMapleBg = Color(0xFFFCEAE2);
  static const chipMapleInk = Color(0xFF8C2F0C);
  static const chipOatBg = Color(0xFFF2E7D8);
  static const chipOatInk = Color(0xFF4A3126);
  static const chipSageBg = Color(0xFFE7EFE3);
  static const chipSageInk = Color(0xFF2E5225);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final leafController = useAnimationController(
      duration: const Duration(milliseconds: 1800),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        leafController.repeat(reverse: true);
      } else {
        leafController.stop();
        leafController.value = 0.0;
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
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_linenTop, _linenBottom],
          ),
          border: Border.all(
            color: isHovered ? _mapleRust : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _mapleRust.withValues(
                alpha: isPressed
                    ? 0.05
                    : isHovered
                        ? 0.18
                        : 0.07,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 14
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _honeyAmber.withValues(alpha: 0.14),
                blurRadius: 10,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.8),
          child: Stack(
            children: [
              // Warm orchard sun corner tint & subtle botanical leaf vein
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _AutumnCornerFiligreePainter(
                      isHovered: isHovered,
                      mapleRust: _mapleRust,
                      honeyAmber: _honeyAmber,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.8),
                  splashColor: _mapleRust.withValues(alpha: 0.12),
                  highlightColor: _honeyAmber.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Orchard Header ──────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: leafController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MapleLeafEmblemPainter(
                                    sway: leafController.value,
                                    isHovered: isHovered,
                                    mapleRust: _mapleRust,
                                    honeyAmber: _honeyAmber,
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
                                  color: _espresso,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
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
                                    color: _honeyAmber.withValues(alpha: 0.55),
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
                              iconColor: _chestnut,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Maple-Bezel Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _honeyAmber.withValues(alpha: 0.80)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Botanical Autumn-Vine Hairline Divider ──────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _AutumnVineDividerPainter(
                              isHovered: isHovered,
                              mapleRust: _mapleRust,
                              honeyAmber: _honeyAmber,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Harvest Metadata Chips ──────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _AutumnChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipMapleBg,
                              foreground: chipMapleInk,
                              borderColor: _mapleRust.withValues(alpha: 0.32),
                            ),
                            _AutumnChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipOatBg,
                              foreground: chipOatInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _AutumnChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipSageBg,
                                foreground: chipSageInk,
                                borderColor: chipSageInk.withValues(alpha: 0.28),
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

class _AutumnChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _AutumnChip({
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
        borderRadius: BorderRadius.circular(7),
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

class _AutumnCornerFiligreePainter extends CustomPainter {
  final bool isHovered;
  final Color mapleRust;
  final Color honeyAmber;

  const _AutumnCornerFiligreePainter({
    required this.isHovered,
    required this.mapleRust,
    required this.honeyAmber,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Warm sunlit honey aura top-left & spiced maple tint bottom-right
    final tlSun = Paint()
      ..shader = RadialGradient(
        colors: [
          honeyAmber.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 58));
    canvas.drawCircle(Offset.zero, 58, tlSun);

    final brMaple = Paint()
      ..shader = RadialGradient(
        colors: [
          mapleRust.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brMaple);

    // Subtle botanical leaf vein accent in top-right outer corner
    final vein = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round
      ..color = mapleRust.withValues(alpha: isHovered ? 0.34 : 0.15);
    canvas.drawLine(Offset(size.width - 14, 5), Offset(size.width - 5, 14), vein);
    canvas.drawLine(Offset(size.width - 9, 10), Offset(size.width - 5, 7), vein);
  }

  @override
  bool shouldRepaint(covariant _AutumnCornerFiligreePainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _MapleLeafEmblemPainter extends CustomPainter {
  final double sway;
  final bool isHovered;
  final Color mapleRust;
  final Color honeyAmber;

  const _MapleLeafEmblemPainter({
    required this.sway,
    required this.isHovered,
    required this.mapleRust,
    required this.honeyAmber,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final tilt = isHovered ? math.sin(sway * math.pi) * 0.18 : 0.0;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(tilt);

    // Stylized 5-point maple silhouette
    final leaf = Path()
      ..moveTo(0, -6.2)
      ..lineTo(2.0, -2.5)
      ..lineTo(5.6, -2.8)
      ..lineTo(3.4, 0.4)
      ..lineTo(4.8, 3.2)
      ..lineTo(1.2, 2.6)
      ..lineTo(0, 4.4)
      ..lineTo(-1.2, 2.6)
      ..lineTo(-4.8, 3.2)
      ..lineTo(-3.4, 0.4)
      ..lineTo(-5.6, -2.8)
      ..lineTo(-2.0, -2.5)
      ..close();

    canvas.drawPath(
      leaf,
      Paint()
        ..color = (isHovered ? mapleRust : honeyAmber).withValues(alpha: 0.90),
    );

    // Delicate stem & center vein
    final vein = Paint()
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..color = isHovered ? honeyAmber : mapleRust;
    canvas.drawLine(const Offset(0, -3.5), const Offset(0, 6.2), vein);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MapleLeafEmblemPainter oldDelegate) =>
      oldDelegate.sway != sway || oldDelegate.isHovered != isHovered;
}

class _AutumnVineDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color mapleRust;
  final Color honeyAmber;

  const _AutumnVineDividerPainter({
    required this.isHovered,
    required this.mapleRust,
    required this.honeyAmber,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.72 : 0.40;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          mapleRust.withValues(alpha: alpha),
          honeyAmber.withValues(alpha: alpha),
          mapleRust.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Tiny centered golden leaf bud
    final bud = Path()
      ..moveTo(cx, cy - 2.8)
      ..quadraticBezierTo(cx + 4.2, cy, cx, cy + 2.8)
      ..quadraticBezierTo(cx - 4.2, cy, cx, cy - 2.8)
      ..close();
    canvas.drawPath(
      bud,
      Paint()..color = (isHovered ? mapleRust : honeyAmber).withValues(alpha: isHovered ? 0.90 : 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant _AutumnVineDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
