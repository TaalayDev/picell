import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Rose Quartz Garden flagship card — Polished Rose-Quartz Porcelain Plate.
/// Features: blush-alabaster quartz plate, rose/sage pastel corner wash &
/// faceted crystal outline filigree, custom-painted 16×16 faceted rose-quartz
/// crystal & eucalyptus-leaf header emblem, compact mobile-safe `✦ SYNC` pill,
/// unobscured quartz-bezel thumbnail, crystal-diamond hairline divider, and
/// WCAG AAA botanical-mineral chips.
class RoseQuartzGardenProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const RoseQuartzGardenProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _porcelainTop = Color(0xFFFFFEFE);
  static const _porcelainBottom = Color(0xFFF9EDF0);
  static const _damaskRose = Color(0xFF9E2D56);
  static const _eucalyptusSage = Color(0xFF1F6B56);
  static const _roseQuartz = Color(0xFFE58AA6);
  static const _rosewood = Color(0xFF361C26);
  static const _dustyTaupe = Color(0xFF6B4251);
  static const _rimRest = Color(0xFFE4C2CD);

  // WCAG AAA Rose Quartz Garden chip & sync pill tokens on quartz porcelain
  static const syncPillBg = Color(0xFFFCE6ED);
  static const syncPillInk = Color(0xFF751A3B);
  static const chipRoseBg = Color(0xFFFBE8EE);
  static const chipRoseInk = Color(0xFF751A3B);
  static const chipQuartzBg = Color(0xFFF5E9ED);
  static const chipQuartzInk = Color(0xFF482433);
  static const chipSageBg = Color(0xFFE0F3EC);
  static const chipSageInk = Color(0xFF144D3D);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final prismController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        prismController.repeat(reverse: true);
      } else {
        prismController.stop();
        prismController.value = 0.0;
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
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_porcelainTop, _porcelainBottom],
          ),
          border: Border.all(
            color: isHovered ? _damaskRose : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _damaskRose.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _roseQuartz.withValues(alpha: 0.20),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.85),
          child: Stack(
            children: [
              // Rose/sage pastel corner wash & delicate faceted quartz filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _QuartzCornerPainter(
                      isHovered: isHovered,
                      roseQuartz: _roseQuartz,
                      eucalyptusSage: _eucalyptusSage,
                      damaskRose: _damaskRose,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.85),
                  splashColor: _damaskRose.withValues(alpha: 0.12),
                  highlightColor: _roseQuartz.withValues(alpha: 0.10),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Conservatory Header ─────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: prismController,
                                builder: (_, __) => CustomPaint(
                                  painter: _QuartzCrystalEmblemPainter(
                                    pulse: prismController.value,
                                    isHovered: isHovered,
                                    damaskRose: _damaskRose,
                                    roseQuartz: _roseQuartz,
                                    eucalyptusSage: _eucalyptusSage,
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
                                  color: _rosewood,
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
                                    color: _damaskRose.withValues(alpha: 0.36),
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
                              iconColor: _dustyTaupe,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Quartz-Bezel Thumbnail ───────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _eucalyptusSage.withValues(alpha: 0.56)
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

                        // ── Botanical-Crystal Hairline Divider ──────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _QuartzDividerPainter(
                              isHovered: isHovered,
                              damaskRose: _damaskRose,
                              roseQuartz: _roseQuartz,
                              eucalyptusSage: _eucalyptusSage,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Botanical-Mineral Metadata Chips ────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _QuartzChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipRoseBg,
                              foreground: chipRoseInk,
                              borderColor: _damaskRose.withValues(alpha: 0.30),
                            ),
                            _QuartzChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipQuartzBg,
                              foreground: chipQuartzInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _QuartzChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipSageBg,
                                foreground: chipSageInk,
                                borderColor: _eucalyptusSage.withValues(alpha: 0.28),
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

class _QuartzChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _QuartzChip({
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

class _QuartzCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color roseQuartz;
  final Color eucalyptusSage;
  final Color damaskRose;

  const _QuartzCornerPainter({
    required this.isHovered,
    required this.roseQuartz,
    required this.eucalyptusSage,
    required this.damaskRose,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          roseQuartz.withValues(alpha: isHovered ? 0.18 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          eucalyptusSage.withValues(alpha: isHovered ? 0.10 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Subtle faceted crystal lines tucked into top-right outer corner
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = damaskRose.withValues(alpha: isHovered ? 0.42 : 0.18);
    final facet = Path()
      ..moveTo(size.width - 17, 0)
      ..lineTo(size.width - 7, 8)
      ..lineTo(size.width, 16);
    canvas.drawPath(facet, facetPaint);
    canvas.drawLine(Offset(size.width - 7, 8), Offset(size.width, 3), facetPaint);
  }

  @override
  bool shouldRepaint(covariant _QuartzCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _QuartzCrystalEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color damaskRose;
  final Color roseQuartz;
  final Color eucalyptusSage;

  const _QuartzCrystalEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.damaskRose,
    required this.roseQuartz,
    required this.eucalyptusSage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;

    // Tiny eucalyptus sage leaf sprig behind right base
    final leaf = Path()
      ..moveTo(cx + 1.4, cy + 4.4)
      ..quadraticBezierTo(cx + 6.4, cy + 2.4, cx + 6.4, cy - 1.2)
      ..quadraticBezierTo(cx + 2.4, cy + 0.4, cx + 1.4, cy + 4.4)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()..color = eucalyptusSage.withValues(alpha: isHovered ? 0.88 : 0.65),
    );

    // Main faceted rose-quartz hexagonal crystal spire
    final spire = Path()
      ..moveTo(cx - 0.5, 1.4)
      ..lineTo(cx + 3.0, 5.2)
      ..lineTo(cx + 2.5, size.height - 1.8)
      ..lineTo(cx - 3.5, size.height - 1.8)
      ..lineTo(cx - 4.0, 5.2)
      ..close();
    canvas.drawPath(
      spire,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isHovered ? damaskRose : roseQuartz,
            damaskRose,
          ],
        ).createShader(Offset.zero & size),
    );

    // Luminous specular facet ridge
    canvas.drawLine(
      Offset(cx - 0.5, 2.2),
      Offset(cx - 0.5, size.height - 2.6),
      Paint()
        ..strokeWidth = 0.85
        ..color = Colors.white.withValues(alpha: isHovered ? (0.72 + pulse * 0.24) : 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant _QuartzCrystalEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _QuartzDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color damaskRose;
  final Color roseQuartz;
  final Color eucalyptusSage;

  const _QuartzDividerPainter({
    required this.isHovered,
    required this.damaskRose,
    required this.roseQuartz,
    required this.eucalyptusSage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.76 : 0.42;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          damaskRose.withValues(alpha: alpha),
          roseQuartz.withValues(alpha: alpha),
          eucalyptusSage.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered faceted quartz diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.9)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.9)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? eucalyptusSage : damaskRose).withValues(alpha: isHovered ? 0.92 : 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant _QuartzDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
