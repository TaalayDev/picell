import 'package:flutter/material.dart';

import '../pv/pv.dart';

/// Shimmer placeholder shaped like the Resume card and the project grid.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key, required this.layout});

  final PvHomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final columns = switch (layout) {
      PvHomeLayout.phone => 2,
      PvHomeLayout.compact => 3,
      PvHomeLayout.rail => 4,
    };
    return Padding(
      padding: EdgeInsets.all(layout == PvHomeLayout.rail ? PvSpace.huge : PvSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PvShimmerBox(height: layout == PvHomeLayout.phone ? 220 : 120, radius: PvRadius.card),
          const SizedBox(height: PvSpace.xl),
          const PvShimmerBox(width: 140, height: 18, radius: 4),
          const SizedBox(height: PvSpace.lg),
          Row(
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) const SizedBox(width: PvSpace.md),
                const Expanded(
                  child: AspectRatio(aspectRatio: 1, child: PvShimmerBox(radius: PvRadius.thumb)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
