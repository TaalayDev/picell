import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/sunset_project_card.dart';
import '../../routing/transitions/sunset_alpenglow_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildSunsetFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: SunsetAlpenglowTransition.builder,
    cardBuilder: (ctx, data) => SunsetProjectCard(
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
      colors: [Color(0xFFFFF8F5), Color(0xFFF9E4DC)],
    ),
    appBarWrapper: (_, original) => _SunsetAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ SUNSET',
    badgeColor: const Color(0xFFB83227),
    badgeTextColor: const Color(0xFFFFFBFA),
  );
}

class _SunsetAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SunsetAppBar({required this.child});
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
                  Color(0xFFEAC2B8),
                  Color(0xFFB83227),
                  Color(0xFFF28B5B),
                  Color(0xFF6F2873),
                  Color(0xFFEAC2B8),
                ],
              ),
            ),
          ),
        ],
      );
}
