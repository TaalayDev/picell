import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/candy_carnival_project_card.dart';
import '../../routing/transitions/candy_bounce_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCandyCarnivalFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: CandyBounceTransition.builder,
    cardBuilder: (ctx, data) => CandyCarnivalProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    // Light strawberry-vanilla gradient keeps dark plum AppBar text > 12:1 contrast.
    appBarGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFF8FB), Color(0xFFFFF1E8)],
    ),
    appBarWrapper: (_, original) => _CandyRibbonAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: 'SWEET',
    badgeColor: const Color(0xFFD62472),
    badgeTextColor: Colors.white,
  );
}

class _CandyRibbonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CandyRibbonAppBar({required this.child});
  final PreferredSizeWidget child;

  static const double _ribbonHeight = 2.0;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + _ribbonHeight);

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          Container(
            height: _ribbonHeight,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFD62472),
                  Color(0xFFFFCA58),
                  Color(0xFF0E807C),
                ],
              ),
            ),
          ),
        ],
      );
}
