import 'dart:ui';

/// Languages supported by the Picell Screenshot Studio.
enum StudioLanguage {
  en('en', 'English', 'en-US', false),
  ru('ru', 'Русский', 'ru-RU', false),
  zh('zh', '简体中文', 'zh-Hans', false),
  ja('ja', '日本語', 'ja-JP', false),
  ky('ky', 'Кыргызча', 'ky-KG', false),
  ar('ar', 'العربية', 'ar-SA', true),
  es('es', 'Español', 'es-ES', false),
  it('it', 'Italiano', 'it-IT', false),
  ko('ko', '한국어', 'ko-KR', false),
  de('de', 'Deutsch', 'de-DE', false),
  pt('pt', 'Português', 'pt-BR', false),
  fr('fr', 'Français', 'fr-FR', false);

  const StudioLanguage(this.code, this.label, this.storeLocale, this.isRtl);

  final String code;
  final String label;
  final String storeLocale;
  final bool isRtl;

  Locale get flutterLocale => Locale(code);

  static StudioLanguage fromCode(String? code) {
    for (final lang in values) {
      if (lang.code == code) return lang;
    }
    return StudioLanguage.en;
  }
}

/// The 7-shot store listing sequence, matching studio/model.ts.
enum StudioSceneId {
  drawing('drawing', 'Drawing tools', Color(0xFFC6F135), Color(0xFF14266B), Color(0xFF080D24), Color(0xFF4CE0FF), -2.0),
  rig('rig', 'Bone rig', Color(0xFF7CF0FF), Color(0xFF0D4E7A), Color(0xFF061428), Color(0xFF9B6BFF), -2.0),
  effects('effects', 'Animated effects', Color(0xFFFFC857), Color(0xFF5B229E), Color(0xFF110824), Color(0xFFFF4D8D), -2.0),
  animation('animation', 'Frame animation', Color(0xFFFF879F), Color(0xFF8E2559), Color(0xFF16071C), Color(0xFFFFD166), -2.0),
  filters('filters', 'Pixel filters', Color(0xFFE1A9FF), Color(0xFF2C3FA8), Color(0xFF0B0B2A), Color(0xFF5CF2D6), -2.0),
  materials('materials', 'Materials & textures', Color(0xFF9DFFE0), Color(0xFF0E6B6B), Color(0xFF061A20), Color(0xFFFFB85C), -2.0),
  export('export', 'Export', Color(0xFFFFD45C), Color(0xFF2E3B66), Color(0xFF0B1024), Color(0xFF66A6FF), -2.0);

  const StudioSceneId(this.id, this.label, this.color, this.soft, this.bgTop, this.secondary, this.defaultTilt);

  final String id;
  final String label;
  final Color color;
  final Color soft;
  final Color bgTop;
  final Color secondary;
  final double defaultTilt;

  static StudioSceneId? tryFromId(String? id) {
    for (final scene in values) {
      if (scene.id == id) return scene;
    }
    return null;
  }
}

/// Store output presets matching studio/model.ts.
enum StudioPreset {
  iphone(
    'iphone',
    'iPhone · Portrait',
    1179,
    2556,
    Size(393, 852),
  ),
  ipad(
    'ipad',
    'iPad · Landscape',
    2752,
    2064,
    Size(1024, 768),
  ),
  macos(
    'macos',
    'macOS · Landscape',
    2880,
    1800,
    Size(1280, 900),
  ),
  play(
    'play',
    'Android · Portrait',
    1080,
    1920,
    Size(432, 768),
  ),
  universal(
    'universal',
    'App Store · Header + Search results',
    5244,
    2950,
    Size(414, 896),
  );

  const StudioPreset(this.id, this.label, this.width, this.height, this.viewport);

  final String id;
  final String label;
  final int width;
  final int height;
  final Size viewport;

  bool get isBanner => this == StudioPreset.universal;
  bool get isLandscape => !isBanner && width > height;
  bool get isPortrait => !isBanner && !isLandscape;

  /// Pixel ratio used when capturing the live app screen at [viewport] size.
  double get capturePixelRatio {
    if (isLandscape) {
      return (width / viewport.width).clamp(1.5, 2.5);
    }
    return (width / viewport.width).clamp(2.0, 3.0);
  }

  String filenameFor(StudioLanguage locale, StudioSceneId scene) {
    final idx = (scene.index + 1).toString().padLeft(2, '0');
    return '$idx-${scene.id}-${locale.code}-${width}x$height.png';
  }
}

enum StudioTheme {
  playful('playful', 'Pixel world'),
  minimal('minimal', 'Pixel grid');

