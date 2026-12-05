import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/storage/local_storage.dart';
import '../pixel/gradient/gradient_options.dart';
import '../pixel/gradient/gradient_renderer.dart';
import '../pixel/tools.dart';
import 'providers.dart';

part 'editor_settings_provider.g.dart';

/// Input mode for touch/stylus handling
enum InputMode {
  /// Both touch and stylus can draw
  standard,

  /// Only stylus can draw, touch is for navigation only
  stylusOnly,
}

enum TransformInterpolation {
  nearest,
  bilinear,

  /// Nearest-neighbour resizing; RotSprite rotation (clean pixel-art
  /// diagonals). Stored by index, so it must stay last.
  rotSprite;

  /// The `PixelUtils` sampler: RotSprite resizes with nearest neighbour.
  int get pixelUtilsValue => this == rotSprite ? nearest.index : index;
}

/// Which colours the gradient uses. Persisted by index.
enum GradientEnd {
  /// Primary → secondary colour.
  secondaryColor,

  /// Primary → transparent.
  transparent,

  /// The saved colour ramp, used verbatim as the bands (no new colours).
  ramp,
}

/// What desktop right-click on the canvas does.
enum RightClickAction {
  eyedropper,
  secondaryColor,
  eraser,
}

/// What mouse scroll-wheel over the canvas does.
enum ScrollWheelMode {
  zoom,
  pan,
}

/// Canvas transparency backdrop style.
enum CheckerboardStyle {
  solid,
  light,
  dark,
}

/// Display pixel aspect ratio for retro/CRT pixel art.
enum PixelAspectRatio {
  square('1:1', 1.0),
  wide('2:1', 2.0),
  tall('1:2', 0.5);

  const PixelAspectRatio(this.label, this.factor);
  final String label;
  final double factor;
}

/// How stylus pressure maps to brush strokes.
enum StylusPressureMode {
  off,
  size,
  opacity,
}

/// Animation playback loop direction.
enum PlaybackLoopMode {
  forward('Forward'),
  reverse('Reverse'),
  pingPong('Ping-Pong');

  const PlaybackLoopMode(this.label);
  final String label;
}

/// Most colours a gradient ramp may hold.
const kMaxGradientRampColors = 16;

/// Editor settings state
class EditorSettings {
  const EditorSettings({
    this.inputMode = InputMode.standard,
    this.showGrid = true,
    this.zoomSensitivity = 0.5,
    this.minZoom = 0.5,
    this.maxZoom = 5.0,
    this.twoFingerUndoEnabled = true,
    this.showPixelGrid = true,
    this.pixelGridOpacity = 0.3,
    this.transformInterpolation = TransformInterpolation.bilinear,
    this.wandTolerance = 0,
    this.wandContiguous = true,
    this.secondaryColor = const Color(0xFFFFFFFF),
    this.gradientType = GradientType.linear,
    this.gradientTarget = GradientTarget.layer,
    this.gradientEnd = GradientEnd.secondaryColor,
    this.gradientSteps = 6,
    this.gradientDither = GradientDither.bayer4,
    this.gradientDitherSpread = 0.5,
    this.gradientBlend = GradientBlend.over,
    this.gradientRamp = const [],
    this.pixelPerfect = false,
    this.brushShape = BrushShape.square,
    this.mirrorAxis = MirrorAxis.vertical,
    this.rightClickAction = RightClickAction.eyedropper,
    this.scrollWheelMode = ScrollWheelMode.zoom,
    this.invertScrollZoom = false,
    this.useCustomCursors = true,
    this.showBrushOutline = true,
    this.tileGridSize = 0,
    this.pixelGridMinZoom = 1.0,
    this.threeFingerRedoEnabled = true,
    this.hapticsEnabled = true,
    this.checkerboardStyle = CheckerboardStyle.solid,
    this.checkerboardSize = 8,
    this.undoHistoryLimit = 100,
    this.defaultExportScale = 4,
    this.leftHandedMode = false,
    this.showMiniPreview = false,
    this.pixelAspectRatio = PixelAspectRatio.square,
    this.stylusPressureMode = StylusPressureMode.off,
    this.onionSkinPrevCount = 1,
    this.onionSkinNextCount = 0,
    this.onionSkinTintEnabled = true,
    this.playbackLoopMode = PlaybackLoopMode.forward,
    this.mirrorAxisOffset = 0.5,
    this.reduceMotion = false,
  });

  /// Current input mode (standard or stylus-only)
  final InputMode inputMode;

  /// Whether to show the canvas grid
  final bool showGrid;

  /// Zoom sensitivity (0.1 - 1.0)
  final double zoomSensitivity;

  /// Minimum zoom level
  final double minZoom;

  /// Maximum zoom level
  final double maxZoom;

  /// Whether two-finger tap triggers undo
  final bool twoFingerUndoEnabled;

  /// Whether to show pixel grid overlay
  final bool showPixelGrid;

  /// Pixel grid opacity (0.0 - 1.0)
  final double pixelGridOpacity;

