import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Forest flagship card.
/// Features: sunlit parchment-sage paper surface, illustrated herbarium corner
/// vines & golden bud flourishes, botanical leaf crest, linen-matted thumbnail,
/// leaf-diamond divider, hover lift & ink-wash ripple, and WCAG AA+ chips.
class ForestProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ForestProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _surfaceTop = Color(0xFFFAFDF8);
  static const _surfaceBottom = Color(0xFFF1F7ED);
  static const _matWell = Color(0xFFEAF2E4);
  static const _border = Color(0xFFCBDCC6);
  static const _pine = Color(0xFF246A35);
  static const _amber = Color(0xFFC99728);
  static const _ink = Color(0xFF1E3725);
  static const _inkMuted = Color(0xFF425C46);

  // WCAG AA+ botanical chip & sync pill tokens (>= 6.5:1)
  static const syncPillBg = Color(0xFF246A35);
  static const syncPillInk = Colors.white;
  static const chipPineBg = Color(0xFFE3F0E5);
  static const chipPineInk = Color(0xFF1D562B);
  static const chipMossBg = Color(0xFFEDF3E8);
  static const chipMossInk = Color(0xFF3E5742);
  static const chipAmberBg = Color(0xFFFBF1DA);
  static const chipAmberInk = Color(0xFF7D4B08);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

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
            colors: [_surfaceTop, _surfaceBottom],
          ),
          border: Border.all(
            color: isHovered ? _pine : _border,
            width: isHovered ? 1.25 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _ink.withValues(
                alpha: isPressed
                    ? 0.05
                    : isHovered
                        ? 0.14
                        : 0.06,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 14
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 5 : 2)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              // Delicate illustrated herbarium corner vine & bud flourishes
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _HerbariumFlourishPainter(
                      leafColor: isHovered
                          ? _pine.withValues(alpha: 0.18)
                          : _pine.withValues(alpha: 0.10),
                      budColor: isHovered
                          ? _amber.withValues(alpha: 0.45)
                          : _amber.withValues(alpha: 0.24),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  splashColor: _pine.withValues(alpha: 0.12),
                  highlightColor: _pine.withValues(alpha: 0.05),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Botanical Header ────────────────────────────────
                        Row(
                          children: [
                            AnimatedContainer(
                              duration: animDuration,
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: isHovered ? _pine : chipPineBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _pine.withValues(alpha: 0.32),
                                  width: 0.9,
                                ),
                              ),
                              child: Icon(
                                MaterialCommunityIcons.leaf,
                                size: 11.5,
                                color: isHovered ? Colors.white : _pine,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.5,
                                    {ScreenSize.md: 14.0, ScreenSize.lg: 15.0},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced)
                              Container(
                                margin: const EdgeInsets.only(left: 6, right: 2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: syncPillBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Feather.cloud, size: 10, color: syncPillInk),
                                    SizedBox(width: 3),
                                    Text(
                                      'SYNC',
                                      style: TextStyle(
                                        color: syncPillInk,
                                        fontSize: 8.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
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

                        // ── Linen-Matted Thumbnail ──────────────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: _matWell,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _pine.withValues(alpha: 0.45)
                                  : _border,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2.5),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(7),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Illustrated Botanical Hairline Divider ──────────
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 8,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _BotanicalDividerPainter(
                              lineColor: _border,
                              accentColor: isHovered ? _pine : _inkMuted.withValues(alpha: 0.55),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Differentiated Botanical Chips ──────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _ForestChip(
                              label: '${project.width}×${project.height}',
                              background: chipPineBg,
                              foreground: chipPineInk,
                              borderColor: _pine.withValues(alpha: 0.26),
                            ),
                            _ForestChip(
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipMossBg,
                              foreground: chipMossInk,
                              borderColor: _border,
                            ),
                            if (project.frames.length > 1)
                              _ForestChip(
                                label: '${project.frames.length}F',
                                background: chipAmberBg,
                                foreground: chipAmberInk,
                                borderColor: chipAmberInk.withValues(alpha: 0.30),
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
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return Strings.of(context).justNow;
  }
}

class _ForestChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _ForestChip({
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 0.85),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Illustrated herbarium corner flourishes: a curved leafy vine with a curled
/// tendril & tiny golden flower bud in bottom-right, plus a subtle pine-bud
/// sprig tucked cleanly in top-left.
class _HerbariumFlourishPainter extends CustomPainter {
  final Color leafColor;
  final Color budColor;

  const _HerbariumFlourishPainter({
    required this.leafColor,
    required this.budColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;
    final budPaint = Paint()
      ..color = budColor
      ..style = PaintingStyle.fill;

    void drawLeaf(Offset pos, double angle, double len) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle);
      final p = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(len * 0.5, -len * 0.44, len, 0)
        ..quadraticBezierTo(len * 0.5, len * 0.44, 0, 0)
        ..close();
      canvas.drawPath(p, leafPaint);
      canvas.restore();
    }

    // Bottom-right curved herbarium vine + tendril + golden bud
    final brStart = Offset(size.width - 2, size.height - 2);
    final brCtrl = Offset(size.width - 14, size.height - 20);
    final brTip = Offset(size.width - 36, size.height - 26);

    final vine = Path()
      ..moveTo(brStart.dx, brStart.dy)
      ..quadraticBezierTo(brCtrl.dx, brCtrl.dy, brTip.dx, brTip.dy);
    canvas.drawPath(vine, stemPaint);

    // Delicate curled tendril off the vine
    final tendril = Path()
      ..moveTo(size.width - 18, size.height - 17)
      ..quadraticBezierTo(size.width - 22, size.height - 6, size.width - 14, size.height - 8);
    canvas.drawPath(tendril, stemPaint);

    drawLeaf(Offset(size.width - 10, size.height - 10), -2.25, 10.0);
    drawLeaf(Offset(size.width - 18, size.height - 17), -1.25, 9.0);
    drawLeaf(Offset(size.width - 26, size.height - 22), -2.45, 8.5);
    drawLeaf(brTip, -2.85, 7.5);
    canvas.drawCircle(Offset(size.width - 24, size.height - 13), 2.4, budPaint);

    // Subtle top-left twin leaf bud flourish
    final tlStem = Path()
      ..moveTo(2, 2)
      ..quadraticBezierTo(9, 7, 16, 4);
    canvas.drawPath(tlStem, stemPaint);
    drawLeaf(const Offset(6, 5), 0.75, 7.0);
    drawLeaf(const Offset(11, 5), -0.35, 6.5);
  }

  @override
  bool shouldRepaint(covariant _HerbariumFlourishPainter oldDelegate) =>
      oldDelegate.leafColor != leafColor || oldDelegate.budColor != budColor;
}

/// Botanical hairline divider with a delicate twin-leaf centerpiece motif.
class _BotanicalDividerPainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;

  const _BotanicalDividerPainter({
    required this.lineColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    final cx = size.width * 0.5;
    const gap = 11.0;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.9;
    final leftEnd = (cx - gap).clamp(0.0, size.width);
    final rightStart = (cx + gap).clamp(0.0, size.width);

    canvas.drawLine(Offset(0, cy), Offset(leftEnd, cy), linePaint);
    canvas.drawLine(Offset(rightStart, cy), Offset(size.width, cy), linePaint);

    // Tiny twin-leaf centerpiece
    final leafPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    final leftLeaf = Path()
      ..moveTo(cx - 1.2, cy)
      ..quadraticBezierTo(cx - 4.5, cy - 3.2, cx - 7.5, cy - 0.5)
      ..quadraticBezierTo(cx - 4.2, cy + 2.4, cx - 1.2, cy)
      ..close();
    final rightLeaf = Path()
      ..moveTo(cx + 1.2, cy)
      ..quadraticBezierTo(cx + 4.5, cy - 3.2, cx + 7.5, cy - 0.5)
      ..quadraticBezierTo(cx + 4.2, cy + 2.4, cx + 1.2, cy)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);
    canvas.drawPath(rightLeaf, leafPaint);
    canvas.drawCircle(Offset(cx, cy), 1.2, leafPaint);
  }

  @override
  bool shouldRepaint(covariant _BotanicalDividerPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.accentColor != accentColor;
}
