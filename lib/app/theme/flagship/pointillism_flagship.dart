import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/pointillism_project_card.dart';
import '../../routing/transitions/pointillism_stipple_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildPointillismFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: PointillismStippleTransition.builder,
    cardBuilder: (ctx, data) => PointillismProjectCard(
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
      colors: [Color(0xFFFAF6EE), Color(0xFFEFE7D8)],
    ),
    appBarWrapper: (_, original) => _PointillismAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '● SEURAT',
    badgeColor: const Color(0xFF2E548E),
    badgeTextColor: const Color(0xFFFAF7F0),
  );
}

class _PointillismAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PointillismAppBar({required this.child});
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
            child: CustomPaint(painter: _SeuratRibbonPainter()),
          ),
        ],
      );
}

class _SeuratRibbonPainter extends CustomPainter {
  const _SeuratRibbonPainter();

  static const List<Color> _dots = [
    Color(0xFF2E548E),
    Color(0xFF4B84C4),
    Color(0xFF4D8A5A),
    Color(0xFFE0B43E),
    Color(0xFFD86730),
    Color(0xFFC45A72),
    Color(0xFF7C62A6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEFE7D8));

    final paint = Paint()..style = PaintingStyle.fill;
    final cy = size.height * 0.5;
    var i = 0;
    for (var x = 3.0; x < size.width; x += 6.5) {
      paint.color = _dots[i % _dots.length].withValues(alpha: 0.82);
      canvas.drawCircle(Offset(x, cy), 1.3, paint);
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _SeuratRibbonPainter oldDelegate) => false;
}
