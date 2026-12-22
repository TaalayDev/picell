import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:picell/data.dart';

import '../../../../app/theme/cherry_blossom.dart' show createSakuraPetalUnitPath;
import '../../../../core.dart';
import '../../../../l10n/strings.dart';
import '../../dialogs/rename_project_dialog.dart';
import '../project_thumbnail.dart';

/// CherryBlossom flagship card.
///
/// Features crisp warm-washi paper styling, sumi-plum title typography,
/// true-color framed artwork thumbnail (no color-tinting wash), notched sakura
/// petal accents with a gentle hover flutter, and animation frame / sync pills.
class CherryBlossomProjectCard extends HookWidget {
  final Project project;
  final Function(Project)? onTapProject;
  final Function(Project)? onDeleteProject;
  final Function(Project)? onEditProject;
  final Function(Project)? onUploadProject;
  final Function(Project)? onUpdateProject;
  final Function(Project)? onDeleteCloudProject;

  const CherryBlossomProjectCard({
    super.key,
    required this.project,
    this.onTapProject,
    this.onDeleteProject,
    this.onEditProject,
    this.onUploadProject,
    this.onUpdateProject,
    this.onDeleteCloudProject,
  });

  static const _sakuraBlush = Color(0xFFFFB7C8);
  static const _sakuraRose = Color(0xFFC4436C);
  static const _matcha = Color(0xFF2F7D67);
  static const _ink = Color(0xFF2D1B22);
  static const _inkMuted = Color(0xFF6B4D58);
  static const _paperTop = Color(0xFFFFFFFF);
  static const _paperBottom = Color(0xFFFFF8FA);
  static const _frameBorder = Color(0xFFEBD7DF);

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final hoverController = useAnimationController(
      duration: const Duration(milliseconds: 180),
    );
    final petalController = useAnimationController(
      duration: const Duration(milliseconds: 1100),
    );

    final staticPetals = useMemoized(() {
      final rng = math.Random(project.id.hashCode ^ 0x5A4B);
      return List.generate(
        4,
        (i) => _PetalPos(
          x: 0.56 + (i * 0.12) + rng.nextDouble() * 0.04,
          y: 0.05 + rng.nextDouble() * 0.16,
          angle: rng.nextDouble() * 2 * math.pi,
          size: 7.0 + rng.nextDouble() * 4.5,
          tint: rng.nextDouble(),
        ),
      );
    }, [project.id]);

