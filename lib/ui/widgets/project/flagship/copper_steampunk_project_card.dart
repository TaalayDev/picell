import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Copper Steampunk flagship card.
/// Features: forged cast-iron plate wrapped in burnished copper, oxidized
/// verdigris patina corner accents, 4 flush slotted copper rivets, twin
/// meshing copper/verdigris mini-gears rotating on hover, and WCAG AA+ chips.
class CopperSteampunkProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CopperSteampunkProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _plateTop = Color(0xFF26201C);
  static const _plateBottom = Color(0xFF191512);
  static const _copper = Color(0xFFE28E4F);
  static const _copperDim = Color(0xFF8C5630);
  static const _verdigris = Color(0xFF49B89E);
  static const _cream = Color(0xFFF5E9D3);
  static const _brassMuted = Color(0xFFD2B896);

  // WCAG AA+ Foundry chip & sync pill tokens (>= 8.0:1)
  static const syncPillBg = Color(0xFF132C26);
  static const syncPillInk = Color(0xFF7BE5CC);
  static const chipCopperBg = Color(0xFF332116);
  static const chipCopperInk = Color(0xFFF5B27C);
  static const chipParchmentBg = Color(0xFF2B241F);
  static const chipParchmentInk = Color(0xFFE0CCA8);
  static const chipVerdigrisBg = Color(0xFF132B26);
  static const chipVerdigrisInk = Color(0xFF78E2C8);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final gearController = useAnimationController(
      duration: const Duration(seconds: 5),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        gearController.repeat();
      } else {
        gearController.stop();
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
          borderRadius: BorderRadius.circular(8),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_plateTop, _plateBottom],
          ),
          border: Border.all(
            color: isHovered ? _copper : _copperDim,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _copper.withValues(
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
                color: _verdigris.withValues(alpha: 0.14),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6.5),
          child: Stack(
            children: [
              // Oxidized verdigris patina corner sheen + 4 flush slotted copper rivets
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CopperFoundryPlatePainter(
                      copperColor: isHovered ? _copper : _copperDim,
                      verdigrisColor: _verdigris,
                      isHovered: isHovered,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(6.5),
                  splashColor: _copper.withValues(alpha: 0.18),
                  highlightColor: _verdigris.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Foundry Header with Meshing Copper & Verdigris Gears ─
                        Row(
                          children: [
                            SizedBox(
                              width: 18,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: gearController,
                                builder: (_, __) => CustomPaint(
                                  painter: _TwinMeshingGearsPainter(
                                    progress: gearController.value,
                                    copperColor: _copper,
                                    verdigrisColor: _verdigris,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                project.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _cream,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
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
                                    color: _verdigris.withValues(alpha: 0.65),
                                    width: 0.85,
                                  ),
                                ),
                                child: const Text(
                                  '⚙ SYNC',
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
                              iconColor: _brassMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Copper-Trimmed Unobscured Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isHovered
                                  ? _copper.withValues(alpha: 0.80)
                                  : _copperDim.withValues(alpha: 0.65),
                              width: 1.1,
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

                        // ── Riveted Copper Hairline Divider ─────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 6,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _RivetSeamDividerPainter(
                              seamColor: _copperDim.withValues(alpha: 0.65),
                              rivetColor: isHovered ? _verdigris : _copper,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Differentiated Foundry Chips ────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _CopperChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipCopperBg,
                              foreground: chipCopperInk,
                              borderColor: _copper.withValues(alpha: 0.45),
                            ),
                            _CopperChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipParchmentBg,
                              foreground: chipParchmentInk,
                              borderColor: _copperDim.withValues(alpha: 0.45),
                            ),
                            if (project.frames.length > 1)
                              _CopperChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipVerdigrisBg,
                                foreground: chipVerdigrisInk,
                                borderColor: _verdigris.withValues(alpha: 0.52),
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

class _CopperChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _CopperChip({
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
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints subtle corner oxidized-verdigris patina washes and 4 flush slotted
/// copper rivets tucked cleanly in the outer card corners.
class _CopperFoundryPlatePainter extends CustomPainter {
  final Color copperColor;
  final Color verdigrisColor;
  final bool isHovered;

  const _CopperFoundryPlatePainter({
    required this.copperColor,
    required this.verdigrisColor,
    required this.isHovered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle corner verdigris patina accents (top-right & bottom-left)
    final patinaPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          verdigrisColor.withValues(alpha: isHovered ? 0.16 : 0.09),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 52));
    canvas.drawCircle(Offset(size.width, 0), 52, patinaPaint);

    final patinaBL = Paint()
      ..shader = RadialGradient(
        colors: [
          verdigrisColor.withValues(alpha: isHovered ? 0.14 : 0.08),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 48));
    canvas.drawCircle(Offset(0, size.height), 48, patinaBL);

    // 4 flush slotted copper rivets
    const inset = 6.5;
    final rivetFill = Paint()..color = copperColor.withValues(alpha: isHovered ? 0.90 : 0.65);
    final slotStroke = Paint()
      ..color = const Color(0xFF151210)
      ..strokeWidth = 0.85;

    for (final pt in [
      const Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ]) {
      canvas.drawCircle(pt, 2.3, rivetFill);
      canvas.drawLine(pt.translate(-1.5, -1.2), pt.translate(1.5, 1.2), slotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _CopperFoundryPlatePainter oldDelegate) =>
      oldDelegate.copperColor != copperColor ||
      oldDelegate.verdigrisColor != verdigrisColor ||
      oldDelegate.isHovered != isHovered;
}

class _TwinMeshingGearsPainter extends CustomPainter {
  final double progress;
  final Color copperColor;
  final Color verdigrisColor;

  const _TwinMeshingGearsPainter({
    required this.progress,
    required this.copperColor,
    required this.verdigrisColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * math.pi * 2.0;
    _drawMiniGear(canvas, const Offset(6.2, 9.2), 4.6, 8, angle, copperColor);
    _drawMiniGear(canvas, const Offset(13.4, 5.6), 3.2, 6, -angle * (8.0 / 6.0) + 0.4, verdigrisColor);
  }

  void _drawMiniGear(Canvas canvas, Offset center, double r, int teeth, double rot, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rot);

    final path = Path();
    for (var i = 0; i < teeth; i++) {
      final a0 = (i / teeth) * math.pi * 2;
      final a1 = ((i + 0.5) / teeth) * math.pi * 2;
      final p0 = Offset(math.cos(a0) * r, math.sin(a0) * r);
      final p1 = Offset(math.cos(a1) * r * 0.72, math.sin(a1) * r * 0.72);
      if (i == 0) {
        path.moveTo(p0.dx, p0.dy);
      } else {
        path.lineTo(p0.dx, p0.dy);
      }
      path.lineTo(p1.dx, p1.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset.zero, r * 0.28, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TwinMeshingGearsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _RivetSeamDividerPainter extends CustomPainter {
  final Color seamColor;
  final Color rivetColor;

  const _RivetSeamDividerPainter({
    required this.seamColor,
    required this.rivetColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    canvas.drawLine(
      Offset(0, cy),
      Offset(size.width, cy),
      Paint()
        ..color = seamColor
        ..strokeWidth = 0.85,
    );

    final rivetPaint = Paint()..color = rivetColor;
    for (final frac in const [0.15, 0.5, 0.85]) {
      canvas.drawCircle(Offset(size.width * frac, cy), 1.6, rivetPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RivetSeamDividerPainter oldDelegate) =>
      oldDelegate.seamColor != seamColor || oldDelegate.rivetColor != rivetColor;
}
