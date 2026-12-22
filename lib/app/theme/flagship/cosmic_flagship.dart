import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/cosmic_project_card.dart';
import '../../routing/transitions/cosmic_warp_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCosmicFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    cardBuilder: (ctx, data) => CosmicProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    transitionBuilder: CosmicWarpTransition.builder,
    appBarGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF120B2E),
        Color(0xFF1E255C),
        Color(0xFF08213A),
      ],
    ),
    appBarWrapper: (_, original) => _CosmicAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF00D9FF),
    iconGlowRadius: 12,
    badgeLabel: '✦ COSMIC',
    badgeColor: const Color(0xFFFF7847),
    badgeTextColor: const Color(0xFF120B2E),
  );
}

class _CosmicAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CosmicAppBar({required this.child});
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
                colors: [Color(0xFFFF7847), Color(0xFF7A6BFF), Color(0xFF00D9FF)],
              ),
            ),
          ),
        ],
      );
}
