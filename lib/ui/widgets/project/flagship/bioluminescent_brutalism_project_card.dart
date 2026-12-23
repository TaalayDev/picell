import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Bioluminescent Brutalism flagship card — Shuttered Concrete Slab & Spore Vein Plate.
/// Features: razor-sharp 2px shuttered basalt-concrete plate, brutalist offset
/// shadow with spore-lime hover glow, tie-rod corner bolts & glowing crack-vein
/// filigree, custom-painted 16×16 monolith & spore emblem, compact mobile-safe
/// `✦ SYNC` pill, recessed coffer thumbnail, expansion-joint divider, and WCAG AAA chips.
class BioluminescentBrutalismProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const BioluminescentBrutalismProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _slabTop = Color(0xFF18201E);
  static const _slabBottom = Color(0xFF111615);
  static const _sporeLime = Color(0xFF6BFF3B);
  static const _bioCyan = Color(0xFF2CF2FF);
  static const _chalkWhite = Color(0xFFEEF5F1);
  static const _aggregateSage = Color(0xFFA9BCB6);
  static const _rimRest = Color(0xFF364542);

  // WCAG AAA Bioluminescent Brutalism chip & sync pill tokens on shuttered concrete
  static const syncPillBg = Color(0xFF0F2612);
  static const syncPillInk = Color(0xFF8FFF6B);
  static const chipSporeBg = Color(0xFF102612);
  static const chipSporeInk = Color(0xFF8FFF6B);
  static const chipConcreteBg = Color(0xFF1D2624);
  static const chipConcreteInk = Color(0xFFEEF5F1);
  static const chipBioCyanBg = Color(0xFF0B252B);
  static const chipBioCyanInk = Color(0xFF7AF4FF);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 2200),
    );

    useEffect(() {
      if (hovered.value && !reducedMotion) {
        pulseController.repeat(reverse: true);
      } else {
        pulseController.stop();
        pulseController.value = 0.0;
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
            ? Matrix4.translationValues(1.5, 1.5, 0.0)
            : (!reducedMotion && isHovered)
                ? Matrix4.translationValues(-1.0, -2.0, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_slabTop, _slabBottom],
          ),
          border: Border.all(
            color: isHovered ? _sporeLime.withValues(alpha: 0.88) : _rimRest,
            width: 1.5,
          ),
          boxShadow: [
            // Hard brutalist architectural offset shadow
            BoxShadow(
              color: isHovered
                  ? _sporeLime.withValues(alpha: 0.36)
                  : Colors.black.withValues(alpha: isPressed ? 0.32 : 0.56),
              blurRadius: 0,
              offset: isPressed
                  ? const Offset(1.5, 1.5)
                  : (isHovered ? const Offset(4.0, 4.0) : const Offset(3.0, 3.0)),
            ),
            if (isHovered)
              BoxShadow(
                color: _sporeLime.withValues(alpha: 0.20),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(1),
          child: Stack(
            children: [
              // Tie-rod bolts & glowing bioluminescent crack-vein filigree
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BrutalistConcreteCornerPainter(
                      isHovered: isHovered,
                      sporeLime: _sporeLime,
                      bioCyan: _bioCyan,
                      rimRest: _rimRest,
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(1),
                  splashColor: _sporeLime.withValues(alpha: 0.14),
                  highlightColor: _bioCyan.withValues(alpha: 0.09),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Brutalist Monolith Header ────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: pulseController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MonolithSporeEmblemPainter(
                                    pulse: pulseController.value,
                                    isHovered: isHovered,
                                    sporeLime: _sporeLime,
                                    bioCyan: _bioCyan,
                                    chalkWhite: _chalkWhite,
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
                                  color: _chalkWhite,
                                  fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                                    12.0,
                                    {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.45,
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
                                  borderRadius: BorderRadius.circular(2),
                                  border: Border.all(
                                    color: _sporeLime.withValues(alpha: 0.50),
                                    width: 0.9,
                                  ),
                                ),
                                child: const Text(
                                  '✦ SYNC',
                                  style: TextStyle(
                                    color: syncPillInk,
                                    fontSize: 8.0,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.45,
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
                              iconColor: _aggregateSage,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Recessed Coffer Thumbnail ─────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFF0D1110),
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(
                              color: isHovered
                                  ? _bioCyan.withValues(alpha: 0.72)
                                  : _rimRest,
                              width: 1.1,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: AspectRatio(
                              aspectRatio: project.width / project.height,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(1),
                                child: ProjectThumbnailWidget(project: project),
                              ),
                            ),
                          ),
                        ),

                        // ── Expansion-Joint Hairline Divider ─────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 7,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _ExpansionJointDividerPainter(
                              isHovered: isHovered,
                              sporeLime: _sporeLime,
                              bioCyan: _bioCyan,
                              chalkWhite: _chalkWhite,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Brutalist Telemetry Metadata Chips ───────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _BrutalistChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipSporeBg,
                              foreground: chipSporeInk,
                              borderColor: _sporeLime.withValues(alpha: 0.40),
                            ),
                            _BrutalistChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipConcreteBg,
                              foreground: chipConcreteInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _BrutalistChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipBioCyanBg,
                                foreground: chipBioCyanInk,
                                borderColor: _bioCyan.withValues(alpha: 0.42),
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

class _BrutalistChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _BrutalistChip({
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
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: borderColor, width: 0.9),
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
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _BrutalistConcreteCornerPainter extends CustomPainter {
  final bool isHovered;
  final Color sporeLime;
  final Color bioCyan;
  final Color rimRest;

  const _BrutalistConcreteCornerPainter({
    required this.isHovered,
    required this.sporeLime,
    required this.bioCyan,
    required this.rimRest,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tlGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          sporeLime.withValues(alpha: isHovered ? 0.14 : 0.05),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 64));
    canvas.drawCircle(Offset.zero, 64, tlGlow);

    final brGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          bioCyan.withValues(alpha: isHovered ? 0.12 : 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, size.height), radius: 54));
    canvas.drawCircle(Offset(size.width, size.height), 54, brGlow);

    // Architectural tie-rod corner dimples (bottom-left & bottom-right)
    final boltPaint = Paint()..color = rimRest.withValues(alpha: isHovered ? 0.72 : 0.45);
    canvas.drawCircle(Offset(5.5, size.height - 5.5), 1.35, boltPaint);
    canvas.drawCircle(Offset(size.width - 5.5, size.height - 5.5), 1.35, boltPaint);

    // Glowing bioluminescent concrete crack-vein filigree in top-right outer corner
    final veinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = sporeLime.withValues(alpha: isHovered ? 0.68 : 0.30);
    final crack = Path()
      ..moveTo(size.width - 20, 0)
      ..lineTo(size.width - 13, 6)
      ..lineTo(size.width - 7, 5)
      ..lineTo(size.width, 12);
    canvas.drawPath(crack, veinPaint);

    canvas.drawCircle(
      Offset(size.width - 13, 6),
      1.5,
      Paint()..color = bioCyan.withValues(alpha: isHovered ? 0.88 : 0.44),
    );
  }

  @override
  bool shouldRepaint(covariant _BrutalistConcreteCornerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}

class _MonolithSporeEmblemPainter extends CustomPainter {
  final double pulse;
  final bool isHovered;
  final Color sporeLime;
  final Color bioCyan;
  final Color chalkWhite;

  const _MonolithSporeEmblemPainter({
    required this.pulse,
    required this.isHovered,
    required this.sporeLime,
    required this.bioCyan,
    required this.chalkWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final boost = isHovered ? pulse : 0.0;

    // Soft spore-lime halo
    canvas.drawCircle(
      Offset(cx, cy),
      7.2,
      Paint()..color = sporeLime.withValues(alpha: isHovered ? 0.22 + boost * 0.08 : 0.10),
    );

    // Sharp brutalist monolithic slab outline
    final blockRect = Rect.fromCenter(center: Offset(cx, cy), width: 10.6, height: 10.6);
    canvas.drawRect(blockRect, Paint()..color = const Color(0xFF101614));
    canvas.drawRect(
      blockRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = isHovered ? sporeLime : bioCyan,
    );

    // Diagonal bioluminescent fracture vein splitting the monolith
    canvas.drawLine(
      Offset(blockRect.left + 1.4, blockRect.bottom - 1.4),
      Offset(blockRect.right - 1.4, blockRect.top + 1.4),
      Paint()
        ..strokeWidth = 1.15
        ..strokeCap = StrokeCap.round
        ..color = isHovered ? bioCyan : sporeLime,
    );

    // Glowing central spore core
    canvas.drawCircle(
      Offset(cx, cy),
      1.9 + boost * 0.45,
      Paint()..color = isHovered ? chalkWhite : sporeLime,
    );
  }

  @override
  bool shouldRepaint(covariant _MonolithSporeEmblemPainter oldDelegate) =>
      oldDelegate.pulse != pulse || oldDelegate.isHovered != isHovered;
}

class _ExpansionJointDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color sporeLime;
  final Color bioCyan;
  final Color chalkWhite;

  const _ExpansionJointDividerPainter({
    required this.isHovered,
    required this.sporeLime,
    required this.bioCyan,
    required this.chalkWhite,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.86 : 0.48;

    final line = Paint()
      ..strokeWidth = 1.05
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          sporeLime.withValues(alpha: alpha),
          bioCyan.withValues(alpha: alpha),
          sporeLime.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(cx - 7, cy), line);
    canvas.drawLine(Offset(cx + 7, cy), Offset(size.width, cy), line);

    // Centered brutalist spore-diamond emblem
    final diamond = Path()
      ..moveTo(cx, cy - 2.9)
      ..lineTo(cx + 2.9, cy)
      ..lineTo(cx, cy + 2.9)
      ..lineTo(cx - 2.9, cy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = (isHovered ? chalkWhite : sporeLime).withValues(alpha: isHovered ? 0.96 : 0.86),
    );
  }

  @override
  bool shouldRepaint(covariant _ExpansionJointDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
