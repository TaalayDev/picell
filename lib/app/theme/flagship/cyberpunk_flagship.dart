import 'package:flutter/material.dart';

import '../../../ui/widgets/project/flagship/cyberpunk_project_card.dart';
import '../../routing/transitions/cyberpunk_scan_transition.dart';
import 'flagship_config.dart';

FlagshipConfig buildCyberpunkFlagshipConfig() {
  return FlagshipConfig(
    isFlagship: true,
    transitionDuration: const Duration(milliseconds: 340),
    transitionBuilder: CyberpunkScanTransition.builder,
    cardBuilder: (ctx, data) => CyberpunkProjectCard(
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
      colors: [Color(0xFF080A12), Color(0xFF141A2E)],
    ),
    appBarWrapper: (_, original) => _CyberpunkAppBar(child: original),
    enableIconGlow: true,
    iconGlowColor: const Color(0xFF2CE8F5),
    iconGlowRadius: 8,
    badgeLabel: '◈ CYBER',
    badgeColor: const Color(0xFF2CE8F5),
    badgeTextColor: const Color(0xFF06131A),
  );
}

class _CyberpunkAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _CyberpunkAppBar({required this.child});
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
                  Color(0xFF2A3554),
                  Color(0xFF2CE8F5),
                  Color(0xFFFF4D79),
                  Color(0xFFF7D547),
                  Color(0xFF2A3554),
                ],
              ),
            ),
          ),
        ],
      );
}
