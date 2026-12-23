import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Emerald Forest flagship card — Sunlit Emerald-Dew Glade Plate.
/// Features: crisp jade-dew plate, emerald-gold sunlit corner wash & fern-vein
/// filigree, custom-painted 16×16 faceted emerald leaf & sun-dew header emblem,
/// compact mobile-safe `✦ SYNC` pill, unobscured glade-bezel thumbnail,
/// leaf-diamond hairline divider, and WCAG AAA botanical metadata chips.
class EmeraldForestProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const EmeraldForestProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _gladeTop = Color(0xFFFFFFFF);
  static const _gladeBottom = Color(0xFFEBF6EF);
  static const _jewelEmerald = Color(0xFF0A6E43);
  static const _sunOchre = Color(0xFF8C5806);
  static const _jadeMint = Color(0xFF28B878);
  static const _sunGold = Color(0xFFE5B44C);
  static const _canopyPine = Color(0xFF0C2E1E);
  static const _mossSlate = Color(0xFF2B5943);
  static const _rimRest = Color(0xFFB5DAC4);

  // WCAG AAA Emerald Forest chip & sync pill tokens on sunlit jade-dew
  static const syncPillBg = Color(0xFFD8F3E5);
  static const syncPillInk = Color(0xFF065231);
  static const chipEmeraldBg = Color(0xFFDCF4E7);
  static const chipEmeraldInk = Color(0xFF065231);
  static const chipMossBg = Color(0xFFE6F2EB);
  static const chipMossInk = Color(0xFF144029);
  static const chipOchreBg = Color(0xFFFBF0D9);
  static const chipOchreInk = Color(0xFF6E4304);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dewController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        dewController.repeat(reverse: true);
      } else {
        dewController.stop();
        dewController.value = 0.0;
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
            colors: [_gladeTop, _gladeBottom],
          ),
          border: Border.all(
            color: isHovered ? _jewelEmerald : _rimRest,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _jewelEmerald.withValues(
                alpha: isPressed ? 0.05 : (isHovered ? 0.16 : 0.06),
              ),
              blurRadius: isPressed ? 4 : (isHovered ? 15 : 6),
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _jadeMint.withValues(alpha: 0.16),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.85),
          child: Stack(
            children: [
              // Emerald-sunlight corner wash & subtle fern-vein filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _GladeCornerPainter(
                      isHovered: isHovered,
                      jadeMint: _jadeMint,
                      sunGold: _sunGold,
                      jewelEmerald: _jewelEmerald,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.85),
                  splashColor: _jewelEmerald.withValues(alpha: 0.12),
                  highlightColor: _jadeMint.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Glade Header ────────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: dewController,
                                builder: (_, __) => CustomPaint(
                                  painter: _EmeraldLeafEmblemPainter(
                                    pulse: dewController.value,
                                    isHovered: isHovered,
                                    jewelEmerald: _jewelEmerald,
                                    jadeMint: _jadeMint,
                                    sunGold: _sunGold,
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
                                  color: _canopyPine,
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
                                    color: _jewelEmerald.withValues(alpha: 0.36),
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
                              iconColor: _mossSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Glade-Bezel Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _sunOchre.withValues(alpha: 0.56)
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

                        // ── Emerald-Leaf Hairline Divider ───────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _EmeraldDividerPainter(
                              isHovered: isHovered,
                              jewelEmerald: _jewelEmerald,
                              jadeMint: _jadeMint,
                              sunOchre: _sunOchre,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Botanical Metadata Chips ────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _EmeraldChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipEmeraldBg,
                              foreground: chipEmeraldInk,
                              borderColor: _jewelEmerald.withValues(alpha: 0.30),
                            ),
                            _EmeraldChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipMossBg,
                              foreground: chipMossInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _EmeraldChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipOchreBg,
                                foreground: chipOchreInk,
                                borderColor: _sunOchre.withValues(alpha: 0.28),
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

class _EmeraldChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _EmeraldChip({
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

class _GladeCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color jadeMint;
  final Color sunGold;
  final Color jewelEmerald;

  const _GladeCornerPainter({
    required this.isHovered,
    required this.jadeMint,
    required this.sunGold,
    required this.jewelEmerald,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          jadeMint.withValues(alpha: isHovered ? 0.16 : 0.07),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 66));
    canvas.drawCircle(Offset.zero, 66, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          sunGold.withValues(alpha: isHovered ? 0.14 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Subtle botanical fern-vein curve in top-right outer corner
    final veinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = jewelEmerald.withValues(alpha: isHovered ? 0.42 : 0.18);
    final stem = Path()
      ..moveTo(size.width, 15)
      ..quadraticBezierTo(size.width - 7, 7, size.width - 15, 0);
    canvas.drawPath(stem, veinPaint);
    canvas.drawLine(Offset(size.width - 6, 8), Offset(size.width - 1, 5), veinPaint);
    canvas.drawLine(Offset(size.width - 10, 4), Offset(size.width - 6, 0), veinPaint);
  }

  @override
  bool shouldRepaint(covariant _GladeCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _EmeraldLeafEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color jewelEmerald;
  final Color jadeMint;
  final Color sunGold;

  const _EmeraldLeafEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.jewelEmerald,
    required this.jadeMint,
    required this.sunGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final leaf = Path()
      ..moveTo(size.width - 2.0, 2.0)
      ..quadraticBezierTo(3.0, 2.2, 2.6, size.height - 2.6)
      ..quadraticBezierTo(size.width - 2.2, size.height - 3.0, size.width - 2.0, 2.0)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            isHovered ? jadeMint : jewelEmerald,
            jewelEmerald,
          ],
        ).createShader(Offset.zero & size),
    );

    // Center leaf midrib vein
    canvas.drawLine(
      Offset(3.2, size.height - 3.2),
      Offset(size.width - 3.6, 3.6),
      Paint()
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.72),
    );

    // Glistening golden sun-dew droplet on leaf tip
    canvas.drawCircle(
      Offset(size.width - 4.2, 4.4),
      1.35 + (isHovered ? pulse * 0.45 : 0.0),
      Paint()..color = isHovered ? sunGold : const Color(0xFFFFF5D0),
    );
  }

  @override
  bool shouldRepaint(covariant _EmeraldLeafEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _EmeraldDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color jewelEmerald;
  final Color jadeMint;
  final Color sunOchre;

  const _EmeraldDividerPainter({
    required this.isHovered,
    required this.jewelEmerald,
    required this.jadeMint,
    required this.sunOchre,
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
          jewelEmerald.withValues(alpha: alpha),
          jadeMint.withValues(alpha: alpha),
          sunOchre.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered emerald leaf diamond
    final diamond = Path()
      ..moveTo(cx, cy - 2.9)
      ..lineTo(cx + 3.2, cy)
      ..lineTo(cx, cy + 2.9)
      ..lineTo(cx - 3.2, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? sunOchre : jewelEmerald).withValues(alpha: isHovered ? 0.92 : 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant _EmeraldDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
