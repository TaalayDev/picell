import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../../config/assets.dart';

/// The app icon and wordmark.
class HomeBrand extends StatelessWidget {
  const HomeBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.asset(
            Assets.images.logo,
            width: 28,
            height: 28,
            filterQuality: FilterQuality.none,
          ),
        ),
        const SizedBox(width: 10),
        Text('picell', style: pv.pixelAccent(size: 20)),
      ],
    );
  }
}