  const StudioTheme(this.id, this.label);
  final String id;
  final String label;

  static StudioTheme fromId(String? id) =>
      id == 'minimal' ? StudioTheme.minimal : StudioTheme.playful;
}

enum BackgroundId {
  gallery('gallery', 'Pixel icon grid', 'Crisp grid of pixel-art icons with accent-lit highlights.'),
  scene('scene', 'Pixel world', 'Crafted feature-specific pixel landscapes.'),
  synthgrid('synthgrid', 'Neon grid', 'Starry horizon with a glowing receding pixel grid.'),
  aurora('aurora', 'Aurora', 'Luminous dual-tone aurora waves and pixel stardust.'),
  spotlight('spotlight', 'Studio glow', 'Product-studio cyclorama with key light and reflective floor.'),
  prism('prism', 'Prism', 'Architectural glass planes with luminous accent edges.'),
  flat('flat', 'Colour field', 'Vibrant editorial colour field with Bayer-dithered pixel aura.'),
  retro('retro', 'Retro sunset', '16-bit dithered sunset sky, sliced pixel sun and rim-lit hills.'),
  blueprint('blueprint', 'Blueprint', 'Pixel CAD drafting grid with margin ticks and focus crosshairs.');

  const BackgroundId(this.id, this.label, this.description);
  final String id;
  final String label;
  final String description;

  static BackgroundId fromId(String? id) {
    for (final bg in values) {
      if (bg.id == id) return bg;
    }
    return BackgroundId.gallery;
  }
}

enum PortraitLayoutId {
  fullscreen('fullscreen', 'Full screen: edge-to-edge capture'),
  portrait('portrait', 'Classic: headline over tilted device'),
  hero('hero', 'Hero: large device cropped at bottom'),
  callout('callout', 'Callout: device with magnified detail'),
  duo('duo', 'Duo: two overlapping screens'),
  art('art', 'Art only: large pixel character, no device');

  const PortraitLayoutId(this.id, this.label);
  final String id;
  final String label;

  static PortraitLayoutId fromId(String? id) {
    for (final layout in values) {
      if (layout.id == id) return layout;
    }
    return PortraitLayoutId.portrait;
  }
}

enum DeviceChoice {
  auto('auto', 'Match store format'),
  iphone('iphone', 'Phone with island'),
  pixel('pixel', 'Phone with punch-hole'),
  ipad('ipad', 'Tablet'),
  none('none', 'Frameless screen');

  const DeviceChoice(this.id, this.label);
  final String id;
  final String label;

  static DeviceChoice fromId(String? id) {
    for (final d in values) {
      if (d.id == id) return d;
    }
    return DeviceChoice.auto;
  }
}

enum VariantId {
  a('A', 'Control'),
  b('B', 'Product clarity'),
  c('C', 'Creative results');

  const VariantId(this.id, this.label);
  final String id;
  final String label;
}

enum ScreenSource {
  autoCaptured('Auto-captured'),
  imported('Imported'),
  english('English fallback'),
  sample('Sample layout');

  const ScreenSource(this.label);
  final String label;
}

const kStudioArtTemplates = <String>[
  'dragon_boss',
  'phoenix_bird',
  'paladin_knight',
  'forest_witch',
  'crystal_ice_mage',
  'battle_mech',
  'woodland_fox',
  'hooded_ranger',
  'scarlet_pirate',
  'sunset_lighthouse',
  'woodland_cabin',
];

const kPanoramaShots = 3;
const kMaxBadgeLength = 16;

/// Fraction rect within a source screenshot (0..1).
class StudioFracRect {
  const StudioFracRect({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });

  final double x;
  final double y;
  final double w;
  final double h;

  StudioFracRect sanitized() {
    final cx = x.clamp(0.0, 0.95);
    final cy = y.clamp(0.0, 0.95);
    final cw = w.clamp(0.05, 1.0 - cx);
    final ch = h.clamp(0.05, 1.0 - cy);
    return StudioFracRect(x: cx, y: cy, w: cw, h: ch);
  }

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'w': w, 'h': h};

  static StudioFracRect? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final x = (raw['x'] as num?)?.toDouble();
    final y = (raw['y'] as num?)?.toDouble();
    final w = (raw['w'] as num?)?.toDouble();
    final h = (raw['h'] as num?)?.toDouble();
    if (x == null || y == null || w == null || h == null) return null;
    return StudioFracRect(x: x, y: y, w: w, h: h).sanitized();
  }
}

class ShotCopy {
  const ShotCopy({
    required this.headline,
    required this.subtitle,
    this.badge,
  });

