import 'package:flutter/material.dart';
import 'package:picell/data.dart';

import 'app_theme_geometry.dart';
import 'flagship/flagship_config.dart';
import 'pv_tokens.dart';
import 'art_deco.dart';
import 'art_nouevau.dart';
import 'autumn_harvest.dart';
import 'cherry_blossom.dart';
import 'candy_carnival.dart';
import 'copper_steampunk.dart';
import 'coral_reef.dart';
import 'cosmic.dart';
import 'crystaline.dart';
import 'cyberpunk.dart';
import 'dark.dart';
import 'data_stream.dart';
import 'enchanted_forest.dart';
import 'forest.dart';
import 'golden_hour.dart';
import 'gothic_theme.dart';
import 'ice_crystal.dart';
import 'light.dart';
import 'lofi_night.dart';
import 'midnight.dart';
import 'monochrome.dart';
import 'neon.dart';
import 'ocean.dart';
import 'origami.dart';
import 'pastel.dart';
import 'pointillism.dart';
import 'prismatic.dart';
import 'purple_rain.dart';
import 'retro_wave.dart';
import 'rose_quartz_garden.dart';
import 'stained_glass.dart';
import 'steampunk.dart';
import 'studio_dark.dart';
import 'sunset.dart';
import 'theme_type.dart';

import 'arctic_aurora.dart';
import 'deep_sea.dart';
import 'dream_scape.dart';
import 'toxic_waste.dart';
import 'volcanic.dart';
import 'emerald_forest.dart';
import 'winter_wonderland.dart';
import 'halloween.dart';
import 'bioluminescent_brutalism.dart';

export 'theme_type.dart';
export 'app_theme_geometry.dart';
export 'flagship/flagship_config.dart';
export 'pv_tokens.dart';

class AppTheme {
  static const defaultType = ThemeType.retroWave;
  static final defaultTheme = AppTheme.fromType(defaultType);

  final ThemeType type;
  final bool isDark;

  // Primary colors
  final Color primaryColor;
  final Color primaryVariant;
  final Color onPrimary;

  // Secondary colors
  final Color accentColor;
  final Color onAccent;

  // Background colors
  final Color background;
  final Color surface;
  final Color surfaceVariant;

  // Text colors
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;

  // UI element colors
  final Color divider;
  final Color toolbarColor;
  final Color error;
  final Color success;
  final Color warning;

  // Grid colors
  final Color gridLine;
  final Color gridBackground;

  // Canvas-related colors
  final Color canvasBackground;
  final Color selectionOutline;
  final Color selectionFill;

  // Icon colors
  final Color activeIcon;
  final Color inactiveIcon;

  // Font settings
  final TextTheme textTheme;
  final FontWeight primaryFontWeight;

  // Geometry — dimensional configuration (radii, paddings, elevations)
  final AppThemeGeometry geometry;

  // Flagship — null for non-flagship themes
  final FlagshipConfig? flagship;

  AppTheme({
    required this.type,
    required this.isDark,
    required this.primaryColor,
    required this.primaryVariant,
    required this.onPrimary,
    required this.accentColor,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.divider,
    required this.toolbarColor,
    required this.error,
    required this.success,
    required this.warning,
    required this.gridLine,
    required this.gridBackground,
    required this.canvasBackground,
    required this.selectionOutline,
    required this.selectionFill,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.textTheme,
    required this.primaryFontWeight,
    this.geometry = AppThemeGeometry.defaults,
    this.flagship,
  });

  factory AppTheme.fromType(ThemeType type) {
    switch (type) {
      case ThemeType.lightMode:
        return buildLightTheme();
      case ThemeType.darkMode:
        return buildDarkTheme();
      case ThemeType.midnight:
        return buildMidnightTheme();
      case ThemeType.forest:
        return buildForestTheme();
      case ThemeType.sunset:
        return buildSunsetTheme();
      case ThemeType.ocean:
        return buildOceanTheme();
      case ThemeType.monochrome:
        return buildMonochromeTheme();
      case ThemeType.neon:
        return buildNeonTheme();
      case ThemeType.cosmic:
        return buildCosmicTheme();
      case ThemeType.pastel:
        return buildPastelTheme();
      case ThemeType.purpleRain:
        return buildPurpleRainTheme();
      case ThemeType.goldenHour:
        return buildGoldenHourTheme();
      case ThemeType.cyberpunk:
        return buildCyberpunkTheme();
      case ThemeType.cherryBlossom:
        return buildCherryBlossomTheme();
      case ThemeType.retroWave:
        return buildRetroWaveTheme();
      case ThemeType.iceCrystal:
        return buildIceCrystalTheme();
      case ThemeType.volcanic:
        return buildVolcanicTheme();
      case ThemeType.arcticAurora:
        return buildArcticAuroraTheme();
      case ThemeType.toxicWaste:
        return buildToxicWasteTheme();
      case ThemeType.dreamscape:
        return buildDreamscapeTheme();
      case ThemeType.deepSea:
        return buildDeepSeaTheme();
      case ThemeType.copperSteampunk:
        return buildCopperSteampunkTheme();
      case ThemeType.prismatic:
        return buildPrismaticTheme();
      case ThemeType.emeraldForest:
        return buildEmeraldForestTheme();
      case ThemeType.roseQuartzGarden:
        return buildRoseQuartzGardenTheme();
      case ThemeType.winterWonderland:
        return buildWinterWonderlandTheme();
      case ThemeType.autumnHarvest:
        return buildAutumnHarvestTheme();
      case ThemeType.halloween:
        return buildHalloweenTheme();
      case ThemeType.steampunk:
        return buildSteampunkTheme();
      case ThemeType.studioDark:
        return buildStudioDarkTheme();
      case ThemeType.gothic:
        return buildGothicTheme();
      case ThemeType.artDeco:
        return buildArtDecoTheme();
      case ThemeType.crystalline:
        return buildCrystallineTheme();
      case ThemeType.enchantedForest:
        return buildEnchantedForestTheme();
      case ThemeType.coralReef:
        return buildCoralReefTheme();
      case ThemeType.stainedGlass:
        return buildStainedGlassTheme();
      case ThemeType.dataStream:
        return buildDataStreamTheme();
      case ThemeType.lofiNight:
        return buildLofiNightTheme();
      case ThemeType.artNouveau:
        return buildArtNouveauTheme();
      case ThemeType.origami:
        return buildOrigamiTheme();
      case ThemeType.pointillism:
        return buildPointillismTheme();
      case ThemeType.candyCarnival:
        return buildCandyCarnivalTheme();
      case ThemeType.bioluminescentBrutalism:
        return buildBioluminescentBrutalismTheme();
    }
  }

