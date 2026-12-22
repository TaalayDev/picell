import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/stained_glass_project_card.dart';
import '../../routing/transitions/stained_glass_light_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildStainedGlassFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: StainedGlassLightTransition.builder,
    cardBuilder: (ctx, data) => StainedGlassProjectCard(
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
      colors: [Color(0xFF0D0C14), Color(0xFF201B30)],
    ),
    appBarWrapper: (_, original) => _StainedGlassAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFF2C14E),
    iconGlowRadius: 8,
    badgeLabel: '✦ ROSE',
    badgeColor: const Color(0xFFF0526E),
    badgeTextColor: const Color(0xFF14080D),
  );
}

class _StainedGlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StainedGlassAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 3.0);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(
            height: 3.0,
            width: double.infinity,
            child: CustomPaint(painter: _LeadedGlassStripPainter()),
          ),
        ],
      );
}

class _LeadedGlassStripPainter extends CustomPainter {
  const _LeadedGlassStripPainter();

  static const List<Color> _panes = [
    Color(0xFFF0526E),
    Color(0xFF3E7BD6),
    Color(0xFFF2C14E),
    Color(0xFF349D6E),
    Color(0xFF9356D1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0A090F));

    const segW = 20.0;
    const came = 2.0;
    final fill = Paint()..style = PaintingStyle.fill;
    var i = 0;
    for (var x = 0.0; x < size.width; x += segW) {
      final w = (segW - came).clamp(0.0, size.width - x);
      if (w <= 0) break;
      fill.color = _panes[i % _panes.length].withValues(alpha: 0.85);
      canvas.drawRect(Rect.fromLTWH(x, 0.5, w, size.height - 1.0), fill);
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _LeadedGlassStripPainter oldDelegate) => false;
}
