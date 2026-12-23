import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Neon flagship card — Midnight Neon-Tube Glass-Box Tile.
/// Features: studio-indigo glass-box plate, curved neon-tube corner arcs &
/// mint/orchid neon bloom on hover, custom-painted glowing neon glass-ring
/// header emblem, unobscured tube-bezel thumbnail, dual-tube filament divider,
/// and WCAG AAA neon chips.
class NeonProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const NeonProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _studioTop = Color(0xFF151730);
  static const _studioBottom = Color(0xFF0D0F22);
  static const _neonMint = Color(0xFF2BFFA8);
  static const _neonOrchid = Color(0xFFFF5CF0);
  static const _mintIce = Color(0xFFECFFF9);
  static const _glassSlate = Color(0xFFA5C4C4);
  static const _rimRest = Color(0xFF313666);

  // WCAG AAA Neon chip & sync pill tokens
  static const syncPillBg = Color(0xFF2F1030);
  static const syncPillInk = Color(0xFFFFAEFA);
  static const chipMintBg = Color(0xFF0B2B22);
  static const chipMintInk = Color(0xFF8CFFD0);
  static const chipIndigoBg = Color(0xFF1D213E);
  static const chipIndigoInk = Color(0xFFD5E2F8);
  static const chipElectricBg = Color(0xFF10243A);
  static const chipElectricInk = Color(0xFF96DCFF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final humController = useAnimationController(
      duration: const Duration(milliseconds: 1900),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        humController.repeat(reverse: true);
      } else {
        humController.stop();
        humController.value = 0.0;
      }
      return null;
    }, [hovered.value, reducedMotion]);

    final isHovered = hovered.value;
    final isPressed = pressed.value;
    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 160);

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
            colors: [_studioTop, _studioBottom],
          ),
          border: Border.all(
            color: isHovered ? _neonMint : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _neonMint.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.26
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
                color: _neonOrchid.withValues(alpha: 0.16),
                blurRadius: 12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.75),
          child: Stack(
            children: [
              // Curved neon-tube corner arcs & soft studio wall glow
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _NeonTubeCornerPainter(
                      isHovered: isHovered,
                      neonMint: _neonMint,
                      neonOrchid: _neonOrchid,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10.75),
                  splashColor: _neonMint.withValues(alpha: 0.16),
                  highlightColor: _neonOrchid.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Neon Studio Header ──────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: humController,
                                builder: (_, __) => CustomPaint(
                                  painter: _NeonRingEmblemPainter(
                                    pulse: humController.value,
                                    isHovered: isHovered,
                                    neonMint: _neonMint,
                                    neonOrchid: _neonOrchid,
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
                                  color: _mintIce,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.35,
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
                                    color: _neonOrchid.withValues(alpha: 0.62),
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
                              iconColor: _glassSlate,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Tube-Bezel Thumbnail ─────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isHovered
                                  ? _neonOrchid.withValues(alpha: 0.80)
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

                        // ── Dual-Tube Filament Hairline Divider ─────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _NeonTubeDividerPainter(
                              isHovered: isHovered,
                              neonMint: _neonMint,
                              neonOrchid: _neonOrchid,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Neon Metadata Chips ─────────────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _NeonChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipMintBg,
                              foreground: chipMintInk,
                              borderColor: _neonMint.withValues(alpha: 0.44),
                            ),
                            _NeonChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipIndigoBg,
                              foreground: chipIndigoInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _NeonChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipElectricBg,
                                foreground: chipElectricInk,
                                borderColor: chipElectricInk.withValues(alpha: 0.44),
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

class _NeonChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _NeonChip({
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

class _NeonTubeCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color neonMint;
  final Color neonOrchid;

  const _NeonTubeCornerPainter({
    required this.isHovered,
    required this.neonMint,
    required this.neonOrchid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          neonMint.withValues(alpha: isHovered ? 0.14 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 58));
    canvas.drawCircle(Offset.zero, 58, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          neonOrchid.withValues(alpha: isHovered ? 0.13 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 56));
    canvas.drawCircle(Offset(size.width, size.height), 56, brGlow);

    // Curved glass-tube arc in top-right outer corner
    final tube = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = (isHovered ? neonOrchid : neonMint).withValues(alpha: isHovered ? 0.62 : 0.26);
    final arcPath = Path()
      ..moveTo(size.width - 14, 4)
      ..quadraticBezierTo(size.width - 4, 4, size.width - 4, 14);
    canvas.drawPath(arcPath, tube);
  }

  @override
  bool shouldRepaint(covariant _NeonTubeCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _NeonRingEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color neonMint;
  final Color neonOrchid;

  const _NeonRingEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.neonMint,
    required this.neonOrchid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.5, size.height * 0.5);
    const r = 5.6;
    final boost = isHovered ? (0.72 + 0.28 * pulse) : 0.85;
    final col = isHovered ? neonOrchid : neonMint;

    // Soft glass outer bloom + crisp tube + white filament core
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = col.withValues(alpha: 0.24 * boost),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = col.withValues(alpha: boost),
    );
    canvas.drawCircle(
      c,
      2.0,
      Paint()..color = isHovered ? neonMint : neonOrchid,
    );
  }

  @override
  bool shouldRepaint(covariant _NeonRingEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _NeonTubeDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color neonMint;
  final Color neonOrchid;

  const _NeonTubeDividerPainter({
    required this.isHovered,
    required this.neonMint,
    required this.neonOrchid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.82 : 0.44;

    final line = Paint()
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          neonMint.withValues(alpha: alpha),
          neonOrchid.withValues(alpha: alpha),
          neonMint.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 8, cy), line);
    canvas.drawLine(Offset(cx + 8, cy), Offset(size.width, cy), line);

    // Centered glowing glass filament bead
    final col = isHovered ? neonOrchid : neonMint;
    canvas.drawCircle(Offset(cx, cy), 3.4, Paint()..color = col.withValues(alpha: 0.28));
    canvas.drawCircle(Offset(cx, cy), 1.8, Paint()..color = col.withValues(alpha: 0.92));
    canvas.drawCircle(Offset(cx, cy), 0.9, Paint()..color = Colors.white.withValues(alpha: 0.90));
  }

  @override
  bool shouldRepaint(covariant _NeonTubeDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