  /// Sampling used for selection resize/rotate transforms
  final TransformInterpolation transformInterpolation;

  /// Magic wand color tolerance as a percentage (0-100). Mapped onto the
  /// service's Euclidean ARGB distance threshold (0-255).
  final int wandTolerance;

  /// Magic wand: flood-fill from the tapped pixel (true) or select every
  /// matching color on the layer (false).
  final bool wandContiguous;

  /// Background/secondary colour; X swaps it with the primary colour.
  final Color secondaryColor;

  final GradientType gradientType;
  final GradientTarget gradientTarget;
  final GradientEnd gradientEnd;

  /// Solid colour bands, or 0 for a smooth gradient.
  final int gradientSteps;
  final GradientDither gradientDither;
  final double gradientDitherSpread;
  final GradientBlend gradientBlend;

  /// Colours for [GradientEnd.ramp], first to last.
  final List<Color> gradientRamp;

  /// Live L-corner ("doubles") removal for 1px freehand pencil strokes.
  final bool pixelPerfect;

  /// Stamp shape used by multi-pixel pencil/eraser strokes and hover outlines.
  final BrushShape brushShape;

  /// Active mirror axis when [PixelModifier.mirror] is enabled.
  final MirrorAxis mirrorAxis;

  /// Action triggered on desktop right-click over the canvas.
  final RightClickAction rightClickAction;

  /// Mouse scroll-wheel navigation mode over the canvas.
  final ScrollWheelMode scrollWheelMode;

  /// Invert scroll-wheel zoom direction.
  final bool invertScrollZoom;

  /// Use custom SVG instrument cursors instead of OS system cursors.
  final bool useCustomCursors;

  /// Draw a crisp pixel-footprint outline under the pointer while hovering.
  final bool showBrushOutline;

  /// Major tile grid spacing in canvas pixels (0 = off; e.g. 8, 16, 32).
  final int tileGridSize;

  /// Auto-hide the 1×1 pixel grid below this viewport zoom scale.
  final double pixelGridMinZoom;

  /// Whether three-finger tap triggers redo on touch devices.
  final bool threeFingerRedoEnabled;

  /// Whether mobile editor actions trigger subtle haptic feedback.
  final bool hapticsEnabled;

  /// Canvas transparency backdrop style (solid white, light checker, or dark checker).
  final CheckerboardStyle checkerboardStyle;

  /// Checkerboard cell size in logical pixels (4, 8, 16, or 32).
  final int checkerboardSize;

  /// Maximum undo steps retained in memory (50, 100, or 250).
  final int undoHistoryLimit;

  /// Default integer export scale multiplier (1, 2, 4, or 8).
  final int defaultExportScale;

  /// Mirrors desktop tool rail & inspector for left-handed artists.
  final bool leftHandedMode;

  /// Shows a floating live 1×/2×/4× mini-preview window over the canvas stage.
  final bool showMiniPreview;

  /// Display pixel aspect ratio (1:1, 2:1, or 1:2).
  final PixelAspectRatio pixelAspectRatio;

  /// How stylus pressure affects brush strokes.
  final StylusPressureMode stylusPressureMode;

  /// Number of previous frames shown in onion skin (1..3).
  final int onionSkinPrevCount;

  /// Number of next frames shown in onion skin (0..2).
  final int onionSkinNextCount;

  /// Whether previous/next onion skin frames are tinted warm red / cool blue.
  final bool onionSkinTintEnabled;

  /// Direction/loop mode for in-place animation playback.
  final PlaybackLoopMode playbackLoopMode;

  /// Normalized position (0.1..0.9) of the mirror symmetry axis across the canvas.
  final double mirrorAxisOffset;

  /// Reduces non-essential UI animations and transitions for accessibility.
  final bool reduceMotion;

  /// Ramp mode is only active with at least two colours; otherwise it falls
  /// back to primary → secondary.
  bool get usesGradientRamp =>
      gradientEnd == GradientEnd.ramp && gradientRamp.length >= 2;

  GradientOptions get gradientOptions => GradientOptions(
        type: gradientType,
        target: gradientTarget,
        endColor: gradientEnd == GradientEnd.transparent
            ? const Color(0x00000000)
            : secondaryColor,
        stops: usesGradientRamp ? gradientRamp : null,
        // A ramp always renders one band per colour, so only its own
        // colours appear (dither mixes neighbours).
        steps: usesGradientRamp
            ? gradientRamp.length
            : (gradientSteps < 2 ? null : gradientSteps),
        dither: gradientDither,
        ditherSpread: gradientDitherSpread,
        blend: gradientBlend,
      );

  /// Whether stylus mode is active
  bool get isStylusMode => inputMode == InputMode.stylusOnly;

