import 'package:picell/app/theme/atelier.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/theme.dart';
import '../../screens/editor/editor_layout.dart';
import '../pv/pv_layout.dart';

/// A square editor control: tool rail tiles, dock slots, strip buttons.
///
/// Keeps a 44 touch target around a smaller visual tile, washes on hover,
/// shrinks to 0.97 while pressed, and draws a 2 px accent focus ring 2 px
/// outside the tile when reached from the keyboard. [selected] fills the tile
/// with the muted accent. The tooltip appears after 400 ms and names the
/// [shortcut] when there is one.
class EditorIconButton extends StatefulWidget {
  const EditorIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.shortcut,
    this.selected = false,
    this.tileSize = 40,
    this.iconSize = 20,
    this.radius = PvRadius.tile,
    this.hasFlyout = false,
    this.badge,
    this.onLongPress,
  });

  final IconData icon;

  /// Tooltip and screen-reader name.
  final String label;
  final VoidCallback? onPressed;

  /// Long press, or a right click with a mouse. Opens a tool's flyout.
  final VoidCallback? onLongPress;

  /// Shown after the label in the tooltip, e.g. `B`.
  final String? shortcut;
  final bool selected;

  /// Visible tile: 40 on the rail, 48 in the dock.
  final double tileSize;
  final double iconSize;
  final double radius;

  /// Draws the small corner triangle that marks a tool with sub-tools.
  final bool hasFlyout;

  /// Small count in the top-right corner, e.g. the number of layers.
  final String? badge;

  @override
  State<EditorIconButton> createState() => _EditorIconButtonState();
}

class _EditorIconButtonState extends State<EditorIconButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final target = widget.tileSize < EditorMetrics.minTarget ? EditorMetrics.minTarget : widget.tileSize;

    final Color fill;
    if (widget.selected) {
      fill = pv.accentMuted;
    } else if (_hovered && _enabled) {
      fill = pv.hover;
    } else {
      fill = pv.hover.withValues(alpha: 0);
    }
    final foreground = !_enabled
        ? pv.textMuted.withValues(alpha: 0.4)
        : widget.selected
            ? pv.accentText
            : pv.textMuted;

    final tooltip = widget.shortcut == null ? widget.label : '${widget.label}  ${widget.shortcut}';

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 400),
      child: Semantics(
        button: true,
        selected: widget.selected,
        enabled: _enabled,
        label: widget.label,
        onTap: widget.onPressed,
        excludeSemantics: true,
        child: FocusableActionDetector(
          enabled: _enabled,
          mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onShowHoverHighlight: (v) => setState(() => _hovered = v),
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            }),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            onLongPress: widget.onLongPress,
            onSecondaryTap: widget.onLongPress,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
            child: SizedBox.square(
              dimension: target,
              child: Center(
                child: AnimatedScale(
                  scale: _pressed && !reduceMotion ? 0.97 : 1,
                  duration: const Duration(milliseconds: 100),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: reduceMotion ? 0 : 120),
                    width: widget.tileSize,
                    height: widget.tileSize,
                    decoration: context.atelier &&
                            (widget.selected ||
                                _pressed ||
                                widget.icon == Icons.undo_rounded ||
                                widget.icon == Icons.redo_rounded)
                        ? Atelier.plate(lit: widget.selected)
                        : BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(widget.radius),
                          ),
                    foregroundDecoration: _focused
                        ? BoxDecoration(
                            borderRadius: BorderRadius.circular(widget.radius + 2),
                            border: Border.all(
                              color: pv.primary,
                              width: 2,
                              strokeAlign: BorderSide.strokeAlignOutside + 1,
                            ),
                          )
                        : null,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Center(
                            child: context.atelier
                                ? Atelier.icon(widget.icon, widget.selected ? Atelier.teal : foreground,
                                    size: widget.iconSize)
                                : Icon(widget.icon, size: widget.iconSize, color: foreground)),
                        if (widget.hasFlyout)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: CustomPaint(size: const Size.square(5), painter: _CornerCue(foreground)),
                          ),
                        if (widget.badge != null)
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 16),
                              height: 16,
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: pv.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(widget.badge!, style: pv.pixelAccent(size: 10, color: pv.ink)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerCue extends CustomPainter {
  _CornerCue(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CornerCue oldDelegate) => oldDelegate.color != color;
}

/// The rounded container behind the contextual strip and the Action Pill:
/// 52 high, elevated surface, hairline border and a soft shadow, so it reads
/// as floating over the stage.
class EditorFloatingPill extends StatelessWidget {
  const EditorFloatingPill({super.key, required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 4)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final pv = context.pv;
    const height = EditorMetrics.floatingPillHeight;
    return Container(
      height: height,
      padding: padding,
      decoration: context.atelier
          ? Atelier.plate(radius: 12)
          : BoxDecoration(
              color: pv.surfaceHigh,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: pv.divider),
              boxShadow: [
                BoxShadow(
                  color: (pv.shadowColor ?? Colors.black).withValues(alpha: pv.isDark ? 0.4 : 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
      child: child,
    );
  }
}
