import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/strings.dart';
import '../pv/pv.dart';
import '../trial_banner.dart';
import 'home_brand.dart';

/// Phone and compact header: brand, trial chip, theme and account.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, required this.height, required this.onTheme, required this.account});

  final double height;
  final VoidCallback onTheme;
  final Widget account;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: height,
        child: Padding(
          // Narrow desktop windows put the macOS buttons beside the brand.
          padding: EdgeInsets.only(left: PvSpace.lgPlus + pvWindowButtonsInset * 3, right: PvSpace.sm),
          child: Row(
            children: [
              const HomeBrand(),
              const SizedBox(width: 10),
              const Expanded(child: Align(alignment: Alignment.centerLeft, child: TrialBanner())),
              IconButton(
                tooltip: Strings.of(context).chooseTheme,
                icon: Icon(Icons.palette_outlined, color: context.pv.textSecondary),
                onPressed: onTheme,
              ),
              account,
            ],
          ),
        ),
      ),
    );
  }
}
