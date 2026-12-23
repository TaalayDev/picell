import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/dreamscape_project_card.dart';
import '../../routing/transitions/dreamscape_cloud_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildDreamscapeFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: DreamscapeCloudTransition.builder,
    cardBuilder: (ctx, data) => DreamscapeProjectCard(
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
      colors: [Color(0xFFFAF6FF), Color(0xFFF4EAFF)],
    ),
    appBarWrapper: (_, original) => _DreamscapeAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ DREAM',
    badgeColor: const Color(0xFF6E3BA8),
    badgeTextColor: const Color(0xFFFFFFFF),
  );
}

class _DreamscapeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _DreamscapeAppBar({required this.child});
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
                  Color(0xFFDFCEF2),
                  Color(0xFF6E3BA8),
                  Color(0xFFB4275E),
                  Color(0xFF5D9CE6),
                  Color(0xFFDFCEF2),
                ],
              ),
            ),
          ),
        ],
      );
}