    return MouseRegion(
      onEnter: (_) {
        if (!reducedMotion) {
          hoverController.forward();
          petalController.forward(from: 0);
        } else {
          hoverController.value = 1.0;
        }
      },
      onExit: (_) {
        if (!reducedMotion) {
          hoverController.reverse();
        } else {
          hoverController.value = 0.0;
        }
      },
      child: AnimatedBuilder(
        animation: hoverController,
        builder: (context, child) {
          final v = hoverController.value;
          final blur = lerpDouble(8.0, 16.0, v);
          final translateY = reducedMotion ? 0.0 : lerpDouble(0.0, -2.5, v);
          final borderColor = Color.lerp(_frameBorder, _sakuraRose.withValues(alpha: 0.55), v)!;

          return Transform.translate(
            offset: Offset(0, translateY),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_paperTop, _paperBottom],
                ),
                border: Border.all(color: borderColor, width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: _sakuraRose.withValues(alpha: 0.08 + v * 0.10),
                    blurRadius: blur,
                    offset: Offset(0, 3 + v * 2),
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            splashColor: _sakuraBlush.withValues(alpha: 0.25),
            highlightColor: _sakuraBlush.withValues(alpha: 0.12),
            onTap: () => onTapProject?.call(project),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ───────────────────────────────────────────────
                  Row(
                    children: [
                      const Text(
                        '✿ ',
                        style: TextStyle(fontSize: 11, color: _sakuraRose, height: 1),
                      ),
                      Expanded(
                        child: Text(
                          project.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _ink,
                            fontSize: MediaQuery.sizeOf(context).adaptiveValue(
                              12.0,
                              {ScreenSize.md: 13.5, ScreenSize.lg: 14.5},
                            ),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      if (project.isCloudSynced)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: _matcha.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _matcha.withValues(alpha: 0.35)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Feather.cloud, size: 9, color: _matcha),
                              SizedBox(width: 3),
                              Text(
                                'SYNC',
                                style: TextStyle(
                                  color: _matcha,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      PopupMenuButton<String>(
                        icon: const Icon(Feather.more_vertical, size: 17, color: _inkMuted),
                        style: IconButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(24, 24),
                        ),
                        itemBuilder: (_) => _buildMenuItems(context),
                        onSelected: (v) => _handle(context, v),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ── Framed artwork thumbnail + notched sakura petals ──────
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: _frameBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: project.width / project.height,
                          child: ProjectThumbnailWidget(project: project),
                        ),
                        // Subtle resting notched petals in upper-right corner.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _StaticPetalPainter(petals: staticPetals),
                            ),
                          ),
                        ),
                        // Gentle petal drift on hover.
                        Positioned.fill(
                          child: IgnorePointer(
                            child: AnimatedBuilder(
                              animation: petalController,
                              builder: (_, __) => CustomPaint(
                                painter: _AnimatedPetalPainter(
                                  progress: petalController.value,
                                  petals: staticPetals,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Metadata chips ───────────────────────────────────────
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _SakuraChip(
                          label: '${project.width}×${project.height}',
                          icon: Feather.grid,
                          accent: _sakuraRose,
                        ),
                        const SizedBox(width: 6),
                        _SakuraChip(
                          label: _formatLastEdited(context, project.editedAt),
                          icon: Feather.clock,
                          accent: _inkMuted,
                        ),
                        if (project.frames.length > 1) ...[
                          const SizedBox(width: 6),
                          _SakuraChip(
                            label: '${project.frames.length}F',
                            icon: Feather.film,
                            accent: _matcha,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return [
      PopupMenuItem(
        value: 'rename',
        child: Row(children: [
          const Icon(Feather.edit_2, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).rename),
        ]),
      ),
      PopupMenuItem(
        value: 'edit',
        child: Row(children: [
          const Icon(Feather.edit, size: 16),
          const SizedBox(width: 8),
          Text(Strings.of(context).edit),
        ]),
      ),
      if (project.isCloudSynced)
        const PopupMenuItem(
          value: 'update',
          child: Row(children: [
            Icon(Feather.upload_cloud, size: 16),
            SizedBox(width: 8),
            Text('Resync'),
          ]),
        )
      else if (project.remoteId == null)
        const PopupMenuItem(
          value: 'upload',
          child: Row(children: [
            Icon(Feather.upload, size: 16),
            SizedBox(width: 8),
            Text('Sync to cloud'),
          ]),
        ),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'delete',
        child: Row(children: [
          Icon(Feather.trash_2, size: 16, color: errorColor),
          const SizedBox(width: 8),
          Text(Strings.of(context).delete, style: TextStyle(color: errorColor)),
        ]),
      ),
    ];
  }

  void _handle(BuildContext context, String value) {
    switch (value) {
      case 'edit':
        onTapProject?.call(project);
      case 'rename':
        showDialog(
          context: context,
          builder: (_) => RenameProjectDialog(
            onRename: (name) => onEditProject?.call(project.copyWith(name: name)),
          ),
        );
      case 'delete':
        onDeleteProject?.call(project);
      case 'upload':
        onUploadProject?.call(project);
      case 'update':
        onUpdateProject?.call(project);
    }
  }

  String _formatLastEdited(BuildContext context, DateTime lastEdited) {
    final diff = DateTime.now().difference(lastEdited);
    if (diff.inDays > 0) return '${diff.inDays}d';
    if (diff.inHours > 0) return '${diff.inHours}h';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m';
    return Strings.of(context).justNow;
  }
}

double lerpDouble(double a, double b, double t) => a + (b - a) * t;

class _PetalPos {
  final double x, y, angle, size, tint;
  const _PetalPos({
    required this.x,
    required this.y,
    required this.angle,
    required this.size,
    required this.tint,
  });
}

class _SakuraChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;

  const _SakuraChip({
    required this.label,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StaticPetalPainter extends CustomPainter {
  final List<_PetalPos> petals;
  _StaticPetalPainter({required this.petals});

  static final Path _unitPetal = createSakuraPetalUnitPath();
  static const _blush = Color(0xFFFFB7C8);
  static const _rose = Color(0xFFE3789B);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in petals) {
      paint.color = Color.lerp(_blush, _rose, p.tint * 0.45)!.withValues(alpha: 0.42);
      canvas.save();
      canvas.translate(p.x * size.width, p.y * size.height);
      canvas.rotate(p.angle);
      canvas.scale(p.size * 0.72, p.size);
      canvas.drawPath(_unitPetal, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StaticPetalPainter old) => old.petals != petals;
}

class _AnimatedPetalPainter extends CustomPainter {
  final double progress;
  final List<_PetalPos> petals;
  _AnimatedPetalPainter({required this.progress, required this.petals});

  static final Path _unitPetal = createSakuraPetalUnitPath();
  static const _blush = Color(0xFFFFB7C8);
  static const _rose = Color(0xFFE3789B);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < petals.length; i++) {
      final p = petals[i];
      final offset = progress * size.height * 0.34;
      final opacity = math.sin(progress * math.pi).clamp(0.0, 1.0);
      final flutter = 0.45 + 0.55 * math.cos(progress * math.pi * 2 + i).abs();
      paint.color = Color.lerp(_blush, _rose, p.tint * 0.5)!.withValues(alpha: opacity * 0.65);

      canvas.save();
      canvas.translate(
        p.x * size.width + math.sin(progress * math.pi * 1.5 + i) * 10,
        p.y * size.height + offset,
      );
      canvas.rotate(p.angle + progress * math.pi * 0.65);
      canvas.scale(p.size * 0.75 * flutter, p.size);
      canvas.drawPath(_unitPetal, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_AnimatedPetalPainter old) => old.progress != progress;
}
