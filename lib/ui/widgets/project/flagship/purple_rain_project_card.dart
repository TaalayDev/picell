import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Purple Rain flagship card — Velvet Amethyst Storm & Rain-Glass Tile.
/// Features: deep velvet rain-plum plate, slanted corner rain-glass streaks &
/// amethyst/orchid mist aura on hover, custom-painted raindrop & ripple header
/// emblem, unobscured rain-bezel thumbnail, ripple hairline divider, and WCAG
/// AAA storm chips.
class PurpleRainProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const PurpleRainProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _plumTop = Color(0xFF201438);
  static const _plumBottom = Color(0xFF140B24);
  static const _amethyst = Color(0xFFC599FF);
  static const _orchid = Color(0xFFF48CEB);
  static const _rainMist = Color(0xFFF3EEFF);
  static const _stormLavender = Color(0xFFC1B3DE);
  static const _rimRest = Color(0xFF3E2D63);

  // WCAG AAA Purple Rain chip & sync pill tokens
  static const syncPillBg = Color(0xFF331434);
  static const syncPillInk = Color(0xFFFFC2F8);
  static const chipAmethystBg = Color(0xFF27184A);
  static const chipAmethystInk = Color(0xFFDEC4FF);
  static const chipPlumBg = Color(0xFF22173B);
  static const chipPlumInk = Color(0xFFDAD1F2);
  static const chipSilverBg = Color(0xFF1A233A);
  static const chipSilverInk = Color(0xFFC8DEFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final rippleController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        rippleController.repeat(reverse: true);
      } else {
        rippleController.stop();
        rippleController.value = 0.0;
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
            colors: [_plumTop, _plumBottom],
          ),
          border: Border.all(
            color: isHovered ? _amethyst : _rimRest,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: _amethyst.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.24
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
                color: _orchid.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.8),
          child: Stack(
            children: [
              // Subtle rain-glass slanted streaks & velvet orchid corner mist
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _RainGlassCornerPainter(
                      isHovered: isHovered,
                      amethyst: _amethyst,
                      orchid: _orchid,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12.8),
                  splashColor: _amethyst.withValues(alpha: 0.16),
                  highlightColor: _orchid.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Rain-Glass Header ───────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: rippleController,
                                builder: (_, __) => CustomPaint(
                                  painter: _RaindropRippleEmblemPainter(
                                    pulse: rippleController.value,
                                    isHovered: isHovered,
                                    amethyst: _amethyst,
                                    orchid: _orchid,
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
                                  color: _rainMist,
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
                                    color: _orchid.withValues(alpha: 0.58),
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
                              iconColor: _stormLavender,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Rain-Bezel Thumbnail ─────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: isHovered
                                  ? _orchid.withValues(alpha: 0.78)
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

                        // ── Raindrop Ripple Hairline Divider ────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _RainRippleDividerPainter(
                              isHovered: isHovered,
                              amethyst: _amethyst,
                              orchid: _orchid,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Storm Metadata Chips ────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _RainChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipAmethystBg,
                              foreground: chipAmethystInk,
                              borderColor: _amethyst.withValues(alpha: 0.44),
                            ),
                            _RainChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipPlumBg,
                              foreground: chipPlumInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _RainChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipSilverBg,
                                foreground: chipSilverInk,
                                borderColor: chipSilverInk.withValues(alpha: 0.40),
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

class _RainChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _RainChip({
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

class _RainGlassCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color amethyst;
  final Color orchid;

  const _RainGlassCornerPainter({
    required this.isHovered,
    required this.amethyst,
    required this.orchid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          amethyst.withValues(alpha: isHovered ? 0.14 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 58));
    canvas.drawCircle(Offset.zero, 58, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          orchid.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Delicate slanted raindrop streaks on top-right glass corner
    final streak = Paint()
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..color = (isHovered ? orchid : amethyst).withValues(alpha: isHovered ? 0.48 : 0.22);
    canvas.drawLine(Offset(size.width - 9, 4), Offset(size.width - 12, 13), streak);
    canvas.drawLine(Offset(size.width - 15, 6), Offset(size.width - 17, 12), streak);
  }

  @override
  bool shouldRepaint(covariant _RainGlassCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _RaindropRippleEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color amethyst;
  final Color orchid;

  const _RaindropRippleEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.amethyst,
    required this.orchid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;

    // Stylized teardrop raindrop
    final drop = Path()
      ..moveTo(cx, cy - 5.8)
      ..quadraticBezierTo(cx + 4.4, cy + 0.2, cx + 3.4, cy + 2.4)
      ..quadraticBezierTo(cx, cy + 5.2, cx - 3.4, cy + 2.4)
      ..quadraticBezierTo(cx - 4.4, cy + 0.2, cx, cy - 5.8)
      ..close();

    canvas.drawPath(
      drop,
      Paint()..color = (isHovered ? orchid : amethyst).withValues(alpha: 0.90),
    );

    // Subtle specular glint inside drop
    canvas.drawCircle(
      Offset(cx - 1.2, cy + 0.6),
      1.0,
      Paint()..color = Colors.white.withValues(alpha: 0.72),
    );

    // Expanding oval puddle ripple below the drop
    final rippleW = 8.4 + (isHovered ? pulse * 3.0 : 0.0);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, size.height - 2.2), width: rippleW, height: 2.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..color = (isHovered ? amethyst : orchid).withValues(alpha: isHovered ? (0.85 - pulse * 0.4) : 0.48),
    );
  }

  @override
  bool shouldRepaint(covariant _RaindropRippleEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _RainRippleDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color amethyst;
  final Color orchid;

  const _RainRippleDividerPainter({
    required this.isHovered,
    required this.amethyst,
    required this.orchid,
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
          amethyst.withValues(alpha: alpha),
          orchid.withValues(alpha: alpha),
          amethyst.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 10, cy), line);
    canvas.drawLine(Offset(cx + 10, cy), Offset(size.width, cy), line);

    // Centered concentric raindrop ripple oval
    final ripplePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..color = (isHovered ? orchid : amethyst).withValues(alpha: isHovered ? 0.92 : 0.72);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 11.0, height: 4.4), ripplePaint);
    canvas.drawCircle(Offset(cx, cy), 1.4, Paint()..color = isHovered ? amethyst : orchid);
  }

  @override
  bool shouldRepaint(covariant _RainRippleDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