  EditorSettings copyWith({
    InputMode? inputMode,
    bool? showGrid,
    double? zoomSensitivity,
    double? minZoom,
    double? maxZoom,
    bool? twoFingerUndoEnabled,
    bool? showPixelGrid,
    double? pixelGridOpacity,
    TransformInterpolation? transformInterpolation,
    int? wandTolerance,
    bool? wandContiguous,
    Color? secondaryColor,
    GradientType? gradientType,
    GradientTarget? gradientTarget,
    GradientEnd? gradientEnd,
    int? gradientSteps,
    GradientDither? gradientDither,
    double? gradientDitherSpread,
    GradientBlend? gradientBlend,
    List<Color>? gradientRamp,
    bool? pixelPerfect,
    BrushShape? brushShape,
    MirrorAxis? mirrorAxis,
    RightClickAction? rightClickAction,
    ScrollWheelMode? scrollWheelMode,
    bool? invertScrollZoom,
    bool? useCustomCursors,
    bool? showBrushOutline,
    int? tileGridSize,
    double? pixelGridMinZoom,
    bool? threeFingerRedoEnabled,
    bool? hapticsEnabled,
    CheckerboardStyle? checkerboardStyle,
    int? checkerboardSize,
    int? undoHistoryLimit,
    int? defaultExportScale,
    bool? leftHandedMode,
    bool? showMiniPreview,
    PixelAspectRatio? pixelAspectRatio,
    StylusPressureMode? stylusPressureMode,
    int? onionSkinPrevCount,
    int? onionSkinNextCount,
    bool? onionSkinTintEnabled,
    PlaybackLoopMode? playbackLoopMode,
    double? mirrorAxisOffset,
    bool? reduceMotion,
  }) {
    return EditorSettings(
      inputMode: inputMode ?? this.inputMode,
      showGrid: showGrid ?? this.showGrid,
      zoomSensitivity: zoomSensitivity ?? this.zoomSensitivity,
      minZoom: minZoom ?? this.minZoom,
      maxZoom: maxZoom ?? this.maxZoom,
      twoFingerUndoEnabled: twoFingerUndoEnabled ?? this.twoFingerUndoEnabled,
      showPixelGrid: showPixelGrid ?? this.showPixelGrid,
      pixelGridOpacity: pixelGridOpacity ?? this.pixelGridOpacity,
      transformInterpolation:
          transformInterpolation ?? this.transformInterpolation,
      wandTolerance: wandTolerance ?? this.wandTolerance,
      wandContiguous: wandContiguous ?? this.wandContiguous,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      gradientType: gradientType ?? this.gradientType,
      gradientTarget: gradientTarget ?? this.gradientTarget,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      gradientSteps: gradientSteps ?? this.gradientSteps,
      gradientDither: gradientDither ?? this.gradientDither,
      gradientDitherSpread: gradientDitherSpread ?? this.gradientDitherSpread,
      gradientBlend: gradientBlend ?? this.gradientBlend,
      gradientRamp: gradientRamp ?? this.gradientRamp,
      pixelPerfect: pixelPerfect ?? this.pixelPerfect,
      brushShape: brushShape ?? this.brushShape,
      mirrorAxis: mirrorAxis ?? this.mirrorAxis,
      rightClickAction: rightClickAction ?? this.rightClickAction,
      scrollWheelMode: scrollWheelMode ?? this.scrollWheelMode,
      invertScrollZoom: invertScrollZoom ?? this.invertScrollZoom,
      useCustomCursors: useCustomCursors ?? this.useCustomCursors,
      showBrushOutline: showBrushOutline ?? this.showBrushOutline,
      tileGridSize: tileGridSize ?? this.tileGridSize,
      pixelGridMinZoom: pixelGridMinZoom ?? this.pixelGridMinZoom,
      threeFingerRedoEnabled:
          threeFingerRedoEnabled ?? this.threeFingerRedoEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      checkerboardStyle: checkerboardStyle ?? this.checkerboardStyle,
      checkerboardSize: checkerboardSize ?? this.checkerboardSize,
      undoHistoryLimit: undoHistoryLimit ?? this.undoHistoryLimit,
      defaultExportScale: defaultExportScale ?? this.defaultExportScale,
      leftHandedMode: leftHandedMode ?? this.leftHandedMode,
      showMiniPreview: showMiniPreview ?? this.showMiniPreview,
      pixelAspectRatio: pixelAspectRatio ?? this.pixelAspectRatio,
      stylusPressureMode: stylusPressureMode ?? this.stylusPressureMode,
      onionSkinPrevCount: onionSkinPrevCount ?? this.onionSkinPrevCount,
      onionSkinNextCount: onionSkinNextCount ?? this.onionSkinNextCount,
      onionSkinTintEnabled: onionSkinTintEnabled ?? this.onionSkinTintEnabled,
      playbackLoopMode: playbackLoopMode ?? this.playbackLoopMode,
      mirrorAxisOffset: mirrorAxisOffset ?? this.mirrorAxisOffset,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EditorSettings &&
        other.inputMode == inputMode &&
        other.showGrid == showGrid &&
        other.zoomSensitivity == zoomSensitivity &&
        other.minZoom == minZoom &&
        other.maxZoom == maxZoom &&
        other.twoFingerUndoEnabled == twoFingerUndoEnabled &&
        other.showPixelGrid == showPixelGrid &&
        other.pixelGridOpacity == pixelGridOpacity &&
        other.transformInterpolation == transformInterpolation &&
        other.wandTolerance == wandTolerance &&
        other.wandContiguous == wandContiguous &&
        other.secondaryColor == secondaryColor &&
        other.gradientType == gradientType &&
        other.gradientTarget == gradientTarget &&
        other.gradientEnd == gradientEnd &&
        other.gradientSteps == gradientSteps &&
        other.gradientDither == gradientDither &&
        other.gradientDitherSpread == gradientDitherSpread &&
        other.gradientBlend == gradientBlend &&
        _listEquals(other.gradientRamp, gradientRamp) &&
        other.pixelPerfect == pixelPerfect &&
        other.brushShape == brushShape &&
        other.mirrorAxis == mirrorAxis &&
        other.rightClickAction == rightClickAction &&
        other.scrollWheelMode == scrollWheelMode &&
        other.invertScrollZoom == invertScrollZoom &&
        other.useCustomCursors == useCustomCursors &&
        other.showBrushOutline == showBrushOutline &&
        other.tileGridSize == tileGridSize &&
        other.pixelGridMinZoom == pixelGridMinZoom &&
        other.threeFingerRedoEnabled == threeFingerRedoEnabled &&
        other.hapticsEnabled == hapticsEnabled &&
        other.checkerboardStyle == checkerboardStyle &&
        other.checkerboardSize == checkerboardSize &&
        other.undoHistoryLimit == undoHistoryLimit &&
        other.defaultExportScale == defaultExportScale &&
        other.leftHandedMode == leftHandedMode &&
        other.showMiniPreview == showMiniPreview &&
        other.pixelAspectRatio == pixelAspectRatio &&
        other.stylusPressureMode == stylusPressureMode &&
        other.onionSkinPrevCount == onionSkinPrevCount &&
        other.onionSkinNextCount == onionSkinNextCount &&
        other.onionSkinTintEnabled == onionSkinTintEnabled &&
        other.playbackLoopMode == playbackLoopMode &&
        other.mirrorAxisOffset == mirrorAxisOffset &&
        other.reduceMotion == reduceMotion;
  }

  @override
  int get hashCode => Object.hashAll([
        inputMode,
        showGrid,
        zoomSensitivity,
        minZoom,
        maxZoom,
        twoFingerUndoEnabled,
        showPixelGrid,
        pixelGridOpacity,
        transformInterpolation,
        wandTolerance,
        wandContiguous,
        secondaryColor,
        gradientType,
        gradientTarget,
        gradientEnd,
        gradientSteps,
        gradientDither,
        gradientDitherSpread,
        gradientBlend,
        Object.hashAll(gradientRamp),
        pixelPerfect,
        brushShape,
        mirrorAxis,
        rightClickAction,
        scrollWheelMode,
        invertScrollZoom,
        useCustomCursors,
        showBrushOutline,
        tileGridSize,
        pixelGridMinZoom,
        threeFingerRedoEnabled,
        hapticsEnabled,
        checkerboardStyle,
        checkerboardSize,
        undoHistoryLimit,
        defaultExportScale,
        leftHandedMode,
        showMiniPreview,
        pixelAspectRatio,
        stylusPressureMode,
        onionSkinPrevCount,
        onionSkinNextCount,
        onionSkinTintEnabled,
        playbackLoopMode,
        mirrorAxisOffset,
        reduceMotion,
      ]);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// Storage keys for editor settings
const _kInputMode = 'editor_input_mode';
const _kShowGrid = 'editor_show_grid';
const _kZoomSensitivity = 'editor_zoom_sensitivity';
const _kMinZoom = 'editor_min_zoom';
const _kMaxZoom = 'editor_max_zoom';
const _kTwoFingerUndo = 'editor_two_finger_undo';
const _kShowPixelGrid = 'editor_show_pixel_grid';
const _kPixelGridOpacity = 'editor_pixel_grid_opacity';
const _kTransformInterpolation = 'editor_transform_interpolation';
const _kWandTolerance = 'editor_wand_tolerance';
const _kWandContiguous = 'editor_wand_contiguous';
const _kSecondaryColor = 'editor_secondary_color';
const _kGradientType = 'editor_gradient_type';
const _kGradientTarget = 'editor_gradient_target';
const _kGradientEnd = 'editor_gradient_end';
const _kGradientSteps = 'editor_gradient_steps';
const _kGradientDither = 'editor_gradient_dither';
const _kGradientDitherSpread = 'editor_gradient_dither_spread';
const _kGradientBlend = 'editor_gradient_blend';
const _kGradientRamp = 'editor_gradient_ramp';
const _kPixelPerfect = 'editor_pixel_perfect';
const _kBrushShape = 'editor_brush_shape';
const _kMirrorAxis = 'editor_mirror_axis';
const _kRightClickAction = 'editor_right_click_action';
const _kScrollWheelMode = 'editor_scroll_wheel_mode';
const _kInvertScrollZoom = 'editor_invert_scroll_zoom';
const _kUseCustomCursors = 'editor_use_custom_cursors';
const _kShowBrushOutline = 'editor_show_brush_outline';
const _kTileGridSize = 'editor_tile_grid_size';
const _kPixelGridMinZoom = 'editor_pixel_grid_min_zoom';
const _kThreeFingerRedo = 'editor_three_finger_redo';
const _kHapticsEnabled = 'editor_haptics_enabled';
const _kCheckerboardStyle = 'editor_checkerboard_style';
const _kCheckerboardSize = 'editor_checkerboard_size';
const _kUndoHistoryLimit = 'editor_undo_history_limit';
const _kDefaultExportScale = 'editor_default_export_scale';
const _kLeftHandedMode = 'editor_left_handed_mode';
const _kShowMiniPreview = 'editor_show_mini_preview';
const _kPixelAspectRatio = 'editor_pixel_aspect_ratio';
const _kStylusPressureMode = 'editor_stylus_pressure_mode';
const _kOnionSkinPrevCount = 'editor_onion_skin_prev_count';
const _kOnionSkinNextCount = 'editor_onion_skin_next_count';
const _kOnionSkinTint = 'editor_onion_skin_tint';
const _kPlaybackLoopMode = 'editor_playback_loop_mode';
const _kMirrorAxisOffset = 'editor_mirror_axis_offset';
const _kReduceMotion = 'editor_reduce_motion';

T _enumAt<T>(List<T> values, int? index, T fallback) =>
    index == null || index < 0 || index >= values.length
        ? fallback
        : values[index];

@riverpod
class EditorSettingsNotifier extends _$EditorSettingsNotifier {
  late LocalStorage _storage;

  @override
  EditorSettings build() {
    _storage = ref.read(localStorageProvider);
    return _loadSettings();
  }

  EditorSettings _loadSettings() {
    final inputModeIndex = _storage.getInt(_kInputMode) ?? 0;
    final showGrid = _storage.getBool(_kShowGrid) ?? true;
    final zoomSensitivity = _storage.getDouble(_kZoomSensitivity) ?? 0.5;
    final minZoom = _storage.getDouble(_kMinZoom) ?? 0.5;
    final maxZoom = _storage.getDouble(_kMaxZoom) ?? 5.0;
    final twoFingerUndo = _storage.getBool(_kTwoFingerUndo) ?? true;
    final showPixelGrid = _storage.getBool(_kShowPixelGrid) ?? true;
    final pixelGridOpacity = _storage.getDouble(_kPixelGridOpacity) ?? 0.3;
    final transformInterpolationIndex =
        _storage.getInt(_kTransformInterpolation) ??
            TransformInterpolation.bilinear.index;
    final wandTolerance = _storage.getInt(_kWandTolerance) ?? 0;
    final wandContiguous = _storage.getBool(_kWandContiguous) ?? true;
    const defaults = EditorSettings();

    return EditorSettings(
      inputMode: InputMode
          .values[inputModeIndex.clamp(0, InputMode.values.length - 1)],
      showGrid: showGrid,
      zoomSensitivity: zoomSensitivity.clamp(0.1, 1.0),
      minZoom: minZoom.clamp(0.1, 1.0),
      maxZoom: maxZoom.clamp(2.0, 20.0),
      twoFingerUndoEnabled: twoFingerUndo,
      showPixelGrid: showPixelGrid,
      pixelGridOpacity: pixelGridOpacity.clamp(0.0, 1.0),
      transformInterpolation:
          TransformInterpolation.values[transformInterpolationIndex.clamp(
        0,
        TransformInterpolation.values.length - 1,
      )],
      wandTolerance: wandTolerance.clamp(0, 100),
      wandContiguous: wandContiguous,
      secondaryColor: Color(
          _storage.getInt(_kSecondaryColor) ??
              defaults.secondaryColor.toARGB32()),
      gradientType: _enumAt(GradientType.values,
          _storage.getInt(_kGradientType), defaults.gradientType),
      gradientTarget: _enumAt(GradientTarget.values,
          _storage.getInt(_kGradientTarget), defaults.gradientTarget),
      gradientEnd: _enumAt(GradientEnd.values, _storage.getInt(_kGradientEnd),
          defaults.gradientEnd),
      gradientSteps: (_storage.getInt(_kGradientSteps) ??
              defaults.gradientSteps)
          .clamp(0, 32),
      gradientDither: _enumAt(GradientDither.values,
          _storage.getInt(_kGradientDither), defaults.gradientDither),
      gradientDitherSpread: (_storage.getDouble(_kGradientDitherSpread) ??
              defaults.gradientDitherSpread)
          .clamp(0.0, 1.0),
      gradientBlend: _enumAt(GradientBlend.values,
          _storage.getInt(_kGradientBlend), defaults.gradientBlend),
      gradientRamp: [
        for (final hex in _storage.getStringList(_kGradientRamp) ?? const [])
          if (int.tryParse(hex, radix: 16) case final v?) Color(v),
      ].take(kMaxGradientRampColors).toList(),
      pixelPerfect: _storage.getBool(_kPixelPerfect) ?? defaults.pixelPerfect,
      brushShape: _enumAt(
          BrushShape.values, _storage.getInt(_kBrushShape), defaults.brushShape),
      mirrorAxis: _enumAt(
          MirrorAxis.values, _storage.getInt(_kMirrorAxis), defaults.mirrorAxis),
      rightClickAction: _enumAt(RightClickAction.values,
          _storage.getInt(_kRightClickAction), defaults.rightClickAction),
      scrollWheelMode: _enumAt(ScrollWheelMode.values,
          _storage.getInt(_kScrollWheelMode), defaults.scrollWheelMode),
      invertScrollZoom:
          _storage.getBool(_kInvertScrollZoom) ?? defaults.invertScrollZoom,
      useCustomCursors:
          _storage.getBool(_kUseCustomCursors) ?? defaults.useCustomCursors,
      showBrushOutline:
          _storage.getBool(_kShowBrushOutline) ?? defaults.showBrushOutline,
      tileGridSize:
          (_storage.getInt(_kTileGridSize) ?? defaults.tileGridSize).clamp(0, 64),
      pixelGridMinZoom:
          (_storage.getDouble(_kPixelGridMinZoom) ?? defaults.pixelGridMinZoom)
              .clamp(0.5, 5.0),
      threeFingerRedoEnabled:
          _storage.getBool(_kThreeFingerRedo) ?? defaults.threeFingerRedoEnabled,
      hapticsEnabled:
          _storage.getBool(_kHapticsEnabled) ?? defaults.hapticsEnabled,
      checkerboardStyle: _enumAt(CheckerboardStyle.values,
          _storage.getInt(_kCheckerboardStyle), defaults.checkerboardStyle),
      checkerboardSize:
          (_storage.getInt(_kCheckerboardSize) ?? defaults.checkerboardSize)
              .clamp(4, 32),
      undoHistoryLimit:
          (_storage.getInt(_kUndoHistoryLimit) ?? defaults.undoHistoryLimit)
              .clamp(20, 500),
      defaultExportScale:
          (_storage.getInt(_kDefaultExportScale) ?? defaults.defaultExportScale)
              .clamp(1, 16),
      leftHandedMode:
          _storage.getBool(_kLeftHandedMode) ?? defaults.leftHandedMode,
      showMiniPreview:
          _storage.getBool(_kShowMiniPreview) ?? defaults.showMiniPreview,
      pixelAspectRatio: _enumAt(PixelAspectRatio.values,
          _storage.getInt(_kPixelAspectRatio), defaults.pixelAspectRatio),
      stylusPressureMode: _enumAt(StylusPressureMode.values,
          _storage.getInt(_kStylusPressureMode), defaults.stylusPressureMode),
      onionSkinPrevCount: (_storage.getInt(_kOnionSkinPrevCount) ??
              defaults.onionSkinPrevCount)
          .clamp(1, 3),
      onionSkinNextCount: (_storage.getInt(_kOnionSkinNextCount) ??
              defaults.onionSkinNextCount)
          .clamp(0, 2),
      onionSkinTintEnabled:
          _storage.getBool(_kOnionSkinTint) ?? defaults.onionSkinTintEnabled,
      playbackLoopMode: _enumAt(PlaybackLoopMode.values,
          _storage.getInt(_kPlaybackLoopMode), defaults.playbackLoopMode),
      mirrorAxisOffset:
          (_storage.getDouble(_kMirrorAxisOffset) ?? defaults.mirrorAxisOffset)
              .clamp(0.1, 0.9),
      reduceMotion:
          _storage.getBool(_kReduceMotion) ?? defaults.reduceMotion,
    );
  }

  void _saveSettings() {
    _storage.setInt(_kInputMode, state.inputMode.index);
    _storage.setBool(_kShowGrid, state.showGrid);
    _storage.setDouble(_kZoomSensitivity, state.zoomSensitivity);
    _storage.setDouble(_kMinZoom, state.minZoom);
    _storage.setDouble(_kMaxZoom, state.maxZoom);
    _storage.setBool(_kTwoFingerUndo, state.twoFingerUndoEnabled);
    _storage.setBool(_kShowPixelGrid, state.showPixelGrid);
    _storage.setDouble(_kPixelGridOpacity, state.pixelGridOpacity);
    _storage.setInt(
      _kTransformInterpolation,
      state.transformInterpolation.index,
    );
    _storage.setInt(_kWandTolerance, state.wandTolerance);
    _storage.setBool(_kWandContiguous, state.wandContiguous);
    _storage.setInt(_kSecondaryColor, state.secondaryColor.toARGB32());
    _storage.setInt(_kGradientType, state.gradientType.index);
    _storage.setInt(_kGradientTarget, state.gradientTarget.index);
    _storage.setInt(_kGradientEnd, state.gradientEnd.index);
    _storage.setInt(_kGradientSteps, state.gradientSteps);
    _storage.setInt(_kGradientDither, state.gradientDither.index);
    _storage.setDouble(_kGradientDitherSpread, state.gradientDitherSpread);
    _storage.setInt(_kGradientBlend, state.gradientBlend.index);
    _storage.setStringList(_kGradientRamp, [
      for (final c in state.gradientRamp) c.toARGB32().toRadixString(16),
    ]);
    _storage.setBool(_kPixelPerfect, state.pixelPerfect);
    _storage.setInt(_kBrushShape, state.brushShape.index);
    _storage.setInt(_kMirrorAxis, state.mirrorAxis.index);
    _storage.setInt(_kRightClickAction, state.rightClickAction.index);
    _storage.setInt(_kScrollWheelMode, state.scrollWheelMode.index);
    _storage.setBool(_kInvertScrollZoom, state.invertScrollZoom);
    _storage.setBool(_kUseCustomCursors, state.useCustomCursors);
    _storage.setBool(_kShowBrushOutline, state.showBrushOutline);
    _storage.setInt(_kTileGridSize, state.tileGridSize);
    _storage.setDouble(_kPixelGridMinZoom, state.pixelGridMinZoom);
    _storage.setBool(_kThreeFingerRedo, state.threeFingerRedoEnabled);
    _storage.setBool(_kHapticsEnabled, state.hapticsEnabled);
    _storage.setInt(_kCheckerboardStyle, state.checkerboardStyle.index);
    _storage.setInt(_kCheckerboardSize, state.checkerboardSize);
    _storage.setInt(_kUndoHistoryLimit, state.undoHistoryLimit);
    _storage.setInt(_kDefaultExportScale, state.defaultExportScale);
    _storage.setBool(_kLeftHandedMode, state.leftHandedMode);
    _storage.setBool(_kShowMiniPreview, state.showMiniPreview);
    _storage.setInt(_kPixelAspectRatio, state.pixelAspectRatio.index);
    _storage.setInt(_kStylusPressureMode, state.stylusPressureMode.index);
    _storage.setInt(_kOnionSkinPrevCount, state.onionSkinPrevCount);
    _storage.setInt(_kOnionSkinNextCount, state.onionSkinNextCount);
    _storage.setBool(_kOnionSkinTint, state.onionSkinTintEnabled);
    _storage.setInt(_kPlaybackLoopMode, state.playbackLoopMode.index);
    _storage.setDouble(_kMirrorAxisOffset, state.mirrorAxisOffset);
    _storage.setBool(_kReduceMotion, state.reduceMotion);
  }

  void setInputMode(InputMode mode) {
    state = state.copyWith(inputMode: mode);
    _saveSettings();
  }

  void toggleStylusMode() {
    final newMode = state.inputMode == InputMode.stylusOnly
        ? InputMode.standard
        : InputMode.stylusOnly;
    setInputMode(newMode);
  }

  void setShowGrid(bool show) {
    state = state.copyWith(showGrid: show);
    _saveSettings();
  }

  void setZoomSensitivity(double sensitivity) {
    state = state.copyWith(zoomSensitivity: sensitivity.clamp(0.1, 1.0));
    _saveSettings();
  }

  void setZoomLimits({double? min, double? max}) {
    state = state.copyWith(
      minZoom: min?.clamp(0.1, 1.0),
      maxZoom: max?.clamp(2.0, 20.0),
    );
    _saveSettings();
  }

  void setTwoFingerUndoEnabled(bool enabled) {
    state = state.copyWith(twoFingerUndoEnabled: enabled);
    _saveSettings();
  }

  void setShowPixelGrid(bool show) {
    state = state.copyWith(showPixelGrid: show);
    _saveSettings();
  }

  void setPixelGridOpacity(double opacity) {
    state = state.copyWith(pixelGridOpacity: opacity.clamp(0.0, 1.0));
    _saveSettings();
  }

  void setTransformInterpolation(TransformInterpolation interpolation) {
    state = state.copyWith(transformInterpolation: interpolation);
    _saveSettings();
  }

  void setWandTolerance(int tolerance) {
    state = state.copyWith(wandTolerance: tolerance.clamp(0, 100));
    _saveSettings();
  }

  void setWandContiguous(bool contiguous) {
    state = state.copyWith(wandContiguous: contiguous);
    _saveSettings();
  }

  void setSecondaryColor(Color color) {
    state = state.copyWith(secondaryColor: color);
    _saveSettings();
  }

  void setGradientType(GradientType type) {
    state = state.copyWith(gradientType: type);
    _saveSettings();
  }

  void setGradientTarget(GradientTarget target) {
    state = state.copyWith(gradientTarget: target);
    _saveSettings();
  }

  void setGradientEnd(GradientEnd end) {
    state = state.copyWith(gradientEnd: end);
    _saveSettings();
  }

  /// 0 (or 1) means smooth.
  void setGradientSteps(int steps) {
    state = state.copyWith(gradientSteps: steps.clamp(0, 32));
    _saveSettings();
  }

  void setGradientDither(GradientDither dither) {
    state = state.copyWith(gradientDither: dither);
    _saveSettings();
  }

  void setGradientDitherSpread(double spread) {
    state = state.copyWith(gradientDitherSpread: spread.clamp(0.0, 1.0));
    _saveSettings();
  }

  void setGradientBlend(GradientBlend blend) {
    state = state.copyWith(gradientBlend: blend);
    _saveSettings();
  }

  void setGradientRamp(List<Color> colors) {
    state = state.copyWith(
      gradientRamp: List.unmodifiable(colors.take(kMaxGradientRampColors)),
    );
    _saveSettings();
  }

  void setPixelPerfect(bool enabled) {
    state = state.copyWith(pixelPerfect: enabled);
    _saveSettings();
  }

  void setBrushShape(BrushShape shape) {
    state = state.copyWith(brushShape: shape);
    _saveSettings();
  }

  void setMirrorAxis(MirrorAxis axis) {
    state = state.copyWith(mirrorAxis: axis);
    _saveSettings();
  }

  void setRightClickAction(RightClickAction action) {
    state = state.copyWith(rightClickAction: action);
    _saveSettings();
  }

  void setScrollWheelMode(ScrollWheelMode mode) {
    state = state.copyWith(scrollWheelMode: mode);
    _saveSettings();
  }

  void setInvertScrollZoom(bool invert) {
    state = state.copyWith(invertScrollZoom: invert);
    _saveSettings();
  }

  void setUseCustomCursors(bool enabled) {
    state = state.copyWith(useCustomCursors: enabled);
    _saveSettings();
  }

  void setShowBrushOutline(bool enabled) {
    state = state.copyWith(showBrushOutline: enabled);
    _saveSettings();
  }

  void setTileGridSize(int size) {
    state = state.copyWith(tileGridSize: size.clamp(0, 64));
    _saveSettings();
  }

  void setPixelGridMinZoom(double minZoom) {
    state = state.copyWith(pixelGridMinZoom: minZoom.clamp(0.5, 5.0));
    _saveSettings();
  }

  void setThreeFingerRedoEnabled(bool enabled) {
    state = state.copyWith(threeFingerRedoEnabled: enabled);
    _saveSettings();
  }

  void setHapticsEnabled(bool enabled) {
    state = state.copyWith(hapticsEnabled: enabled);
    _saveSettings();
  }

  void setCheckerboardStyle(CheckerboardStyle style) {
    state = state.copyWith(checkerboardStyle: style);
    _saveSettings();
  }

  void setCheckerboardSize(int size) {
    state = state.copyWith(checkerboardSize: size.clamp(4, 32));
    _saveSettings();
  }

  void setUndoHistoryLimit(int limit) {
    state = state.copyWith(undoHistoryLimit: limit.clamp(20, 500));
    _saveSettings();
  }

  void setDefaultExportScale(int scale) {
    state = state.copyWith(defaultExportScale: scale.clamp(1, 16));
    _saveSettings();
  }

  void setLeftHandedMode(bool enabled) {
    state = state.copyWith(leftHandedMode: enabled);
    _saveSettings();
  }

  void setShowMiniPreview(bool enabled) {
    state = state.copyWith(showMiniPreview: enabled);
    _saveSettings();
  }

  void setPixelAspectRatio(PixelAspectRatio ratio) {
    state = state.copyWith(pixelAspectRatio: ratio);
    _saveSettings();
  }

  void setStylusPressureMode(StylusPressureMode mode) {
    state = state.copyWith(stylusPressureMode: mode);
    _saveSettings();
  }

  void setOnionSkinPrevCount(int count) {
    state = state.copyWith(onionSkinPrevCount: count.clamp(1, 3));
    _saveSettings();
  }

  void setOnionSkinNextCount(int count) {
    state = state.copyWith(onionSkinNextCount: count.clamp(0, 2));
    _saveSettings();
  }

  void setOnionSkinTintEnabled(bool enabled) {
    state = state.copyWith(onionSkinTintEnabled: enabled);
    _saveSettings();
  }

  void setPlaybackLoopMode(PlaybackLoopMode mode) {
    state = state.copyWith(playbackLoopMode: mode);
    _saveSettings();
  }

  void setMirrorAxisOffset(double offset) {
    state = state.copyWith(mirrorAxisOffset: offset.clamp(0.1, 0.9));
    _saveSettings();
  }

  void setReduceMotion(bool enabled) {
    state = state.copyWith(reduceMotion: enabled);
    _saveSettings();
  }

  void resetToDefaults() {
    state = const EditorSettings();
    _saveSettings();
  }
}
