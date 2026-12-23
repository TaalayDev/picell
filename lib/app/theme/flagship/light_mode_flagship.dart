import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/light_mode_project_card.dart';
import '../../routing/transitions/light_mode_sheen_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildLightModeFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 300),
    transitionBuilder: LightModeSheenTransition.builder,
    cardBuilder: (ctx, data) => LightModeProjectCard(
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
      colors: [Color(0xFFFFFFFF), Color(0xFFEFF5F3)],
    ),
    appBarWrapper: (_, original) => _LightModeAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '☀ LIGHT',
    badgeColor: const Color(0xFF0E7343),
    badgeTextColor: const Color(0xFFFFFFFF),
  );
}

class _LightModeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _LightModeAppBar({required this.child});
  final PreferredSizeWidget child;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + 1.25);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: 1.25,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFD0DDD8),
                  Color(0xFF0E7343),
                  Color(0xFF3B52B8),
                  Color(0xFFD0DDD8),
                ],
              ),
            ),
          ),
        ],
      );
}