  final String headline;
  final String subtitle;
  final String? badge;

  ShotCopy copyWith({
    String? headline,
    String? subtitle,
    String? badge,
    bool clearBadge = false,
  }) =>
      ShotCopy(
        headline: headline ?? this.headline,
        subtitle: subtitle ?? this.subtitle,
        badge: clearBadge ? null : (badge ?? this.badge),
      );

  Map<String, dynamic> toJson() => {
        'headline': headline,
        'subtitle': subtitle,
        if (badge != null && badge!.isNotEmpty) 'badge': badge,
      };

  factory ShotCopy.fromJson(Map<String, dynamic> json) => ShotCopy(
        headline: (json['headline'] as String?) ?? '',
        subtitle: (json['subtitle'] as String?) ?? '',
        badge: json['badge'] as String?,
      );
}

class ShotStyle {
  const ShotStyle({
    this.layout = PortraitLayoutId.portrait,
    this.device = DeviceChoice.auto,
    this.tilt,
    this.scale = 1.0,
    this.offsetY = 0.0,
    this.accent,
    this.motif = 1.0,
    this.background = BackgroundId.gallery,
    this.callout,
    this.duoScene = StudioSceneId.drawing,
    this.art = 'dragon_boss',
  });

  final PortraitLayoutId layout;
  final DeviceChoice device;
  final double? tilt;
  final double scale;
  final double offsetY;
  final Color? accent;
  final double motif;
  final BackgroundId background;
  final StudioFracRect? callout;
  final StudioSceneId duoScene;
  final String art;

  ShotStyle copyWith({
    PortraitLayoutId? layout,
    DeviceChoice? device,
    double? tilt,
    bool clearTilt = false,
    double? scale,
    double? offsetY,
    Color? accent,
    bool clearAccent = false,
    double? motif,
    BackgroundId? background,
    StudioFracRect? callout,
    bool clearCallout = false,
    StudioSceneId? duoScene,
    String? art,
  }) =>
      ShotStyle(
        layout: layout ?? this.layout,
        device: device ?? this.device,
        tilt: clearTilt ? null : (tilt ?? this.tilt),
        scale: (scale ?? this.scale).clamp(0.7, 1.25),
        offsetY: (offsetY ?? this.offsetY).clamp(-200.0, 200.0),
        accent: clearAccent ? null : (accent ?? this.accent),
        motif: (motif ?? this.motif).clamp(0.0, 1.0),
        background: background ?? this.background,
        callout: clearCallout ? null : (callout ?? this.callout),
        duoScene: duoScene ?? this.duoScene,
        art: art ?? this.art,
      );

  Map<String, dynamic> toJson() => {
        'layout': layout.id,
        'device': device.id,
        'tilt': tilt,
        'scale': scale,
        'offsetY': offsetY,
        'accent': accent != null
            ? '#${(accent!.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'
            : null,
        'motif': motif,
        'background': background.id,
        'callout': callout?.toJson(),
        'duoScene': duoScene.id,
        'art': art,
      };

  factory ShotStyle.fromJson(Map<String, dynamic> json, ShotStyle fallback) {
    Color? parsedAccent;
    final rawAccent = json['accent'];
    if (rawAccent is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(rawAccent)) {
      parsedAccent = Color(0xFF000000 | int.parse(rawAccent.substring(1), radix: 16));
    }
    return ShotStyle(
      layout: PortraitLayoutId.fromId(json['layout'] as String?),
      device: DeviceChoice.fromId(json['device'] as String?),
      tilt: (json['tilt'] as num?)?.toDouble().clamp(-12.0, 12.0),
      scale: ((json['scale'] as num?)?.toDouble() ?? fallback.scale).clamp(0.7, 1.25),
      offsetY: ((json['offsetY'] as num?)?.toDouble() ?? fallback.offsetY).clamp(-200.0, 200.0),
      accent: parsedAccent,
      motif: ((json['motif'] as num?)?.toDouble() ?? fallback.motif).clamp(0.0, 1.0),
      background: BackgroundId.fromId(json['background'] as String?),
      callout: StudioFracRect.tryFromJson(json['callout']),
      duoScene: StudioSceneId.tryFromId(json['duoScene'] as String?) ?? fallback.duoScene,
      art: kStudioArtTemplates.contains(json['art']) ? json['art'] as String : fallback.art,
    );
  }
}

class StudioVariant {
  const StudioVariant({
    required this.theme,
    required this.copy,
    required this.styles,
    this.panorama = false,
  });

