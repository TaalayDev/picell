import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/forest_project_card.dart';
import '../../routing/transitions/forest_canopy_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildForestFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: ForestCanopyTransition.builder,
    cardBuilder: (ctx, data) => ForestProjectCard(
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
      colors: [Color(0xFFF8FAF4), Color(0xFFE6EFE0)],
    ),
    appBarWrapper: (_, original) => _ForestAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '🌿 FOREST',
    badgeColor: const Color(0xFF246A35),
    badgeTextColor: Colors.white,
  );
}

class _ForestAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ForestAppBar({required this.child});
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
                  Color(0xFF246A35),
                  Color(0xFFC99728),
                  Color(0xFF93B396),
                ],
              ),
            ),
          ),
        ],
      );
}
