import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/rose_quartz_garden_project_card.dart';
import '../../routing/transitions/rose_quartz_shimmer_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildRoseQuartzGardenFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: RoseQuartzShimmerTransition.builder,
    cardBuilder: (ctx, data) => RoseQuartzGardenProjectCard(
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
      colors: [Color(0xFFFFF9FA), Color(0xFFF7E5EB)],
    ),
    appBarWrapper: (_, original) => _RoseQuartzGardenAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ QUARTZ',
    badgeColor: const Color(0xFF9E2D56),
    badgeTextColor: const Color(0xFFFFFBFC),
  );
}

class _RoseQuartzGardenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _RoseQuartzGardenAppBar({required this.child});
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
                  Color(0xFFE4C2CD),
                  Color(0xFF9E2D56),
                  Color(0xFFE58AA6),
                  Color(0xFF1F6B56),
                  Color(0xFFE4C2CD),
                ],
              ),
            ),
          ),
        ],
      );
}
