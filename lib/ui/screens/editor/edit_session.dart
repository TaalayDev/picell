import 'package:flutter/foundation.dart';

import '../../../pixel/tools.dart';

/// A pending edit that ends with Apply or Cancel. While one is open the
/// Action Pill shows, and Apply is the screen's only filled accent.
@immutable
sealed class EditSession {
  const EditSession();

  /// Works out the open session from the editor's state, in the order the
  /// editor has always resolved them: a moved, resized or rotated selection
  /// first, then the pen and gradient tools, then a plain selection.
  static EditSession? resolve({
    required PixelTool tool,
    required bool hasSelection,
    required bool hasTransformSession,
  }) {
    if (hasTransformSession) return const TransformSession();
    if (tool == PixelTool.pen) return const PenPathSession();
    if (tool == PixelTool.gradient) return const GradientSession();
    if (hasSelection) return const SelectionSession();
    return null;
  }
}

/// A selection with nothing moved yet: quick actions plus Deselect.
final class SelectionSession extends EditSession {
  const SelectionSession();

  @override
  bool operator ==(Object other) => other is SelectionSession;

  @override
  int get hashCode => (SelectionSession).hashCode;
}

/// A moved, resized or rotated selection waiting to be dropped or reverted.
final class TransformSession extends EditSession {
  const TransformSession();

  @override
  bool operator ==(Object other) => other is TransformSession;

  @override
  int get hashCode => (TransformSession).hashCode;
}

/// A pen path being drawn: Finish closes it, Cancel drops it.
final class PenPathSession extends EditSession {
  const PenPathSession();

  @override
  bool operator ==(Object other) => other is PenPathSession;

  @override
  int get hashCode => (PenPathSession).hashCode;
}

/// A gradient placed but not yet committed.
final class GradientSession extends EditSession {
  const GradientSession();

  @override
  bool operator ==(Object other) => other is GradientSession;

  @override
  int get hashCode => (GradientSession).hashCode;
}
