import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/monochrome_project_card.dart';
import '../../routing/transitions/monochrome_shutter_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildMonochromeFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: MonochromeShutterTransition.builder,
    cardBuilder: (ctx, data) => MonochromeProjectCard(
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
      colors: [Color(0xFF0A0A0B), Color(0xFF18181B)],
    ),
    appBarWrapper: (_, original) => _MonochromeAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '◇ MONO',
    badgeColor: const Color(0xFFFFFFFF),
    badgeTextColor: const Color(0xFF0A0A0B),
  );
}

class _MonochromeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _MonochromeAppBar({required this.child});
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
                  Color(0xFF35353A),
                  Color(0xFFE2E2E6),
                  Color(0xFFFFFFFF),
                  Color(0xFFE2E2E6),
                  Color(0xFF35353A),
                ],
              ),
            ),
          ),
        ],
      );
}
