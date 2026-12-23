import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/midnight_project_card.dart';
import '../../routing/transitions/midnight_starlight_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildMidnightFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: MidnightStarlightTransition.builder,
    cardBuilder: (ctx, data) => MidnightProjectCard(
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
      colors: [Color(0xFF060A17), Color(0xFF121D3A)],
    ),
    appBarWrapper: (_, original) => _MidnightAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF95A8FF),
    iconGlowRadius: 8,
    badgeLabel: '✦ MIDNIGHT',
    badgeColor: const Color(0xFF95A8FF),
    badgeTextColor: const Color(0xFF070C1E),
  );
}

class _MidnightAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _MidnightAppBar({required this.child});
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
                  Color(0xFF162242),
                  Color(0xFF95A8FF),
                  Color(0xFF4CEAD6),
                  Color(0xFF95A8FF),
                  Color(0xFF162242),
                ],
              ),
            ),
          ),
        ],
      );
}
