import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/autumn_harvest_project_card.dart';
import '../../routing/transitions/autumn_leaf_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildAutumnHarvestFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: AutumnLeafTransition.builder,
    cardBuilder: (ctx, data) => AutumnHarvestProjectCard(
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
      colors: [Color(0xFFFCF6EC), Color(0xFFF6E9D6)],
    ),
    appBarWrapper: (_, original) => _AutumnHarvestAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ HARVEST',
    badgeColor: const Color(0xFFA63B12),
    badgeTextColor: const Color(0xFFFFFBF4),
  );
}

class _AutumnHarvestAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AutumnHarvestAppBar({required this.child});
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
                  Color(0xFFDECAB0),
                  Color(0xFFA63B12),
                  Color(0xFFD98A1C),
                  Color(0xFF3E6435),
                  Color(0xFFDECAB0),
                ],
              ),
            ),
          ),
        ],
      );
}
