import 'package:flutter/material.dart';

import '../../../providers/home_tab_provider.dart';

/// Keeps every visited tab alive, so each holds its scroll position, and
/// fades between them. A tab is first built when it is first opened.
class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key, required this.current, required this.builder});

  final HomeTab current;
  final Widget Function(HomeTab tab) builder;

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 160), value: 1);
  final _visited = <HomeTab>{};

  @override
  void didUpdateWidget(HomeTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current) _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _visited.add(widget.current);
    return FadeTransition(
      opacity: _fade,
      child: IndexedStack(
        index: widget.current.index,
        sizing: StackFit.expand,
        children: [
          for (final tab in HomeTab.values)
            TickerMode(
              enabled: tab == widget.current,
              child: _visited.contains(tab) ? widget.builder(tab) : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
