import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/pastel_project_card.dart';
import '../../routing/transitions/pastel_breeze_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildPastelFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 380),
    transitionBuilder: PastelBreezeTransition.builder,
    cardBuilder: (ctx, data) => PastelProjectCard(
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
      colors: [Color(0xFFFDF9FC), Color(0xFFF2EAF6)],
    ),
    appBarWrapper: (_, original) => _PastelAppBar(child: original),
    enableIconGlow: false,
    badgeLabel: '✦ PASTEL',
    badgeColor: const Color(0xFF5D4396),
    badgeTextColor: const Color(0xFFFFFDFF),
  );
}

class _PastelAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _PastelAppBar({required this.child});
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
                  Color(0xFFDDD0E6),
                  Color(0xFF5D4396),
                  Color(0xFFF4B3C4),
                  Color(0xFF9DD9B9),
                  Color(0xFFDDD0E6),
                ],
              ),
            ),
          ),
        ],
      );
}
