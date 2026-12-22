import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/cherry_blossom_project_card.dart';
import '../../routing/transitions/cherry_petal_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCherryBlossomFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 360),
    transitionBuilder: CherryPetalTransition.builder,
    cardBuilder: (ctx, data) => CherryBlossomProjectCard(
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
      colors: [Color(0xFFFFFDFD), Color(0xFFFCF0F4)],
    ),
    appBarWrapper: (_, original) => _SakuraAppBar(child: original),
    enableIconGlow: false,
    iconGlowColor: const Color(0xFFC4436C),
    iconGlowRadius: 6,
    badgeLabel: '桜 SAKURA',
    badgeColor: const Color(0xFFC4436C),
    badgeTextColor: Colors.white,
  );
}

/// Wraps an [AppBar] with a delicate 1.5px sakura petal hairline gradient
/// along its bottom edge.
class _SakuraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _SakuraAppBar({required this.child});

  final PreferredSizeWidget child;

  static const double _accentHeight = 1.5;

  @override
  Size get preferredSize => Size(child.preferredSize.width, child.preferredSize.height + _accentHeight);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        Container(
          height: _accentHeight,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFF5C2D1),
                Color(0xFFC4436C),
                Color(0xFFF5C2D1),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
