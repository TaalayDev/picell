enum ThemeType {
  darkMode,
  lightMode,
  midnight,
  forest,
  sunset,
  ocean,
  monochrome,
  neon,
  cosmic,
  pastel,
  purpleRain,
  goldenHour,
  cyberpunk,
  cherryBlossom,
  retroWave,
  iceCrystal,
  volcanic,
  arcticAurora,
  toxicWaste,
  dreamscape,
  deepSea,
  copperSteampunk,
  prismatic,
  emeraldForest,
  roseQuartzGarden,
  winterWonderland,
  autumnHarvest,
  halloween,
  steampunk,
  gothic,
  artDeco,
  crystalline,
  enchantedForest,
  coralReef,
  stainedGlass,
  dataStream,
  lofiNight,
  artNouveau,
  origami,
  pointillism,
  candyCarnival,
  bioluminescentBrutalism,
  studioDark;

  // Selector category is independent of the visual FlagshipConfig.
  static const flagshipThemeTypes = [
    ThemeType.cosmic,
    ThemeType.cherryBlossom,
    ThemeType.retroWave,
    ThemeType.steampunk,
    ThemeType.crystalline,
    ThemeType.origami,
    ThemeType.candyCarnival,
    ThemeType.studioDark,
  ];

  static const List<ThemeType> lockedThemeTypes = [
    ThemeType.ocean,
    ThemeType.monochrome,
    ThemeType.neon,
    ThemeType.purpleRain,
    ThemeType.goldenHour,
    ThemeType.cyberpunk,
    ThemeType.volcanic,
    ThemeType.arcticAurora,
    ThemeType.toxicWaste,
    ThemeType.dreamscape,
    ThemeType.deepSea,
    ThemeType.copperSteampunk,
    ThemeType.prismatic,
    ThemeType.autumnHarvest,
    ThemeType.gothic,
    ThemeType.artDeco,
    ThemeType.enchantedForest,
    ThemeType.coralReef,
    ThemeType.stainedGlass,
    ThemeType.lofiNight,
    ThemeType.artNouveau,
    ThemeType.pointillism,
  ];

  bool get isDark => [
        ThemeType.darkMode,
        ThemeType.midnight,
        ThemeType.monochrome,
        ThemeType.neon,
        ThemeType.cosmic,
        ThemeType.purpleRain,
        ThemeType.cyberpunk,
        ThemeType.retroWave,
        ThemeType.iceCrystal,
        ThemeType.volcanic,
        ThemeType.toxicWaste,
        ThemeType.deepSea,
        ThemeType.copperSteampunk,
        ThemeType.prismatic,
        ThemeType.halloween,
        ThemeType.steampunk,
        ThemeType.gothic,
        ThemeType.artDeco,
        ThemeType.crystalline,
        ThemeType.enchantedForest,
        ThemeType.stainedGlass,
        ThemeType.dataStream,
        ThemeType.lofiNight,
        ThemeType.bioluminescentBrutalism,
        ThemeType.studioDark,
      ].contains(this);

  bool get isLocked => lockedThemeTypes.contains(this);

  bool get isLight => !isDark;

  String get displayName {
    switch (this) {
      case ThemeType.darkMode:
        return 'Dark Mode';
      case ThemeType.lightMode:
        return 'Light Mode';
      case ThemeType.midnight:
        return 'Midnight';
      case ThemeType.forest:
        return 'Forest';
      case ThemeType.sunset:
        return 'Sunset';
      case ThemeType.ocean:
        return 'Ocean';
      case ThemeType.monochrome:
        return 'Monochrome';
      case ThemeType.neon:
        return 'Neon';
      case ThemeType.cosmic:
        return 'Cosmic';
      case ThemeType.pastel:
        return 'Pastel';
      case ThemeType.purpleRain:
        return 'Purple Rain';
      case ThemeType.goldenHour:
        return 'Golden Hour';
      case ThemeType.cyberpunk:
        return 'Cyberpunk';
      case ThemeType.cherryBlossom:
        return 'Cherry Blossom';
      case ThemeType.retroWave:
        return 'Retro Wave';
      case ThemeType.iceCrystal:
        return 'Ice Crystal';
      case ThemeType.volcanic:
        return 'Volcanic';
      case ThemeType.arcticAurora:
        return 'Arctic Aurora';
      case ThemeType.toxicWaste:
        return 'Toxic Waste';
      case ThemeType.dreamscape:
        return 'Dreamscape';
      case ThemeType.deepSea:
        return 'Deep Sea';
      case ThemeType.copperSteampunk:
        return 'Copper Steampunk';
      case ThemeType.prismatic:
        return 'Prismatic';
      case ThemeType.emeraldForest:
        return 'Emerald Forest';
      case ThemeType.roseQuartzGarden:
        return 'Rose Quartz Garden';
      case ThemeType.winterWonderland:
        return 'Winter Wonderland';
      case ThemeType.autumnHarvest:
        return 'Autumn Harvest';
      case ThemeType.halloween:
        return 'Halloween';
      case ThemeType.steampunk:
        return 'Steampunk';
      case ThemeType.gothic:
        return 'Gothic';
      case ThemeType.artDeco:
        return 'Art Deco';
      case ThemeType.crystalline:
        return 'Crystalline';
      case ThemeType.enchantedForest:
        return 'Enchanted Forest';
      case ThemeType.coralReef:
        return 'Coral Reef';
      case ThemeType.stainedGlass:
        return 'Stained Glass';
      case ThemeType.dataStream:
        return 'Data Stream';
      case ThemeType.lofiNight:
        return 'Lofi Night';
      case ThemeType.artNouveau:
        return 'Art Nouveau';
      case ThemeType.origami:
        return 'Origami';
      case ThemeType.pointillism:
        return 'Pointillism';
      case ThemeType.candyCarnival:
        return 'Candy Carnival';
      case ThemeType.bioluminescentBrutalism:
        return 'Bioluminescent Brutalism';
      case ThemeType.studioDark:
        return 'Studio Dark';
    }
  }

  Duration get animationDuration {
    switch (this) {
      case ThemeType.cosmic:
        return const Duration(seconds: 52);
      case ThemeType.neon:
        return const Duration(seconds: 68);
      case ThemeType.midnight:
        return const Duration(seconds: 76);
      case ThemeType.ocean:
        return const Duration(seconds: 76);
      case ThemeType.forest:
        return const Duration(seconds: 52);
      case ThemeType.sunset:
        return const Duration(seconds: 76);
      case ThemeType.pastel:
        return const Duration(seconds: 76);
      case ThemeType.purpleRain:
        return const Duration(seconds: 64);
      case ThemeType.goldenHour:
        return const Duration(seconds: 72);
      case ThemeType.cyberpunk:
        return const Duration(seconds: 72);
      case ThemeType.cherryBlossom:
        return const Duration(seconds: 25);
      case ThemeType.retroWave:
        return const Duration(seconds: 14);
      case ThemeType.iceCrystal:
        return const Duration(seconds: 76);
      case ThemeType.volcanic:
        return const Duration(seconds: 68);
      case ThemeType.arcticAurora:
        return const Duration(seconds: 76);
      case ThemeType.toxicWaste:
        return const Duration(seconds: 52);
      case ThemeType.dreamscape:
        return const Duration(seconds: 80);
      case ThemeType.deepSea:
        return const Duration(seconds: 76);
      case ThemeType.halloween:
        return const Duration(seconds: 76);
      case ThemeType.copperSteampunk:
        return const Duration(seconds: 56);
      case ThemeType.prismatic:
        return const Duration(seconds: 52);
      case ThemeType.emeraldForest:
        return const Duration(seconds: 76);
      case ThemeType.roseQuartzGarden:
        return const Duration(seconds: 76);
      case ThemeType.winterWonderland:
        return const Duration(seconds: 52);
      case ThemeType.autumnHarvest:
        return const Duration(seconds: 52);
      case ThemeType.artDeco:
        return const Duration(seconds: 52);
      case ThemeType.crystalline:
        return const Duration(seconds: 48);
      case ThemeType.enchantedForest:
        return const Duration(seconds: 56);
      case ThemeType.coralReef:
        return const Duration(seconds: 52);
      case ThemeType.stainedGlass:
        return const Duration(seconds: 56);
      case ThemeType.dataStream:
        return const Duration(seconds: 76);
      case ThemeType.candyCarnival:
        return const Duration(seconds: 48);
      case ThemeType.origami:
        return const Duration(seconds: 56);
      case ThemeType.pointillism:
        return const Duration(seconds: 52);
      case ThemeType.artNouveau:
        return const Duration(seconds: 56);
      case ThemeType.darkMode:
        return const Duration(seconds: 48);
      case ThemeType.lightMode:
        return const Duration(seconds: 48);
      case ThemeType.lofiNight:
        return const Duration(seconds: 56);
      case ThemeType.gothic:
        return const Duration(seconds: 56);
      case ThemeType.monochrome:
        return const Duration(seconds: 76);
      case ThemeType.studioDark:
        return const Duration(seconds: 40);
      case ThemeType.bioluminescentBrutalism:
        return const Duration(seconds: 76);
      default:
        return const Duration(seconds: 10);
    }
  }
}