  final StudioTheme theme;
  final Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> copy;
  final Map<StudioSceneId, ShotStyle> styles;
  final bool panorama;

  StudioVariant copyWith({
    StudioTheme? theme,
    Map<StudioLanguage, Map<StudioSceneId, ShotCopy>>? copy,
    Map<StudioSceneId, ShotStyle>? styles,
    bool? panorama,
  }) =>
      StudioVariant(
        theme: theme ?? this.theme,
        copy: copy ?? this.copy,
        styles: styles ?? this.styles,
        panorama: panorama ?? this.panorama,
      );

  Map<String, dynamic> toJson() => {
        'theme': theme.id,
        'panorama': panorama,
        'styles': {for (final e in styles.entries) e.key.id: e.value.toJson()},
        'copy': {
          for (final langEntry in copy.entries)
            langEntry.key.code: {
              for (final sceneEntry in langEntry.value.entries) sceneEntry.key.id: sceneEntry.value.toJson(),
            },
        },
      };
}

/// Complete, deterministic spec passed to the renderer.
class ShotSpec {
  const ShotSpec({
    required this.scene,
    required this.locale,
    required this.preset,
    required this.copy,
    required this.theme,
    required this.style,
    this.panoramaIndex,
    this.panoramaCount = kPanoramaShots,
    this.panoramaBackground,
    this.panoramaMotif,
  });

  final StudioSceneId scene;
  final StudioLanguage locale;
  final StudioPreset preset;
  final ShotCopy copy;
  final StudioTheme theme;
  final ShotStyle style;
  final int? panoramaIndex;
  final int panoramaCount;
  final BackgroundId? panoramaBackground;
  final double? panoramaMotif;

  bool get hasPanorama => panoramaIndex != null && preset.isPortrait && style.layout != PortraitLayoutId.fullscreen;

  String get cacheKey =>
      '${scene.id}:${locale.code}:${preset.id}:${theme.id}:${style.toJson()}:${copy.toJson()}:$panoramaIndex';
}

Map<StudioSceneId, ShotStyle> defaultShotStyles() => const {
      StudioSceneId.drawing: ShotStyle(layout: PortraitLayoutId.hero),
      StudioSceneId.rig: ShotStyle(layout: PortraitLayoutId.callout),
      StudioSceneId.effects: ShotStyle(layout: PortraitLayoutId.portrait),
      StudioSceneId.animation: ShotStyle(layout: PortraitLayoutId.callout),
      StudioSceneId.filters: ShotStyle(layout: PortraitLayoutId.duo, duoScene: StudioSceneId.drawing),
      StudioSceneId.materials: ShotStyle(layout: PortraitLayoutId.portrait),
      StudioSceneId.export: ShotStyle(layout: PortraitLayoutId.callout),
    };

