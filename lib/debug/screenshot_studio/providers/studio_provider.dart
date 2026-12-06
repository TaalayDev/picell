import 'dart:async';
import 'dart:ui';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../data/studio_copy_loader.dart';
import '../data/studio_storage.dart';
import '../models/studio_models.dart';

class StudioState {
  const StudioState({
    required this.initialized,
    required this.locale,
    required this.preset,
    required this.selectedScene,
    required this.variantId,
    required this.variants,
    required this.defaultCopy,
    required this.featureWords,
    required this.featureSlots,
    required this.revision,
    this.compareVariants = false,
    this.showAllLanguages = false,
  });

  final bool initialized;
  final StudioLanguage locale;
  final StudioPreset preset;
  final StudioSceneId selectedScene;
  final VariantId variantId;
  final Map<VariantId, StudioVariant> variants;
  final Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> defaultCopy;
  final Map<StudioLanguage, List<String>> featureWords;
  final List<StudioSceneId> featureSlots;
  final int revision;
  final bool compareVariants;
  final bool showAllLanguages;

  StudioVariant get currentVariant => variants[variantId]!;
  ShotStyle get currentStyle => currentVariant.styles[selectedScene]!;
  ShotCopy get currentCopy => currentVariant.copy[locale]![selectedScene]!;
  ShotSpec get selectedSpec => buildShotSpec(currentVariant, selectedScene, locale, preset);

  StudioState copyWith({
    bool? initialized,
    StudioLanguage? locale,
    StudioPreset? preset,
    StudioSceneId? selectedScene,
    VariantId? variantId,
    Map<VariantId, StudioVariant>? variants,
    Map<StudioLanguage, Map<StudioSceneId, ShotCopy>>? defaultCopy,
    Map<StudioLanguage, List<String>>? featureWords,
    List<StudioSceneId>? featureSlots,
    int? revision,
    bool? compareVariants,
    bool? showAllLanguages,
  }) =>
      StudioState(
        initialized: initialized ?? this.initialized,
        locale: locale ?? this.locale,
        preset: preset ?? this.preset,
        selectedScene: selectedScene ?? this.selectedScene,
        variantId: variantId ?? this.variantId,
        variants: variants ?? this.variants,
        defaultCopy: defaultCopy ?? this.defaultCopy,
        featureWords: featureWords ?? this.featureWords,
        featureSlots: featureSlots ?? this.featureSlots,
        revision: revision ?? this.revision,
        compareVariants: compareVariants ?? this.compareVariants,
        showAllLanguages: showAllLanguages ?? this.showAllLanguages,
      );
}

class StudioNotifier extends StateNotifier<StudioState> {
  StudioNotifier(this.storage)
      : super(
          const StudioState(
            initialized: false,
            locale: StudioLanguage.en,
            preset: StudioPreset.iphone,
            selectedScene: StudioSceneId.drawing,
            variantId: VariantId.a,
            variants: {},
            defaultCopy: {},
            featureWords: {},
            featureSlots: [StudioSceneId.drawing, StudioSceneId.effects, StudioSceneId.rig],
            revision: 0,
          ),
        ) {
    _init();
  }

  final StudioStorage storage;

  Future<void> _init() async {
    final loaded = await StudioCopyLoader.load();
    final variants = await storage.loadVariants(loaded.scenes);
    final slots = await storage.loadFeatureSlots();
    if (!mounted) return;
    state = state.copyWith(
      initialized: true,
      variants: variants,
      defaultCopy: loaded.scenes,
      featureWords: loaded.featureWords,
      featureSlots: slots,
      revision: state.revision + 1,
    );
  }

  void setLocale(StudioLanguage locale) => state = state.copyWith(locale: locale);
  void setPreset(StudioPreset preset) => state = state.copyWith(preset: preset);
  void setSelectedScene(StudioSceneId scene) => state = state.copyWith(selectedScene: scene);
  void setVariantId(VariantId id) => state = state.copyWith(variantId: id);
  void setCompareVariants(bool value) => state = state.copyWith(compareVariants: value);
  void setShowAllLanguages(bool value) => state = state.copyWith(showAllLanguages: value);

  void bumpRevision() => state = state.copyWith(revision: state.revision + 1);

  void _updateCurrentVariant(StudioVariant Function(StudioVariant) transform) {
    final updated = {
      ...state.variants,
      state.variantId: transform(state.currentVariant),
    };
    state = state.copyWith(variants: updated);
    unawaited(storage.saveVariants(updated));
  }

  void setTheme(StudioTheme theme) => _updateCurrentVariant((v) => v.copyWith(theme: theme));
  void setPanorama(bool panorama) => _updateCurrentVariant((v) => v.copyWith(panorama: panorama));

  void updateStyle(ShotStyle Function(ShotStyle) transform) {
    _updateCurrentVariant(
      (v) => v.copyWith(
        styles: {
          ...v.styles,
          state.selectedScene: transform(v.styles[state.selectedScene]!),
        },
      ),
    );
  }

  void applyBackgroundToAll(BackgroundId background) {
    _updateCurrentVariant(
      (v) => v.copyWith(
        styles: {
          for (final entry in v.styles.entries) entry.key: entry.value.copyWith(background: background),
        },
      ),
    );
  }

  void updateCopy({String? headline, String? subtitle, String? badge, bool clearBadge = false}) {
    _updateCurrentVariant((v) {
      final langCopy = Map<StudioSceneId, ShotCopy>.from(v.copy[state.locale]!);
      langCopy[state.selectedScene] = langCopy[state.selectedScene]!.copyWith(
        headline: headline,
        subtitle: subtitle,
        badge: badge,
        clearBadge: clearBadge,
      );
      return v.copyWith(
        copy: {
          ...v.copy,
          state.locale: langCopy,
        },
      );
    });
  }

  void resetCurrentCopy() {
    final def = state.defaultCopy[state.locale]![state.selectedScene]!;
    updateCopy(headline: def.headline, subtitle: def.subtitle, clearBadge: true);
  }

  void resetCurrentVariant() {
    final defaults = buildDefaultVariants(state.defaultCopy);
    _updateCurrentVariant((_) => defaults[state.variantId]!);
  }

  void copyVariantFrom(VariantId source) {
    final src = state.variants[source]!;
    _updateCurrentVariant(
      (_) => StudioVariant(
        theme: src.theme,
        panorama: src.panorama,
        styles: Map<StudioSceneId, ShotStyle>.from(src.styles),
        copy: {
          for (final e in src.copy.entries) e.key: Map<StudioSceneId, ShotCopy>.from(e.value),
        },
      ),
    );
  }

  void setAccentColor(Color? color) => updateStyle((s) => s.copyWith(accent: color, clearAccent: color == null));

  void setFeatureSlot(int slotIndex, StudioSceneId scene) {
    final next = List<StudioSceneId>.from(state.featureSlots);
    next[slotIndex] = scene;
    state = state.copyWith(featureSlots: next);
    unawaited(storage.saveFeatureSlots(next));
  }
}

final studioStorageProvider = Provider<StudioStorage>((ref) => StudioStorage());

final studioProvider = StateNotifierProvider<StudioNotifier, StudioState>(
  (ref) => StudioNotifier(ref.read(studioStorageProvider)),
);
