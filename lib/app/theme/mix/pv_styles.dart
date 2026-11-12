import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

import 'pv_mix_tokens.dart';

/// Reusable mix styles for the `Pv*` widgets.
///
/// Every themed value is a [PvMix] token, so one style serves all themes and
/// follows a theme switch. Widgets resolve them under a [PvMixBoundary].
abstract final class PvStyles {
  /// Offset of the card shadow at rest and while lifted. The blur comes from
  /// the theme's elevation (see [PvMix.cardShadowBlur]).
  static const _restShadowOffset = Offset(0, 2);
  static const _liftedShadowOffset = Offset(0, 6);

  /// A card at rest: surface fill, the theme's radius, outline and shadow.
  static BoxStyler card() => BoxStyler()
      .color(PvMix.surface())
      .borderRadius(BorderRadiusGeometryMix.all(PvMix.cardRadius()))
      .border(BorderMix.all(BorderSideMix(color: PvMix.divider(), width: PvMix.cardBorderWidth())))
      .shadow(
        BoxShadowMix(
          color: PvMix.cardShadowColor(),
          blurRadius: PvMix.cardShadowBlur(),
          offset: _restShadowOffset,
        ),
      );

  /// The accent outline and raised shadow of a hovered, focused or selected card.
  static BoxStyler cardActive() =>
      BoxStyler().border(BorderMix.all(BorderSideMix(color: PvMix.accent(), width: PvMix.cardBorderWidth()))).shadow(
            BoxShadowMix(
              color: PvMix.cardShadowColorActive(),
              blurRadius: PvMix.cardShadowBlurActive(),
              offset: _liftedShadowOffset,
            ),
          );

  /// A card that is selected: always shows the active outline and shadow.
  static BoxStyler cardSelected() => card().merge(cardActive());

  /// A tappable card: [cardActive] on hover or focus, lifted 2 px, and shrunk
  /// slightly while pressed. A [selected] card keeps its active look throughout.
  static BoxStyler cardInteractive({bool selected = false}) {
    final rest = selected ? cardSelected() : card();
    return rest
        .onHovered(cardActive().translate(0, -2))
        .onFocused(cardActive().translate(0, -2))
        .onPressed(rest.scale(0.97));
  }

  // ── Home screen pieces ────────────────────────────────────────────────────

  static BorderRadiusGeometryMix _radius(RadiusToken t) => BorderRadiusGeometryMix.all(t());

  static BorderMix _outline(ColorToken color, [double width = 2]) =>
      BorderMix.all(BorderSideMix(color: color(), width: width));

  /// The "Create" tile: an empty outline that washes with the accent on hover.
  static BoxStyler createTile() => BoxStyler()
      .color(const Color(0x00000000))
      .borderRadius(_radius(PvMix.cardRadius))
      .border(_outline(PvMix.divider))
      .onHovered(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)).translate(0, -2))
      .onFocused(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)))
      .onPressed(BoxStyler().scale(0.97));

  /// The plus icon of the create tile: grows on hover.
  static BoxStyler createIcon() => BoxStyler().onHovered(BoxStyler().scale(1.18)).onFocused(BoxStyler().scale(1.18));

  /// Thumbnail artwork: eases up slightly while its card is hovered.
  static BoxStyler thumbnail() => BoxStyler().onHovered(BoxStyler().scale(1.06));

  /// A round icon button (the resume arrow).
  static BoxStyler roundButton() => BoxStyler()
      .color(PvMix.accent())
      .borderRadius(BorderRadiusGeometryMix.circular(999))
      .shadow(BoxShadowMix(color: PvMix.accentGlow(), blurRadius: 8, offset: const Offset(0, 2)))
      .onHovered(BoxStyler().color(PvMix.primary()).scale(1.1))
      .onFocused(BoxStyler().color(PvMix.primary()).scale(1.1))
      .onPressed(BoxStyler().scale(0.92));

  /// A pill action button (Resume on the wide card).
  static BoxStyler pillButton() => BoxStyler()
      .color(PvMix.accent())
      .borderRadius(_radius(PvMix.buttonRadius))
      .shadow(BoxShadowMix(color: PvMix.accentGlow(), blurRadius: 12, offset: const Offset(0, 4)))
      .onHovered(BoxStyler().color(PvMix.primary()).translate(0, -2))
      .onFocused(BoxStyler().color(PvMix.primary()).translate(0, -2))
      .onPressed(BoxStyler().scale(0.96));

  /// A selectable chip on a raised surface (the quick-create sizes).
  static BoxStyler optionChip() => BoxStyler()
      .color(PvMix.surfaceHigh())
      .borderRadius(_radius(PvMix.buttonRadius))
      .border(_outline(PvMix.surfaceHigh))
      .onHovered(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)).translate(0, -1))
      .onFocused(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)))
      .onPressed(BoxStyler().scale(0.97));

  /// A dashed-feel drop zone: outline that lights up on hover.
  static BoxStyler dropZone() => BoxStyler()
      .color(const Color(0x00000000))
      .borderRadius(_radius(PvMix.buttonRadius))
      .border(_outline(PvMix.divider))
      .onHovered(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)))
      .onFocused(BoxStyler().color(PvMix.accentSoft()).border(_outline(PvMix.accent)))
      .onPressed(BoxStyler().scale(0.98));

  /// A sidebar row. [selected] keeps the wash; hover previews it.
  static BoxStyler navItem({bool selected = false}) {
    final rest = BoxStyler()
        .borderRadius(_radius(PvMix.buttonRadius))
        .color(selected ? PvMix.primarySoft() : const Color(0x00000000));
    return rest
        .onHovered(BoxStyler().color(PvMix.primarySoft()))
        .onFocused(BoxStyler().color(PvMix.primarySoft()))
        .onPressed(BoxStyler().scale(0.98));
  }

  /// The slim marker at the left of a sidebar row; grows in on hover or select.
  static BoxStyler navMarker({bool selected = false}) {
    final hidden = BoxStyler().color(PvMix.accent()).borderRadius(BorderRadiusGeometryMix.circular(2));
    return (selected ? hidden : hidden.scale(0.0))
        .onHovered(BoxStyler().transformReset())
        .onFocused(BoxStyler().transformReset());
  }

  /// A quiet round icon button (header actions): washes on hover, dips on press.
  static BoxStyler iconButton() => BoxStyler()
      .color(const Color(0x00000000))
      .borderRadius(BorderRadiusGeometryMix.circular(999))
      .onHovered(BoxStyler().color(PvMix.primarySoft()).scale(1.08))
      .onFocused(BoxStyler().color(PvMix.primarySoft()).scale(1.08))
      .onPressed(BoxStyler().scale(0.92));

  /// A search field shell that lifts its outline when it has focus.
  static BoxStyler searchField() => BoxStyler()
      .color(PvMix.surfaceHigh())
      .borderRadius(BorderRadiusGeometryMix.circular(22))
      .border(_outline(PvMix.surfaceHigh, 1.5));

  /// The same shell once the field holds focus.
  static BoxStyler searchFieldFocused() => searchField()
      .border(_outline(PvMix.accent, 1.5))
      .shadow(BoxShadowMix(color: PvMix.accentGlow(), blurRadius: 10, offset: const Offset(0, 2)));
}
