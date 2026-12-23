import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Dark Mode flagship card — Carbon-OLED & Emerald Mint Tile.
/// Features: matte low-glare carbon plate, subtle emerald-to-periwinkle top
/// edge highlight on hover, crescent-moon & pixel-spark header emblem,
/// unobscured carbon-bezel thumbnail, emerald-periwinkle hairline divider,
/// and WCAG AAA carbon chips.
class DarkModeProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const DarkModeProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _carbonTop = Color(0xFF181E20);
  static const _carbonBottom = Color(0xFF121719);
  static const _emerald = Color(0xFF22D978);
  static const _periwinkle = Color(0xFF7B9CFF);
  static const _softWhite = Color(0xFFF0F4F3);
  static const _mist = Color(0xFFA5B3B0);
  static const _rimRest = Color(0xFF2E373B);

  // WCAG AAA Carbon chip & sync pill tokens (>= 8.5:1)
  static const syncPillBg = Color(0xFF0F2B1D);
  static const syncPillInk = Color(0xFF6CF2A8);
  static const chipEmeraldBg = Color(0xFF0F2B1D);
  static const chipEmeraldInk = Color(0xFF6CF2A8);
  static const chipCarbonBg = Color(0xFF1E2528);
  static const chipCarbonInk = Color(0xFFC5D1CE);
  static const chipIndigoBg = Color(0xFF16203A);
  static const chipIndigoInk = Color(0xFFA6BFFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final glowController = useAnimationController(
      duration: const Duration(milliseconds: 320),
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
        reducedMotion ? Duration.zero : const Duration(milliseconds: 150);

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
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_carbonTop, _carbonBottom],
          ),
          border: Border.all(
            color: isHovered ? _emerald : _rimRest,
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: _emerald.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.22
                        : 0.06,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _periwinkle.withValues(alpha: 0.12),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            children: [
              // Subtle top-edge emerald-to-periwinkle OLED accent line
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    duration: animDuration,
                    opacity: isHovered ? 0.90 : 0.35,
                    child: Container(
                      height: 1.5,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            _emerald,
                            _periwinkle,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  splashColor: _emerald.withValues(alpha: 0.16),
                  highlightColor: _periwinkle.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Carbon-OLED Header ──────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: glowController,
                                builder: (_, __) => CustomPaint(
                                  painter: _CrescentPixelEmblemPainter(
                                    glow: glowController.value,
                                    emerald: _emerald,
                                    periwinkle: _periwinkle,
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
                                  color: _softWhite,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.15,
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
                                    color: _emerald.withValues(alpha: 0.55),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '● SYNC',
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

                        // ── Unobscured Carbon-Bezel Thumbnail ───────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isHovered
                                  ? _emerald.withValues(alpha: 0.65)
                                  : _rimRest,
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Emerald-Periwinkle Hairline Divider ─────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 5,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _CarbonHairlineDividerPainter(
                              isHovered: isHovered,
                              emerald: _emerald,
                              periwinkle: _periwinkle,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Carbon-OLED Metadata Chips ──────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _CarbonChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipEmeraldBg,
                              foreground: chipEmeraldInk,
                              borderColor: _emerald.withValues(alpha: 0.42),
                            ),
                            _CarbonChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipCarbonBg,
                              foreground: chipCarbonInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _CarbonChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipIndigoBg,
                                foreground: chipIndigoInk,
                                borderColor: _periwinkle.withValues(alpha: 0.48),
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

class _CarbonChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CarbonChip({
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
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CrescentPixelEmblemPainter extends CustomPainter {
  final double glow;
  final Color emerald;
  final Color periwinkle;

  const _CrescentPixelEmblemPainter({
    required this.glow,
    required this.emerald,
    required this.periwinkle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.46, size.height * 0.54);
    final r = size.shortestSide * 0.38;

    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()..addOval(Rect.fromCircle(center: c + Offset(r * 0.52, -r * 0.28), radius: r * 0.82)),
    );
    canvas.drawPath(
      moon,
      Paint()..color = Color.lerp(emerald.withValues(alpha: 0.88), emerald, glow)!,
    );

    // Tiny periwinkle pixel spark beside the crescent
    final sparkSize = 2.0 + glow * 0.8;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width * 0.78, size.height * 0.26),
        width: sparkSize,
        height: sparkSize,
      ),
      Paint()..color = periwinkle.withValues(alpha: 0.72 + glow * 0.28),
    );
  }

  @override
  bool shouldRepaint(covariant _CrescentPixelEmblemPainter oldDelegate) =>
      oldDelegate.glow != glow;
}

class _CarbonHairlineDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color emerald;
  final Color periwinkle;

  const _CarbonHairlineDividerPainter({
    required this.isHovered,
    required this.emerald,
    required this.periwinkle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.78 : 0.36;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          emerald.withValues(alpha: alpha),
          periwinkle.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), line);

    // Center emerald pixel square
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, cy), width: 3.0, height: 3.0),
      Paint()..color = emerald.withValues(alpha: isHovered ? 0.95 : 0.60),
    );
  }

  @override
  bool shouldRepaint(covariant _CarbonHairlineDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
