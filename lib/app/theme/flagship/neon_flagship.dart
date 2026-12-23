import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/neon_project_card.dart';
import '../../routing/transitions/neon_tube_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildNeonFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: NeonTubeTransition.builder,
    cardBuilder: (ctx, data) => NeonProjectCard(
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
      colors: [Color(0xFF090A16), Color(0xFF161934)],
    ),
    appBarWrapper: (_, original) => _NeonAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF2BFFA8),
    iconGlowRadius: 8,
    badgeLabel: '✦ NEON',
    badgeColor: const Color(0xFF2BFFA8),
    badgeTextColor: const Color(0xFF051610),
  );
}

class _NeonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _NeonAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 1.5);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 1.5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF313666),
                  Color(0xFF2BFFA8),
                  Color(0xFFFF5CF0),
                  Color(0xFF53C9FF),
                  Color(0xFF313666),
                ],
              ),
            ),
          ),
        ],
      );
}
