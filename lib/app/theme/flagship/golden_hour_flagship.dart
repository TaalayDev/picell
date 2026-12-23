import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/golden_hour_project_card.dart';
import '../../routing/transitions/golden_hour_sunbeam_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildGoldenHourFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: GoldenHourSunbeamTransition.builder,
    cardBuilder: (ctx, data) => GoldenHourProjectCard(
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
      colors: [Color(0xFFFFF9EE), Color(0xFFFAF0DC)],
    ),
    appBarWrapper: (_, original) => _GoldenHourAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ GOLDEN',
    badgeColor: const Color(0xFF945308),
    badgeTextColor: const Color(0xFFFFFDFA),
  );
}

class _GoldenHourAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _GoldenHourAppBar({required this.child});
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
                  Color(0xFFE7D0B0),
                  Color(0xFF945308),
                  Color(0xFFEAAB36),
                  Color(0xFFAC362B),
                  Color(0xFFE7D0B0),
                ],
              ),
            ),
          ),
        ],
      );
}
