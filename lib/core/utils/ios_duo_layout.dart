import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Describes how top chrome (such as the editor's tab bar) can share the top
/// horizontal band on iPhone Duo when `UIVerticalBarBehavior.disabled` places
/// the circular status bar + punch-hole camera cluster in the top-right corner.
@immutable
class DuoTopBarMetrics {
  const DuoTopBarMetrics({
    required this.topOffset,
    required this.bottomPadding,
    required this.trailingClearance,
  });

  /// Vertical offset from the physical top edge so the inline bar aligns with
  /// the status bar cluster (and clears the top corner radius).
  final double topOffset;

  /// Breathing room below the inline bar so the next toolbar clears the
  /// hardware camera cutout.
  final double bottomPadding;

  /// Physical right-edge width occupied by the status bar + camera cutout.
  final double trailingClearance;

  @override
  bool operator ==(Object other) =>
      other is DuoTopBarMetrics &&
      other.topOffset == topOffset &&
      other.bottomPadding == bottomPadding &&
      other.trailingClearance == trailingClearance;

  @override
  int get hashCode => Object.hash(topOffset, bottomPadding, trailingClearance);
}

/// Provides [DuoTopBarMetrics] down the widget tree when the current viewport
/// matches iPhone Duo's oversized horizontal status-bar top inset.
class DuoLayoutScope extends InheritedWidget {
  const DuoLayoutScope({
    super.key,
    required this.topBarMetrics,
    required super.child,
  });

  final DuoTopBarMetrics? topBarMetrics;

  static DuoTopBarMetrics? topBarMetricsOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<DuoLayoutScope>()?.topBarMetrics;
  }

  @override
  bool updateShouldNotify(DuoLayoutScope oldWidget) => topBarMetrics != oldWidget.topBarMetrics;
}

/// Normalizes iOS 27.1+ iPhone Duo's oversized top safe-area inset when
/// `UIVerticalBarBehavior.disabled` moves the vertical bar to the top axis.
///
/// Standard iPhones report `padding.top <= 62 pt` (Dynamic Island), whereas
/// iPhone Duo reports `~70–82 pt` even though the status bar ends at `~55–58 pt`
/// and the outer punch-hole camera ends at `~65 pt`. Trimming that excess dead
/// margin keeps every screen compact while preserving full clearance for the
/// camera and status bar, and exposes [DuoTopBarMetrics] so top tab strips can
/// sit inline beside the top-right status cluster.
class IosDuoMediaQueryAdapter extends StatelessWidget {
  const IosDuoMediaQueryAdapter({
    super.key,
    required this.child,
    this.platformOverride,
  });

  final Widget child;
  @visibleForTesting
  final TargetPlatform? platformOverride;

  /// Standard iPhones max out at 62 pt (Dynamic Island). Anything above 66 pt
  /// on iOS comes from iPhone Duo's horizontal bar region (~70–82 pt).
  static const double _duoTopInsetThreshold = 66.0;
  static const double _normalizedOuterTopInset = 62.0;
  static const double _normalizedInnerLandscapeTopInset = 58.0;

  @override
  Widget build(BuildContext context) {
    final platform = platformOverride ?? defaultTargetPlatform;
    final data = MediaQuery.maybeOf(context);
    if (kIsWeb || platform != TargetPlatform.iOS || data == null) {
      return child;
    }

    final rawTop = data.padding.top;
    if (rawTop <= _duoTopInsetThreshold) {
      return child;
    }

    final size = data.size;
    final isWideLandscape = size.width > size.height && size.width >= 750;
    final normalizedTop = isWideLandscape ? _normalizedInnerLandscapeTopInset : _normalizedOuterTopInset;

    DuoTopBarMetrics? topBarMetrics;
    if (data.padding.left == 0 && data.padding.right == 0) {
      if (isWideLandscape) {
        // Inner display landscape (e.g. 890x626 pt): status bar occupies the
        // far top-right (~111 pt wide, y = 26..55 pt), with no visible camera.
        topBarMetrics = const DuoTopBarMetrics(
          topOffset: 22,
          bottomPadding: 4,
          trailingClearance: 120,
        );
      } else if (size.height > size.width && size.width >= 420) {
        // Outer display portrait (e.g. 466x678 pt): status bar + punch-hole
        // camera occupy the top-right (~175 pt wide, y = 28..65 pt), leaving
        // ~284 pt on the left for an inline tab row.
        topBarMetrics = const DuoTopBarMetrics(
          topOffset: 26,
          bottomPadding: 6,
          trailingClearance: 182,
        );
      }
    }

    final adjusted = data.copyWith(
      padding: data.padding.copyWith(top: normalizedTop),
      viewPadding: data.viewPadding.copyWith(
        top: data.viewPadding.top > normalizedTop ? normalizedTop : data.viewPadding.top,
      ),
    );

    return MediaQuery(
      data: adjusted,
      child: DuoLayoutScope(
        topBarMetrics: topBarMetrics,
        child: child,
      ),
    );
  }
}
