import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../project_menu_button.dart';
import '../project_thumbnail.dart';

/// Enchanted Forest flagship card — Moonlit Fairy Glade & Firefly Moss Plate.
/// Features: deep woodland moss plate, botanical corner curls & bioluminescent
/// firefly glints glowing warmly on hover, glowing mushroom & firefly header
/// emblem, unobscured gold-moss thumbnail, firefly-vine hairline divider, and
/// WCAG AAA woodland chips.
class EnchantedForestProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const EnchantedForestProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _mossTop = Color(0xFF16281C);
  static const _mossBottom = Color(0xFF0F1C13);
  static const _gold = Color(0xFFE2B95F);
  static const _fairyMint = Color(0xFF6BD9A6);
  static const _parchment = Color(0xFFF3EEDB);
  static const _sageMuted = Color(0xFFBCC9B0);
  static const _rimRest = Color(0xFF2D4534);

  // WCAG AAA Fairy-Glade chip & sync pill tokens (>= 10.0:1)
  static const syncPillBg = Color(0xFF0F2D22);
  static const syncPillInk = Color(0xFF80F0BC);
  static const chipGoldBg = Color(0xFF2B2413);
  static const chipGoldInk = Color(0xFFF7D788);
  static const chipMossBg = Color(0xFF1A2B1F);
  static const chipMossInk = Color(0xFFD0DEC5);
  static const chipMintBg = Color(0xFF0F2D22);
  static const chipMintInk = Color(0xFF80F0BC);

  @override
  Widget build(BuildContext context) {
    final hovered = useState(false);
    final pressed = useState(false);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final glowController = useAnimationController(
      duration: const Duration(milliseconds: 420),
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
        reducedMotion ? Duration.zero : const Duration(milliseconds: 200);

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
                ? Matrix4.translationValues(0.0, -2.5, 0.0)
                : Matrix4.identity(),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_mossTop, _mossBottom],
          ),
          border: Border.all(
            color: isHovered ? _gold : _rimRest,
            width: 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _gold.withValues(
                alpha: isPressed
                    ? 0.06
                    : isHovered
                        ? 0.24
                        : 0.08,
              ),
              blurRadius: isPressed
                  ? 4
                  : isHovered
                      ? 18
                      : 7,
              offset: Offset(0, isPressed ? 1 : (isHovered ? 4 : 2)),
            ),
            if (isHovered)
              BoxShadow(
                color: _fairyMint.withValues(alpha: 0.14),
                blurRadius: 14,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.75),
          child: Stack(
            children: [
              // Bioluminescent fairy corner washes & delicate moss-vine curls
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: glowController,
                    builder: (_, __) => CustomPaint(
                      painter: _FairyGladeCornerPainter(
                        glow: glowController.value,
                        isHovered: isHovered,
                        gold: _gold,
                        fairyMint: _fairyMint,
                      ),
                    ),
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.75),
                  splashColor: _gold.withValues(alpha: 0.16),
                  highlightColor: _fairyMint.withValues(alpha: 0.08),
                  hoverColor: Colors.transparent,
                  onHighlightChanged: (active) => pressed.value = active,
                  onTap: () => onTapProject?.call(project),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Fairy Glade Header ──────────────────────────────
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: AnimatedBuilder(
                                animation: glowController,
                                builder: (_, __) => CustomPaint(
                                  painter: _MushroomFireflyEmblemPainter(
                                    glow: glowController.value,
                                    gold: _gold,
                                    fairyMint: _fairyMint,
                                    parchment: _parchment,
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
                                  color: _parchment,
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
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: _fairyMint.withValues(alpha: 0.58),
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
                              iconColor: _sageMuted,
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // ── Unobscured Gold-Moss Thumbnail ──────────────────
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isHovered
                                  ? _gold.withValues(alpha: 0.72)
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

                        // ── Firefly-Vine Hairline Divider ───────────────────
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 6,
                          width: double.infinity,
                          child: CustomPaint(
                            painter: _FireflyVineDividerPainter(
                              isHovered: isHovered,
                              gold: _gold,
                              fairyMint: _fairyMint,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // ── Fairy-Glade Metadata Chips ──────────────────────
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _GladeChip(
                              icon: Feather.grid,
                              label: '${project.width}×${project.height}',
                              background: chipGoldBg,
                              foreground: chipGoldInk,
                              borderColor: _gold.withValues(alpha: 0.45),
                            ),
                            _GladeChip(
                              icon: Feather.clock,
                              label: _formatLastEdited(context, project.editedAt),
                              background: chipMossBg,
                              foreground: chipMossInk,
                              borderColor: _rimRest,
                            ),
                            if (project.frames.length > 1)
                              _GladeChip(
                                icon: Feather.film,
                                label: '${project.frames.length}F',
                                background: chipMintBg,
                                foreground: chipMintInk,
                                borderColor: _fairyMint.withValues(alpha: 0.50),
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

class _GladeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  const _GladeChip({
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

class _FairyGladeCornerPainter extends CustomPainter {
  final double glow;
  final bool isHovered;
  final Color gold;
  final Color fairyMint;

  const _FairyGladeCornerPainter({
    required this.glow,
    required this.isHovered,
    required this.gold,
    required this.fairyMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Soft bioluminescent corner washes
    final trWash = Paint()
      ..shader = RadialGradient(
        colors: [
          gold.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(size.width, 0), radius: 56));
    canvas.drawCircle(Offset(size.width, 0), 56, trWash);

    final blWash = Paint()
      ..shader = RadialGradient(
        colors: [
          fairyMint.withValues(alpha: isHovered ? 0.14 : 0.06),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(0, size.height), radius: 54));
    canvas.drawCircle(Offset(0, size.height), 54, blWash);

    // Delicate corner firefly glints
    final alpha = 0.35 + glow * 0.55;
    canvas.drawCircle(Offset(size.width - 9, 9), 1.6, Paint()..color = gold.withValues(alpha: alpha));
    canvas.drawCircle(Offset(9, size.height - 9), 1.5, Paint()..color = fairyMint.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(covariant _FairyGladeCornerPainter oldDelegate) =>
      oldDelegate.glow != glow || oldDelegate.isHovered != isHovered;
}

class _MushroomFireflyEmblemPainter extends CustomPainter {
  final double glow;
  final Color gold;
  final Color fairyMint;
  final Color parchment;

  const _MushroomFireflyEmblemPainter({
    required this.glow,
    required this.gold,
    required this.fairyMint,
    required this.parchment,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.46;
    final stemTop = size.height * 0.52;
    final stemBot = size.height * 0.88;

    // Mushroom stem
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - 2.0, stemTop, cx + 2.0, stemBot),
        const Radius.circular(1.2),
      ),
      Paint()..color = parchment.withValues(alpha: 0.78),
    );

    // Glowing bioluminescent mushroom cap
    final cap = Path()
      ..moveTo(cx - 6.0, stemTop + 1.0)
      ..quadraticBezierTo(cx - 5.5, size.height * 0.14, cx, size.height * 0.16)
      ..quadraticBezierTo(cx + 5.5, size.height * 0.14, cx + 6.0, stemTop + 1.0)
      ..close();
    canvas.drawPath(
      cap,
      Paint()..color = Color.lerp(fairyMint.withValues(alpha: 0.85), fairyMint, glow)!,
    );

    // Tiny luminous cap spots
    canvas.drawCircle(Offset(cx - 2.0, size.height * 0.34), 0.9, Paint()..color = parchment);
    canvas.drawCircle(Offset(cx + 1.8, size.height * 0.38), 0.75, Paint()..color = parchment);

    // Tiny golden firefly hovering near upper-right of the mushroom
    final flyPos = Offset(size.width * 0.84, size.height * (0.24 - glow * 0.05));
    canvas.drawCircle(
      flyPos,
      2.4 + glow * 1.0,
      Paint()..color = gold.withValues(alpha: 0.25 + glow * 0.25),
    );
    canvas.drawCircle(flyPos, 1.25, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _MushroomFireflyEmblemPainter oldDelegate) =>
      oldDelegate.glow != glow;
}

class _FireflyVineDividerPainter extends CustomPainter {
  final bool isHovered;
  final Color gold;
  final Color fairyMint;

  const _FireflyVineDividerPainter({
    required this.isHovered,
    required this.gold,
    required this.fairyMint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final alpha = isHovered ? 0.78 : 0.40;

    final line = Paint()
      ..strokeWidth = 0.95
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          fairyMint.withValues(alpha: alpha),
          gold.withValues(alpha: alpha),
          fairyMint.withValues(alpha: alpha),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), line);

    // Central golden firefly dot
    canvas.drawCircle(
      Offset(cx, cy),
      isHovered ? 2.4 : 1.7,
      Paint()..color = gold.withValues(alpha: isHovered ? 0.95 : 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant _FireflyVineDividerPainter oldDelegate) =>
      oldDelegate.isHovered != isHovered;
}
