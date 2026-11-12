import 'package:flutter/material.dart';
import 'package:mix/mix.dart';

import '../../../ui/widgets/pv/pv_layout.dart';
import '../theme.dart';

/// Mix token names for the active [AppTheme].
///
/// Tokens are only names. Their values come from [pvMixTokens], which
/// [PvMixScope] places above the app, so switching themes swaps every value
/// without touching a widget. Everything derives from [PvTokens] and
/// [AppThemeGeometry], so mix and `context.pv` can never disagree.
abstract final class PvMix {
  // ── Colors ────────────────────────────────────────────────────────────────
  static const primary = ColorToken('pv.color.primary');
  static const accent = ColorToken('pv.color.accent');
  static const ink = ColorToken('pv.color.ink');
  static const background = ColorToken('pv.color.background');
  static const surface = ColorToken('pv.color.surface');
  static const surfaceHigh = ColorToken('pv.color.surfaceHigh');
  static const divider = ColorToken('pv.color.divider');
  static const textPrimary = ColorToken('pv.color.textPrimary');
  static const textSecondary = ColorToken('pv.color.textSecondary');
  static const ok = ColorToken('pv.color.ok');
  static const warn = ColorToken('pv.color.warn');
  static const err = ColorToken('pv.color.err');

  /// Translucent fills for hover and selection washes and glows.
  static const primarySoft = ColorToken('pv.color.primarySoft');
  static const accentSoft = ColorToken('pv.color.accentSoft');
  static const accentGlow = ColorToken('pv.color.accentGlow');
  static const checkerA = ColorToken('pv.color.checkerA');
  static const checkerB = ColorToken('pv.color.checkerB');

  // ── Radii ─────────────────────────────────────────────────────────────────
  static const cardRadius = RadiusToken('pv.radius.card');
  static const buttonRadius = RadiusToken('pv.radius.button');
  static const chipRadius = RadiusToken('pv.radius.chip');
  static const dialogRadius = RadiusToken('pv.radius.dialog');
  static const inputRadius = RadiusToken('pv.radius.input');

  // ── Spacing (the [PvSpace] 4 px grid) ─────────────────────────────────────
  static const spaceXxs = SpaceToken('pv.space.xxs');
  static const spaceXs = SpaceToken('pv.space.xs');
  static const spaceSm = SpaceToken('pv.space.sm');
  static const spaceMd = SpaceToken('pv.space.md');
  static const spaceLg = SpaceToken('pv.space.lg');
  static const spaceXl = SpaceToken('pv.space.xl');
  static const spaceXxl = SpaceToken('pv.space.xxl');
  static const spaceXxxl = SpaceToken('pv.space.xxxl');

  // ── Card chrome ───────────────────────────────────────────────────────────
  /// Card outline width (at least 1 px, so a border-less theme still outlines).
  static const cardBorderWidth = DoubleToken('pv.card.borderWidth');

  /// Card shadow at rest and while hovered or selected. The elevation sets the
  /// blur; a theme with no elevation and no shadow color gets a clear shadow.
  static const cardShadowColor = ColorToken('pv.card.shadowColor');
  static const cardShadowBlur = DoubleToken('pv.card.shadowBlur');
  static const cardShadowColorActive = ColorToken('pv.card.shadowColorActive');
  static const cardShadowBlurActive = DoubleToken('pv.card.shadowBlurActive');

  // ── Type ──────────────────────────────────────────────────────────────────
  static const pixelTitle = TextStyleToken('pv.text.pixelTitle');
  static const pixelLabel = TextStyleToken('pv.text.pixelLabel');
  static const body = TextStyleToken('pv.text.body');
  static const mono = TextStyleToken('pv.text.mono');

  // ── Motion ────────────────────────────────────────────────────────────────
  static const hoverDuration = DurationToken('pv.motion.hoverDuration');

  /// Every token above. A test checks [pvMixTokens] defines exactly these.
  static const all = <MixToken>[
    primary, accent, ink, primarySoft, accentSoft, accentGlow, background, surface, surfaceHigh, divider, textPrimary,
    textSecondary, ok, warn, err,
    checkerA, checkerB, //
    cardRadius, buttonRadius, chipRadius, dialogRadius, inputRadius, //
    spaceXxs, spaceXs, spaceSm, spaceMd, spaceLg, spaceXl, spaceXxl, spaceXxxl, //
    cardBorderWidth, cardShadowColor, cardShadowBlur, cardShadowColorActive, cardShadowBlurActive, //
    pixelTitle, pixelLabel, body, mono, hoverDuration,
  ];
}

