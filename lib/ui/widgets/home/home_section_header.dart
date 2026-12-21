import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../pv/pv.dart';

/// A home section title with an optional item count and trailing action.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title, this.count, this.trailing});

  final String title;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.atelier
                          ? Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 16,
                              color: Atelier.brass,
                              shadows: const [Shadow(offset: Offset(0, 1), color: Colors.black)])
                          : pv.body(size: 17, weight: FontWeight.w600),
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: PvSpace.sm),
                  Text('$count', style: pv.pixelAccent(size: 13, color: pv.textSecondary)),
                ],
              ],
            ),
          ),
          if (context.atelier) const SizedBox(width: 24, child: Divider(indent: 4, endIndent: 4, color: Atelier.rim)),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
