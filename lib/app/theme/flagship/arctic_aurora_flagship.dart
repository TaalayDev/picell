import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/arctic_aurora_project_card.dart';
import '../../routing/transitions/arctic_aurora_ribbon_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildArcticAuroraFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: ArcticAuroraRibbonTransition.builder,
    cardBuilder: (ctx, data) => ArcticAuroraProjectCard(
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
      colors: [Color(0xFFF4FCFB), Color(0xFFE4F4F7)],
    ),
    appBarWrapper: (_, original) => _ArcticAuroraAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ AURORA',
    badgeColor: const Color(0xFF066E59),
    badgeTextColor: const Color(0xFFFAFEFD),
  );
}

class _ArcticAuroraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ArcticAuroraAppBar({required this.child});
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
                  Color(0xFFBDDFE6),
                  Color(0xFF066E59),
                  Color(0xFF2CC4EC),
                  Color(0xFF0D5E8C),
                  Color(0xFFBDDFE6),
                ],
              ),
            ),
          ),
        ],
      );
}