Map<VariantId, StudioVariant> buildDefaultVariants(
  Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> defaultCopy,
) {
  Map<StudioLanguage, Map<StudioSceneId, ShotCopy>> cloneCopy({bool stripSubtitles = false}) => {
        for (final lang in StudioLanguage.values)
          lang: {
            for (final scene in StudioSceneId.values)
              scene: stripSubtitles
                  ? defaultCopy[lang]![scene]!.copyWith(subtitle: '')
                  : defaultCopy[lang]![scene]!,
          },
      };

  // Variant A — Control
  final stylesA = {
    for (final scene in StudioSceneId.values)
      scene: defaultShotStyles()[scene]!.copyWith(
        layout: (scene == StudioSceneId.drawing || scene == StudioSceneId.effects)
            ? PortraitLayoutId.fullscreen
            : PortraitLayoutId.portrait,
      ),
  };

  // Variant B — Product clarity
  final copyB = cloneCopy(stripSubtitles: true);
  copyB[StudioLanguage.en] = {
    ...copyB[StudioLanguage.en]!,
    StudioSceneId.drawing: const ShotCopy(headline: 'Pro pixel art\ntools.', subtitle: '', badge: 'Layers & palettes'),
    StudioSceneId.rig: const ShotCopy(headline: '*Bone rigging*\nwith IK.', subtitle: '', badge: 'IK poses'),
    StudioSceneId.effects: const ShotCopy(headline: '*190+* live\neffects.', subtitle: '', badge: 'Live preview'),
    StudioSceneId.animation: const ShotCopy(headline: '*80+* ready\nanimations.', subtitle: '', badge: 'Timeline'),
    StudioSceneId.filters: const ShotCopy(headline: '*60+* pixel\nfilters.', subtitle: '', badge: 'CRT · Dither'),
    StudioSceneId.materials: const ShotCopy(headline: 'Wood, metal,\n*stone, ice.*', subtitle: '', badge: 'One tap'),
    StudioSceneId.export: const ShotCopy(headline: '*PNG, GIF* &\nsprite sheets.', subtitle: '', badge: 'Game-ready'),
  };
  final stylesB = {
    for (final scene in StudioSceneId.values)
      scene: defaultShotStyles()[scene]!.copyWith(
        layout: PortraitLayoutId.hero,
        background: BackgroundId.flat,
        device: DeviceChoice.iphone,
        motif: 0.2,
        tilt: 0.0,
      ),
  };

  // Variant C — Creative results
  final copyC = cloneCopy(stripSubtitles: true);
  copyC[StudioLanguage.en] = {
    ...copyC[StudioLanguage.en]!,
    StudioSceneId.drawing: const ShotCopy(headline: 'Make your next\n*pixel masterpiece.*', subtitle: ''),
    StudioSceneId.rig: const ShotCopy(headline: 'Give your hero\n*a skeleton.*', subtitle: '', badge: 'NEW'),
    StudioSceneId.effects: const ShotCopy(headline: 'Make it *glow,*\nburn, shimmer.', subtitle: '', badge: 'Live'),
    StudioSceneId.animation: const ShotCopy(headline: 'Watch your\nsprites *breathe.*', subtitle: ''),
    StudioSceneId.filters: const ShotCopy(headline: 'Give it that\n*retro* look.', subtitle: '', badge: 'Retro'),
    StudioSceneId.materials: const ShotCopy(headline: 'Turn flat into\n*gold & ice.*', subtitle: ''),
    StudioSceneId.export: const ShotCopy(headline: 'Drop it into\n*your game.*', subtitle: ''),
  };
  final stylesC = <StudioSceneId, ShotStyle>{
    StudioSceneId.drawing: const ShotStyle(
      layout: PortraitLayoutId.hero,
      background: BackgroundId.retro,
      accent: Color(0xFFC6F135),
      tilt: 4,
    ),
    StudioSceneId.rig: const ShotStyle(
      layout: PortraitLayoutId.callout,
      background: BackgroundId.scene,
      accent: Color(0xFFFF7AC6),
      tilt: -6,
    ),
    StudioSceneId.effects: const ShotStyle(
      layout: PortraitLayoutId.duo,
      duoScene: StudioSceneId.drawing,
      background: BackgroundId.retro,
      accent: Color(0xFF4FE3FF),
      tilt: 5,
    ),
    StudioSceneId.animation: const ShotStyle(
      layout: PortraitLayoutId.hero,
      background: BackgroundId.scene,
      accent: Color(0xFF9DFF6B),
      tilt: -4,
    ),
    StudioSceneId.filters: const ShotStyle(
      layout: PortraitLayoutId.callout,
      background: BackgroundId.retro,
      accent: Color(0xFFFFB454),
      tilt: 6,
    ),
    StudioSceneId.materials: const ShotStyle(
      layout: PortraitLayoutId.duo,
      duoScene: StudioSceneId.effects,
      background: BackgroundId.scene,
      accent: Color(0xFFFFD45C),
      tilt: -5,
    ),
    StudioSceneId.export: const ShotStyle(
      layout: PortraitLayoutId.hero,
      background: BackgroundId.scene,
      accent: Color(0xFF7BBEFF),
      tilt: 4,
    ),
  };

  return {
    VariantId.a: StudioVariant(
      theme: StudioTheme.playful,
      copy: cloneCopy(),
      styles: stylesA,
    ),
    VariantId.b: StudioVariant(
      theme: StudioTheme.minimal,
      copy: copyB,
      styles: stylesB,
    ),
    VariantId.c: StudioVariant(
      theme: StudioTheme.playful,
      copy: copyC,
      styles: stylesC,
    ),
  };
}

ShotSpec buildShotSpec(
  StudioVariant variant,
  StudioSceneId scene,
  StudioLanguage locale,
  StudioPreset preset,
) {
  final firstStyle = variant.styles[StudioSceneId.drawing]!;
  final usePanorama = variant.panorama && scene.index < kPanoramaShots;
  return ShotSpec(
    scene: scene,
    locale: locale,
    preset: preset,
    copy: variant.copy[locale]![scene]!,
    theme: variant.theme,
    style: variant.styles[scene]!,
    panoramaIndex: usePanorama ? scene.index : null,
    panoramaCount: kPanoramaShots,
    panoramaBackground: usePanorama ? firstStyle.background : null,
    panoramaMotif: usePanorama ? firstStyle.motif : null,
  );
}