  ThemeData get themeData {
    final g = geometry;
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(g.cardRadius),
      side: g.cardBorderWidth > 0
          ? BorderSide(
              color: primaryColor.withValues(alpha: 0.4),
              width: g.cardBorderWidth,
            )
          : BorderSide.none,
    );

    var t = ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primaryColor,
        onPrimary: onPrimary,
        secondary: accentColor,
        onSecondary: onAccent,
        error: error,
        onError: isDark ? Colors.black : Colors.white,
        _background: background,
        _onBackground: textPrimary,
        surface: surface,
        onSurface: textPrimary,
      ),
      primaryColor: primaryColor,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: g.hasDividers ? divider : Colors.transparent,
      textTheme: textTheme,
      iconTheme: IconThemeData(
        color: activeIcon,
        size: g.iconSize,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: toolbarColor,
        foregroundColor: textPrimary,
        centerTitle: true,
        elevation: g.appBarElevation,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: textPrimary,
          letterSpacing: g.titleLetterSpacing,
        ),
      ),
      dialogBackgroundColor: surface,
      dialogTheme: DialogThemeData(
        elevation: g.dialogElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(g.dialogRadius),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        textStyle: TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(g.dialogRadius),
        ),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: toolbarColor,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(g.bottomSheetRadius),
          ),
        ),
        backgroundColor: surface,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(g.tooltipRadius),
          border: Border.all(color: divider),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        shadowColor: g.shadowColor ?? (isDark ? Colors.black54 : Colors.black12),
        elevation: g.cardElevation,
        shape: cardShape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: surfaceVariant,
        filled: true,
        labelStyle: TextStyle(color: textSecondary),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: divider),
          borderRadius: BorderRadius.circular(g.inputRadius),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: primaryColor, width: 2),
          borderRadius: BorderRadius.circular(g.inputRadius),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: error),
          borderRadius: BorderRadius.circular(g.inputRadius),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: error, width: 2),
          borderRadius: BorderRadius.circular(g.inputRadius),
        ),
        contentPadding: g.buttonPadding,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: onPrimary,
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(g.buttonRadius),
          ),
          padding: g.buttonPadding,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(g.buttonRadius),
          ),
          padding: g.buttonPadding,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          foregroundColor: onPrimary,
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(g.buttonRadius),
          ),
          padding: g.buttonPadding,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(g.buttonRadius),
          ),
          padding: g.buttonPadding,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.3),
        thumbColor: onPrimary,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return isDark ? Colors.grey.shade800 : Colors.grey.shade200;
        }),
        checkColor: WidgetStateProperty.all(onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(g.buttonRadius * 0.25),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return isDark ? Colors.grey.shade800 : Colors.grey.shade200;
        }),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor;
          }
          return isDark ? Colors.grey.shade800 : Colors.grey.shade300;
        }),
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return onPrimary;
          }
          return isDark ? Colors.grey.shade200 : Colors.white;
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[
        if (flagship != null) flagship!,
        PvTokens.fromTheme(this),
      ],
    );

    return t;
  }

  Color shift(Color c, double amount) {
    amount *= (isDark ? -1 : 1);

    /// Convert to HSL
    var hslc = HSLColor.fromColor(c);

    /// Add/Remove lightness
    double lightness = (hslc.lightness + amount).clamp(0, 1.0).toDouble();

    /// Convert back to Color
    return hslc.withLightness(lightness).toColor();
  }
}

class ThemeProvider extends ChangeNotifier {
  static const _themeKey = 'app_theme';
  AppTheme _currentTheme = AppTheme.defaultTheme;

  AppTheme get theme => _currentTheme;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = LocalStorage();
    final themeString = prefs.getString(_themeKey);

    if (themeString != null) {
      try {
        final themeType = ThemeType.values.firstWhere(
          (t) => t.toString() == themeString,
          orElse: () => ThemeType.darkMode,
        );
        _currentTheme = AppTheme.fromType(themeType);
        notifyListeners();
      } catch (e) {
        // If theme loading fails, use default
        _currentTheme = AppTheme.defaultTheme;
      }
    }
  }

  Future<void> setTheme(ThemeType themeType) async {
    _currentTheme = AppTheme.fromType(themeType);

    final prefs = LocalStorage();
    prefs.setString(_themeKey, themeType.toString());

    notifyListeners();
  }
}