/// Every token value for [theme]. Keys are the tokens in [PvMix].
Map<MixToken, Object> pvMixTokens(AppTheme theme) {
  final pv = PvTokens.fromTheme(theme);
  final g = theme.geometry;

  // Same numbers [PvTokens.cardDecoration] uses, so the two stay identical.
  BoxShadow? shadowOf(bool active) => pv.cardDecoration(hovered: active).boxShadow?.firstOrNull;
  final rest = shadowOf(false);
  final lifted = shadowOf(true);
  const none = Color(0x00000000);

  final borderWidth = pv.cardBorderWidth < 1 ? 1.0 : pv.cardBorderWidth;

  return <MixToken, Object>{
    PvMix.primary: pv.primary,
    PvMix.accent: pv.accent,
    PvMix.ink: pv.ink,
    PvMix.background: pv.background,
    PvMix.surface: pv.surface,
    PvMix.surfaceHigh: pv.surfaceHigh,
    PvMix.divider: pv.divider,
    PvMix.textPrimary: pv.textPrimary,
    PvMix.textSecondary: pv.textSecondary,
    PvMix.ok: pv.ok,
    PvMix.warn: pv.warn,
    PvMix.err: pv.err,
    PvMix.primarySoft: pv.primary.withValues(alpha: pv.isDark ? 0.16 : 0.10),
    PvMix.accentSoft: pv.accent.withValues(alpha: pv.isDark ? 0.16 : 0.10),
    PvMix.accentGlow: pv.accent.withValues(alpha: pv.isDark ? 0.35 : 0.22),
    PvMix.checkerA: pv.checkerA,
    PvMix.checkerB: pv.checkerB,
    PvMix.cardRadius: Radius.circular(g.cardRadius),
    PvMix.buttonRadius: Radius.circular(g.buttonRadius),
    PvMix.chipRadius: Radius.circular(g.chipRadius),
    PvMix.dialogRadius: Radius.circular(g.dialogRadius),
    PvMix.inputRadius: Radius.circular(g.inputRadius),
    PvMix.spaceXxs: PvSpace.xxs,
    PvMix.spaceXs: PvSpace.xs,
    PvMix.spaceSm: PvSpace.sm,
    PvMix.spaceMd: PvSpace.md,
    PvMix.spaceLg: PvSpace.lg,
    PvMix.spaceXl: PvSpace.xl,
    PvMix.spaceXxl: PvSpace.xxl,
    PvMix.spaceXxxl: PvSpace.xxxl,
    PvMix.cardBorderWidth: borderWidth,
    PvMix.cardShadowColor: rest?.color ?? none,
    PvMix.cardShadowBlur: rest?.blurRadius ?? 0.0,
    PvMix.cardShadowColorActive: lifted?.color ?? none,
    PvMix.cardShadowBlurActive: lifted?.blurRadius ?? 0.0,
    PvMix.pixelTitle: pv.pixelTitle(),
    PvMix.pixelLabel: pv.pixelLabel(),
    PvMix.body: pv.body(),
    PvMix.mono: pv.mono(),
    PvMix.hoverDuration: g.hoverDuration,
  };
}

/// Provides the [PvMix] token values for [theme] to everything below it.
///
/// Placed in `MaterialApp.builder`, so it rebuilds when the theme changes.
class PvMixScope extends StatelessWidget {
  const PvMixScope({super.key, required this.theme, required this.child});

  final AppTheme theme;
  final Widget child;

  @override
  Widget build(BuildContext context) => MixScope(tokens: pvMixTokens(theme), child: child);
}

/// The token values for one [AppTheme], carried on its [ThemeData].
///
/// Lets [PvMixBoundary] provide tokens where no [PvMixScope] sits above, such
/// as a widget test that pumps a bare `MaterialApp`. Values are built on first
/// use, because the text styles touch google_fonts.
@immutable
class PvMixTokenSet extends ThemeExtension<PvMixTokenSet> {
  PvMixTokenSet(this.theme);

  final AppTheme theme;
  late final Map<MixToken, Object> tokens = pvMixTokens(theme);

  @override
  PvMixTokenSet copyWith() => PvMixTokenSet(theme);

  @override
  PvMixTokenSet lerp(ThemeExtension<PvMixTokenSet>? other, double t) =>
      t < 0.5 || other is! PvMixTokenSet ? this : other;
}

/// Makes sure [PvMix] tokens resolve below it.
///
/// A no-op under the app's [PvMixScope]; otherwise it provides the tokens of
/// the surrounding [Theme].
class PvMixBoundary extends StatelessWidget {
  const PvMixBoundary({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MixScope.maybeOf(context, 'tokens') != null) return child;
    final set = Theme.of(context).extension<PvMixTokenSet>() ?? PvMixTokenSet(AppTheme.defaultTheme);
    return MixScope(tokens: set.tokens, child: child);
  }
}
