import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Art Deco flagship card.
/// Features: deep obsidian-lacquer surface, stepped geometric double-hairline
/// gold frame, corner fan accents, hover gilded shimmer sweep, diamond-keystone
/// divider, WCAG AA+ gold/champagne/peacock-jade chips, and shared menu parity.
class ArtDecoProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const ArtDecoProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _surfaceTop = Color(0xFF1A1820);
  static const _surfaceBottom = Color(0xFF121116);
  static const _gold = Color(0xFFD9B44A);
  static const _goldDim = Color(0xFF7D672B);
  static const _jade = Color(0xFF2AB3A6);
  static const _cream = Color(0xFFF5EFE0);
  static const _champagne = Color(0xFFC4B696);

  // WCAG AA+ Art Deco pill & chip tokens (>= 9.0:1)
  static const syncPillBg = Color(0xFF282112);
  static const syncPillInk = Color(0xFFF3D57C);
  static const chipGoldBg = Color(0xFF282214);
  static const chipGoldInk = Color(0xFFEED078);
  static const chipChampagneBg = Color(0xFF221F1A);
  static const chipChampagneInk = Color(0xFFD6C9AE);
  static const chipJadeBg = Color(0xFF122928);
  static const chipJadeInk = Color(0xFF6AE0D4);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final shimmerController = useAnimationController(
      duration: const Duration(milliseconds: 950),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        shimmerController.forward(from: 0);
      } else {
        shimmerController.stop();
        shimmerController.value = 1;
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
          borderRadius: BorderRadius.circular(4),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_surfaceTop, _surfaceBottom],
          ),
          border: Border.all(
            color: isHovered ? _gold : _goldDim.withValues(alpha: 0.72),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: _gold.withValues(
                alpha: isPressed
                    ? 0.08
                    : isHovered
                        ? 0.24
                        : 0.08,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 16
                      : 6,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: Stack(
            children: [
              // Stepped double-hairline Deco frame & corner fan accents
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _ArtDecoCardFramePainter(
                      goldColor: isHovered ? _gold : _goldDim,
                      jadeColor: _jade,
                      isHovered: isHovered,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(3),
                  splashColor: _gold.withValues(alpha: 0.16),
                  highlightColor: _jade.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Gatsby Header ───────────────────────────────────
                        Row(
                          children: [
                            Text(
                              '❖',
                              style: TextStyle(
                                color: isHovered ? _jade : _gold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                project.name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _cream,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    11.5,
                                    {ScreenSize.md: 13.0, ScreenSize.lg: 14.0},
                                  ),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.3,
                                ),
                              ),
                            ),
                            if (project.isCloudSynced)
                              Container(
                                margin: const EdgeInsets.only(left: 4, right: 2),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: syncPillBg,
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                    color: _gold.withValues(alpha: 0.65),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '❖ SYNC',
                                  style: TextStyle(
                                    color: syncPillInk,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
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
                              iconColor: _champagne,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Gold-Trimmed Unobscured Thumbnail ───────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: isHovered
                                  ? _gold.withValues(alpha: 0.75)
                                  : _goldDim.withValues(alpha: 0.55),
                              width: 1.0,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Diamond Keystone Hairline Divider ───────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 8,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _DecoKeystoneDividerPainter(
                              lineColor: _goldDim.withValues(alpha: 0.65),
                              diamondColor: isHovered ? _jade : _gold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Differentiated Art Deco Chips ───────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _DecoChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipGoldBg,
                              foreground: chipGoldInk,
                              borderColor: _gold.withValues(alpha: 0.45),
                            ),
                            _DecoChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipChampagneBg,
                              foreground: chipChampagneInk,
                              borderColor: _goldDim.withValues(alpha: 0.45),
                            ),
                            if (project.frames.length > 1)
                              _DecoChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipJadeBg,
                                foreground: chipJadeInk,
                                borderColor: _jade.withValues(alpha: 0.52),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Scoped diagonal gilded shimmer sweep on hover
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: shimmerController,
                    builder: (_, __) => shimmerController.value > 0 &&
                            shimmerController.value < 1
                        ? CustomPaint(
                            painter: _GildedShimmerPainter(
                              progress: shimmerController.value,
                            ),
                          )
                        : const SizedBox.shrink(),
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

class _DecoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _DecoChip({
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
        borderRadius: BorderRadius.circular(3),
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
              letterSpacing: 0.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a stepped double-hairline Art Deco inner border with geometric corner
/// notch brackets and subtle peacock-jade corner dots.
class _ArtDecoCardFramePainter extends CustomPainter {
  final Color goldColor;
  final Color jadeColor;
  final bool isHovered;

  const _ArtDecoCardFramePainter({
    required this.goldColor,
    required this.jadeColor,
    required this.isHovered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 4.0;
    const notch = 8.0;

    final hairline = Paint()
      ..color = goldColor.withValues(alpha: isHovered ? 0.55 : 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final cornerPaint = Paint()
      ..color = goldColor.withValues(alpha: isHovered ? 0.90 : 0.60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final dotPaint = Paint()
      ..color = jadeColor.withValues(alpha: isHovered ? 0.85 : 0.45)
      ..style = PaintingStyle.fill;

    // Inner hairline rectangle
    canvas.drawRect(
      Rect.fromLTRB(inset, inset, size.width - inset, size.height - inset),
      hairline,
    );

    // Stepped Deco corner brackets at all 4 corners
    void drawCorner(double x, double y, double dx, double dy) {
      final path = Path()
        ..moveTo(x + dx * notch, y)
        ..lineTo(x + dx * notch, y + dy * 3.5)
        ..lineTo(x + dx * 3.5, y + dy * 3.5)
        ..lineTo(x + dx * 3.5, y + dy * notch)
        ..lineTo(x, y + dy * notch);
      canvas.drawPath(path, cornerPaint);
      canvas.drawCircle(Offset(x + dx * 2.0, y + dy * 2.0), 1.1, dotPaint);
    }

    drawCorner(inset, inset, 1, 1);
    drawCorner(size.width - inset, inset, -1, 1);
    drawCorner(inset, size.height - inset, 1, -1);
    drawCorner(size.width - inset, size.height - inset, -1, -1);
  }

  @override
  bool shouldRepaint(covariant _ArtDecoCardFramePainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.jadeColor != jadeColor ||
      oldDelegate.isHovered != isHovered;
}

class _DecoKeystoneDividerPainter extends CustomPainter {
  final Color lineColor;
  final Color diamondColor;

  const _DecoKeystoneDividerPainter({
    required this.lineColor,
    required this.diamondColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    final cx = size.width * 0.5;
    const gap = 10.0;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.85;

    canvas.drawLine(Offset(0, cy), Offset((cx - gap).clamp(0.0, size.width), cy), linePaint);
    canvas.drawLine(Offset((cx + gap).clamp(0.0, size.width), cy), Offset(size.width, cy), linePaint);

    // Centered stepped Art Deco diamond keystone
    final diamond = Path()
      ..moveTo(cx, cy - 3.4)
      ..lineTo(cx + 5.8, cy)
      ..lineTo(cx, cy + 3.4)
      ..lineTo(cx - 5.8, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = diamondColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _DecoKeystoneDividerPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor || oldDelegate.diamondColor != diamondColor;
}

class _GildedShimmerPainter extends CustomPainter {
  final double progress;

  const _GildedShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final travel = size.width + size.height;
    final x = -size.height * 0.5 + travel * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFFD9B44A).withValues(alpha: 0.10),
          const Color(0xFFF5EFE0).withValues(alpha: 0.16),
          const Color(0xFF2AB3A6).withValues(alpha: 0.07),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(x - 56, 0, 112, size.height));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _GildedShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
