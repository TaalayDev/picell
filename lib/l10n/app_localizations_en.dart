// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Picell';

  @override
  String get aboutTitle => 'About Picell';

  @override
  String get welcome => 'Welcome to Picell!';

  @override
  String get aboutAppDescription =>
      'Picell is your gateway to creating amazing pixel art. Whether you\'re a seasoned artist or just starting out, our app provides the tools you need to bring your pixelated visions to life.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get features =>
      'Intuitive pixel editing tools, \nCustom color palettes, Layer support for complex artwork, \nAnimation timeline for creating GIFs, \nExport in various formats, \nCommunity sharing and inspiration';

  @override
  String get featuresTitle => 'Key Features:';

  @override
  String get visitWebsite => 'Visit my website for more information:';

  @override
  String get pickAColor => 'Pick a color';

  @override
  String get colorPicker => 'Color Picker';

  @override
  String get gotIt => 'Got it';

  @override
  String get undo => 'Undo';

  @override
  String get redo => 'Redo';

  @override
  String get clear => 'Clear';

  @override
  String get save => 'Save';

  @override
  String get saveAs => 'Save As';

  @override
  String get open => 'Open';

  @override
  String get export => 'Export';

  @override
  String get import => 'Import';

  @override
  String get share => 'Share';

  @override
  String get close => 'Close';

  @override
  String get projects => 'Projects';

  @override
  String get lineTool => 'Line';

  @override
  String get rectangleTool => 'Rectangle';

  @override
  String get circleTool => 'Circle';

  @override
  String get about => 'About';

  @override
  String get invalidFileContent => 'Invalid file content';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get tryAgain => 'Try again';

  @override
  String get creatingProject => 'Creating project...';

  @override
  String get openingProject => 'Opening project...';

  @override
  String get noProjectsFound => 'No projects found';

  @override
  String get createNewProject => 'Create New';

  @override
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteProject => 'Delete Project';

  @override
  String get areYouSureWantToDeleteProject => 'Are you sure you want to delete this project?';

  @override
  String get renameProject => 'Rename Project';

  @override
  String get projectName => 'Project Name';

  @override
  String timeAgo(String time) {
    return '$time ago';
  }

  @override
  String get justNow => 'Just now';

  @override
  String frameCount(int current, int total) {
    return 'Frame $current/$total';
  }

  @override
  String get playbackSpeed => 'Speed:';

  @override
  String duration(int ms) {
    return 'Duration: ${ms}ms';
  }

  @override
  String get animationPreview => 'Animation Preview';

  @override
  String get colorPalette => 'Color Palette';

  @override
  String get currentColor => 'Current Color';

  @override
  String get add => 'Add';

  @override
  String get layers => 'Layers';

  @override
  String get deleteLayer => 'Delete Layer';

  @override
  String get areYouSureWantToDeleteLayer => 'Are you sure you want to delete this layer?';

  @override
  String get newProject => 'New Project';

  @override
  String get template => 'Template';

  @override
  String get category => 'Category';

  @override
  String get width => 'Width';

  @override
  String get height => 'Height';

  @override
  String get create => 'Create';

  @override
  String get subscriptions => 'Subscriptions';

  @override
  String get fileMenu => 'File';

  @override
  String get profile => 'Profile';

  @override
  String get logout => 'Logout';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get signInToSyncProjects => 'Sign in to sync your projects.';

  @override
  String get signingIn => 'Signing In...';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get noEmail => 'No email';

  @override
  String get feedback_title => 'Feedback';

  @override
  String get feedback_thank_you => 'Thank you for your feedback!';

  @override
  String get feedback_thank_you_message => 'Your opinion is very important to us and will help make the app better.';

  @override
  String get feedback_return => 'Return';

  @override
  String get feedback_help_us => 'Help us become better';

  @override
  String get feedback_intro =>
      'Your opinion is very important for the project development. Please answer a few questions.';

  @override
  String feedback_answered(int count, int total) {
    return 'Answered: $count of $total';
  }

  @override
  String get feedback_required => 'Required';

  @override
  String get feedback_sending => 'Sending...';

  @override
  String get feedback_send => 'Send';

  @override
  String get feedback_validation_error => 'Please answer all required questions';

  @override
  String get feedback_very_poor => 'Very poor';

  @override
  String get feedback_excellent => 'Excellent';

  @override
  String get feedback_yes => 'Yes';

  @override
  String get feedback_no => 'No';

  @override
  String get feedback_text_placeholder => 'Enter your answer...';

  @override
  String get feedback_q_satisfaction => 'How satisfied are you with the app?';

  @override
  String get feedback_q_missing_features => 'What features are you missing?';

  @override
  String get feedback_q_missing_features_placeholder => 'Describe the features you would like to see...';

  @override
  String get feedback_q_bug_reports => 'Have you encountered any errors or crashes?';

  @override
  String get feedback_q_bug_reports_placeholder => 'Describe the problems you encountered...';

  @override
  String get feedback_q_price_satisfaction => 'Are you satisfied with the current app price?';

  @override
  String get feedback_q_price_feedback => 'If not, what price do you consider fair?';

  @override
  String get feedback_q_price_free => 'Free';

  @override
  String get feedback_q_price_up_to_5 => 'Up to \$5';

  @override
  String get feedback_q_price_5_to_10 => '\$5 - \$10';

  @override
  String get feedback_q_price_10_to_20 => '\$10 - \$20';

  @override
  String get feedback_q_price_more_20 => 'More than \$20';

  @override
  String get feedback_q_usage_frequency => 'How often do you use the app?';

  @override
  String get feedback_q_usage_daily => 'Every day';

  @override
  String get feedback_q_usage_several_week => 'Several times a week';

  @override
  String get feedback_q_usage_once_week => 'Once a week';

  @override
  String get feedback_q_usage_several_month => 'Several times a month';

  @override
  String get feedback_q_usage_rarely => 'Rarely';

  @override
  String get feedback_q_main_use_case => 'What do you mainly use the app for?';

  @override
  String get feedback_q_use_pixel_art => 'Creating pixel art';

  @override
  String get feedback_q_use_game_design => 'Game design';

  @override
  String get feedback_q_use_animation => 'Animation';

  @override
  String get feedback_q_use_hobby => 'Hobby/entertainment';

  @override
  String get feedback_q_use_professional => 'Professional work';

  @override
  String get feedback_q_use_learning => 'Learning';

  @override
  String get feedback_q_additional_feedback => 'Additional comments and suggestions';

  @override
  String get feedback_q_additional_feedback_placeholder => 'Share your thoughts about the app...';

  @override
  String get feedback_q_recommend => 'Would you recommend this app to friends?';

  @override
  String get firstFrame => 'First Frame';

  @override
  String get previousFrame => 'Previous Frame';

  @override
  String get pause => 'Pause';

  @override
  String get play => 'Play';

  @override
  String get nextFrame => 'Next Frame';

  @override
  String get lastFrame => 'Last Frame';

  @override
  String get feedback_dialog_title => 'We\'d Love Your Feedback!';

  @override
  String get feedback_dialog_description =>
      'Your opinion matters! Help us make the app better by sharing your thoughts.';

  @override
  String get feedback_dialog_benefit_1 => 'Share ideas for new features';

  @override
  String get feedback_dialog_benefit_2 => 'Report bugs and issues';

  @override
  String get feedback_dialog_benefit_3 => 'Help shape the app\'s future';

  @override
  String get feedback_dialog_leave_feedback => 'Leave Feedback';

  @override
  String get feedback_dialog_maybe_later => 'Maybe Later';

  @override
  String get feedback_dialog_dont_ask => 'Don\'t ask again';

  @override
  String get paletteBasic => 'Basic';

  @override
  String get paletteShades => 'Shades';

  @override
  String get paletteComplementary => 'Complementary';

  @override
  String get paletteAnalogous => 'Analogous';

  @override
  String get paletteTriadic => 'Triadic';

  @override
  String get paletteMonochromatic => 'Monochromatic';

  @override
  String get paletteCustom => 'Custom';

  @override
  String get paletteImported => 'Imported';

  @override
  String get paletteImportedCount => 'colors';

  @override
  String get addToCustomPalette => 'Add to custom palette';

  @override
  String get noCustomColors => 'No custom colors added yet.\nAdd colors using the + button above.';

  @override
  String get effects => 'Effects';

  @override
  String get effectWorkspaceFilters => 'Filters';

  @override
  String get effectWorkspaceTextures => 'Textures';

  @override
  String get effectWorkspaceGenerators => 'Generators';

  @override
  String get effectWorkspaceAnimation => 'Animation';

  @override
  String get animationTransformers => 'Transformers';

  @override
  String get animationSpecialEffects => 'Special effects';

  @override
  String get effectWorkspaceLighting => 'Lighting';

  @override
  String get effectWorkspaceDistortions => 'Distortions';

  @override
  String get effectIconGeneratorTitle => 'Effect Icon Generator';

  @override
  String get effectIconGeneratorSubtitle =>
      'Smiley input for effects, empty input for generators. Static assets export as JPG and animated assets as GIF.';

  @override
  String get effectIconExportVisible => 'Export visible';

  @override
  String get effectIconExporting => 'Exporting effect icons';

  @override
  String get effectIconSmileySource => 'Smiley source';

  @override
  String get effectIconEmptySource => 'Empty source';

  @override
  String get effectIconExportComplete => 'Effect icon export complete';

  @override
  String get effectIconExportFailed => 'Effect icon export failed';

  @override
  String get effectIconOutputSize => 'Output size';

  @override
  String get effectRequiresPixels => 'This effect needs visible pixels or a generator on the layer.';

  @override
  String get effectRequiresEmptyLayer => 'Generators can only be added to an empty layer.';

  @override
  String get effectGeneratorAlreadyAdded => 'This layer already has a generator.';

  @override
  String get convertToPixels => 'Convert to pixels';

  @override
  String get convertProceduralLayerTitle => 'Convert procedural layer?';

  @override
  String get convertProceduralLayerMessage =>
      'This bakes the generator and all following effects into editable pixels. You can undo this action.';

  @override
  String get proceduralLayerDrawingBlocked => 'Convert this procedural layer to pixels before drawing.';

  @override
  String get proceduralLayerConverted => 'The procedural layer is now editable pixels.';

  @override
  String get editorSettings => 'Editor Settings';

  @override
  String get resetToDefaults => 'Reset to defaults';

  @override
  String get revertChanges => 'Revert changes';

  @override
  String get effectResultLabel => 'Result';

  @override
  String get input => 'Input';

  @override
  String get display => 'Display';

  @override
  String get showGrid => 'Show Grid';

  @override
  String get showGridSubtitle => 'Display grid lines on canvas';

  @override
  String get pixelGridOverlay => 'Pixel Grid Overlay';

  @override
  String get pixelGridSubtitle => 'Show pixel boundaries when zoomed in';

  @override
  String get gridOpacity => 'Grid Opacity';

  @override
  String get selectionTransforms => 'Selection Transforms';

  @override
  String get transformInterpolation => 'Interpolation';

  @override
  String get transformInterpolationSubtitle => 'Sampling used when resizing and rotating selections';

  @override
  String get nearestNeighbor => 'Nearest';

  @override
  String get bilinear => 'Bilinear';

  @override
  String get zoomNavigation => 'Zoom & Navigation';

  @override
  String get zoomSensitivity => 'Zoom Sensitivity';

  @override
  String get zoomSensitivitySubtitle => 'How fast pinch-to-zoom responds';

  @override
  String get minZoom => 'Min Zoom';

  @override
  String get maxZoom => 'Max Zoom';

  @override
  String get gestures => 'Gestures';

  @override
  String get twoFingerUndo => 'Two-Finger Tap Undo';

  @override
  String get twoFingerUndoSubtitle => 'Quick tap with two fingers to undo';

  @override
  String get done => 'Done';

  @override
  String get stylusMode => 'Stylus Mode';

  @override
  String get stylusModeSubtitleOn => 'Draw with stylus only • Touch for navigation';

  @override
  String get stylusModeSubtitleOff => 'Draw with both touch and stylus';

  @override
  String get importImage => 'Import Image';

  @override
  String get selectImportOption => 'Select how you want to import your image:';

  @override
  String get convertToPixelArt => 'Convert to Pixel Art';

  @override
  String get convertToPixelArtDescription =>
      'Import and automatically convert the image to pixel art style on a new layer.';

  @override
  String get importAsBackground => 'Import as Background';

  @override
  String get importAsBackgroundDescription => 'Import the image as-is and use it as a reference background layer.';

  @override
  String get conversionSettings => 'Conversion Settings';

  @override
  String get paletteColors => 'Palette Colors';

  @override
  String get fullColor => 'Full Color';

  @override
  String get dithering => 'Dithering';

  @override
  String get noDithering => 'None';

  @override
  String get alphaThreshold => 'Alpha Threshold';

  @override
  String get chooseImage => 'Choose Image';

  @override
  String get tinyIcon => 'Tiny Icon';

  @override
  String get smallSprite => 'Small Sprite';

  @override
  String get mediumCharacter => 'Medium Character';

  @override
  String get largeScene => 'Large Scene';

  @override
  String get projectNameRequired => 'Please enter a project name';

  @override
  String get templateRequired => 'Please select a template';

  @override
  String planLimitError(int limit) {
    return 'Your plan is limited to $limit pixels';
  }

  @override
  String get widthRequired => 'Enter width';

  @override
  String get heightRequired => 'Enter height';

  @override
  String widthRangeError(int max) {
    return 'Width: 1-$max';
  }

  @override
  String heightRangeError(int max) {
    return 'Height: 1-$max';
  }

  @override
  String get saveImage => 'Save Image';

  @override
  String get png => 'PNG';

  @override
  String get animatedGif => 'Animated GIF';

  @override
  String get proPlanRequired => 'Pro Plan Required';

  @override
  String get spriteSheet => 'Sprite Sheet';

  @override
  String get transparentBackground => 'Transparent Background';

  @override
  String get transparent => 'Transparent';

  @override
  String get spriteSheetOptions => 'Sprite Sheet Options';

  @override
  String get columnsLabel => 'Columns';

  @override
  String get spacingPx => 'Spacing (px)';

  @override
  String get exportSize => 'Export Size';

  @override
  String scaleWithValues(String scale) {
    return 'Scale: ${scale}x';
  }

  @override
  String get format => 'Format';

  @override
  String get options => 'Options';

  @override
  String editEffect(String name) {
    return 'Edit $name Effect';
  }

  @override
  String get applyChanges => 'Apply Changes';

  @override
  String get preview => 'Preview';

  @override
  String get quickPresets => 'Quick Presets';

  @override
  String get parameters => 'Parameters';

  @override
  String get previewNotAvailable => 'Preview not available';

  @override
  String get tapToChange => 'Tap to change';

  @override
  String get enable => 'Enable';

  @override
  String get uiFieldTap => 'Tap';

  @override
  String get uiFieldEnabled => 'Enabled';

  @override
  String get uiFieldDisabled => 'Disabled';

  @override
  String get presetDarker => 'Darker';

  @override
  String get presetNormal => 'Normal';

  @override
  String get presetBrighter => 'Brighter';

  @override
  String get presetVeryBright => 'Very Bright';

  @override
  String get presetLow => 'Low';

  @override
  String get presetHigh => 'High';

  @override
  String get presetVeryHigh => 'Very High';

  @override
  String get presetSubtle => 'Subtle';

  @override
  String get presetSoft => 'Soft';

  @override
  String get presetMedium => 'Medium';

  @override
  String get presetStrong => 'Strong';

  @override
  String get effectBrightness => 'Brightness';

  @override
  String get effectContrast => 'Contrast';

  @override
  String get effectBlur => 'Blur';

  @override
  String get effectVignette => 'Vignette';

  @override
  String get effectInvert => 'Invert';

  @override
  String get effectGrayscale => 'Grayscale';

  @override
  String get effectSepia => 'Sepia';

  @override
  String get effectThreshold => 'Threshold';

  @override
  String get effectPixelate => 'Pixelate';

  @override
  String get effectSharpen => 'Sharpen';

  @override
  String get effectNoise => 'Noise';

  @override
  String get effectGlow => 'Glow';

  @override
  String get effectGlitch => 'Glitch';

  @override
  String get effectSparkle => 'Sparkle';

  @override
  String get effectFire => 'Fire';

  @override
  String get effectRain => 'Rain';

  @override
  String get selectEffect => 'Select Effect';

  @override
  String get searchEffects => 'Search effects...';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryColorTone => 'Color & Tone';

  @override
  String get categoryBlurSharpen => 'Blur & Sharpen';

  @override
  String get categoryArtistic => 'Artistic';

  @override
  String get categoryAnimation => 'Animation';

  @override
  String get categoryNature => 'Nature';

  @override
  String get categoryParticles => 'Particles';

  @override
  String get categoryDistortion => 'Distortion';

  @override
  String get categoryTextures => 'Textures';

  @override
  String get categorySpecialFx => 'Special FX';

  @override
  String get noEffectsMatch => 'No effects match your search';

  @override
  String get premiumEffect => 'Premium Effect';

  @override
  String get proVersionStatus => 'This effect is available in the Pro version.';

  @override
  String get proFeaturesInclude => 'Pro features include:';

  @override
  String get featureAdvancedEffects => 'Advanced effects and tools';

  @override
  String get featureUnlimitedProjects => 'Unlimited projects';

  @override
  String get featureCloudBackup => 'Cloud Backup';

  @override
  String get featurePrioritySupport => 'Priority Support';

  @override
  String get maybeLater => 'Maybe Later';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get effectsPanelRemoveEffectTitle => 'Remove Effect';

  @override
  String effectsPanelRemoveEffectMessage(String effectName) {
    return 'Are you sure you want to remove the $effectName effect?';
  }

  @override
  String get effectsPanelClearAllEffectsTitle => 'Clear All Effects';

  @override
  String get effectsPanelClearAllEffectsMessage => 'Are you sure you want to remove all effects from this layer?';

  @override
  String get effectsPanelClearAll => 'Clear All';

  @override
  String effectsPanelAppliedToLayerMessage(String effectName) {
    return 'Effect $effectName applied to layer';
  }

  @override
  String get effectsPanelActionApply => 'Apply';

  @override
  String get effectsPanelActionRemove => 'Remove';

  @override
  String get effectsPanelActionMore => 'More';

  @override
  String get effectsPanelMoreActionsTitle => 'More Actions';

  @override
  String get effectsPanelApplyAll => 'Apply All';

  @override
  String get ellipseSelection => 'Ellipse Selection';

  @override
  String get ellipseSelectionTooltip => 'Select an elliptical area';

  @override
  String get autoSelectLayer => 'Auto-Select';

  @override
  String get autoSelectLayerTooltip => 'Select all non-empty pixels in the current layer';

  @override
  String get selectionAnchor => 'Selection Anchor';

  @override
  String get feedback => 'Feedback';

  @override
  String get createNewProjectTooltip => 'Create New Project';

  @override
  String failedToProcessFile(String fileName) {
    return 'Failed to process $fileName';
  }

  @override
  String importingFile(String fileName) {
    return 'Importing $fileName...';
  }

  @override
  String importedProjectSuccessfully(String projectName) {
    return 'Imported \"$projectName\" successfully';
  }

  @override
  String failedToImport(String error) {
    return 'Failed to import: $error';
  }

  @override
  String unsupportedFileType(String fileName) {
    return 'Unsupported file type: $fileName';
  }

  @override
  String get pleaseSignInToUploadProjects => 'Please sign in to upload projects';

  @override
  String get pleaseSignInToUpdateProjects => 'Please sign in to update projects';

  @override
  String get projectNotSyncedToCloud => 'Project is not synced to cloud';

  @override
  String get pleaseSignInToRemoveCloudProjects => 'Please sign in to remove cloud projects';

  @override
  String get removingFromCloud => 'Removing from cloud...';

  @override
  String get projectRemovedFromCloudSuccessfully => 'Project removed from cloud successfully';

  @override
  String failedToRemoveFromCloud(String error) {
    return 'Failed to remove from cloud: $error';
  }

  @override
  String get search => 'Search...';

  @override
  String get myProjects => 'My Projects';

  @override
  String get noProjectsYet => 'No projects yet';

  @override
  String get createOne => 'Create one';

  @override
  String get searchProjects => 'Search projects...';

  @override
  String get discoverAmazingPixelArt => 'Discover amazing pixel art';

  @override
  String get sortBy => 'Sort by';

  @override
  String get mostRecent => 'Most Recent';

  @override
  String get mostPopular => 'Most Popular';

  @override
  String get mostViewed => 'Most Viewed';

  @override
  String get mostLiked => 'Most Liked';

  @override
  String get titleAZ => 'Title A-Z';

  @override
  String get all => 'All';

  @override
  String get featuredProjects => 'Featured Projects';

  @override
  String get errorLoadingProjects => 'Error loading projects';

  @override
  String get deletingProject => 'Deleting project...';

  @override
  String get projectDeletedSuccessfully => 'Project deleted successfully';

  @override
  String get failedToDeleteProject => 'Failed to delete project';

  @override
  String failedToDeleteProjectWithError(String error) {
    return 'Failed to delete project: $error';
  }

  @override
  String get unlike => 'Unlike';

  @override
  String get like => 'Like';

  @override
  String get editProject => 'Edit Project';

  @override
  String get public => 'Public';

  @override
  String get private => 'Private';

  @override
  String get analytics => 'Analytics';

  @override
  String get stats => 'Stats';

  @override
  String likeCountLabel(String count) {
    return '$count Likes';
  }

  @override
  String commentCountLabel(String count) {
    return '$count Comments';
  }

  @override
  String get download => 'Download';

  @override
  String get openProject => 'Open Project';

  @override
  String get downloadProject => 'Download Project';

  @override
  String get localProjectNotFound => 'Local project not found';

  @override
  String get comments => 'Comments';

  @override
  String get addComment => 'Add Comment';

  @override
  String get noCommentsYet => 'No comments yet';

  @override
  String get beFirstToComment => 'Be the first to leave a comment!';

  @override
  String get failedToLoadComments => 'Failed to load comments';

  @override
  String get edited => 'Edited';

  @override
  String get makeProjectPublic => 'Make Project Public';

  @override
  String get makeProjectPrivate => 'Make Project Private';

  @override
  String get makeProjectPublicMessage =>
      'This will make your project visible to everyone in the community. Anyone will be able to view, like, and comment on it.';

  @override
  String get makeProjectPrivateMessage =>
      'This will hide your project from the public community. Only you will be able to see it.';

  @override
  String get projectWillBePublic => 'Project will be publicly visible';

  @override
  String get projectWillBePrivate => 'Project will be private';

  @override
  String get projectIsNowPublic => 'Project is now public';

  @override
  String get projectIsNowPrivate => 'Project is now private';

  @override
  String failedToUpdateVisibility(String error) {
    return 'Failed to update visibility: $error';
  }

  @override
  String get makePublic => 'Make Public';

  @override
  String get makePrivate => 'Make Private';

  @override
  String get deleteProjectCannotBeUndone =>
      'Are you sure you want to delete this project? This action cannot be undone.';

  @override
  String get thisWillPermanentlyDelete => 'This will permanently delete:';

  @override
  String get deleteProjectConsequences => '• Project data and artwork\n• All comments and likes\n• Download statistics';

  @override
  String typeProjectTitleToConfirmDeletion(String title) {
    return 'Type \"$title\" to confirm deletion:';
  }

  @override
  String get enterProjectTitle => 'Enter project title...';

  @override
  String get deleteForever => 'Delete Forever';

  @override
  String get openingProjectEditor => 'Opening project editor...';

  @override
  String get projectLinkCopied => 'Project link copied to clipboard!';

  @override
  String get addedToFavorites => 'Added to favorites!';

  @override
  String nowFollowingUser(String username) {
    return 'Now following $username!';
  }

  @override
  String get reportProject => 'Report Project';

  @override
  String get reportProjectMessage =>
      'Are you sure you want to report this project? Please only report content that violates our community guidelines.';

  @override
  String get reportThanks => 'Thank you for your report. We will review it shortly.';

  @override
  String get report => 'Report';

  @override
  String get premiumRequiredToDownloadProjects => 'Premium subscription required to download projects';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get downloadProjectRewardSubtitle => 'To download this project, you can either:';

  @override
  String get thankYouWatchingDownloadStarting => 'Thank you for watching! Your download is starting...';

  @override
  String get pleaseSignInToAddComments => 'Please sign in to add comments';

  @override
  String get writeYourComment => 'Write your comment...';

  @override
  String get commentAddedSuccessfully => 'Comment added successfully!';

  @override
  String failedToAddComment(String error) {
    return 'Failed to add comment: $error';
  }

  @override
  String get post => 'Post';

  @override
  String get chooseTheme => 'Choose Theme';

  @override
  String get importFile => 'Import File';

  @override
  String get theme => 'Theme';

  @override
  String get getPro => 'Get Pro';

  @override
  String get supportOnKofi => 'Support on Ko-fi';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get size => 'Size';

  @override
  String get views => 'Views';

  @override
  String get downloads => 'Downloads';

  @override
  String get published => 'Published!';

  @override
  String get forkedFrom => 'Forked from ';

  @override
  String byUser(String username) {
    return ' by $username';
  }

  @override
  String get projectAnalytics => 'Project Analytics';

  @override
  String get totalViews => 'Total Views';

  @override
  String get totalLikes => 'Total Likes';

  @override
  String get detailedAnalytics => 'Detailed Analytics';

  @override
  String get advancedAnalyticsSoon => 'Advanced analytics features will be available soon.';

  @override
  String get details => 'Details';

  @override
  String get title => 'Title';

  @override
  String get projectTitleHint => 'Give your project a name';

  @override
  String get description => 'Description';

  @override
  String get projectDescriptionHint => 'Tell the community about this project (optional)';

  @override
  String get visibility => 'Visibility';

  @override
  String get tags => 'Tags';

  @override
  String get searchTags => 'Search tags…';

  @override
  String get failedToLoadTags => 'Failed to load tags';

  @override
  String get pleaseEnterTitle => 'Please enter a title';

  @override
  String get removeFromCloudQuestion => 'Remove from Cloud?';

  @override
  String get removeFromCommunityMessage =>
      'This will remove the project from the community. Your local copy will remain.';

  @override
  String get remove => 'Remove';

  @override
  String get updateProject => 'Update Project';

  @override
  String get publishToCommunity => 'Publish to Community';

  @override
  String get synced => 'Synced';

  @override
  String get visibleToEveryone => 'Visible to everyone';

  @override
  String get onlyVisibleToYou => 'Only visible to you';

  @override
  String get maximumTagsAllowed => 'Maximum 5 tags allowed';

  @override
  String frameCountSimple(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'frames',
      one: 'frame',
    );
    return '$count $_temp0';
  }

  @override
  String layerCountSimple(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'layers',
      one: 'layer',
    );
    return '$count $_temp0';
  }

  @override
  String get cloudManagement => 'Cloud Management';

  @override
  String cloudId(String id) {
    return 'Cloud ID: $id';
  }

  @override
  String get preparingUpdate => 'Preparing update…';

  @override
  String get preparingProject => 'Preparing project…';

  @override
  String get generatingThumbnail => 'Generating thumbnail…';

  @override
  String get updatingOnCloud => 'Updating on cloud…';

  @override
  String get uploadingToCloud => 'Uploading to cloud…';

  @override
  String get finalizing => 'Finalizing…';

  @override
  String get updated => 'Updated!';

  @override
  String get updating => 'Updating…';

  @override
  String get publishing => 'Publishing…';

  @override
  String get update => 'Update';

  @override
  String get publish => 'Publish';

  @override
  String get downloadingProject => 'Downloading Project';

  @override
  String get downloadingProjectData => 'Downloading project data...';

  @override
  String get downloadComplete => 'Download Complete!';

  @override
  String get projectSavedLocal => 'Project saved to your local projects';

  @override
  String get downloadFailed => 'Download Failed';

  @override
  String get resyncWithCloud => 'Resync with cloud';

  @override
  String get syncToCloud => 'Sync to cloud';

  @override
  String get removeFromCloud => 'Remove from Cloud';

  @override
  String get removeFromCloudMessage =>
      'This will remove the project from the cloud and make it local-only. Your local copy will remain unchanged. Are you sure?';

  @override
  String get syncedCloudDeleteWarning =>
      'This project is synced to the cloud. Deleting locally will not affect the cloud version.';

  @override
  String get openLocalProject => 'Open Local Project';

  @override
  String get premiumRequired => 'Premium Required';

  @override
  String byUserInline(String username) {
    return 'by $username';
  }

  @override
  String get createTemplate => 'Create Template';

  @override
  String layerNameLabel(String name) {
    return 'Name: $name';
  }

  @override
  String layerSizeLabel(int width, int height) {
    return 'Size: $width×$height';
  }

  @override
  String nonTransparentPixels(int count) {
    return 'Pixels: $count non-transparent';
  }

  @override
  String get templateName => 'Template Name';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get saveOptions => 'Save Options';

  @override
  String get saveLocally => 'Save Locally';

  @override
  String get storeOnDeviceOnly => 'Store on this device only';

  @override
  String get uploadToCloud => 'Upload to Cloud';

  @override
  String get shareWithCommunity => 'Share with the community';

  @override
  String get privateCloudStorage => 'Private cloud storage';

  @override
  String get otherUsersCanDiscoverTemplate => 'Other users can discover and use this template';

  @override
  String get onlyYouCanAccessTemplate => 'Only you can access this template';

  @override
  String get saveLocallyAndUpload => 'Save Locally & Upload';

  @override
  String get bestOfBothWorlds => 'Best of both worlds';

  @override
  String get signInToUploadTemplates => 'Sign in to upload templates';

  @override
  String get shareTemplatesWithCommunity => 'Share your templates with the community';

  @override
  String get failedToConvertLayerToTemplate => 'Failed to convert layer to template';

  @override
  String get failedToSaveTemplateLocally => 'Failed to save template locally';

  @override
  String get failedToUploadTemplateToServer => 'Failed to upload template to server';

  @override
  String errorCreatingTemplate(String error) {
    return 'Error creating template: $error';
  }

  @override
  String get templateSavedLocally => 'Template saved locally!';

  @override
  String get templateUploadedSuccessfully => 'Template uploaded successfully!';

  @override
  String get templateSavedAndUploaded => 'Template saved locally and uploaded!';

  @override
  String get templateSavedUploadFailed => 'Template saved locally (upload failed)';

  @override
  String get templateUploadedLocalSaveFailed => 'Template uploaded (local save failed)';

  @override
  String get templateCreationFailed => 'Template creation failed';

  @override
  String get templateGallery => 'Template Gallery';

  @override
  String get allTemplates => 'All Templates';

  @override
  String get local => 'Local';

  @override
  String get community => 'Community';

  @override
  String get failedTemplateDetailsCached => 'Failed to load template details. Using cached data.';

  @override
  String errorLoadingTemplate(String error) {
    return 'Error loading template: $error';
  }

  @override
  String get loadingTemplate => 'Loading template...';

  @override
  String get deleteTemplate => 'Delete Template';

  @override
  String deleteTemplateQuestion(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get deleteLocalTemplateWarning => 'This template will be permanently removed from your local storage.';

  @override
  String get deleteCloudTemplateWarning => 'This template will be removed from the cloud and can\'t be recovered.';

  @override
  String templateDeletedSuccessfully(String name) {
    return 'Template \"$name\" deleted successfully';
  }

  @override
  String failedToDeleteTemplate(String name) {
    return 'Failed to delete template \"$name\"';
  }

  @override
  String get searchTemplates => 'Search templates...';

  @override
  String get loadingTemplates => 'Loading templates...';

  @override
  String get premiumTemplate => 'Premium Template';

  @override
  String get templateAvailableInPro => 'This template is available in the Pro version.';

  @override
  String get premiumTemplatesFeature => '• Premium templates';

  @override
  String get advancedEffectsToolsFeature => '• Advanced effects and tools';

  @override
  String get unlimitedProjectsFeature => '• Unlimited projects';

  @override
  String get cloudBackupFeature => '• Cloud backup';

  @override
  String get prioritySupportFeature => '• Priority support';

  @override
  String get noLocalTemplates => 'No local templates found.\nCreate your first template from a layer!';

  @override
  String get noCommunityTemplates => 'No community templates found.\nTry adjusting your search or filters.';

  @override
  String get noUploadedTemplates =>
      'You haven\'t uploaded any templates yet.\nShare your creations with the community!';

  @override
  String get noTemplatesFoundAdjust => 'No templates found.\nTry adjusting your search or filters.';

  @override
  String showingTemplates(int displayed, String total) {
    String _temp0 = intl.Intl.selectLogic(
      total,
      {
        'none': '',
        'other': ' of $total',
      },
    );
    return 'Showing $displayed$_temp0 templates';
  }

  @override
  String get clickTemplateToApply => 'Click a template to apply it';

  @override
  String get pro => 'PRO';

  @override
  String get pleaseEnterTemplateName => 'Please enter a template name';

  @override
  String get signInToUploadTemplatesTitle => 'Sign in to Upload Templates';

  @override
  String get signInToUploadTemplatesSubtitle => 'Create an account to share your templates with the community.';

  @override
  String get myTemplates => 'My Templates';

  @override
  String get cloud => 'Cloud';

  @override
  String get tapToUnlock => 'Tap to Unlock';

  @override
  String get layerTemplateDefaultName => 'Layer Template';

  @override
  String get undoHistoryTitle => 'History';

  @override
  String undoHistoryStepCount(int total) {
    return '($total steps)';
  }

  @override
  String get undoHistoryRevertAll => 'Revert all';

  @override
  String get undoHistoryCurrentState => 'Current state';

  @override
  String undoHistoryFrameLayer(int frame, int layer) {
    return 'Frame $frame, Layer $layer';
  }

  @override
  String get keyboardShortcuts => 'Keyboard Shortcuts';

  @override
  String get copySelection => 'Copy selection';

  @override
  String get cutSelection => 'Cut selection';

  @override
  String get paste => 'Paste';

  @override
  String get duplicateLayer => 'Duplicate layer';

  @override
  String get selection => 'Selection';

  @override
  String get selectAll => 'Select all';

  @override
  String get deselect => 'Deselect';

  @override
  String get closePenPath => 'Close pen path';

  @override
  String get tools => 'Tools';

  @override
  String get pencil => 'Pencil';

  @override
  String get eraser => 'Eraser';

  @override
  String get eyedropper => 'Eyedropper';

  @override
  String get fill => 'Fill';

  @override
  String get selectMarquee => 'Select / Marquee';

  @override
  String get moveDrag => 'Move / Drag';

  @override
  String get pen => 'Pen';

  @override
  String get sprayPaint => 'Spray paint';

  @override
  String get panHold => 'Pan (hold)';

  @override
  String get eyedropperHold => 'Eyedropper (hold)';

  @override
  String get brush => 'Brush';

  @override
  String get increaseSize => 'Increase size';

  @override
  String get decreaseSize => 'Decrease size';

  @override
  String get colors => 'Colors';

  @override
  String get swapColors => 'Swap colors';

  @override
  String get defaultColors => 'Default colors';

  @override
  String get view => 'View';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get zoomToFit => 'Zoom to fit';

  @override
  String get zoomOneToOne => 'Zoom 1:1';

  @override
  String get toggleUi => 'Toggle UI';

  @override
  String get selectLayerOneToNine => 'Select layer 1-9';

  @override
  String get newLayer => 'New layer';

  @override
  String get deleteAccountCannotBeUndone => 'This action cannot be undone';

  @override
  String get deleteAccountPermanentDataWarning => 'Deleting your account will permanently remove all your data.';

  @override
  String get deleteAccountItemsIntro => 'The following will be permanently deleted:';

  @override
  String get deleteAccountPreferencesTitle => 'App Preferences';

  @override
  String get deleteAccountPreferencesSubtitle => 'Settings and customizations';

  @override
  String get deleteAccountInfoTitle => 'Account Information';

  @override
  String get deleteAccountInfoSubtitle => 'Profile and authentication data';

  @override
  String get deleteAccountTypeConfirm => 'Type \"DELETE\" to confirm:';

  @override
  String get deleteAccountTypeHint => 'Type DELETE here...';

  @override
  String get deleteAccountIrreversibleImmediate => 'This action is irreversible and will take effect immediately.';

  @override
  String get deleteAccountQuickConfirm => 'Are you sure you want to permanently delete your account?';

  @override
  String get deleteAccountQuickWarningList =>
      '• All your projects will be lost\n• Cloud backups will be deleted\n• This action cannot be undone';

  @override
  String failedToDeleteAccount(String error) {
    return 'Failed to delete account: $error';
  }

  @override
  String get proAccessActive => 'Pro Access Active';

  @override
  String proAccessRemaining(String time) {
    return 'You have $time of Pro access remaining.';
  }

  @override
  String get buyPro => 'Buy Pro';

  @override
  String get rewardUpgradeBullets =>
      '• Unlimited access to all features\n• One-time purchase\n• No ads\n• Priority support';

  @override
  String get tryProOneHour => 'Try Pro for 1 Hour';

  @override
  String get rewardAdReadyBullets => '• Watch a short video ad\n• Get 1 hour of Pro access';

  @override
  String get rewardAdLoadingBullets => '• Video ad is loading...\n• Please try again in a moment';

  @override
  String get watchAd => 'Watch ad';

  @override
  String get loadingEllipsis => 'Loading...';

  @override
  String get loadingVideoAd => 'Loading video ad...';

  @override
  String get proAccessGrantedOneHour => '🎉 Pro access granted for 1 hour!';

  @override
  String get videoAdNotCompleted => 'Video ad was not completed. Please try again.';

  @override
  String failedToLoadVideoAd(String error) {
    return 'Failed to load video ad: $error';
  }

  @override
  String get rewardTimeZeroMinutes => '0 minutes';

  @override
  String rewardTimeMinutesSeconds(int minutes, int seconds) {
    return '$minutes min ${seconds}s';
  }

  @override
  String rewardTimeSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get selectionOptions => 'Selection Options';

  @override
  String get clearSelection => 'Clear Selection';

  @override
  String get invertSelection => 'Invert Selection';

  @override
  String get growSelectionOnePixel => 'Grow (+1px)';

  @override
  String get shrinkSelectionOnePixel => 'Shrink (-1px)';

  @override
  String get rotate90 => 'Rotate 90°';

  @override
  String get rotate180 => 'Rotate 180°';

  @override
  String get flipHorizontal => 'Flip Horizontal';

  @override
  String get flipVertical => 'Flip Vertical';

  @override
  String get cutToNewLayer => 'Cut to New Layer';

  @override
  String get copyToNewLayer => 'Copy to New Layer';

  @override
  String get cut => 'Cut';

  @override
  String get copy => 'Copy';

  @override
  String get clearArea => 'Clear Area';

  @override
  String get replaceSelection => 'Replace selection';

  @override
  String get addToSelectionShift => 'Add to selection (Shift)';

  @override
  String get subtractFromSelectionAlt => 'Subtract from selection (Alt)';

  @override
  String get textureBrush => 'Texture Brush';

  @override
  String get triangle => 'Triangle';

  @override
  String get diamond => 'Diamond';

  @override
  String get hexagon => 'Hexagon';

  @override
  String get heart => 'Heart';

  @override
  String get arrow => 'Arrow';

  @override
  String get lightning => 'Lightning';

  @override
  String get cross => 'Cross';

  @override
  String get spiral => 'Spiral';

  @override
  String get cloudShape => 'Cloud';

  @override
  String get rectangleSelect => 'Rectangle Select';

  @override
  String get lasso => 'Lasso';

  @override
  String get magicWand => 'Magic Wand';

  @override
  String get effectsPanelAllAppliedMessage => 'All effects applied to layer and removed from effects list';

  @override
  String effectsForLayer(String layerName) {
    return 'Effects for $layerName';
  }

  @override
  String get effectsPanelAddEffect => 'Add Effect';

  @override
  String get appliedEffects => 'Applied Effects';

  @override
  String effectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count effects',
      one: '1 effect',
      zero: '0 effects',
    );
    return '$_temp0';
  }

  @override
  String get effectsPreview => 'Effects Preview';

  @override
  String get effectPreview => 'Effect Preview';

  @override
  String get noEffectsApplied => 'No effects applied';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get finalResult => 'Final Result';

  @override
  String get original => 'Original';

  @override
  String get withEffect => 'With Effect';

  @override
  String get withEffects => 'With Effects';

  @override
  String effectsAppliedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count effects applied',
      one: '1 effect applied',
      zero: '0 effects applied',
    );
    return '$_temp0';
  }

  @override
  String get effectsAppliedInOrder => 'Effects are applied in order';

  @override
  String get effectsReorderHint => 'Effects are applied from top to bottom. Drag to reorder.';

  @override
  String get addYourFirstEffect => 'Add your first effect';

  @override
  String get layerEffects => 'Layer Effects';

  @override
  String get effectWatercolor => 'Watercolor';

  @override
  String get effectHalftone => 'Halftone';

  @override
  String get effectOilPaint => 'Oil Paint';

  @override
  String get effectEmboss => 'Emboss';

  @override
  String get ok => 'OK';

  @override
  String get staticEffect => 'Static Effect';

  @override
  String effectNotAnimatedMessage(String effectName) {
    return 'The $effectName effect is not an animated effect. Animation frame generation is only available for effects that support animation.';
  }

  @override
  String get generateAnimation => 'Generate Animation';

  @override
  String generateAnimationForEffect(String effectName) {
    return 'Generate animation frames for $effectName effect?';
  }

  @override
  String get animationDetails => 'Animation Details';

  @override
  String animationDetailEffect(String effectName) {
    return '• Effect: $effectName';
  }

  @override
  String animationDetailEstimatedFrames(int count) {
    return '• Estimated frames: ~$count';
  }

  @override
  String animationDetailProcessingTime(int seconds) {
    return '• Processing time: ~$seconds seconds';
  }

  @override
  String get generateAnimationTimelineNote =>
      'This will create multiple animation frames that you can add to your timeline.';

  @override
  String get generateAnimationFrames => 'Generate Animation Frames';

  @override
  String effectNameLabel(String effectName) {
    return '$effectName Effect';
  }

  @override
  String framesGeneratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frames generated',
      one: '1 frame generated',
      zero: '0 frames generated',
    );
    return '$_temp0';
  }

  @override
  String get generateFrames => 'Generate Frames';

  @override
  String get stop => 'Stop';

  @override
  String get frameLabel => 'Frame:';

  @override
  String get generatingFrames => 'Generating frames...';

  @override
  String get noFramesGenerated => 'No frames generated';

  @override
  String get animationSettings => 'Animation Settings';

  @override
  String get durationSeconds => 'Duration (seconds)';

  @override
  String get fps => 'FPS';

  @override
  String get totalFrames => 'Total Frames:';

  @override
  String get pingPongAnimation => 'Ping-Pong Animation';

  @override
  String get playForwardThenBackward => 'Play forward then backward';

  @override
  String get frameGeneration => 'Frame Generation';

  @override
  String get generateNewFrames => 'Generate New Frames';

  @override
  String get createNewFramesForAnimation => 'Create new frames for this animation';

  @override
  String get insertIntoTimeline => 'Insert Into Timeline';

  @override
  String get addFramesToExistingTimeline => 'Add frames to existing timeline';

  @override
  String get insertPosition => 'Insert Position:';

  @override
  String afterFrame(int frame) {
    return 'After frame $frame';
  }

  @override
  String get effectParameters => 'Effect Parameters';

  @override
  String get editParameters => 'Edit Parameters';

  @override
  String get effectParametersBaseNote => 'Current effect settings will be used as the base for animation';

  @override
  String get editBaseParameters => 'Edit Base Parameters';

  @override
  String get applyAndRegenerate => 'Apply & Regenerate';

  @override
  String get animationFrameGenerator => 'Animation Frame Generator';

  @override
  String get animationGeneratorHelpIntro =>
      'This tool generates multiple animation frames by applying the selected effect with different time parameters.\n';

  @override
  String get animationHelpDuration => '• Duration: Total length of the animation in seconds';

  @override
  String get animationHelpFps => '• FPS: Frames per second (higher = smoother but more frames)';

  @override
  String get animationHelpPingPong => '• Ping-Pong: Makes animation play forward then backward';

  @override
  String get animationHelpInterpolation =>
      '• The effect parameters are interpolated over time to create smooth animations';

  @override
  String get tips => 'Tips:';

  @override
  String get animationTipLowerFps => '• Start with lower FPS for testing';

  @override
  String get animationTipUsePreview => '• Use Preview to see the animation before generating';

  @override
  String get animationTipLongerDurations => '• Longer durations work better for slower effects';

  @override
  String effectFrameName(int index) {
    return 'Effect Frame $index';
  }

  @override
  String effectAnimationName(int index) {
    return 'Effect Animation $index';
  }

  @override
  String effectAnimationReturnName(int index) {
    return 'Effect Animation $index (Return)';
  }

  @override
  String generatedAnimationFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animation frames',
      one: '1 animation frame',
      zero: '0 animation frames',
    );
    return 'Generated $_temp0!';
  }

  @override
  String get viewTimeline => 'View Timeline';

  @override
  String featureBullet(String feature) {
    return '• $feature';
  }

  @override
  String defaultLayerName(int index) {
    return 'Layer $index';
  }

  @override
  String get select => 'Select';

  @override
  String get menu => 'Menu';

  @override
  String get adjustOpacity => 'Adjust Opacity';

  @override
  String get adjustLayerOpacity => 'Adjust Layer Opacity';

  @override
  String get addToTemplate => 'Add to Template';

  @override
  String get editLayer => 'Edit Layer';

  @override
  String get layerName => 'Layer Name';

  @override
  String get backgroundShort => 'BG';

  @override
  String get reference => 'Reference';

  @override
  String get reset => 'Reset';

  @override
  String get fit => 'Fit';

  @override
  String get removeBackgroundImage => 'Remove background image';

  @override
  String get removeBackgroundImageMessage => 'Are you sure you want to remove the background image?';

  @override
  String get themeSelector => 'Theme Selector';

  @override
  String unlockThemeTitle(String themeName) {
    return 'Unlock $themeName Theme';
  }

  @override
  String get watchAdToUnlockTheme => 'Watch a video ad to unlock this theme.';

  @override
  String themeUnlocked(String themeName) {
    return '$themeName theme unlocked!';
  }

  @override
  String themeShowcaseTitle(String themeName) {
    return 'Theme: $themeName';
  }

  @override
  String get primaryColors => 'Primary Colors';

  @override
  String get primary => 'Primary';

  @override
  String get primaryVariant => 'Primary Variant';

  @override
  String get onPrimary => 'On Primary';

  @override
  String get accent => 'Accent';

  @override
  String get onAccent => 'On Accent';

  @override
  String get backgroundColors => 'Background Colors';

  @override
  String get background => 'Background';

  @override
  String get surface => 'Surface';

  @override
  String get surfaceVariant => 'Surface Variant';

  @override
  String get textColors => 'Text Colors';

  @override
  String get textPrimary => 'Text Primary';

  @override
  String get textSecondary => 'Text Secondary';

  @override
  String get textDisabled => 'Text Disabled';

  @override
  String get utilityColors => 'Utility Colors';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get uiElements => 'UI Elements';

  @override
  String get elevated => 'Elevated';

  @override
  String get filled => 'Filled';

  @override
  String get outlined => 'Outlined';

  @override
  String get text => 'Text';

  @override
  String get inputField => 'Input field';

  @override
  String get enterText => 'Enter text';

  @override
  String previewingTheme(String themeName) {
    return 'Previewing $themeName';
  }

  @override
  String currentTheme(String themeName) {
    return 'Current: $themeName';
  }

  @override
  String get unlockPremiumThemes => 'Unlock Premium Themes';

  @override
  String get getAccessToAllThemesWithPro => 'Get access to all themes with Pro';

  @override
  String get flagship => 'Flagship';

  @override
  String get free => 'Free';

  @override
  String get freeThemes => 'Free Themes';

  @override
  String get premiumThemes => 'Premium Themes';

  @override
  String get apply => 'Apply';

  @override
  String importedFileAsNewLayer(String fileName) {
    return 'Imported \"$fileName\" as new layer';
  }

  @override
  String get importAsepriteFile => 'Import Aseprite File';

  @override
  String howImportAsepriteFile(String fileName) {
    return 'How would you like to import \"$fileName\"?';
  }

  @override
  String importedFirstLayerFromFile(String fileName) {
    return 'Imported first layer from \"$fileName\"';
  }

  @override
  String get importAsLayer => 'Import as Layer';

  @override
  String get dropImageTitle => 'Import Image';

  @override
  String dropImageMessage(String fileName) {
    return 'What do you want to do with \"$fileName\"?';
  }

  @override
  String get dropImageNewLayer => 'Create New Layer';

  @override
  String get dropImageThisLayer => 'Import to This Layer';

  @override
  String get dropImageNewProject => 'Create New Project';

  @override
  String get openAsProject => 'Open as Project';

  @override
  String get copyFrame => 'Copy Frame';

  @override
  String get addFrame => 'Add Frame';

  @override
  String get deleteFrame => 'Delete Frame';

  @override
  String get collapse => 'Collapse';

  @override
  String get expand => 'Expand';

  @override
  String get addState => 'Add State';

  @override
  String get copyState => 'Copy State';

  @override
  String get addAnimationState => 'Add Animation State';

  @override
  String get stateName => 'State Name';

  @override
  String get columns => 'Columns';

  @override
  String get tileModeTooltip => 'Tile Mode - preview seamless tiling';

  @override
  String get settingsStylusMode => 'Settings (Stylus Mode)';

  @override
  String get onionSkinTooltip => 'Onion Skin (long-press to set opacity)';

  @override
  String get sprayPaintToolDescription => 'Creates a spray effect with particles';

  @override
  String get lineToolDescription => 'Draw straight lines between two points';

  @override
  String get circleToolDescription => 'Draw perfect circles and ellipses';

  @override
  String get rectangleToolDescription => 'Draw rectangles and squares';

  @override
  String get triangleToolDescription => 'Draw triangular shapes';

  @override
  String get diamondToolDescription => 'Draw diamond shapes';

  @override
  String get hexagonToolDescription => 'Draw hexagonal shapes';

  @override
  String get heartToolDescription => 'Draw heart shapes';

  @override
  String get arrowToolDescription => 'Draw arrow shapes';

  @override
  String get lightningToolDescription => 'Draw lightning bolt shapes';

  @override
  String get crossToolDescription => 'Draw cross or plus shapes';

  @override
  String get spiralToolDescription => 'Draw spiral shapes';

  @override
  String get cloudToolDescription => 'Draw cloud shapes';

  @override
  String get penToolDescription => 'Advanced freehand drawing tool';

  @override
  String get rectangleSelectToolDescription => 'Select a rectangular area';

  @override
  String get ellipseSelectToolDescription => 'Select an elliptical area';

  @override
  String get lassoToolDescription => 'Freehand selection tool';

  @override
  String get magicWandToolDescription => 'Select contiguous pixels by color';

  @override
  String get curve => 'Curve';

  @override
  String get curveToolDescription => 'Draw smooth curved lines';

  @override
  String get move => 'Move';

  @override
  String get moveToolDescription => 'Move and drag elements';

  @override
  String get restore => 'Restore';

  @override
  String get purchaseFailed => 'Purchase failed';

  @override
  String get proAccessActiveExclaim => 'Pro Access Active!';

  @override
  String temporaryProTimeRemaining(int minutes, int seconds) {
    return 'Time remaining: ${minutes}m ${seconds}s';
  }

  @override
  String get tryProForFreeExclaim => 'Try Pro for Free!';

  @override
  String get watchAdUnlockProOneHour => 'Watch ad to unlock Pro features for 1 hour. You choose when to start each ad.';

  @override
  String temporaryProAdsCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Completed: $completed/$total ads',
      one: 'Completed: $completed/$total ad',
    );
    return '$_temp0';
  }

  @override
  String get loadingNextAd => 'Loading next ad...';

  @override
  String adCompletedStartNext(int completed, int total) {
    return 'Ad completed: $completed/$total. Start the next ad when it is ready.';
  }

  @override
  String get unlockPremiumPixelCreation => 'Unlock Premium Pixel Creation';

  @override
  String get oneTimePurchaseTryAdsFirst => 'One-time purchase • No recurring fees • Try with ads first';

  @override
  String get featureProjects => 'Projects';

  @override
  String get featureCanvasSize => 'Canvas Size';

  @override
  String get featureToolsEffects => 'Tools & Effects';

  @override
  String get featureExportFormats => 'Export Formats';

  @override
  String get featureTryProFeatures => 'Try Pro Features';

  @override
  String get featureAds => 'Ads';

  @override
  String freeProjectsCount(int count) {
    return '$count projects';
  }

  @override
  String get unlimitedProjects => 'Unlimited projects';

  @override
  String freeCanvasSizeUpTo(int size) {
    return 'Up to $size×$size pixels';
  }

  @override
  String get proCanvasSizeUpTo => 'Up to 1024×1024 pixels';

  @override
  String get basicTools => 'Basic tools';

  @override
  String get advancedToolsEffectsTemplates => 'Advanced tools & effects & templates';

  @override
  String get pngJpegFormats => 'PNG, JPEG';

  @override
  String get allFormatsVideoGif => 'All formats including Video & GIF';

  @override
  String get watchAdsForTemporaryAccess => 'Watch ads for temporary access';

  @override
  String get unlimitedAccess => 'Unlimited access';

  @override
  String get watchAdsForProFeatures => 'Watch ads for pro features';

  @override
  String get noAds => 'No ads';

  @override
  String get freeVsProFeatures => 'Free vs Pro Features';

  @override
  String get featureColumnHeader => 'Feature';

  @override
  String get proColumnHeader => 'Pro';

  @override
  String get chooseYourPlan => 'Choose Your Plan';

  @override
  String get agreeToTermsAndPrivacy => 'By continuing, you agree to our Terms of Service and Privacy Policy.';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get oneTimePurchaseLifetimeAccess => 'One-time purchase • No recurring charges • Lifetime access';

  @override
  String get continueWithFree => 'Continue with Free';

  @override
  String get bestValue => 'BEST VALUE';

  @override
  String get unlockUnlimitedProjects => 'Unlock Unlimited Projects';

  @override
  String get unlockLargerCanvasSizes => 'Unlock Larger Canvas Sizes';

  @override
  String get unlockAllExportFormats => 'Unlock All Export Formats';

  @override
  String get unlockAdvancedTools => 'Unlock Advanced Tools';

  @override
  String get enableCloudBackup => 'Enable Cloud Backup';

  @override
  String get removeWatermark => 'Remove Watermark';

  @override
  String get getPrioritySupport => 'Get Priority Support';

  @override
  String get unlockSpecialEffects => 'Unlock Special Effects';

  @override
  String get unlockTemplates => 'Unlock Templates';

  @override
  String get unlockProTheme => 'Unlock Pro Theme';

  @override
  String get upgradePromptMaxProjectsSubtitle =>
      'You\'ve reached your free plan project limit • Watch an ad for temporary access or buy Pro';

  @override
  String get upgradePromptMaxCanvasSizeSubtitle => 'Create pixel art at higher resolutions • Try with ads first';

  @override
  String get upgradePromptExportFormatsSubtitle => 'Export your art in more formats • Watch ad for temporary access';

  @override
  String get upgradePromptAdvancedToolsSubtitle => 'Access premium tools and effects • Try with video ads';

  @override
  String get upgradePromptCloudBackupSubtitle => 'Never lose your pixel art creations';

  @override
  String get upgradePromptNoWatermarkSubtitle => 'Export clean art without watermarks';

  @override
  String get upgradePromptPrioritySupportSubtitle => 'Get faster support for any issues';

  @override
  String get plansTitle => 'Plans';

  @override
  String get planPro => 'Pro';

  @override
  String get planUltimate => 'Ultimate';

  @override
  String get freePlanDescription => 'Basic pixel art creation';

  @override
  String get proPlanDescription => 'All tools and features, one-time purchase';

  @override
  String get ultimatePlanDescription => 'Everything forever, including future effect packs';

  @override
  String get ultimateUpgradeDescription => 'Upgrade your Pro and unlock everything forever';

  @override
  String get offerStarterEffects => 'Starter effects from every category';

  @override
  String get offerAllToolsTemplates => 'All tools & templates';

  @override
  String get offerBasicFiltersPack => 'Basic Filters effect pack';

  @override
  String get offerNoWatermarks => 'No watermarks';

  @override
  String get offerEverythingInPro => 'Everything in Pro';

  @override
  String get offerAllEffectPacks => 'All effect packs, current and future';

  @override
  String get offerCloudSync => 'Cloud sync & backup';

  @override
  String getPlan(String plan) {
    return 'Get $plan';
  }

  @override
  String get upgradeToUltimate => 'Upgrade to Ultimate';

  @override
  String currentPlan(String plan) {
    return 'Your plan: $plan';
  }

  @override
  String get ultimateOwnedSubtitle => 'Everything is unlocked. Thank you for your support!';

  @override
  String get proOwnedSubtitle => 'Upgrade to Ultimate to get every effect pack and cloud sync.';

  @override
  String get planComparisonTitle => 'Compare Plans';

  @override
  String get featureEffectPacks => 'Effect packs';

  @override
  String get effectsStarterSet => 'Starter set';

  @override
  String get effectsPlusBasicFilters => '+ Basic Filters';

  @override
  String get effectsAllIncludingFuture => 'All, including future';

  @override
  String get cloudAddonAvailable => 'Add-on';

  @override
  String get effectIncludedInPro => 'This effect is included in Pro and Ultimate.';

  @override
  String get effectIncludedInUltimate =>
      'This effect is part of a premium effect pack. Ultimate unlocks every pack, including future ones.';

  @override
  String get viewPlans => 'View plans';

  @override
  String get promoBannerSubtitle => 'Unlock all tools, unlimited projects and effect packs';

  @override
  String get effectStoreTitle => 'Effect Store';

  @override
  String get effectPackOwned => 'Owned';

  @override
  String get effectPackIncludedInPro => 'In Pro';

  @override
  String effectPackBuyFor(String price) {
    return 'Buy for $price';
  }

  @override
  String get effectPackUnavailable => 'Not available yet';

  @override
  String get effectStoreUltimateTitle => 'Get every pack with Ultimate';

  @override
  String get effectStoreUltimateSubtitle => 'Includes future packs, cloud sync and all Pro features';

  @override
  String get effectStoreAllUnlocked => 'All effect packs are unlocked';

  @override
  String effectPackPurchased(String pack) {
    return '$pack unlocked!';
  }

  @override
  String get getPack => 'Get pack';

  @override
  String get browseEffectPacks => 'Or buy individual effect packs';

  @override
  String effectLockedTooltip(String pack) {
    return 'Locked: get the $pack pack to edit';
  }

  @override
  String get packNameFree => 'Free Essentials';

  @override
  String get packDescFree => 'A taste of every category';

  @override
  String get packNameBasicFilters => 'Basic Filters';

  @override
  String get packDescBasicFilters => 'Blur, sharpen, dithering, palettes and retro screens';

  @override
  String get packNameArtistic => 'Artistic Styles';

  @override
  String get packDescArtistic => 'Watercolor, oil, woodblock, comics and print techniques';

  @override
  String get packNameMaterials => 'Materials & Textures';

  @override
  String get packDescMaterials => 'Wood, metal, stone, ice, rust and more surfaces';

  @override
  String get packNameWorldGenerators => 'World Generators';

  @override
  String get packDescWorldGenerators => 'Mountains, forests, oceans, cities and dungeons in one tap';

  @override
  String get packNameLightingDistortion => 'Lighting & Distortion';

  @override
  String get packDescLightingDistortion => 'God rays, auroras, halos, glitches and motion blur';

  @override
  String get packNameMotion => 'Motion';

  @override
  String get packDescMotion => 'Pulse, wave, float, shake, dissolve and more animations';

  @override
  String get packNameVfxNature => 'VFX: Nature & Weather';

  @override
  String get packDescVfxNature => 'Fire, rain, snow, waterfalls, fireflies and slime';

  @override
  String get packNameVfxMagic => 'VFX: Magic & Dark Fantasy';

  @override
  String get packDescVfxMagic => 'Auras, portals, runes, spirits and eldritch horrors';

  @override
  String get packNameVfxAction => 'VFX: Action & Sci-Fi';

  @override
  String get packDescVfxAction => 'Explosions, lightning, shields, thrusters and hit effects';

  @override
  String get storeTabPacks => 'Packs';

  @override
  String get storeTabQuests => 'Quests';

  @override
  String get dailyQuestsTitle => 'Daily quests';

  @override
  String get starterQuestsTitle => 'Getting started';

  @override
  String get questClaim => 'Claim';

  @override
  String get questClaimed => 'Done';

  @override
  String questRewardEffect(String effect) {
    return '+ $effect';
  }

  @override
  String streakTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String streakNextReward(int days, int coins) {
    return 'Next reward on day $days: +$coins gems';
  }

  @override
  String watchAdForCoins(int coins) {
    return 'Watch an ad: +$coins gems';
  }

  @override
  String adsLeftToday(int count) {
    return '$count left today';
  }

  @override
  String unlockForCoins(int coins) {
    return 'Unlock for $coins gems';
  }

  @override
  String get notEnoughCoins => 'Not enough gems. Complete quests to earn more.';

  @override
  String unlockEffectConfirm(String effect, int coins) {
    return 'Unlock $effect for $coins gems?';
  }

  @override
  String get tryPackForAnHour => 'Try for 1 hour (ad)';

  @override
  String get packTrialActive => 'Trial active';

  @override
  String questCompletedToast(String quest) {
    return 'Quest complete: $quest';
  }

  @override
  String streakRewardToast(int days, int coins) {
    return '$days-day streak! +$coins gems';
  }

  @override
  String effectUnlocked(String effect) {
    return '$effect unlocked!';
  }

  @override
  String get openAction => 'Open';

  @override
  String get unlockAction => 'Unlock';

  @override
  String get walletTooltip => 'Your gems — earn them by completing quests';

  @override
  String questProjectCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count projects',
      one: 'Create a project',
    );
    return '$_temp0';
  }

  @override
  String questStrokeCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Draw $count strokes',
      one: 'Draw a stroke',
    );
    return '$_temp0';
  }

  @override
  String questLayerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count layers',
      one: 'Add a layer',
    );
    return '$_temp0';
  }

  @override
  String questFrameAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count animation frames',
      one: 'Add an animation frame',
    );
    return '$_temp0';
  }

  @override
  String questEffectAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Apply $count effects',
      one: 'Apply an effect',
    );
    return '$_temp0';
  }

  @override
  String questAnimationGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Generate $count effect animations',
      one: 'Generate an effect animation',
    );
    return '$_temp0';
  }

  @override
  String questImageExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $count images',
      one: 'Export an image',
    );
    return '$_temp0';
  }

  @override
  String questAnimationExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $count animations',
      one: 'Export an animation',
    );
    return '$_temp0';
  }

  @override
  String questProjectImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count projects',
      one: 'Import a project',
    );
    return '$_temp0';
  }

  @override
  String questProjectPublished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Publish $count projects',
      one: 'Publish a project to the community',
    );
    return '$_temp0';
  }

  @override
  String gemsReward(int count) {
    return '+$count gems';
  }

  @override
  String get managePurchases => 'Manage purchases';

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String questTemplateUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use $count templates',
      one: 'Start from a template',
    );
    return '$_temp0';
  }

  @override
  String questImageImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count images',
      one: 'Import an image',
    );
    return '$_temp0';
  }

  @override
  String questAnimationStateAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create $count animation states',
      one: 'Create an animation state',
    );
    return '$_temp0';
  }

  @override
  String get challengesTitle => 'Challenges';

  @override
  String get challengeCadenceDaily => 'Daily';

  @override
  String get challengeCadenceWeekly => 'Weekly';

  @override
  String get challengeCadenceMonthly => 'Monthly';

  @override
  String get challengeCadenceSeasonal => 'Seasonal';

  @override
  String challengeEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String durationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String challengeEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries yet',
    );
    return '$_temp0';
  }

  @override
  String get challengeJoined => 'You\'re in';

  @override
  String get challengeTopPrize => 'Top prize';

  @override
  String get challengeHowToJoin => 'How to join';

  @override
  String get challengeJoinSteps => 'Draw something on the theme, then publish it to the community with this tag.';

  @override
  String get challengeCopyTag => 'Copy tag';

  @override
  String get challengeTagCopied => 'Tag copied';

  @override
  String get challengeRewards => 'Rewards';

  @override
  String get challengeParticipationReward => 'For taking part';

  @override
  String challengePlace(int place) {
    return 'Place $place';
  }

  @override
  String get challengeEffectPackReward => '+ effect pack';

  @override
  String get challengeStartDrawing => 'Start drawing';

  @override
  String get challengeTagsLabel => 'Enter a challenge';

  @override
  String get challengeEntryPublicOnly => 'Only public projects can enter challenges.';

  @override
  String get challengeEntryOldProjectHint => 'Projects first published before a challenge started can\'t enter it.';

  @override
  String challengeStartsIn(String time) {
    return 'Starts in $time';
  }

  @override
  String get challengeStatusJudging => 'Picking winners';

  @override
  String challengeResultsBy(String date) {
    return 'Results by $date';
  }

  @override
  String get challengeStatusCompleted => 'Finished';

  @override
  String get challengeStatusCancelled => 'Cancelled';

  @override
  String get challengeRulesTitle => 'Rules';

  @override
  String challengeRuleMaxEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count entries per person',
      one: 'One entry per person',
    );
    return '$_temp0';
  }

  @override
  String get challengeRuleStartsAfter => 'Only projects first published after the challenge starts';

  @override
  String challengeRuleRequiredPack(String pack) {
    return 'Use at least one effect from $pack';
  }

  @override
  String get challengeYourEntries => 'Your entries';

  @override
  String challengeEntryNumber(int number) {
    return 'Entry $number';
  }

  @override
  String get challengeEntryPending => 'Under review';

  @override
  String get challengeEntryAccepted => 'Accepted';

  @override
  String get challengeEntryRejected => 'Rejected';

  @override
  String get challengeEntryWithdrawn => 'Withdrawn';

  @override
  String get challengeEntryWinner => 'Winner';

  @override
  String get challengeWinnersTitle => 'Winners';

  @override
  String get challengeMention => 'Honorable mention';

  @override
  String get challengeEntriesTitle => 'Entries';

  @override
  String get challengeSortRecent => 'Newest';

  @override
  String get challengeNoEntriesYet => 'No entries yet. Be the first!';

  @override
  String get challengeLoadFailed => 'Couldn\'t load this challenge';

  @override
  String get challengeEntriesLoadFailed => 'Couldn\'t load entries';

  @override
  String challengeEnteredToast(String tags) {
    return 'Entered $tags! Your drawing shows up in the gallery after a quick review.';
  }

  @override
  String challengeWarningNotActive(String tag) {
    return '$tag isn\'t open for entries right now.';
  }

  @override
  String challengeWarningNotPublic(String tag) {
    return 'Make the project public to enter $tag.';
  }

  @override
  String challengeWarningBeforeStart(String tag) {
    return 'Only drawings published after $tag started can enter. Publish a new drawing to join.';
  }

  @override
  String challengeWarningLimit(String tag) {
    return 'You\'ve reached the entry limit for $tag.';
  }

  @override
  String get challengeWarningNotEligible => 'Your account can\'t enter challenges right now.';

  @override
  String serverRewardGems(int gems) {
    return '+$gems gems';
  }

  @override
  String serverRewardParticipationTitle(String challenge) {
    return 'Thanks for joining $challenge!';
  }

  @override
  String serverRewardPlacementTitle(String challenge) {
    return 'You placed in $challenge!';
  }

  @override
  String serverRewardMentionTitle(String challenge) {
    return 'Honorable mention in $challenge!';
  }

  @override
  String get serverRewardGiftTitle => 'You received a reward';

  @override
  String get myChallengeEntriesEmpty =>
      'You haven\'t entered a challenge yet. Add a challenge tag when you publish a drawing to join.';

  @override
  String get myChallengeEntriesLoadFailed => 'Couldn\'t load your entries';

  @override
  String get challengeCompetition => 'Competition';

  @override
  String get challengeRuleCompetition => 'Competition: winners are picked after it ends';

  @override
  String get challengeRuleNoWinners => 'No winners: every accepted entry gets the reward';

  @override
  String get challengeRuleJustForFun => 'No winners and no prizes, just for fun';

  @override
  String get challengeAcceptedEntryReward => 'For an accepted entry';

  @override
  String get challengeYourReward => 'Your reward';

  @override
  String get challengeClaimReward => 'Claim';

  @override
  String get challengeRewardClaimed => 'Received';

  @override
  String get challengeRewardPrize => 'Prize';

  @override
  String get challengeRewardAfterReview => 'You\'ll get it once your entry is accepted';

  @override
  String get challengeRewardAfterResults => 'Paid when the winners are announced';

  @override
  String get challengeRewardSoon => 'On its way, check back in a minute';

  @override
  String get challengeRewardClaimFailed => 'Couldn\'t claim the reward. Try again.';

  @override
  String get feedback_chat_title => 'Your feedback';

  @override
  String get feedback_chat_new_feedback => 'New feedback';

  @override
  String get feedback_chat_submitted => 'Feedback sent';

  @override
  String get feedback_chat_intro =>
      'Thanks! Want to add something? Write here. We read every message and reply in this chat.';

  @override
  String get feedback_chat_hint => 'Write a message…';

  @override
  String get feedback_chat_send => 'Send';

  @override
  String get feedback_chat_closed => 'This conversation was closed. Writing a message opens it again.';

  @override
  String get feedback_chat_load_failed => 'Couldn\'t load messages';

  @override
  String get feedback_chat_send_failed => 'Couldn\'t send the message. Try again.';

  @override
  String get feedback_chat_team => 'Picell team';

  @override
  String get feedback_reply_toast => 'New reply to your feedback';

  @override
  String get feedback_reply_open => 'Open';

  @override
  String get deleteAlsoFromCloud => 'Also delete from the community';

  @override
  String get deleteAlsoFromCloudHint => 'Removes the published version with its likes and comments.';

  @override
  String questFillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Use the fill tool $count times',
      one: 'Use the fill tool',
    );
    return '$_temp0';
  }

  @override
  String questShapeDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Draw $count shapes',
      one: 'Draw a shape',
    );
    return '$_temp0';
  }

  @override
  String questProjectLiked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Like $count community projects',
      one: 'Like a project in the community',
    );
    return '$_temp0';
  }

  @override
  String questChallengeEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enter $count challenges',
      one: 'Enter a challenge',
    );
    return '$_temp0';
  }

  @override
  String questOldProjectStroke(int count) {
    return 'Come back to a project older than a week: $count strokes';
  }

  @override
  String get questTierEasy => 'Easy';

  @override
  String get questTierMedium => 'Medium';

  @override
  String get questTierHard => 'Hard';

  @override
  String get questBonusTitle => 'Bonus quest';

  @override
  String get questBonusHint => 'Optional: a little extra for a little more';

  @override
  String get dailyBonusTitle => 'All three done';

  @override
  String get dailyBonusHint => 'Claim all three daily quests for a bonus';

  @override
  String get questReroll => 'Swap quest';

  @override
  String questRerollsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count swaps left today',
      one: '1 swap left today',
      zero: 'No swaps left today',
    );
    return '$_temp0';
  }

  @override
  String loginCycleTomorrow(int coins) {
    return 'Tomorrow: +$coins gems';
  }

  @override
  String get loginCycleGrace => 'Missed a day? One per week won\'t break your streak.';

  @override
  String questDailyQuestClaimed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Complete $count daily quests',
      one: 'Complete a daily quest',
    );
    return '$_temp0';
  }

  @override
  String get weeklyQuestsTitle => 'Weekly quests';

  @override
  String weeklyResetsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'New quests in $days days',
      one: 'New quests tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get weeklyBonusTitle => 'All weekly quests done';

  @override
  String get weeklyBonusHint => 'Claim all three weekly quests for a bonus';

  @override
  String get welcomeBackTitle => 'Welcome back!';

  @override
  String get welcomeBackHint => 'Daily quests pay double today.';

  @override
  String savingsGoalTitle(String pack) {
    return 'Saving for $pack';
  }

  @override
  String savingsGoalEta(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '≈ $days days at your pace',
      one: '≈ 1 day at your pace',
    );
    return '$_temp0';
  }

  @override
  String get savingsGoalReady => 'You have enough — unlock it!';

  @override
  String get savingsGoalNoPace => 'Do a few quests to see how long it will take';

  @override
  String get savingsGoalPick => 'Pick a pack to save for';

  @override
  String get savingsGoalPickAction => 'Choose';

  @override
  String get savingsGoalSet => 'Save for this pack';

  @override
  String get savingsGoalActive => 'Your savings goal';

  @override
  String packPriceCredit(int coins) {
    return '−$coins for effects you own';
  }

  @override
  String get packFirstDiscount => 'First pack −40%';

  @override
  String get featured => 'Featured';

  @override
  String get forks => 'Forks';

  @override
  String forksCount(int count) {
    return 'Forks ($count)';
  }

  @override
  String moreByUser(String username) {
    return 'More by $username';
  }

  @override
  String get unknownArtist => 'Unknown Artist';

  @override
  String shareProjectMessage(String title, String author) {
    return 'Check out this amazing pixel art project: $title\nCreated by $author';
  }

  @override
  String relativeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String relativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String relativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String get remixProject => 'Remix';

  @override
  String get previousProject => 'Previous project';

  @override
  String get nextProject => 'Next project';

  @override
  String get effectApplyingToLayers => 'Applying to layers';

  @override
  String get effectAddLayer => 'Add layer';

  @override
  String get effectLayersCombined => 'Combined';

  @override
  String get effectLayersSeparate => 'Separate';

  @override
  String get effectLayersCombinedHint =>
      'The layers are transformed together as one image. The result is flattened onto the top layer.';

  @override
  String get effectLayersSeparateHint => 'Each layer is transformed on its own, using the same settings.';

  @override
  String get effectPrimaryLayerLocked => 'The layer you are editing can\'t be removed.';

  @override
  String get effectLayersCombinedKeepHint => 'The layers move together as one image and stay on their own layers.';

  @override
  String rigBoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bones',
      one: '$count bone',
    );
    return '$_temp0';
  }

  @override
  String rigLayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count layers',
      one: '$count layer',
    );
    return '$_temp0';
  }

  @override
  String get rigNothingKeyed => 'Pose a bone or move an IK target first: nothing is keyed yet.';

  @override
  String get rigPreviewFailed => 'Couldn\'t make the preview.';

  @override
  String get rigDiscardTitle => 'Discard rig changes?';

  @override
  String get rigDiscardBody => 'The changes you made to this rig won\'t be saved.';

  @override
  String get rigKeepEditing => 'Keep editing';

  @override
  String get rigDiscard => 'Discard';

  @override
  String rigSkeletonAdded(String name, int bones, int bound) {
    String _temp0 = intl.Intl.pluralLogic(
      bones,
      locale: localeName,
      other: '$bones bones',
      one: '1 bone',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bound,
      locale: localeName,
      other: ', $bound layers bound by name',
      one: ', 1 layer bound by name',
      zero: '',
    );
    return '$name added: $_temp0$_temp1.';
  }

  @override
  String rigNoBonesForMotion(String name, String examples) {
    return 'No bones for \"$name\". Name them like $examples, or add a ready-made skeleton in Setup.';
  }

  @override
  String get rigSelectBoneFirst => 'Select a bone first.';

  @override
  String get rigSelectBoneFirstShort => 'Select a bone first';

  @override
  String rigMotionApplied(String name, int matched, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      matched,
      locale: localeName,
      other: '$matched bones',
      one: '1 bone',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: ' ($missing not found)',
      zero: '',
    );
    return '\"$name\" applied to $_temp0$_temp1. Undo brings the old animation back.';
  }

  @override
  String get rigTitle => 'Rig';

  @override
  String get rigBonesAndLayers => 'Bones and layers';

  @override
  String get rigModeSetup => 'Setup';

  @override
  String get rigModeAnimate => 'Animate';

  @override
  String get rigToolSelectAnimate => 'Select a bone (V)';

  @override
  String get rigToolSelectSetup => 'Select and move bones (V)';

  @override
  String get rigToolDraw => 'Draw a bone (B)';

  @override
  String get rigToolPaint => 'Paint what the selected bone moves (P)';

  @override
  String get rigAddSkeleton => 'Add a ready-made skeleton';

  @override
  String get rigToolRotate => 'Rotate a bone (R)';

  @override
  String get rigToolMove => 'Move a bone (M)';

  @override
  String get rigToolScale => 'Scale a bone (S)';

  @override
  String get rigScaleLength => 'Length %';

  @override
  String get rigScaleWidth => 'Width %';

  @override
  String get rigFlipV => 'Flip vertically';

  @override
  String get rigFlipBoneVertical => 'Flip the selected bone vertically';

  @override
  String get rigRelative => 'Relative';

  @override
  String get rigRelativeHint => 'Typed values are added to each selected bone\'s pose';

  @override
  String rigBonesSelected(int count) {
    return '$count bones';
  }

  @override
  String get rigLayerRotation => 'Per layer';

  @override
  String get rigLayerRotationHint => 'Draw some layers differently, e.g. keep a face crisp while limbs turn smoothly';

  @override
  String get rigRotationAsRig => 'As the rig';

  @override
  String get rigRotationNearest => 'Nearest';

  @override
  String get rigRotationRotSprite => 'RotSprite';

  @override
  String get rigFlipBone => 'Flip the selected bone';

  @override
  String get rigSelectMultiple => 'Select multiple bones';

  @override
  String get rigSnapping => 'Joint snapping (Alt bypasses)';

  @override
  String get rigFit => 'Fit to screen';

  @override
  String rigNextBoneMoves(String layer) {
    return 'Next bone moves \"$layer\"';
  }

  @override
  String get rigDontBindLayer => 'Don\'t bind a layer';

  @override
  String get rigPaintErasing => 'Erasing: pixels stay still';

  @override
  String get rigPaintSelectBone => 'Select a bone to paint for';

  @override
  String rigPaintingFor(String bone) {
    return 'Painting for $bone';
  }

  @override
  String get rigErase => 'Erase';

  @override
  String get rigAnyVisibleLayer => 'Any visible layer';

  @override
  String rigPlacePrompt(String name) {
    return 'Place \"$name\": drag the box to move it, its edges to stretch it.';
  }

  @override
  String get rigMirror => 'Mirror';

  @override
  String get rigWithIk => 'With IK';

  @override
  String rigAttachTo(String bone) {
    return 'Attach to $bone';
  }

  @override
  String get rigAddSkeletonButton => 'Add skeleton';

  @override
  String get rigPreviewTitle => 'Animation preview';

  @override
  String get rigSaveGif => 'Save GIF';

  @override
  String get rigSkeletonsTitle => 'Ready-made skeletons';

  @override
  String get rigSkeletonsHint => 'Pick one, then move and stretch it over your artwork before adding it.';

  @override
  String get rigWholeFigures => 'Whole figures';

  @override
  String get rigPartsToAdd => 'Parts to add to a bone';

  @override
  String rigPresetBones(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bones',
      one: '$count bone',
    );
    return '$name · $_temp0';
  }

  @override
  String get rigAnimationsTitle => 'Ready-made animations';

  @override
  String rigBonesFound(int matched, int total) {
    return '$matched of $total bones found';
  }

  @override
  String rigNoBonesNamedLike(String examples) {
    return 'No bones named like $examples';
  }

  @override
  String get rigSelectedBoneAndBelow => 'Selected bone and below';

  @override
  String get rigSelectedBone => 'Selected bone';

  @override
  String rigMotionMeta(int frames, int fps) {
    String _temp0 = intl.Intl.pluralLogic(
      frames,
      locale: localeName,
      other: '$frames frames',
      one: '$frames frame',
    );
    return '$_temp0 · $fps fps';
  }

  @override
  String rigMotionMetaOnce(int frames, int fps) {
    String _temp0 = intl.Intl.pluralLogic(
      frames,
      locale: localeName,
      other: '$frames frames',
      one: '$frames frame',
    );
    return '$_temp0 · $fps fps · once';
  }

  @override
  String rigUnmappedRoles(String roles) {
    return 'Unmapped roles: $roles. Choose bones under Bone role mapping.';
  }

  @override
  String get rigStrength => 'Strength';

  @override
  String get rigFrames => 'Frames';

  @override
  String get rigFrameRate => 'Frame rate';

  @override
  String get rigLoop => 'Loop';

  @override
  String get rigFaceOther => 'Face the other way';

  @override
  String get rigFaceOtherHint => 'Swap left and right and reverse the swings.';

  @override
  String get rigScaleMotion => 'Scale motion to body proportions';

  @override
  String get rigKeepPosition => 'Keep current position';

  @override
  String get rigAlignFeet => 'Align feet to ground';

  @override
  String get rigGroundY => 'Ground Y';

  @override
  String get rigRoleMapping => 'Bone role mapping';

  @override
  String get rigAutomaticByName => 'Automatic (by name)';

  @override
  String get rigPlantFeet => 'Plant feet';

  @override
  String get rigPlantFeetHint => 'Keep foot contacts on the ground.';

  @override
  String get rigLockLegs => 'Lock leg joints';

  @override
  String get rigLockLegsHint => 'Hold thighs, shins and feet in place.';

  @override
  String get rigPlayPreview => 'Play preview';

  @override
  String get rigPausePreview => 'Pause preview';

  @override
  String rigConfigure(String name) {
    return 'Configure $name';
  }

  @override
  String get rigCloseConfig => 'Close configuration';

  @override
  String rigNoMatchingBones(String examples) {
    return 'No matching bones. Name bones like $examples.';
  }

  @override
  String get rigSelectBoneBeforePreset => 'Select a bone before choosing this preset.';

  @override
  String rigFpsValue(int fps) {
    return '$fps fps';
  }

  @override
  String get rigAddBonesHint => 'Add bones in Setup to start posing.';

  @override
  String get rigNewClip => 'New animation clip';

  @override
  String get rigRenameClip => 'Rename animation clip';

  @override
  String get rigClipName => 'Clip name';

  @override
  String get rigClipActions => 'Animation clip actions';

  @override
  String get rigDuplicateClip => 'Duplicate clip';

  @override
  String get rigRenameClipItem => 'Rename clip';

  @override
  String get rigDeleteClip => 'Delete clip';

  @override
  String get rigUnfreezeRange => 'Unfreeze joint (selected frames or whole clip)';

  @override
  String get rigFreezeRange => 'Freeze joint (selected frames or whole clip)';

  @override
  String get rigAutoKeyOn => 'Auto-key on: posing records keys (A)';

  @override
  String get rigAutoKeyOff => 'Auto-key off: posing only previews (A)';

  @override
  String get rigKeyPose => 'Key pose';

  @override
  String get rigDiscardUnkeyed => 'Discard unkeyed pose';

  @override
  String get rigPrevFrame => 'Previous frame';

  @override
  String get rigNextFrame => 'Next frame';

  @override
  String get rigLooping => 'Looping';

  @override
  String get rigPlaysOnce => 'Plays once';

  @override
  String get rigMirrorFramePose => 'Mirror this frame\'s pose';

  @override
  String get rigSwapLeftRight => 'Swap left and right (opposite phase)';

  @override
  String get rigMirrorCentre => 'Mirror across the centre';

  @override
  String get rigFixLoop => 'Fix loop';

  @override
  String get rigCopyPose => 'Copy this frame\'s pose';

  @override
  String get rigPastePose => 'Paste pose here';

  @override
  String get rigClearAll => 'Clear all animations and frames';

  @override
  String get rigSelectRange => 'Select frame range (Shift-click or long-press frames)';

  @override
  String get rigFrom => 'From';

  @override
  String get rigTo => 'To';

  @override
  String get rigMoveKeysLeftReplace => 'Move selected keys left (replaces destination keys)';

  @override
  String get rigMoveKeysRightReplace => 'Move selected keys right (replaces destination keys)';

  @override
  String get rigDuplicateFrames => 'Duplicate selected frames';

  @override
  String get rigDeleteFrames => 'Delete selected frames';

  @override
  String get rigPlantFoot => 'Plant selected foot for selected frames (current contact point)';

  @override
  String get rigReleaseFoot => 'Release foot plant in selected frames';

  @override
  String get rigPreviewGif => 'Preview as GIF';

  @override
  String rigFewer(String label) {
    return 'Fewer $label';
  }

  @override
  String rigMore(String label) {
    return 'More $label';
  }

  @override
  String get rigSelectedTracks => 'Selected tracks';

  @override
  String get rigAllTracks => 'All tracks';

  @override
  String get rigCopyKeys => 'Copy keys in range';

  @override
  String get rigPasteKeys => 'Paste keys at current frame';

  @override
  String get rigMoveKeysLeft => 'Move keys left';

  @override
  String get rigMoveKeysRight => 'Move keys right';

  @override
  String get rigDeleteKeys => 'Delete keys without removing frames';

  @override
  String get rigSetEasing => 'Set selected keys easing';

  @override
  String get rigRippleOn => 'Ripple paste: on';

  @override
  String get rigRippleOff => 'Ripple paste: off';

  @override
  String get rigEasingLinear => 'Linear';

  @override
  String get rigEasingIn => 'Ease in';

  @override
  String get rigEasingOut => 'Ease out';

  @override
  String get rigEasingInOut => 'Ease in and out';

  @override
  String get rigEasingStepped => 'Hold, then snap';

  @override
  String rigSelectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bones',
      one: '$count bone',
    );
    return 'Selection · $_temp0';
  }

  @override
  String get rigSelectDescendants => 'Select descendants';

  @override
  String get rigMoveX => 'Move X';

  @override
  String get rigMoveY => 'Move Y';

  @override
  String get rigRotateGroup => 'Rotate group';

  @override
  String get rigRotateAboutActive => 'Rotate about active joint';

  @override
  String get rigLockSelected => 'Lock selected joints';

  @override
  String get rigUnlockSelected => 'Unlock selected joints';

  @override
  String get rigNumericPose => 'Numeric pose';

  @override
  String get rigPoseRotation => 'Pose rotation';

  @override
  String get rigOffsetX => 'Offset X';

  @override
  String get rigOffsetY => 'Offset Y';

  @override
  String get rigPoseGhosting => 'Pose ghosting';

  @override
  String get rigSkeletonGhosts => 'Skeleton ghosts';

  @override
  String get rigArtworkGhosts => 'Artwork ghosts';

  @override
  String get rigOpacity => 'Opacity';

  @override
  String get rigFrameSpacing => 'Frame spacing';

  @override
  String get rigPinPose => 'Pin current pose';

  @override
  String get rigUnpinPose => 'Unpin reference pose';

  @override
  String get rigAttachmentPoints => 'Attachment points';

  @override
  String get rigSocketHint =>
      'Name a foot socket foot_contact to use it as a planting anchor. Offsets follow the bone.';

  @override
  String get rigAddToBone => 'Add to selected bone';

  @override
  String get rigMissingBone => 'Missing bone';

  @override
  String get rigSocketName => 'Socket name';

  @override
  String get rigLocalX => 'Local X';

  @override
  String get rigLocalY => 'Local Y';

  @override
  String get rigSocketAngle => 'Socket angle';

  @override
  String rigArtworkPivot(String layer) {
    return 'Artwork pivot · $layer';
  }

  @override
  String get rigArtworkX => 'Artwork X';

  @override
  String get rigArtworkY => 'Artwork Y';

  @override
  String get rigDeleteAttachment => 'Delete attachment';

  @override
  String get rigSectionBones => 'Bones';

  @override
  String get rigSectionLayers => 'Layers';

  @override
  String get rigSectionBone => 'Bone';

  @override
  String rigSectionPose(int frame) {
    return 'Pose · frame $frame';
  }

  @override
  String get rigSectionPoses => 'Poses';

  @override
  String get rigSectionCheck => 'Check';

  @override
  String get rigEmptyHint => 'Pick the bone tool and drag on the canvas to draw your first bone.';

  @override
  String get rigOrAddSkeleton => 'Or add a ready-made skeleton';

  @override
  String rigUnfreezeBone(String bone) {
    return 'Unfreeze $bone';
  }

  @override
  String rigFreezeBone(String bone) {
    return 'Freeze $bone';
  }

  @override
  String get rigBoneActions => 'Bone actions';

  @override
  String get rigUnfreezeJoint => 'Unfreeze joint';

  @override
  String get rigFreezeJoint => 'Freeze joint';

  @override
  String get rigConnectJoints => 'Connect joints…';

  @override
  String get rigInheritMotion => 'Inherit motion only…';

  @override
  String get rigImplicitNote => 'Implicit: motion only';

  @override
  String get rigExplicitNote => 'Explicit: joint and inherited layer';

  @override
  String get rigDisconnect => 'Disconnect';

  @override
  String rigConnectTo(String bone) {
    return 'Connect $bone to';
  }

  @override
  String get rigNoOtherBones => 'There are no other bones to attach to.';

  @override
  String get rigRenameBone => 'Rename bone';

  @override
  String get rigNoLayers => 'This animation has no layers.';

  @override
  String get rigStaysStill => 'Stays still';

  @override
  String rigChooseBoneFor(String layer) {
    return 'Choose the bone that moves $layer';
  }

  @override
  String rigOrderLabel(String state) {
    return 'Layer order: $state';
  }

  @override
  String get rigOrderNormal => 'Normal';

  @override
  String rigOrderFront(int count) {
    return '$count in front';
  }

  @override
  String rigOrderBehind(int count) {
    return '$count behind';
  }

  @override
  String get rigSendBehind => 'Send behind one more layer from this frame';

  @override
  String get rigBringFront => 'Bring in front of one more layer from this frame';

  @override
  String get rigRemoveOrderKey => 'Remove this frame\'s order key';

  @override
  String get rigMoveConnected => 'Move connected chain';

  @override
  String get rigLength => 'Length';

  @override
  String get rigAngle => 'Angle';

  @override
  String get rigEnterHint => 'Enter to apply · 0.5 px steps';

  @override
  String get rigLimitRotation => 'Limit rotation';

  @override
  String get rigRange => 'Range';

  @override
  String rigRangeValue(int min, int max) {
    return '$min° to $max°';
  }

  @override
  String get rigMinAngle => 'Min angle';

  @override
  String get rigMaxAngle => 'Max angle';

  @override
  String get rigInvalidValue => 'Invalid value';

  @override
  String get rigJointFrozen => 'Joint frozen in this clip. Parent motion and IK cannot move it.';

  @override
  String get rigRotation => 'Rotation';

  @override
  String get rigOffset => 'Offset';

  @override
  String get rigSteeredByIk => 'Steered by IK: drag its ring on the canvas to pose it.';

  @override
  String get rigFlipH => 'Flip horizontally';

  @override
  String get rigBetweenKeys => 'Between keys';

  @override
  String get rigKeyedHere => 'Keyed on this frame';

  @override
  String get rigAddKey => 'Add key';

  @override
  String get rigUpdateKey => 'Update key';

  @override
  String get rigRemoveKey => 'Remove key';

  @override
  String rigIkPartOf(String name) {
    return 'Part of the IK chain \"$name\".';
  }

  @override
  String get rigEditChain => 'Edit that chain';

  @override
  String get rigIkAttachHint => 'Attach this bone to a parent to make a chain that bends to a target.';

  @override
  String get rigIkBendHint => 'Bend this bone and the ones above it to reach a target, like a hand or a foot.';

  @override
  String get rigAddIkToBone => 'Add IK to this bone';

  @override
  String get rigAddIkChain => 'Add IK chain';

  @override
  String get rigChain => 'Chain';

  @override
  String get rigFewerBones => 'Fewer bones in the chain';

  @override
  String get rigMoreBones => 'More bones in the chain';

  @override
  String get rigFoldOther => 'Fold the other way';

  @override
  String get rigFootPlanted => 'Foot planted on this frame';

  @override
  String get rigIkOff => 'Off: drag the ring to place the target';

  @override
  String get rigTargetBetween => 'Target between keys';

  @override
  String get rigTargetKeyed => 'Target keyed on this frame';

  @override
  String get rigKeyTarget => 'Key target';

  @override
  String get rigRemoveTargetKey => 'Remove target key';

  @override
  String get rigRemoveIk => 'Remove IK';

  @override
  String get rigPoseSaveHint => 'Save the pose on this frame to reuse it on other frames.';

  @override
  String rigPutPose(String name, int frame) {
    return 'Put \"$name\" on frame $frame';
  }

  @override
  String get rigPoseActions => 'Pose actions';

  @override
  String get rigRenamePose => 'Rename pose';

  @override
  String get rigSavePose => 'Save pose';

  @override
  String rigPoseDefault(int n) {
    return 'Pose $n';
  }

  @override
  String rigSaveFrameAsPose(int frame) {
    return 'Save frame $frame as a pose';
  }

  @override
  String get rigTailX => 'Tail X';

  @override
  String get rigTailY => 'Tail Y';

  @override
  String get rigSectionRotation => 'Pixel rotation';

  @override
  String get rigRotSprite => 'Edge-preserving rotation (RotSprite)';

  @override
  String get rigRotSpriteHint => 'Keeps thin lines and diagonals intact when parts turn. Slower to draw.';

  @override
  String get rigSnapAngle => 'Angle snap';

  @override
  String get rigSnapDefault => 'Default angle snap';

  @override
  String get rigSnapRigDefault => 'Rig default';

  @override
  String get rigSnapOff => 'Off';

  @override
  String rigSnapDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get rigEasingCustom => 'Custom curve';

  @override
  String get rigEditCurve => 'Edit easing curve';

  @override
  String get rigCurveTitle => 'Easing curve';

  @override
  String get rigCurveHint => 'Drag the two handles to shape how the motion accelerates between keys.';

  @override
  String get rigCurveOvershoot => 'Overshoot';

  @override
  String get rigCurveAnticipate => 'Anticipate';

  @override
  String get rigCurveStrongOut => 'Strong ease out';

  @override
  String get rigCurveStrongInOut => 'Strong ease in-out';

  @override
  String get rigExperimental => 'Experimental';

  @override
  String get rigExperimentalHint =>
      'Bone rigging is experimental and may change. Keep a copy of your project before relying on it.';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get whatsNewEmpty => 'Nothing new yet. Check back soon!';

  @override
  String get whatsNewLoadFailed => 'Couldn\'t load the latest news.';

  @override
  String get whatsNewBoneRigTitle => 'Bone rigger';

  @override
  String get whatsNewBoneRigBody =>
      'Rig your pixel art with bones and animate it with poses, clips and easing curves. Open any project\'s animation tools to try it.';

  @override
  String get whatsNewOpenExample => 'Open example';

  @override
  String get continueWhereYouLeftOff => 'Continue where you left off';

  @override
  String get resumeProject => 'Resume';

  @override
  String get noProjectsSubtitle => 'Your pixel art lives here. Start with a blank canvas or a template.';

  @override
  String get createFirstProject => 'Create your first project';

  @override
  String get newBadge => 'NEW';

  @override
  String get rigCoachTitle => 'Rig this sprite';

  @override
  String get rigCoachPreset => 'Pick a skeleton preset';

  @override
  String get rigCoachDraw => 'Draw bones';

  @override
  String get rigCoachBind => 'Bind layers to bones';

  @override
  String get startSomethingNew => 'Start something new';

  @override
  String get pickCanvasSize => 'Pick a canvas size';

  @override
  String get importImageOrProject => 'Import image or project file';

  @override
  String get searchProjectsAndCommunity => 'Search projects and community';

  @override
  String get untitledProject => 'Untitled';

  @override
  String get planOneTime => 'one-time';

  @override
  String get planCurrentChip => 'Current';

  @override
  String get planCurrentPlanLabel => 'Current plan';

  @override
  String get planSelectedLabel => 'Selected';

  @override
  String get planUpgradeToLabel => 'Upgrade to';

  @override
  String get planUpgradeNote => 'upgrade, one-time';

  @override
  String get planProcessing => 'Processing';

  @override
  String get planConfirmingWithStore => 'Confirming with the store. Please keep this screen open.';

  @override
  String get planOwnEverything => 'You own everything';

  @override
  String get planUnlocksWithPro => 'Unlocks with Pro';

  @override
  String get planUnlockedWithYourPlan => 'Unlocked with your plan';

  @override
  String get planStoreUnavailableTitle => 'Store unavailable here.';

  @override
  String get planStoreUnavailableBody =>
      'Purchases happen in the PixelVerse app for Android, iOS or desktop. Your plan syncs automatically.';

  @override
  String get planOpenAppToPurchase => 'Open the app to purchase. Prices shown for reference.';

  @override
  String get planRetry => 'Retry';

  @override
  String get planRestorePurchases => 'Restore purchases';

  @override
  String get gradient => 'Gradient';

  @override
  String get gradientLinear => 'Linear';

  @override
  String get gradientRadial => 'Radial';

  @override
  String get gradientBands => 'Color bands';

  @override
  String get gradientSmooth => 'Smooth';

  @override
  String gradientStepsCount(int count) {
    return '$count steps';
  }

  @override
  String get gradientDitherNone => 'No dither';

  @override
  String gradientDitherBayer(String size) {
    return 'Bayer $size';
  }

  @override
  String get gradientDitherWidth => 'Dither width';

  @override
  String get gradientTargetLayer => 'Whole layer';

  @override
  String get gradientTargetArea => 'Same-color area';

  @override
  String get gradientBlendOver => 'Blend over';

  @override
  String get gradientBlendReplace => 'Replace pixels';

  @override
  String get gradientBlendLockAlpha => 'Keep transparency';

  @override
  String get gradientEndSecondary => 'To secondary color';

  @override
  String get gradientEndTransparent => 'To transparent';

  @override
  String get secondaryColorSwap => 'Secondary color (tap to swap, X)';

  @override
  String get gradientReflected => 'Reflected';

  @override
  String get gradientDiamond => 'Diamond';

  @override
  String get gradientAngle => 'Angle';

  @override
  String get gradientRamp => 'Color ramp';

  @override
  String get gradientRampEdit => 'Edit color ramp';

  @override
  String get gradientRampHint =>
      'Each color becomes one band, so only these colors are used. Tap a color to remove it.';

  @override
  String get gradientRampEmpty => 'No colors yet';

  @override
  String get gradientRampAddCurrent => 'Add current color';

  @override
  String get gradientRampAddSecondary => 'Add secondary color';

  @override
  String get gradientRampFromPalette => 'Use imported palette';

  @override
  String get gradientRampReverse => 'Reverse';

  @override
  String get gradientRampClear => 'Clear';

  @override
  String get whatsNewGradientTitle => 'Gradient tool';

  @override
  String get whatsNewGradientBody =>
      'Pixel-art gradients in five shapes, banded and dithered so only your colors are used, including your own color ramps. Drag, adjust the handles, press Enter. Shortcut: Shift+G.';

  @override
  String trialStartPlan(int days) {
    return 'Try free for $days days';
  }

  @override
  String get trialSignInTitle => 'Sign in to start your free trial';

  @override
  String get trialSignInSubtitle => 'Free trials belong to your account, so each one can only be used once.';

  @override
  String get trialStarted => 'Free trial started';

  @override
  String get trialAlreadyUsed => 'You\'ve already used this free trial';

  @override
  String get trialUnavailable => 'Free trials aren\'t available right now';

  @override
  String get trialRigTitle => 'Try the rig editor free';

  @override
  String get trialRigBody =>
      'Use it on one project of your choice. The Friendly Robot example is always free, and baked animations stay yours after the trial.';

  @override
  String get trialOnThisProject => 'Try free on this project';

  @override
  String get trialPackNote => 'Free on this project only';

  @override
  String get trialSeePlans => 'See plans';

  @override
  String trialBannerDaysLeft(String plan, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '$days day left',
    );
    return '$plan trial · $_temp0';
  }

  @override
  String trialBannerEndsToday(String plan) {
    return '$plan trial ends today';
  }

  @override
  String get homeStudio => 'Studio';

  @override
  String get homeNew => 'New';

  @override
  String get homeDuplicate => 'Duplicate';

  @override
  String homeCopyName(String name) {
    return '$name copy';
  }

  @override
  String get homeContinue => 'Continue';

  @override
  String get homeLibrary => 'Library';

  @override
  String get homeCloudSynced => 'Cloud synced';

  @override
  String get homeOnDevice => 'On this device';

  @override
  String get homeSortName => 'Name';

  @override
  String get homeSortSize => 'Canvas size';

  @override
  String get homeFilterSort => 'Filter and sort';

  @override
  String homeToClaim(int count) {
    return '$count to claim';
  }

  @override
  String get homeTileset => 'Tileset';

  @override
  String get homePresetTileset => 'Procedural tiles';

  @override
  String get homePresetIcons => 'Icons and items';

  @override
  String get homePresetCharacters => 'Characters';

  @override
  String get homePresetDetailed => 'Detailed sprites';

  @override
  String get homePresetScenes => 'Large scenes';

  @override
  String get homeCustomSize => 'Custom size…';

  @override
  String get homeImportFormats => 'Image, .aseprite or .pxv';

  @override
  String get homeFirstTitle => 'Your first sprite starts here';

  @override
  String get homeFirstBody => 'Pick a canvas size to begin, or bring in something you have already drawn.';

  @override
  String get homeStartCanvas => 'Start a canvas';

  @override
  String get homeRigExampleTitle => 'Open the Bone Rig example';

  @override
  String get homeRigExampleBody => 'See a rigged sprite in motion';

  @override
  String get homeQuickCreate => 'Quick create';

  @override
  String get homeDropFiles => 'Drop images, .aseprite or .pxv files';

  @override
  String get homeSearchCommunity => 'Search community';

  @override
  String get homeFeaturedPick => 'Featured pick';

  @override
  String get homeRefresh => 'Refresh';

  @override
  String get homeAllProjects => 'All projects';

  @override
  String get homeChallengesAndQuests => 'Challenges and quests';

  @override
  String get editorBackToProjects => 'Back to projects';

  @override
  String get editorMore => 'More';

  @override
  String get editorUnsavedChanges => 'Unsaved changes';

  @override
  String get editorSaved => 'Saved';

  @override
  String get editorSwitchProject => 'Switch project';

  @override
  String get editorTextureFill => 'Texture fill';

  @override
  String get editorTimeline => 'Timeline';

  @override
  String get editorShapes => 'Shapes';

  @override
  String get editorSwapColors => 'Swap colors';

  @override
  String get editorSymmetry => 'Symmetry';

  @override
  String get editorIntensity => 'Intensity';

  @override
  String get editorOutline => 'Outline';

  @override
  String get editorPenPath => 'Pen path';

  @override
  String get editorLock => 'Lock';

  @override
  String get editorColor => 'Color';

  @override
  String get editorBoneRig => 'Bone rig';

  @override
  String get editorTrialBadge => 'Trial';

  @override
  String get editorProBadge => 'Pro';

  @override
  String get editorFocusMode => 'Focus mode';

  @override
  String get editorExitFocus => 'Exit focus mode';
}
