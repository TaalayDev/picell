import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/art_nouveau_project_card.dart';
import '../../routing/transitions/art_nouveau_bloom_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildArtNouveauFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: ArtNouveauBloomTransition.builder,
    cardBuilder: (ctx, data) => ArtNouveauProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    appBarGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFBF6EA), Color(0xFFEFE4CB)],
    ),
    appBarWrapper: (_, original) => _ArtNouveauAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '❦ MUCHA',
    badgeColor: const Color(0xFF1F5B63),
    badgeTextColor: const Color(0xFFFAF5EA),
  );
}

class _ArtNouveauAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ArtNouveauAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 2.5);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(
            height: 2.5,
            width: double.infinity,
            child: CustomPaint(painter: _WhiplashWaveHairlinePainter()),
          ),
        ],
      );
}

class _WhiplashWaveHairlinePainter extends CustomPainter {
  const _WhiplashWaveHairlinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEFE4CB));

    final path = Path();
    const wavelength = 36.0;
    final cy = size.height * 0.5;
    path.moveTo(0, cy);
    for (var x = 0.0; x <= size.width; x += 4.0) {
      final y = cy + math.sin((x / wavelength) * math.pi * 2.0) * 0.85;
      path.lineTo(x, y);
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF1F5B63),
          Color(0xFFC9A24B),
          Color(0xFFA65261),
          Color(0xFFC9A24B),
          Color(0xFF1F5B63),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _WhiplashWaveHairlinePainter oldDelegate) => false;
}
