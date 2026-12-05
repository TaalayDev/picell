import 'package:flutter/widgets.dart';

/// The editor's three layouts, picked by the width it is given.
///
/// Phones and narrow folds stack the chrome above and below the stage; from
/// [wideMinWidth] up the tools move into a rail and the inspector sits beside
/// the stage.
enum EditorClass {
  /// Under 600: top bar, stage, color strip, tool dock.
  phone,

  /// 600 to 799: the same stack, a little tighter (466 × 678 folds land here
  /// too when held in landscape).
  compact,

  /// 800 and up: tool rail, stage, inspector, timeline.
  wide;

  static const double compactMinWidth = 600;
  static const double wideMinWidth = 800;

  static EditorClass forWidth(double width) {
    if (width >= wideMinWidth) return wide;
    if (width >= compactMinWidth) return compact;
    return phone;
  }

  static EditorClass of(BuildContext context) => forWidth(MediaQuery.sizeOf(context).width);

  bool get isWide => this == wide;

  /// Phone and compact share one stacked layout.
  bool get isStacked => !isWide;

  EditorMetrics get metrics => switch (this) {
        phone => EditorMetrics.phone,
        compact => EditorMetrics.compact,
        wide => EditorMetrics.wide,
      };
}

/// Chrome sizes for one [EditorClass], in logical pixels. Safe-area insets
/// are added on top of these.
@immutable
class EditorMetrics {
  const EditorMetrics({
    required this.topBar,
    required this.colorStrip,
    required this.toolDock,
    required this.optionsBar,
    required this.toolRail,
    required this.inspector,
    required this.timelineExpanded,
    required this.timelineCollapsed,
  });

  static const phone = EditorMetrics(
    topBar: 48,
    colorStrip: 52,
    toolDock: 56,
    optionsBar: 0,
    toolRail: 0,
    inspector: 0,
    timelineExpanded: 164,
    timelineCollapsed: 0,
  );

  static const compact = EditorMetrics(
    topBar: 44,
    colorStrip: 48,
    toolDock: 52,
    optionsBar: 0,
    toolRail: 0,
    inspector: 0,
    timelineExpanded: 164,
    timelineCollapsed: 0,
  );

  static const wide = EditorMetrics(
    topBar: 48,
    colorStrip: 0,
    toolDock: 0,
    optionsBar: 40,
    toolRail: 56,
    inspector: 280,
    timelineExpanded: 136,
    timelineCollapsed: 36,
  );

  final double topBar;

  /// Quick color row above the dock. Zero where the inspector holds the palette.
  final double colorStrip;

  /// Bottom tool dock, before the bottom safe area. Zero on wide.
  final double toolDock;

  /// Active tool's options under the top bar. Wide only.
  final double optionsBar;

  /// Left tool rail. Wide only.
  final double toolRail;

  /// Right inspector panel. Wide only; stacked layouts use a sheet.
  final double inspector;

  final double timelineExpanded;
  final double timelineCollapsed;

  /// The contextual strip and Action Pill: 52 high, fully rounded.
  static const double floatingPillHeight = 52;

  /// Gap between a floating pill and the chrome below it.
  static const double floatingPillGap = 10;

  /// Smallest touch target for any editor control.
  static const double minTarget = 44;
}
