import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Volcanic flagship card — Forged Basalt & Molten Magma Tile.
/// Features: cooled obsidian-charcoal stone plate, glowing corner magma-fissure
/// veins & forged-gold hover glow, custom-painted caldera-flame header emblem,
/// unobscured magma-bezel thumbnail, glowing fissure divider, and WCAG AAA
/// volcanic chips.
class VolcanicProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const VolcanicProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _basaltTop = Color(0xFF221510);
  static const _basaltBottom = Color(0xFF140C09);
  static const _magmaCoral = Color(0xFFFF6A3D);
  static const _forgeGold = Color(0xFFF7C948);
  static const _ashIvory = Color(0xFFFFF3E2);
  static const _pumiceTan = Color(0xFFD4B8A5);
  static const _rimRest = Color(0xFF462C22);

  // WCAG AAA Volcanic chip & sync pill tokens
  static const syncPillBg = Color(0xFF33240B);
  static const syncPillInk = Color(0xFFFBE082);
  static const chipMagmaBg = Color(0xFF38170E);
  static const chipMagmaInk = Color(0xFFFFAB8F);
  static const chipBasaltBg = Color(0xFF291B16);
  static const chipBasaltInk = Color(0xFFE8D5C8);
  static const chipEmberBg = Color(0xFF33240B);
  static const chipEmberInk = Color(0xFFFBE082);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final flameController = useAnimationController(
      duration: const Duration(milliseconds: 1900),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        flameController.repeat(reverse: true);
      } else {
        flameController.stop();
        flameController.value = 0.0;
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
            colors: [_basaltTop, _basaltBottom],
          ),
          border: Border.all(
            color: isHovered ? _magmaCoral : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _magmaCoral.withValues(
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
                color: _forgeGold.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.75),
          child: Stack(
            children: [
              // Glowing corner magma-fissure veins & warm forged aura
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _MagmaCornerVeinsPainter(
                      isHovered: isHovered,
                      magmaCoral: _magmaCoral,
                      forgeGold: _forgeGold,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.75),
                  splashColor: _magmaCoral.withValues(alpha: 0.16),
                  highlightColor: _forgeGold.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Caldera Header ──────────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: flameController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CalderaFlameEmblemPainter(
                                    pulse: flameController.value,
                                    isHovered: isHovered,
                                    magmaCoral: _magmaCoral,
                                    forgeGold: _forgeGold,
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
                                  color: _ashIvory,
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
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: _forgeGold.withValues(alpha: 0.60),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '▲ SYNC',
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
                              iconColor: _pumiceTan,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Magma-Bezel Thumbnail ────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: isHovered
                                  ? _forgeGold.withValues(alpha: 0.78)
                                  : _rimRest,
                              width: 1.0,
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

                        // ── Magma-Fissure Hairline Divider ──────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _MagmaFissureDividerPainter(
                              isHovered: isHovered,
                              magmaCoral: _magmaCoral,
                              forgeGold: _forgeGold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Volcanic Metadata Chips ─────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _VolcanicChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipMagmaBg,
                              foreground: chipMagmaInk,
                              borderColor: _magmaCoral.withValues(alpha: 0.48),
                            ),
                            _VolcanicChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipBasaltBg,
                              foreground: chipBasaltInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _VolcanicChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipEmberBg,
                                foreground: chipEmberInk,
                                borderColor: _forgeGold.withValues(alpha: 0.50),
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

class _VolcanicChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _VolcanicChip({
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

class _MagmaCornerVeinsPainter extends CustomPainter {
  final bool isHovered;
  final Color magmaCoral;
  final Color forgeGold;

  const _MagmaCornerVeinsPainter({
    required this.isHovered,
    required this.magmaCoral,
    required this.forgeGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final blMagma = Paint()
      ..shader = RadialGradient(
        colors: [
          magmaCoral.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 58));
    canvas.drawCircle(Offset(0, size.height), 58, blMagma);

    final trGold = Paint()
      ..shader = RadialGradient(
        colors: [
          forgeGold.withValues(alpha: isHovered ? 0.12 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 52));
    canvas.drawCircle(Offset(size.width, 0), 52, trGold);

    // Subtle volcanic fissure crack line in top-right outer corner
    final crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = magmaCoral.withValues(alpha: isHovered ? 0.52 : 0.22);
    final path = Path()
      ..moveTo(size.width - 14, 3)
      ..lineTo(size.width - 9, 8)
      ..lineTo(size.width - 10, 12)
      ..lineTo(size.width - 5, 16);
    canvas.drawPath(path, crack);
  }

  @override
  bool shouldRepaint(covariant _MagmaCornerVeinsPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _CalderaFlameEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color magmaCoral;
  final Color forgeGold;

  const _CalderaFlameEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.magmaCoral,
    required this.forgeGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final glowBoost = isHovered ? (0.76 + 0.24 * pulse) : 0.85;

    // Stylized volcanic cone base
    final cone = Path()
      ..moveTo(cx - 6.2, cy + 5.8)
      ..lineTo(cx - 2.4, cy - 0.5)
      ..lineTo(cx + 2.4, cy - 0.5)
      ..lineTo(cx + 6.2, cy + 5.8)
      ..close();
    canvas.drawPath(
      cone,
      Paint()..color = magmaCoral.withValues(alpha: 0.36),
    );
    canvas.drawPath(
      cone,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = isHovered ? forgeGold : magmaCoral,
    );

    // Rising caldera flame plume
    final flame = Path()
      ..moveTo(cx - 2.4, cy - 0.8)
      ..quadraticBezierTo(cx - 3.0, cy - 4.2, cx, cy - 6.6)
      ..quadraticBezierTo(cx + 3.0, cy - 4.2, cx + 2.4, cy - 0.8)
      ..close();
    canvas.drawPath(
      flame,
      Paint()..color = (isHovered ? forgeGold : magmaCoral).withValues(alpha: glowBoost),
    );
    canvas.drawCircle(
      Offset(cx, cy - 2.6),
      1.3,
      Paint()..color = isHovered ? magmaCoral : forgeGold,
    );
  }

  @override
  bool shouldRepaint(covariant _CalderaFlameEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _MagmaFissureDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color magmaCoral;
  final Color forgeGold;

  const _MagmaFissureDividerPainter({
    required this.isHovered,
    required this.magmaCoral,
    required this.forgeGold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.82 : 0.46;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          magmaCoral.withValues(alpha: alpha),
          forgeGold.withValues(alpha: alpha),
          magmaCoral.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered molten ember diamond
    final ember = Path()
      ..moveTo(cx, cy - 3.0)
      ..lineTo(cx + 4.2, cy)
      ..lineTo(cx, cy + 3.0)
      ..lineTo(cx - 4.2, cy)
      ..close();
    canvas.drawPath(
      ember,
      Paint()..color = (isHovered ? forgeGold : magmaCoral).withValues(alpha: isHovered ? 0.94 : 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _MagmaFissureDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
