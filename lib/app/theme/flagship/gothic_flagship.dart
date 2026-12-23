import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/gothic_project_card.dart';
import '../../routing/transitions/gothic_veil_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildGothicFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: GothicVeilTransition.builder,
    cardBuilder: (ctx, data) => GothicProjectCard(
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
      colors: [Color(0xFF0C0B10), Color(0xFF1B1724)],
    ),
    appBarWrapper: (_, original) => _GothicAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFFE0C263),
    iconGlowRadius: 8,
    badgeLabel: '❖ GOTHIC',
    badgeColor: const Color(0xFFE0C263),
    badgeTextColor: const Color(0xFF161108),
  );
}

class _GothicAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _GothicAppBar({required this.child});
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
                  Color(0xFF352F42),
                  Color(0xFFE8687B),
                  Color(0xFFE0C263),
                  Color(0xFFE8687B),
                  Color(0xFF352F42),
                ],
              ),
            ),
          ),
        ],
      );
}
