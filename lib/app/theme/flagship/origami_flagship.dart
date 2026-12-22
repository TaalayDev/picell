import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/origami_project_card.dart';
import '../../routing/transitions/origami_fold_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildOrigamiFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: OrigamiFoldTransition.builder,
    cardBuilder: (ctx, data) => OrigamiProjectCard(
      project: data.project,
      onTapProject: data.onTapProject,
      onDeleteProject: data.onDeleteProject,
      onEditProject: data.onEditProject,
      onUploadProject: data.onUploadProject,
      onUpdateProject: data.onUpdateProject,
      onDeleteCloudProject: data.onDeleteCloudProject,
    ),
    appBarGradient: const LinearGradient(
      colors: [Color(0xFFFAFAF8), Color(0xFFEDE7DC)],
    ),
    appBarWrapper: (_, original) => _OrigamiAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '折り FOLD',
    badgeColor: const Color(0xFF4A7362),
    badgeTextColor: Colors.white,
  );
}

class _OrigamiAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _OrigamiAppBar({required this.child});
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
                colors: [Color(0xFF4A7362), Color(0xFFDDD4C9), Color(0xFFB84C6E)],
              ),
            ),
          ),
        ],
      );
}
