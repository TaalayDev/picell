// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class StringsZh extends Strings {
  StringsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => '像素工房';

  @override
  String get aboutTitle => '关于像素工房';

  @override
  String get welcome => '欢迎使用像素工房！';

  @override
  String get aboutAppDescription => '像素工房是您创作像素艺术的理想工具。无论您是经验丰富的艺术家还是初学者，我们的应用都能为您提供所需的工具，帮助您将像素创意变为现实。';

  @override
  String version(String version) {
    return '版本 $version';
  }

  @override
  String get features => '直观的像素编辑工具\n自定义调色板\n图层支持复杂作品\n动画时间轴创建GIF\n多种格式导出\n社区分享功能';

  @override
  String get featuresTitle => '主要功能：';

  @override
  String get visitWebsite => '访问我们的网站了解更多：';

  @override
  String get pickAColor => '选择颜色';

  @override
  String get colorPicker => '颜色选择器';

  @override
  String get gotIt => '知道了';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get clear => '清除';

  @override
  String get save => '保存';

  @override
  String get saveAs => '另存为';

  @override
  String get open => '打开';

  @override
  String get export => '导出';

  @override
  String get import => '导入';

  @override
  String get share => '分享';

  @override
  String get close => '关闭';

  @override
  String get projects => '项目';

  @override
  String get lineTool => '直线';

  @override
  String get rectangleTool => '矩形';

  @override
  String get circleTool => '圆形';

  @override
  String get about => '关于';

  @override
  String get invalidFileContent => '文件内容无效';

  @override
  String get anErrorOccurred => '发生错误';

  @override
  String get tryAgain => '重试';

  @override
  String get creatingProject => '正在创建项目...';

  @override
  String get openingProject => '正在打开项目...';

  @override
  String get noProjectsFound => '未找到项目';

  @override
  String get createNewProject => '创建新项目';

  @override
  String get rename => '重命名';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get cancel => '取消';

  @override
  String get deleteProject => '删除项目';

  @override
  String get areYouSureWantToDeleteProject => '确定要删除此项目吗？';

  @override
  String get renameProject => '重命名项目';

  @override
  String get projectName => '项目名称';

  @override
  String timeAgo(String time) {
    return '$time前';
  }

  @override
  String get justNow => '刚刚';

  @override
  String frameCount(int current, int total) {
    return '帧 $current/$total';
  }

  @override
  String get playbackSpeed => '速度：';

  @override
  String duration(int ms) {
    return '时长: ${ms}ms';
  }

  @override
  String get animationPreview => '动画预览';

  @override
  String get colorPalette => '调色板';

  @override
  String get currentColor => '当前颜色';

  @override
  String get add => '添加';

  @override
  String get layers => '图层';

  @override
  String get deleteLayer => '删除图层';

  @override
  String get areYouSureWantToDeleteLayer => '确定要删除此图层吗？';

  @override
  String get newProject => '新建项目';

  @override
  String get template => '模板';

  @override
  String get category => '类别';

  @override
  String get width => '宽度';

  @override
  String get height => '高度';

  @override
  String get create => '创建';

  @override
  String get subscriptions => '订阅';

  @override
  String get fileMenu => '文件';

  @override
  String get profile => '个人资料';

  @override
  String get logout => '登出';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get signInToContinue => '登录以继续';

  @override
  String get signInToSyncProjects => '登录以同步您的项目。';

  @override
  String get signingIn => '登录中...';

  @override
  String get continueWithApple => '使用 Apple 登录';

  @override
  String get signInWithGoogle => '使用 Google 登录';

  @override
  String get skipForNow => '暂时跳过';

  @override
  String get noEmail => '无电子邮件';

  @override
  String get feedback_title => '反馈';

  @override
  String get feedback_thank_you => '感谢您的反馈！';

  @override
  String get feedback_thank_you_message => '您的意见对我们非常重要，将帮助我们改进应用。';

  @override
  String get feedback_return => '返回';

  @override
  String get feedback_help_us => '帮助我们做得更好';

  @override
  String get feedback_intro => '您的意见对项目发展非常重要。请回答几个问题。';

  @override
  String feedback_answered(int count, int total) {
    return '已回答：$count/$total';
  }

  @override
  String get feedback_required => '必填';

  @override
  String get feedback_sending => '发送中...';

  @override
  String get feedback_send => '发送';

  @override
  String get feedback_validation_error => '请回答所有必填问题';

  @override
  String get feedback_very_poor => '非常差';

  @override
  String get feedback_excellent => '优秀';

  @override
  String get feedback_yes => '是';

  @override
  String get feedback_no => '否';

  @override
  String get feedback_text_placeholder => '输入您的答案...';

  @override
  String get feedback_q_satisfaction => '您对应用的满意度如何？';

  @override
  String get feedback_q_missing_features => '您觉得缺少哪些功能？';

  @override
  String get feedback_q_missing_features_placeholder => '描述您希望看到的功能...';

  @override
  String get feedback_q_bug_reports => '您是否遇到过任何错误或崩溃？';

  @override
  String get feedback_q_bug_reports_placeholder => '描述您遇到的问题...';

  @override
  String get feedback_q_price_satisfaction => '您对目前的应用价格满意吗？';

  @override
  String get feedback_q_price_feedback => '如果不满意，您认为合理的价格是多少？';

  @override
  String get feedback_q_price_free => '免费';

  @override
  String get feedback_q_price_up_to_5 => '最多\$5';

  @override
  String get feedback_q_price_5_to_10 => '\$5 - \$10';

  @override
  String get feedback_q_price_10_to_20 => '\$10 - \$20';

  @override
  String get feedback_q_price_more_20 => '超过\$20';

  @override
  String get feedback_q_usage_frequency => '您多久使用一次应用？';

  @override
  String get feedback_q_usage_daily => '每天';

  @override
  String get feedback_q_usage_several_week => '每周几次';

  @override
  String get feedback_q_usage_once_week => '每周一次';

  @override
  String get feedback_q_usage_several_month => '每月几次';

  @override
  String get feedback_q_usage_rarely => '很少';

  @override
  String get feedback_q_main_use_case => '您主要用应用做什么？';

  @override
  String get feedback_q_use_pixel_art => '创作像素艺术';

  @override
  String get feedback_q_use_game_design => '游戏设计';

  @override
  String get feedback_q_use_animation => '动画';

  @override
  String get feedback_q_use_hobby => '爱好/娱乐';

  @override
  String get feedback_q_use_professional => '专业工作';

  @override
  String get feedback_q_use_learning => '学习';

  @override
  String get feedback_q_additional_feedback => '其他评论和建议';

  @override
  String get feedback_q_additional_feedback_placeholder => '分享您对应用的看法...';

  @override
  String get feedback_q_recommend => '您会向朋友推荐这个应用吗？';

  @override
  String get firstFrame => '第一帧';

  @override
  String get previousFrame => '上一帧';

  @override
  String get pause => '暂停';

  @override
  String get play => '播放';

  @override
  String get nextFrame => '下一帧';

  @override
  String get lastFrame => '最后一帧';

  @override
  String get feedback_dialog_title => '我们期待您的反馈！';

  @override
  String get feedback_dialog_description => '您的意见很重要！分享您的想法，帮助我们把应用做得更好。';

  @override
  String get feedback_dialog_benefit_1 => '分享新功能创意';

  @override
  String get feedback_dialog_benefit_2 => '反馈错误和问题';

  @override
  String get feedback_dialog_benefit_3 => '帮助塑造应用未来';

  @override
  String get feedback_dialog_leave_feedback => '提交反馈';

  @override
  String get feedback_dialog_maybe_later => '稍后再说';

  @override
  String get feedback_dialog_dont_ask => '不再询问';

  @override
  String get paletteBasic => '基本';

  @override
  String get paletteShades => '阴影';

  @override
  String get paletteComplementary => '互补色';

  @override
  String get paletteAnalogous => '邻近色';

  @override
  String get paletteTriadic => '三角色';

  @override
  String get paletteMonochromatic => '单色';

  @override
  String get paletteCustom => '自定义';

  @override
  String get paletteImported => '已导入';

  @override
  String get paletteImportedCount => '种颜色';

  @override
  String get addToCustomPalette => '添加到自定义色板';

  @override
  String get noCustomColors => '尚未添加自定义颜色。\n使用上方的 + 按钮添加颜色。';

  @override
  String get effects => '特效';

  @override
  String get effectWorkspaceFilters => '滤镜';

  @override
  String get effectWorkspaceTextures => '纹理';

  @override
  String get effectWorkspaceGenerators => '生成器';

  @override
  String get effectWorkspaceAnimation => '动画';

  @override
  String get animationTransformers => '变换';

  @override
  String get animationSpecialEffects => '特效';

  @override
  String get effectWorkspaceLighting => '光照';

  @override
  String get effectWorkspaceDistortions => '扭曲';

  @override
  String get effectIconGeneratorTitle => '效果图标生成器';

  @override
  String get effectIconGeneratorSubtitle => '普通效果使用笑脸输入，生成器使用空图层。静态资源导出为 JPG，动画资源导出为 GIF。';

  @override
  String get effectIconExportVisible => '导出可见项';

  @override
  String get effectIconExporting => '正在导出效果图标';

  @override
  String get effectIconSmileySource => '输入：笑脸';

  @override
  String get effectIconEmptySource => '输入：空图层';

  @override
  String get effectIconExportComplete => '效果图标导出完成';

  @override
  String get effectIconExportFailed => '效果图标导出失败';

  @override
  String get effectIconOutputSize => '输出尺寸';

  @override
  String get effectRequiresPixels => '此效果需要图层中有可见像素或生成器。';

  @override
  String get effectRequiresEmptyLayer => '生成器只能添加到空图层。';

  @override
  String get effectGeneratorAlreadyAdded => '此图层已有生成器。';

  @override
  String get convertToPixels => '转换为像素';

  @override
  String get convertProceduralLayerTitle => '转换程序化图层？';

  @override
  String get convertProceduralLayerMessage => '这会将生成器及其后的所有效果烘焙为可编辑像素。此操作可以撤销。';

  @override
  String get proceduralLayerDrawingBlocked => '绘制前请先将此程序化图层转换为像素。';

  @override
  String get proceduralLayerConverted => '程序化图层现已转换为可编辑像素。';

  @override
  String get editorSettings => '编辑器设置';

  @override
  String get resetToDefaults => '重置为默认值';

  @override
  String get revertChanges => 'Revert changes';

  @override
  String get effectResultLabel => 'Result';

  @override
  String get input => '输入';

  @override
  String get display => '显示';

  @override
  String get showGrid => '显示网格';

  @override
  String get showGridSubtitle => '在画布上显示网格线';

  @override
  String get pixelGridOverlay => '像素网格叠加';

  @override
  String get pixelGridSubtitle => '放大时显示像素边界';

  @override
  String get gridOpacity => '网格不透明度';

  @override
  String get selectionTransforms => '选区变换';

  @override
  String get transformInterpolation => '插值';

  @override
  String get transformInterpolationSubtitle => '用于选区缩放和旋转';

  @override
  String get nearestNeighbor => '最近邻';

  @override
  String get bilinear => '双线性';

  @override
  String get zoomNavigation => '缩放和导航';

  @override
  String get zoomSensitivity => '缩放灵敏度';

  @override
  String get zoomSensitivitySubtitle => '捏合缩放的响应速度';

  @override
  String get minZoom => '最小缩放';

  @override
  String get maxZoom => '最大缩放';

  @override
  String get gestures => '手势';

  @override
  String get twoFingerUndo => '双指点击撤销';

  @override
  String get twoFingerUndoSubtitle => '双指快速点击以撤销';

  @override
  String get done => '完成';

  @override
  String get stylusMode => '手写笔模式';

  @override
  String get stylusModeSubtitleOn => '仅使用手写笔绘图 • 触控用于导航';

  @override
  String get stylusModeSubtitleOff => '同时使用触控和手写笔绘图';

  @override
  String get importImage => '导入图像';

  @override
  String get selectImportOption => '选择您想要导入图像的方式：';

  @override
  String get convertToPixelArt => '转换为像素艺术';

  @override
  String get convertToPixelArtDescription => '导入并在新图层上自动将图像转换为像素艺术风格。';

  @override
  String get importAsBackground => '作为背景导入';

  @override
  String get importAsBackgroundDescription => '原样导入图像并将其用作参考背景图层。';

  @override
  String get conversionSettings => '转换设置';

  @override
  String get paletteColors => '调色板颜色';

  @override
  String get fullColor => '全彩';

  @override
  String get dithering => '抖动';

  @override
  String get noDithering => '无';

  @override
  String get alphaThreshold => '透明度阈值';

  @override
  String get chooseImage => '选择图像';

  @override
  String get tinyIcon => '小图标';

  @override
  String get smallSprite => '小精灵';

  @override
  String get mediumCharacter => '中型角色';

  @override
  String get largeScene => '大型场景';

  @override
  String get projectNameRequired => '请输入项目名称';

  @override
  String get templateRequired => '请选择一个模板';

  @override
  String planLimitError(int limit) {
    return '您的计划仅限于 $limit 像素';
  }

  @override
  String get widthRequired => '请输入宽度';

  @override
  String get heightRequired => '请输入高度';

  @override
  String widthRangeError(int max) {
    return '宽度：1-$max';
  }

  @override
  String heightRangeError(int max) {
    return '高度：1-$max';
  }

  @override
  String get saveImage => '保存图像';

  @override
  String get png => 'PNG';

  @override
  String get animatedGif => '动态 GIF';

  @override
  String get proPlanRequired => '需要 Pro 计划';

  @override
  String get spriteSheet => '精灵表';

  @override
  String get transparentBackground => '透明背景';

  @override
  String get transparent => '透明';

  @override
  String get spriteSheetOptions => '精灵表选项';

  @override
  String get columnsLabel => '列数';

  @override
  String get spacingPx => '间距 (px)';

  @override
  String get exportSize => '导出尺寸';

  @override
  String scaleWithValues(String scale) {
    return '缩放: ${scale}x';
  }

  @override
  String get format => '格式';

  @override
  String get options => '选项';

  @override
  String editEffect(String name) {
    return '编辑效果 $name';
  }

  @override
  String get applyChanges => '应用更改';

  @override
  String get preview => '预览';

  @override
  String get quickPresets => '快速预设';

  @override
  String get parameters => '参数';

  @override
  String get previewNotAvailable => '预览不可用';

  @override
  String get tapToChange => '点击更改';

  @override
  String get enable => '启用';

  @override
  String get uiFieldTap => '点击';

  @override
  String get uiFieldEnabled => '已启用';

  @override
  String get uiFieldDisabled => '已禁用';

  @override
  String get presetDarker => '更暗';

  @override
  String get presetNormal => '正常';

  @override
  String get presetBrighter => '更亮';

  @override
  String get presetVeryBright => '非常亮';

  @override
  String get presetLow => '低';

  @override
  String get presetHigh => '高';

  @override
  String get presetVeryHigh => '非常高';

  @override
  String get presetSubtle => '细微';

  @override
  String get presetSoft => '柔和';

  @override
  String get presetMedium => '中等';

  @override
  String get presetStrong => '强烈';

  @override
  String get effectBrightness => '亮度';

  @override
  String get effectContrast => '对比度';

  @override
  String get effectBlur => '模糊';

  @override
  String get effectVignette => '渐晕';

  @override
  String get effectInvert => '反相';

  @override
  String get effectGrayscale => '灰度';

  @override
  String get effectSepia => '怀旧';

  @override
  String get effectThreshold => '阈值';

  @override
  String get effectPixelate => '像素化';

  @override
  String get effectSharpen => '锐化';

  @override
  String get effectNoise => '噪点';

  @override
  String get effectGlow => '发光';

  @override
  String get effectGlitch => '故障';

  @override
  String get effectSparkle => '闪烁';

  @override
  String get effectFire => '火焰';

  @override
  String get effectRain => '下雨';

  @override
  String get selectEffect => '选择效果';

  @override
  String get searchEffects => '搜索效果...';

  @override
  String get categoryAll => '全部';

  @override
  String get categoryColorTone => '颜色和色调';

  @override
  String get categoryBlurSharpen => '模糊和锐化';

  @override
  String get categoryArtistic => '艺术';

  @override
  String get categoryAnimation => '动画';

  @override
  String get categoryNature => '自然';

  @override
  String get categoryParticles => '粒子';

  @override
  String get categoryDistortion => '失真';

  @override
  String get categoryTextures => '纹理';

  @override
  String get categorySpecialFx => '特殊效果';

  @override
  String get noEffectsMatch => '没有符合搜索条件的效果';

  @override
  String get premiumEffect => '高级效果';

  @override
  String get proVersionStatus => '此效果在Pro版本中可用。';

  @override
  String get proFeaturesInclude => 'Pro 功能包括：';

  @override
  String get featureAdvancedEffects => '高级效果和工具';

  @override
  String get featureUnlimitedProjects => '无限项目';

  @override
  String get featureCloudBackup => '云备份';

  @override
  String get featurePrioritySupport => '优先支持';

  @override
  String get maybeLater => '稍后再说';

  @override
  String get upgradeToPro => '升级到 Pro';

  @override
  String get effectsPanelRemoveEffectTitle => '移除效果';

  @override
  String effectsPanelRemoveEffectMessage(String effectName) {
    return '确定要移除$effectName效果吗？';
  }

  @override
  String get effectsPanelClearAllEffectsTitle => '清除所有效果';

  @override
  String get effectsPanelClearAllEffectsMessage => '确定要从该图层移除所有效果吗？';

  @override
  String get effectsPanelClearAll => '全部清除';

  @override
  String effectsPanelAppliedToLayerMessage(String effectName) {
    return '效果$effectName已应用到图层';
  }

  @override
  String get effectsPanelActionApply => '应用';

  @override
  String get effectsPanelActionRemove => '移除';

  @override
  String get effectsPanelActionMore => '更多';

  @override
  String get effectsPanelMoreActionsTitle => '更多操作';

  @override
  String get effectsPanelApplyAll => '全部应用';

  @override
  String get ellipseSelection => '椭圆选区';

  @override
  String get ellipseSelectionTooltip => '选择椭圆区域';

  @override
  String get autoSelectLayer => '自动选择';

  @override
  String get autoSelectLayerTooltip => '选择当前图层中所有非空像素';

  @override
  String get selectionAnchor => '选区锚点';

  @override
  String get feedback => '反馈';

  @override
  String get createNewProjectTooltip => '创建新项目';

  @override
  String failedToProcessFile(String fileName) {
    return '无法处理 $fileName';
  }

  @override
  String importingFile(String fileName) {
    return '正在导入 $fileName...';
  }

  @override
  String importedProjectSuccessfully(String projectName) {
    return '已成功导入“$projectName”';
  }

  @override
  String failedToImport(String error) {
    return '导入失败：$error';
  }

  @override
  String unsupportedFileType(String fileName) {
    return '不支持的文件类型：$fileName';
  }

  @override
  String get pleaseSignInToUploadProjects => '请登录以上传项目';

  @override
  String get pleaseSignInToUpdateProjects => '请登录以更新项目';

  @override
  String get projectNotSyncedToCloud => '项目尚未同步到云端';

  @override
  String get pleaseSignInToRemoveCloudProjects => '请登录以移除云端项目';

  @override
  String get removingFromCloud => '正在从云端移除...';

  @override
  String get projectRemovedFromCloudSuccessfully => '项目已成功从云端移除';

  @override
  String failedToRemoveFromCloud(String error) {
    return '从云端移除失败：$error';
  }

  @override
  String get search => '搜索...';

  @override
  String get myProjects => '我的项目';

  @override
  String get noProjectsYet => '还没有项目';

  @override
  String get createOne => '创建一个';

  @override
  String get searchProjects => '搜索项目...';

  @override
  String get discoverAmazingPixelArt => '发现精彩像素艺术';

  @override
  String get sortBy => '排序方式';

  @override
  String get mostRecent => '最新';

  @override
  String get mostPopular => '最受欢迎';

  @override
  String get mostViewed => '浏览最多';

  @override
  String get mostLiked => '点赞最多';

  @override
  String get titleAZ => '标题 A-Z';

  @override
  String get all => '全部';

  @override
  String get featuredProjects => '精选项目';

  @override
  String get errorLoadingProjects => '加载项目出错';

  @override
  String get deletingProject => '正在删除项目...';

  @override
  String get projectDeletedSuccessfully => '项目已删除';

  @override
  String get failedToDeleteProject => '删除项目失败';

  @override
  String failedToDeleteProjectWithError(String error) {
    return '删除项目失败：$error';
  }

  @override
  String get unlike => '取消点赞';

  @override
  String get like => '点赞';

  @override
  String get editProject => '编辑项目';

  @override
  String get public => '公开';

  @override
  String get private => '私密';

  @override
  String get analytics => '分析';

  @override
  String get stats => '统计';

  @override
  String likeCountLabel(String count) {
    return '$count 个赞';
  }

  @override
  String commentCountLabel(String count) {
    return '$count 条评论';
  }

  @override
  String get download => '下载';

  @override
  String get openProject => '打开项目';

  @override
  String get downloadProject => '下载项目';

  @override
  String get localProjectNotFound => '未找到本地项目';

  @override
  String get comments => '评论';

  @override
  String get addComment => '添加评论';

  @override
  String get noCommentsYet => '还没有评论';

  @override
  String get beFirstToComment => '来发表第一条评论吧！';

  @override
  String get failedToLoadComments => '加载评论失败';

  @override
  String get edited => '已编辑';

  @override
  String get makeProjectPublic => '设为公开项目';

  @override
  String get makeProjectPrivate => '设为私密项目';

  @override
  String get makeProjectPublicMessage => '你的项目将对社区所有人可见。其他人可以查看、点赞和评论。';

  @override
  String get makeProjectPrivateMessage => '你的项目将从公开社区隐藏。只有你可以看到它。';

  @override
  String get projectWillBePublic => '项目将公开可见';

  @override
  String get projectWillBePrivate => '项目将设为私密';

  @override
  String get projectIsNowPublic => '项目现在是公开的';

  @override
  String get projectIsNowPrivate => '项目现在是私密的';

  @override
  String failedToUpdateVisibility(String error) {
    return '更新可见性失败：$error';
  }

  @override
  String get makePublic => '设为公开';

  @override
  String get makePrivate => '设为私密';

  @override
  String get deleteProjectCannotBeUndone => '确定要删除此项目吗？此操作无法撤销。';

  @override
  String get thisWillPermanentlyDelete => '这将永久删除：';

  @override
  String get deleteProjectConsequences => '• 项目数据和作品\n• 所有评论和点赞\n• 下载统计';

  @override
  String typeProjectTitleToConfirmDeletion(String title) {
    return '输入“$title”以确认删除：';
  }

  @override
  String get enterProjectTitle => '输入项目标题...';

  @override
  String get deleteForever => '永久删除';

  @override
  String get openingProjectEditor => '正在打开项目编辑器...';

  @override
  String get projectLinkCopied => '项目链接已复制！';

  @override
  String get addedToFavorites => '已加入收藏！';

  @override
  String nowFollowingUser(String username) {
    return '已关注 $username！';
  }

  @override
  String get reportProject => '举报项目';

  @override
  String get reportProjectMessage => '确定要举报此项目吗？请只举报违反社区准则的内容。';

  @override
  String get reportThanks => '感谢你的举报。我们会尽快审核。';

  @override
  String get report => '举报';

  @override
  String get premiumRequiredToDownloadProjects => '下载项目需要 Premium 订阅';

  @override
  String get upgrade => '升级';

  @override
  String get downloadProjectRewardSubtitle => '要下载此项目，你可以：';

  @override
  String get thankYouWatchingDownloadStarting => '感谢观看！下载即将开始...';

  @override
  String get pleaseSignInToAddComments => '请登录以添加评论';

  @override
  String get writeYourComment => '写下你的评论...';

  @override
  String get commentAddedSuccessfully => '评论已添加！';

  @override
  String failedToAddComment(String error) {
    return '添加评论失败：$error';
  }

  @override
  String get post => '发布';

  @override
  String get chooseTheme => '选择主题';

  @override
  String get importFile => '导入文件';

  @override
  String get theme => '主题';

  @override
  String get getPro => '获取 Pro';

  @override
  String get supportOnKofi => '在 Ko-fi 支持';

  @override
  String get copyLink => '复制链接';

  @override
  String get size => '尺寸';

  @override
  String get views => '浏览';

  @override
  String get downloads => '下载';

  @override
  String get published => '已发布！';

  @override
  String get forkedFrom => '派生自 ';

  @override
  String byUser(String username) {
    return ' 作者 $username';
  }

  @override
  String get projectAnalytics => '项目分析';

  @override
  String get totalViews => '总浏览量';

  @override
  String get totalLikes => '总点赞数';

  @override
  String get detailedAnalytics => '详细分析';

  @override
  String get advancedAnalyticsSoon => '高级分析功能即将推出。';

  @override
  String get details => '详情';

  @override
  String get title => '标题';

  @override
  String get projectTitleHint => '给你的项目起个名字';

  @override
  String get description => '描述';

  @override
  String get projectDescriptionHint => '向社区介绍这个项目（可选）';

  @override
  String get visibility => '可见性';

  @override
  String get tags => '标签';

  @override
  String get searchTags => '搜索标签…';

  @override
  String get failedToLoadTags => '加载标签失败';

  @override
  String get pleaseEnterTitle => '请输入标题';

  @override
  String get removeFromCloudQuestion => '从云端移除？';

  @override
  String get removeFromCommunityMessage => '这会将项目从社区移除。你的本地副本会保留。';

  @override
  String get remove => '移除';

  @override
  String get updateProject => '更新项目';

  @override
  String get publishToCommunity => '发布到社区';

  @override
  String get synced => '已同步';

  @override
  String get visibleToEveryone => '所有人可见';

  @override
  String get onlyVisibleToYou => '仅你可见';

  @override
  String get maximumTagsAllowed => '最多允许 5 个标签';

  @override
  String frameCountSimple(int count) {
    return '$count 帧';
  }

  @override
  String layerCountSimple(int count) {
    return '$count 图层';
  }

  @override
  String get cloudManagement => '云端管理';

  @override
  String cloudId(String id) {
    return 'Cloud ID: $id';
  }

  @override
  String get preparingUpdate => '正在准备更新…';

  @override
  String get preparingProject => '正在准备项目…';

  @override
  String get generatingThumbnail => '正在生成缩略图…';

  @override
  String get updatingOnCloud => '正在更新云端…';

  @override
  String get uploadingToCloud => '正在上传到云端…';

  @override
  String get finalizing => '正在完成…';

  @override
  String get updated => '已更新！';

  @override
  String get updating => '正在更新…';

  @override
  String get publishing => '正在发布…';

  @override
  String get update => '更新';

  @override
  String get publish => '发布';

  @override
  String get downloadingProject => '正在下载项目';

  @override
  String get downloadingProjectData => '正在下载项目数据...';

  @override
  String get downloadComplete => '下载完成！';

  @override
  String get projectSavedLocal => '项目已保存到本地项目';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get resyncWithCloud => '重新同步云端';

  @override
  String get syncToCloud => '同步到云端';

  @override
  String get removeFromCloud => '从云端移除';

  @override
  String get removeFromCloudMessage => '这会将项目从云端移除并变为仅本地项目。本地副本不会更改。确定吗？';

  @override
  String get syncedCloudDeleteWarning => '此项目已同步到云端。仅删除本地副本不会影响云端版本。';

  @override
  String get openLocalProject => '打开本地项目';

  @override
  String get premiumRequired => '需要 Premium';

  @override
  String byUserInline(String username) {
    return '作者 $username';
  }

  @override
  String get createTemplate => '创建模板';

  @override
  String layerNameLabel(String name) {
    return '名称：$name';
  }

  @override
  String layerSizeLabel(int width, int height) {
    return '尺寸：$width×$height';
  }

  @override
  String nonTransparentPixels(int count) {
    return '像素：$count 个非透明';
  }

  @override
  String get templateName => '模板名称';

  @override
  String get descriptionOptional => '描述（可选）';

  @override
  String get saveOptions => '保存选项';

  @override
  String get saveLocally => '保存到本地';

  @override
  String get storeOnDeviceOnly => '仅存储在此设备';

  @override
  String get uploadToCloud => '上传到云端';

  @override
  String get shareWithCommunity => '与社区分享';

  @override
  String get privateCloudStorage => '私密云端存储';

  @override
  String get otherUsersCanDiscoverTemplate => '其他用户可以发现并使用此模板';

  @override
  String get onlyYouCanAccessTemplate => '只有你可以访问此模板';

  @override
  String get saveLocallyAndUpload => '保存到本地并上传';

  @override
  String get bestOfBothWorlds => '两全其美';

  @override
  String get signInToUploadTemplates => '登录以上传模板';

  @override
  String get shareTemplatesWithCommunity => '与社区分享你的模板';

  @override
  String get failedToConvertLayerToTemplate => '无法将图层转换为模板';

  @override
  String get failedToSaveTemplateLocally => '本地保存模板失败';

  @override
  String get failedToUploadTemplateToServer => '上传模板到服务器失败';

  @override
  String errorCreatingTemplate(String error) {
    return '创建模板出错：$error';
  }

  @override
  String get templateSavedLocally => '模板已保存到本地！';

  @override
  String get templateUploadedSuccessfully => '模板上传成功！';

  @override
  String get templateSavedAndUploaded => '模板已保存到本地并上传！';

  @override
  String get templateSavedUploadFailed => '模板已保存到本地（上传失败）';

  @override
  String get templateUploadedLocalSaveFailed => '模板已上传（本地保存失败）';

  @override
  String get templateCreationFailed => '模板创建失败';

  @override
  String get templateGallery => '模板库';

  @override
  String get allTemplates => '全部模板';

  @override
  String get local => '本地';

  @override
  String get community => '社区';

  @override
  String get failedTemplateDetailsCached => '加载模板详情失败。正在使用缓存数据。';

  @override
  String errorLoadingTemplate(String error) {
    return '加载模板出错：$error';
  }

  @override
  String get loadingTemplate => '正在加载模板...';

  @override
  String get deleteTemplate => '删除模板';

  @override
  String deleteTemplateQuestion(String name) {
    return '确定要删除“$name”吗？';
  }

  @override
  String get deleteLocalTemplateWarning => '此模板将从本地存储中永久移除。';

  @override
  String get deleteCloudTemplateWarning => '此模板将从云端移除且无法恢复。';

  @override
  String templateDeletedSuccessfully(String name) {
    return '模板“$name”已删除';
  }

  @override
  String failedToDeleteTemplate(String name) {
    return '删除模板“$name”失败';
  }

  @override
  String get searchTemplates => '搜索模板...';

  @override
  String get loadingTemplates => '正在加载模板...';

  @override
  String get premiumTemplate => 'Premium 模板';

  @override
  String get templateAvailableInPro => '此模板在 Pro 版本中可用。';

  @override
  String get premiumTemplatesFeature => '• Premium 模板';

  @override
  String get advancedEffectsToolsFeature => '• 高级效果和工具';

  @override
  String get unlimitedProjectsFeature => '• 无限项目';

  @override
  String get cloudBackupFeature => '• 云端备份';

  @override
  String get prioritySupportFeature => '• 优先支持';

  @override
  String get noLocalTemplates => '未找到本地模板。\n从图层创建你的第一个模板吧！';

  @override
  String get noCommunityTemplates => '未找到社区模板。\n请尝试调整搜索或筛选条件。';

  @override
  String get noUploadedTemplates => '你还没有上传任何模板。\n与社区分享你的创作吧！';

  @override
  String get noTemplatesFoundAdjust => '未找到模板。\n请尝试调整搜索或筛选条件。';

  @override
  String showingTemplates(int displayed, String total) {
    String _temp0 = intl.Intl.selectLogic(
      total,
      {
        'none': '',
        'other': ' / $total',
      },
    );
    return '显示 $displayed$_temp0 个模板';
  }

  @override
  String get clickTemplateToApply => '点击模板以应用';

  @override
  String get pro => 'PRO';

  @override
  String get pleaseEnterTemplateName => '请输入模板名称';

  @override
  String get signInToUploadTemplatesTitle => '登录以上传模板';

  @override
  String get signInToUploadTemplatesSubtitle => '创建账号，与社区分享你的模板。';

  @override
  String get myTemplates => '我的模板';

  @override
  String get cloud => '云端';

  @override
  String get tapToUnlock => '点击解锁';

  @override
  String get layerTemplateDefaultName => '图层模板';

  @override
  String get undoHistoryTitle => '历史记录';

  @override
  String undoHistoryStepCount(int total) {
    return '（$total步）';
  }

  @override
  String get undoHistoryRevertAll => '全部还原';

  @override
  String get undoHistoryCurrentState => '当前状态';

  @override
  String undoHistoryFrameLayer(int frame, int layer) {
    return '帧 $frame，图层 $layer';
  }

  @override
  String get keyboardShortcuts => '键盘快捷键';

  @override
  String get copySelection => '复制选区';

  @override
  String get cutSelection => '剪切选区';

  @override
  String get paste => '粘贴';

  @override
  String get duplicateLayer => '复制图层';

  @override
  String get selection => '选择';

  @override
  String get selectAll => '全选';

  @override
  String get deselect => '取消选择';

  @override
  String get closePenPath => '闭合钢笔路径';

  @override
  String get tools => '工具';

  @override
  String get pencil => '铅笔';

  @override
  String get eraser => '橡皮擦';

  @override
  String get eyedropper => '吸管';

  @override
  String get fill => '填充';

  @override
  String get selectMarquee => '选择 / 选框';

  @override
  String get moveDrag => '移动 / 拖拽';

  @override
  String get pen => '钢笔';

  @override
  String get sprayPaint => '喷漆';

  @override
  String get panHold => '平移（按住）';

  @override
  String get eyedropperHold => '吸管（按住）';

  @override
  String get brush => '画笔';

  @override
  String get increaseSize => '增大尺寸';

  @override
  String get decreaseSize => '减小尺寸';

  @override
  String get colors => '颜色';

  @override
  String get swapColors => '交换颜色';

  @override
  String get defaultColors => '默认颜色';

  @override
  String get view => '视图';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '缩小';

  @override
  String get zoomToFit => '适应窗口';

  @override
  String get zoomOneToOne => '1:1 缩放';

  @override
  String get toggleUi => '切换界面';

  @override
  String get selectLayerOneToNine => '选择图层 1-9';

  @override
  String get newLayer => '新建图层';

  @override
  String get deleteAccountCannotBeUndone => '此操作无法撤销';

  @override
  String get deleteAccountPermanentDataWarning => '删除账号会永久移除你的所有数据。';

  @override
  String get deleteAccountItemsIntro => '以下内容将被永久删除：';

  @override
  String get deleteAccountPreferencesTitle => '应用偏好设置';

  @override
  String get deleteAccountPreferencesSubtitle => '设置和自定义内容';

  @override
  String get deleteAccountInfoTitle => '账号信息';

  @override
  String get deleteAccountInfoSubtitle => '个人资料和认证数据';

  @override
  String get deleteAccountTypeConfirm => '输入“DELETE”以确认：';

  @override
  String get deleteAccountTypeHint => '在此输入 DELETE...';

  @override
  String get deleteAccountIrreversibleImmediate => '此操作不可逆，并会立即生效。';

  @override
  String get deleteAccountQuickConfirm => '确定要永久删除你的账号吗？';

  @override
  String get deleteAccountQuickWarningList => '• 你的所有项目都会丢失\n• 云备份将被删除\n• 此操作无法撤销';

  @override
  String failedToDeleteAccount(String error) {
    return '删除账号失败：$error';
  }

  @override
  String get proAccessActive => 'Pro 权限已激活';

  @override
  String proAccessRemaining(String time) {
    return '你的 Pro 权限还剩 $time。';
  }

  @override
  String get buyPro => '购买 Pro';

  @override
  String get rewardUpgradeBullets => '• 无限使用所有功能\n• 一次性购买\n• 无广告\n• 优先支持';

  @override
  String get tryProOneHour => '试用 Pro 1 小时';

  @override
  String get rewardAdReadyBullets => '• 观看一段短视频广告\n• 获得 1 小时 Pro 权限';

  @override
  String get rewardAdLoadingBullets => '• 视频广告正在加载...\n• 请稍后再试';

  @override
  String get watchAd => '观看广告';

  @override
  String get loadingEllipsis => '加载中...';

  @override
  String get loadingVideoAd => '正在加载视频广告...';

  @override
  String get proAccessGrantedOneHour => '🎉 已获得 1 小时 Pro 权限！';

  @override
  String get videoAdNotCompleted => '视频广告未看完，请重试。';

  @override
  String failedToLoadVideoAd(String error) {
    return '视频广告加载失败：$error';
  }

  @override
  String get rewardTimeZeroMinutes => '0 分钟';

  @override
  String rewardTimeMinutesSeconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String rewardTimeSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get selectionOptions => '选择选项';

  @override
  String get clearSelection => '清除选择';

  @override
  String get invertSelection => '反选';

  @override
  String get growSelectionOnePixel => '扩大（+1px）';

  @override
  String get shrinkSelectionOnePixel => '缩小（-1px）';

  @override
  String get rotate90 => '旋转 90°';

  @override
  String get rotate180 => '旋转 180°';

  @override
  String get flipHorizontal => '水平翻转';

  @override
  String get flipVertical => '垂直翻转';

  @override
  String get cutToNewLayer => '剪切到新图层';

  @override
  String get copyToNewLayer => '复制到新图层';

  @override
  String get cut => '剪切';

  @override
  String get copy => '复制';

  @override
  String get clearArea => '清除区域';

  @override
  String get replaceSelection => '替换选择';

  @override
  String get addToSelectionShift => '添加到选择（Shift）';

  @override
  String get subtractFromSelectionAlt => '从选择中减去（Alt）';

  @override
  String get textureBrush => '纹理画笔';

  @override
  String get triangle => '三角形';

  @override
  String get diamond => '菱形';

  @override
  String get hexagon => '六边形';

  @override
  String get heart => '心形';

  @override
  String get arrow => '箭头';

  @override
  String get lightning => '闪电';

  @override
  String get cross => '十字';

  @override
  String get spiral => '螺旋';

  @override
  String get cloudShape => '云朵';

  @override
  String get rectangleSelect => '矩形选择';

  @override
  String get lasso => '套索';

  @override
  String get magicWand => '魔棒';

  @override
  String get effectsPanelAllAppliedMessage => '所有效果已应用到图层，并从效果列表中移除';

  @override
  String effectsForLayer(String layerName) {
    return '$layerName 的效果';
  }

  @override
  String get effectsPanelAddEffect => '添加效果';

  @override
  String get appliedEffects => '已应用效果';

  @override
  String effectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个效果',
      one: '1 个效果',
      zero: '0 个效果',
    );
    return '$_temp0';
  }

  @override
  String get effectsPreview => '效果预览';

  @override
  String get effectPreview => '效果预览';

  @override
  String get noEffectsApplied => '未应用效果';

  @override
  String get saveChanges => '保存更改';

  @override
  String get finalResult => '最终结果';

  @override
  String get original => '原始';

  @override
  String get withEffect => '带效果';

  @override
  String get withEffects => '带效果';

  @override
  String effectsAppliedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已应用 $count 个效果',
      one: '已应用 1 个效果',
      zero: '已应用 0 个效果',
    );
    return '$_temp0';
  }

  @override
  String get effectsAppliedInOrder => '效果按顺序应用';

  @override
  String get effectsReorderHint => '效果会从上到下应用。拖动可重新排序。';

  @override
  String get addYourFirstEffect => '添加第一个效果';

  @override
  String get layerEffects => '图层效果';

  @override
  String get effectWatercolor => '水彩';

  @override
  String get effectHalftone => '半色调';

  @override
  String get effectOilPaint => '油画';

  @override
  String get effectEmboss => '浮雕';

  @override
  String get ok => 'OK';

  @override
  String get staticEffect => '静态效果';

  @override
  String effectNotAnimatedMessage(String effectName) {
    return '$effectName 效果不是动画效果。动画帧生成仅适用于支持动画的效果。';
  }

  @override
  String get generateAnimation => '生成动画';

  @override
  String generateAnimationForEffect(String effectName) {
    return '为 $effectName 效果生成动画帧？';
  }

  @override
  String get animationDetails => '动画详情';

  @override
  String animationDetailEffect(String effectName) {
    return '• 效果：$effectName';
  }

  @override
  String animationDetailEstimatedFrames(int count) {
    return '• 预计帧数：~$count';
  }

  @override
  String animationDetailProcessingTime(int seconds) {
    return '• 处理时间：约 $seconds 秒';
  }

  @override
  String get generateAnimationTimelineNote => '这会创建多个动画帧，你可以将它们添加到时间线。';

  @override
  String get generateAnimationFrames => '生成动画帧';

  @override
  String effectNameLabel(String effectName) {
    return '$effectName 效果';
  }

  @override
  String framesGeneratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已生成 $count 帧',
      one: '已生成 1 帧',
      zero: '已生成 0 帧',
    );
    return '$_temp0';
  }

  @override
  String get generateFrames => '生成帧';

  @override
  String get stop => '停止';

  @override
  String get frameLabel => '帧：';

  @override
  String get generatingFrames => '正在生成帧...';

  @override
  String get noFramesGenerated => '未生成帧';

  @override
  String get animationSettings => '动画设置';

  @override
  String get durationSeconds => '时长（秒）';

  @override
  String get fps => 'FPS';

  @override
  String get totalFrames => '总帧数：';

  @override
  String get pingPongAnimation => '往返动画';

  @override
  String get playForwardThenBackward => '先正向播放再反向播放';

  @override
  String get frameGeneration => '帧生成';

  @override
  String get generateNewFrames => '生成新帧';

  @override
  String get createNewFramesForAnimation => '为此动画创建新帧';

  @override
  String get insertIntoTimeline => '插入到时间线';

  @override
  String get addFramesToExistingTimeline => '将帧添加到现有时间线';

  @override
  String get insertPosition => '插入位置：';

  @override
  String afterFrame(int frame) {
    return '第 $frame 帧之后';
  }

  @override
  String get effectParameters => '效果参数';

  @override
  String get editParameters => '编辑参数';

  @override
  String get effectParametersBaseNote => '当前效果设置将作为动画的基础';

  @override
  String get editBaseParameters => '编辑基础参数';

  @override
  String get applyAndRegenerate => '应用并重新生成';

  @override
  String get animationFrameGenerator => '动画帧生成器';

  @override
  String get animationGeneratorHelpIntro => '此工具会使用不同时间参数应用所选效果，从而生成多个动画帧。\n';

  @override
  String get animationHelpDuration => '• 时长：动画总长度（秒）';

  @override
  String get animationHelpFps => '• FPS：每秒帧数（越高越流畅，但帧数更多）';

  @override
  String get animationHelpPingPong => '• 往返：先向前播放，再向后播放';

  @override
  String get animationHelpInterpolation => '• 效果参数会随时间插值，以创建平滑动画';

  @override
  String get tips => '提示：';

  @override
  String get animationTipLowerFps => '• 测试时先使用较低 FPS';

  @override
  String get animationTipUsePreview => '• 生成前使用预览查看动画';

  @override
  String get animationTipLongerDurations => '• 较长时长更适合慢速效果';

  @override
  String effectFrameName(int index) {
    return '效果帧 $index';
  }

  @override
  String effectAnimationName(int index) {
    return '效果动画 $index';
  }

  @override
  String effectAnimationReturnName(int index) {
    return '效果动画 $index（返回）';
  }

  @override
  String generatedAnimationFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已生成 $count 个动画帧',
      one: '已生成 1 个动画帧',
      zero: '已生成 0 个动画帧',
    );
    return '$_temp0！';
  }

  @override
  String get viewTimeline => '查看时间线';

  @override
  String featureBullet(String feature) {
    return '• $feature';
  }

  @override
  String defaultLayerName(int index) {
    return '图层 $index';
  }

  @override
  String get select => '选择';

  @override
  String get menu => '菜单';

  @override
  String get adjustOpacity => '调整不透明度';

  @override
  String get adjustLayerOpacity => '调整图层不透明度';

  @override
  String get addToTemplate => '添加到模板';

  @override
  String get editLayer => '编辑图层';

  @override
  String get layerName => '图层名称';

  @override
  String get backgroundShort => '背景';

  @override
  String get reference => '参考';

  @override
  String get reset => '重置';

  @override
  String get fit => '适应';

  @override
  String get removeBackgroundImage => '移除背景图像';

  @override
  String get removeBackgroundImageMessage => '确定要移除背景图像吗？';

  @override
  String get themeSelector => '主题选择器';

  @override
  String unlockThemeTitle(String themeName) {
    return '解锁 $themeName 主题';
  }

  @override
  String get watchAdToUnlockTheme => '观看视频广告即可解锁此主题。';

  @override
  String themeUnlocked(String themeName) {
    return '$themeName 主题已解锁！';
  }

  @override
  String themeShowcaseTitle(String themeName) {
    return '主题：$themeName';
  }

  @override
  String get primaryColors => '主色';

  @override
  String get primary => '主色';

  @override
  String get primaryVariant => '主色变体';

  @override
  String get onPrimary => '主色上的颜色';

  @override
  String get accent => '强调色';

  @override
  String get onAccent => '强调色上的颜色';

  @override
  String get backgroundColors => '背景颜色';

  @override
  String get background => '背景';

  @override
  String get surface => '表面';

  @override
  String get surfaceVariant => '表面变体';

  @override
  String get textColors => '文本颜色';

  @override
  String get textPrimary => '主文本';

  @override
  String get textSecondary => '次级文本';

  @override
  String get textDisabled => '禁用文本';

  @override
  String get utilityColors => '辅助颜色';

  @override
  String get error => '错误';

  @override
  String get success => '成功';

  @override
  String get warning => '警告';

  @override
  String get uiElements => '界面元素';

  @override
  String get elevated => '凸起';

  @override
  String get filled => '填充';

  @override
  String get outlined => '描边';

  @override
  String get text => '文本';

  @override
  String get inputField => '输入字段';

  @override
  String get enterText => '输入文本';

  @override
  String previewingTheme(String themeName) {
    return '正在预览 $themeName';
  }

  @override
  String currentTheme(String themeName) {
    return '当前：$themeName';
  }

  @override
  String get unlockPremiumThemes => '解锁高级主题';

  @override
  String get getAccessToAllThemesWithPro => '使用 Pro 获取所有主题';

  @override
  String get flagship => '旗舰';

  @override
  String get free => '免费';

  @override
  String get freeThemes => '免费主题';

  @override
  String get premiumThemes => '高级主题';

  @override
  String get apply => '应用';

  @override
  String importedFileAsNewLayer(String fileName) {
    return '已将“$fileName”导入为新图层';
  }

  @override
  String get importAsepriteFile => '导入 Aseprite 文件';

  @override
  String howImportAsepriteFile(String fileName) {
    return '你想如何导入“$fileName”？';
  }

  @override
  String importedFirstLayerFromFile(String fileName) {
    return '已从“$fileName”导入第一层';
  }

  @override
  String get importAsLayer => '作为图层导入';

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
  String get openAsProject => '作为项目打开';

  @override
  String get copyFrame => '复制帧';

  @override
  String get addFrame => '添加帧';

  @override
  String get deleteFrame => '删除帧';

  @override
  String get collapse => '收起';

  @override
  String get expand => '展开';

  @override
  String get addState => '添加状态';

  @override
  String get copyState => '复制状态';

  @override
  String get addAnimationState => '添加动画状态';

  @override
  String get stateName => '状态名称';

  @override
  String get columns => '列';

  @override
  String get tileModeTooltip => '平铺模式 - 预览无缝平铺';

  @override
  String get settingsStylusMode => '设置（触控笔模式）';

  @override
  String get onionSkinTooltip => '洋葱皮（长按设置不透明度）';

  @override
  String get sprayPaintToolDescription => '使用粒子创建喷涂效果';

  @override
  String get lineToolDescription => '在两点之间绘制直线';

  @override
  String get circleToolDescription => '绘制完美圆形和椭圆';

  @override
  String get rectangleToolDescription => '绘制矩形和正方形';

  @override
  String get triangleToolDescription => '绘制三角形';

  @override
  String get diamondToolDescription => '绘制菱形';

  @override
  String get hexagonToolDescription => '绘制六边形';

  @override
  String get heartToolDescription => '绘制心形';

  @override
  String get arrowToolDescription => '绘制箭头';

  @override
  String get lightningToolDescription => '绘制闪电形状';

  @override
  String get crossToolDescription => '绘制十字或加号形状';

  @override
  String get spiralToolDescription => '绘制螺旋形状';

  @override
  String get cloudToolDescription => '绘制云朵形状';

  @override
  String get penToolDescription => '高级手绘工具';

  @override
  String get rectangleSelectToolDescription => '选择矩形区域';

  @override
  String get ellipseSelectToolDescription => '选择椭圆区域';

  @override
  String get lassoToolDescription => '手绘选择工具';

  @override
  String get magicWandToolDescription => '按颜色选择连续像素';

  @override
  String get curve => '曲线';

  @override
  String get curveToolDescription => '绘制平滑曲线';

  @override
  String get move => '移动';

  @override
  String get moveToolDescription => '移动和拖拽元素';

  @override
  String get restore => '恢复购买';

  @override
  String get purchaseFailed => '购买失败';

  @override
  String get proAccessActiveExclaim => 'Pro 权限已激活！';

  @override
  String temporaryProTimeRemaining(int minutes, int seconds) {
    return '剩余时间：$minutes 分 $seconds 秒';
  }

  @override
  String get tryProForFreeExclaim => '免费试用 Pro！';

  @override
  String get watchAdUnlockProOneHour => '观看广告即可解锁 Pro 功能 1 小时。您可以自行选择何时开始观看每个广告。';

  @override
  String temporaryProAdsCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '已完成：$completed/$total 个广告',
    );
    return '$_temp0';
  }

  @override
  String get loadingNextAd => '正在加载下一个广告...';

  @override
  String adCompletedStartNext(int completed, int total) {
    return '已完成广告：$completed/$total。准备好后开始下一个。';
  }

  @override
  String get unlockPremiumPixelCreation => '解锁高级像素创作';

  @override
  String get oneTimePurchaseTryAdsFirst => '一次性购买 • 无需订阅 • 先用广告试用';

  @override
  String get featureProjects => '项目';

  @override
  String get featureCanvasSize => '画布尺寸';

  @override
  String get featureToolsEffects => '工具与特效';

  @override
  String get featureExportFormats => '导出格式';

  @override
  String get featureTryProFeatures => '试用 Pro 功能';

  @override
  String get featureAds => '广告';

  @override
  String freeProjectsCount(int count) {
    return '$count 个项目';
  }

  @override
  String get unlimitedProjects => '无限项目';

  @override
  String freeCanvasSizeUpTo(int size) {
    return '最高 $size×$size 像素';
  }

  @override
  String get proCanvasSizeUpTo => '最高 1024×1024 像素';

  @override
  String get basicTools => '基础工具';

  @override
  String get advancedToolsEffectsTemplates => '高级工具、特效与模板';

  @override
  String get pngJpegFormats => 'PNG、JPEG';

  @override
  String get allFormatsVideoGif => '包括视频和 GIF 在内的所有格式';

  @override
  String get watchAdsForTemporaryAccess => '观看广告获取临时访问权限';

  @override
  String get unlimitedAccess => '无限访问';

  @override
  String get watchAdsForProFeatures => '观看广告以使用 Pro 功能';

  @override
  String get noAds => '无广告';

  @override
  String get freeVsProFeatures => '免费版与 Pro 版功能对比';

  @override
  String get featureColumnHeader => '功能';

  @override
  String get proColumnHeader => 'Pro';

  @override
  String get chooseYourPlan => '选择您的方案';

  @override
  String get agreeToTermsAndPrivacy => '继续即表示您同意我们的服务条款和隐私政策。';

  @override
  String get termsOfService => '服务条款';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get oneTimePurchaseLifetimeAccess => '一次性购买 • 无需重复扣款 • 终身使用';

  @override
  String get continueWithFree => '继续使用免费版';

  @override
  String get bestValue => '超值';

  @override
  String get unlockUnlimitedProjects => '解锁无限项目';

  @override
  String get unlockLargerCanvasSizes => '解锁更大画布尺寸';

  @override
  String get unlockAllExportFormats => '解锁所有导出格式';

  @override
  String get unlockAdvancedTools => '解锁高级工具';

  @override
  String get enableCloudBackup => '启用云备份';

  @override
  String get removeWatermark => '移除水印';

  @override
  String get getPrioritySupport => '获得优先支持';

  @override
  String get unlockSpecialEffects => '解锁特殊特效';

  @override
  String get unlockTemplates => '解锁模板';

  @override
  String get unlockProTheme => '解锁 Pro 主题';

  @override
  String get upgradePromptMaxProjectsSubtitle => '您已达到免费版的项目数量上限 • 观看广告获取临时权限，或购买 Pro';

  @override
  String get upgradePromptMaxCanvasSizeSubtitle => '以更高分辨率创作像素画 • 先用广告试用';

  @override
  String get upgradePromptExportFormatsSubtitle => '以更多格式导出作品 • 观看广告获取临时权限';

  @override
  String get upgradePromptAdvancedToolsSubtitle => '使用高级工具和特效 • 通过观看视频广告试用';

  @override
  String get upgradePromptCloudBackupSubtitle => '再也不会丢失您的像素艺术作品';

  @override
  String get upgradePromptNoWatermarkSubtitle => '导出无水印的干净作品';

  @override
  String get upgradePromptPrioritySupportSubtitle => '任何问题都能获得更快的支持';

  @override
  String get plansTitle => '套餐';

  @override
  String get planPro => 'Pro';

  @override
  String get planUltimate => 'Ultimate';

  @override
  String get freePlanDescription => '基础像素画创作';

  @override
  String get proPlanDescription => '全部工具与功能，一次性购买';

  @override
  String get ultimatePlanDescription => '永久拥有全部内容，包括未来的特效包';

  @override
  String get ultimateUpgradeDescription => '升级您的 Pro，永久解锁全部内容';

  @override
  String get offerStarterEffects => '每个类别的入门特效';

  @override
  String get offerAllToolsTemplates => '全部工具和模板';

  @override
  String get offerBasicFiltersPack => '“基础滤镜”特效包';

  @override
  String get offerNoWatermarks => '无水印';

  @override
  String get offerEverythingInPro => '包含 Pro 的全部内容';

  @override
  String get offerAllEffectPacks => '全部特效包，包括现有和未来的';

  @override
  String get offerCloudSync => '云同步与备份';

  @override
  String getPlan(String plan) {
    return '获取 $plan';
  }

  @override
  String get upgradeToUltimate => '升级到 Ultimate';

  @override
  String currentPlan(String plan) {
    return '您的套餐：$plan';
  }

  @override
  String get ultimateOwnedSubtitle => '已解锁全部内容。感谢您的支持！';

  @override
  String get proOwnedSubtitle => '升级到 Ultimate 即可获得全部特效包和云同步。';

  @override
  String get planComparisonTitle => '套餐对比';

  @override
  String get featureEffectPacks => '特效包';

  @override
  String get effectsStarterSet => '入门套装';

  @override
  String get effectsPlusBasicFilters => '+ 基础滤镜';

  @override
  String get effectsAllIncludingFuture => '全部，包括未来的';

  @override
  String get cloudAddonAvailable => '附加项';

  @override
  String get effectIncludedInPro => '此特效包含在 Pro 和 Ultimate 中。';

  @override
  String get effectIncludedInUltimate => '此特效属于高级特效包。Ultimate 可解锁全部特效包，包括未来的。';

  @override
  String get viewPlans => '查看套餐';

  @override
  String get promoBannerSubtitle => '解锁全部工具、无限项目和特效包';

  @override
  String get effectStoreTitle => '特效商店';

  @override
  String get effectPackOwned => '已拥有';

  @override
  String get effectPackIncludedInPro => '含于 Pro';

  @override
  String effectPackBuyFor(String price) {
    return '以 $price 购买';
  }

  @override
  String get effectPackUnavailable => '暂不可购买';

  @override
  String get effectStoreUltimateTitle => '通过 Ultimate 获取全部特效包';

  @override
  String get effectStoreUltimateSubtitle => '包含未来特效包、云同步及全部 Pro 功能';

  @override
  String get effectStoreAllUnlocked => '已解锁全部特效包';

  @override
  String effectPackPurchased(String pack) {
    return '已解锁“$pack”！';
  }

  @override
  String get getPack => '获取特效包';

  @override
  String get browseEffectPacks => '或单独购买特效包';

  @override
  String effectLockedTooltip(String pack) {
    return '已锁定：获取“$pack”特效包后可编辑';
  }

  @override
  String get packNameFree => '免费基础包';

  @override
  String get packDescFree => '每个类别的精选体验';

  @override
  String get packNameBasicFilters => '基础滤镜';

  @override
  String get packDescBasicFilters => '模糊、锐化、抖动、调色板与复古屏幕';

  @override
  String get packNameArtistic => '艺术风格';

  @override
  String get packDescArtistic => '水彩、油画、木刻、漫画与印刷技法';

  @override
  String get packNameMaterials => '材质与纹理';

  @override
  String get packDescMaterials => '木材、金属、石材、冰、锈迹等表面';

  @override
  String get packNameWorldGenerators => '世界生成器';

  @override
  String get packDescWorldGenerators => '一键生成山脉、森林、海洋、城市与地牢';

  @override
  String get packNameLightingDistortion => '光效与扭曲';

  @override
  String get packDescLightingDistortion => '光束、极光、光环、故障与动态模糊';

  @override
  String get packNameMotion => '动态';

  @override
  String get packDescMotion => '脉动、波浪、漂浮、抖动、溶解等动画';

  @override
  String get packNameVfxNature => '特效：自然与天气';

  @override
  String get packDescVfxNature => '火焰、雨、雪、瀑布、萤火虫与史莱姆';

  @override
  String get packNameVfxMagic => '特效：魔法与黑暗奇幻';

  @override
  String get packDescVfxMagic => '光环、传送门、符文、灵魂与远古恐惧';

  @override
  String get packNameVfxAction => '特效：动作与科幻';

  @override
  String get packDescVfxAction => '爆炸、闪电、护盾、推进器与打击特效';

  @override
  String get storeTabPacks => '特效包';

  @override
  String get storeTabQuests => '任务';

  @override
  String get dailyQuestsTitle => '每日任务';

  @override
  String get starterQuestsTitle => '新手任务';

  @override
  String get questClaim => '领取';

  @override
  String get questClaimed => '已完成';

  @override
  String questRewardEffect(String effect) {
    return '+ $effect';
  }

  @override
  String streakTitle(int days) {
    return '连续 $days 天';
  }

  @override
  String streakNextReward(int days, int coins) {
    return '第 $days 天奖励：+$coins 宝石';
  }

  @override
  String watchAdForCoins(int coins) {
    return '观看广告：+$coins 宝石';
  }

  @override
  String adsLeftToday(int count) {
    return '今天还剩 $count 次';
  }

  @override
  String unlockForCoins(int coins) {
    return '用 $coins 宝石 解锁';
  }

  @override
  String get notEnoughCoins => '宝石不足。完成任务即可获得更多。';

  @override
  String unlockEffectConfirm(String effect, int coins) {
    return '用 $coins 宝石 解锁“$effect”？';
  }

  @override
  String get tryPackForAnHour => '试用 1 小时（广告）';

  @override
  String get packTrialActive => '试用中';

  @override
  String questCompletedToast(String quest) {
    return '任务完成：$quest';
  }

  @override
  String streakRewardToast(int days, int coins) {
    return '连续 $days 天！+$coins 宝石';
  }

  @override
  String effectUnlocked(String effect) {
    return '已解锁“$effect”！';
  }

  @override
  String get openAction => '打开';

  @override
  String get unlockAction => '解锁';

  @override
  String get walletTooltip => '您的宝石 — 完成任务即可获得';

  @override
  String questProjectCreated(int count) {
    return '创建 $count 个项目';
  }

  @override
  String questStrokeCompleted(int count) {
    return '绘制 $count 笔';
  }

  @override
  String questLayerAdded(int count) {
    return '添加 $count 个图层';
  }

  @override
  String questFrameAdded(int count) {
    return '添加 $count 个动画帧';
  }

  @override
  String questEffectAdded(int count) {
    return '应用 $count 个特效';
  }

  @override
  String questAnimationGenerated(int count) {
    return '生成 $count 个特效动画';
  }

  @override
  String questImageExported(int count) {
    return '导出 $count 张图片';
  }

  @override
  String questAnimationExported(int count) {
    return '导出 $count 个动画';
  }

  @override
  String questProjectImported(int count) {
    return '导入 $count 个项目';
  }

  @override
  String questProjectPublished(int count) {
    return '向社区发布 $count 个项目';
  }

  @override
  String gemsReward(int count) {
    return '+$count 宝石';
  }

  @override
  String get managePurchases => '管理购买';

  @override
  String get achievementsTitle => '成就';

  @override
  String questTemplateUsed(int count) {
    return '使用 $count 次模板';
  }

  @override
  String questImageImported(int count) {
    return '导入 $count 张图片';
  }

  @override
  String questAnimationStateAdded(int count) {
    return '创建 $count 个动画状态';
  }

  @override
  String get challengesTitle => '挑战';

  @override
  String get challengeCadenceDaily => '每日';

  @override
  String get challengeCadenceWeekly => '每周';

  @override
  String get challengeCadenceMonthly => '每月';

  @override
  String get challengeCadenceSeasonal => '季节';

  @override
  String challengeEndsIn(String time) {
    return '剩余 $time';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days天$hours小时';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours小时$minutes分钟';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes分钟';
  }

  @override
  String challengeEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个作品',
      zero: '暂无作品',
    );
    return '$_temp0';
  }

  @override
  String get challengeJoined => '已参加';

  @override
  String get challengeTopPrize => '最高奖励';

  @override
  String get challengeHowToJoin => '如何参加';

  @override
  String get challengeJoinSteps => '按主题创作，然后带上此标签发布到社区。';

  @override
  String get challengeCopyTag => '复制标签';

  @override
  String get challengeTagCopied => '标签已复制';

  @override
  String get challengeRewards => '奖励';

  @override
  String get challengeParticipationReward => '参与奖励';

  @override
  String challengePlace(int place) {
    return '第$place名';
  }

  @override
  String get challengeEffectPackReward => '+ 特效包';

  @override
  String get challengeStartDrawing => '开始创作';

  @override
  String get challengeTagsLabel => '参加挑战';

  @override
  String get challengeEntryPublicOnly => '只有公开项目可以参加挑战。';

  @override
  String get challengeEntryOldProjectHint => '在挑战开始前首次发布的项目无法参加。';

  @override
  String challengeStartsIn(String time) {
    return '$time 后开始';
  }

  @override
  String get challengeStatusJudging => '正在评选';

  @override
  String challengeResultsBy(String date) {
    return '$date 前公布结果';
  }

  @override
  String get challengeStatusCompleted => '已结束';

  @override
  String get challengeStatusCancelled => '已取消';

  @override
  String get challengeRulesTitle => '规则';

  @override
  String challengeRuleMaxEntries(int count) {
    return '每人最多 $count 个作品';
  }

  @override
  String get challengeRuleStartsAfter => '仅限挑战开始后首次发布的项目';

  @override
  String challengeRuleRequiredPack(String pack) {
    return '至少使用一个“$pack”特效';
  }

  @override
  String get challengeYourEntries => '你的作品';

  @override
  String challengeEntryNumber(int number) {
    return '作品 $number';
  }

  @override
  String get challengeEntryPending => '审核中';

  @override
  String get challengeEntryAccepted => '已通过';

  @override
  String get challengeEntryRejected => '未通过';

  @override
  String get challengeEntryWithdrawn => '已撤回';

  @override
  String get challengeEntryWinner => '获奖';

  @override
  String get challengeWinnersTitle => '获奖作品';

  @override
  String get challengeMention => '荣誉提名';

  @override
  String get challengeEntriesTitle => '参赛作品';

  @override
  String get challengeSortRecent => '最新';

  @override
  String get challengeNoEntriesYet => '还没有作品，来做第一个吧！';

  @override
  String get challengeLoadFailed => '无法加载挑战';

  @override
  String get challengeEntriesLoadFailed => '无法加载作品';

  @override
  String challengeEnteredToast(String tags) {
    return '已参加 $tags！作品经过简单审核后会出现在画廊中。';
  }

  @override
  String challengeWarningNotActive(String tag) {
    return '$tag 目前不接受投稿。';
  }

  @override
  String challengeWarningNotPublic(String tag) {
    return '请将项目设为公开以参加 $tag。';
  }

  @override
  String challengeWarningBeforeStart(String tag) {
    return '只有在 $tag 开始后发布的作品才能参加。请发布一幅新作品。';
  }

  @override
  String challengeWarningLimit(String tag) {
    return '你已达到 $tag 的投稿上限。';
  }

  @override
  String get challengeWarningNotEligible => '你的账号目前无法参加挑战。';

  @override
  String serverRewardGems(int gems) {
    return '+$gems 宝石';
  }

  @override
  String serverRewardParticipationTitle(String challenge) {
    return '感谢参加 $challenge！';
  }

  @override
  String serverRewardPlacementTitle(String challenge) {
    return '你在 $challenge 中获奖了！';
  }

  @override
  String serverRewardMentionTitle(String challenge) {
    return '你在 $challenge 中获得荣誉提名！';
  }

  @override
  String get serverRewardGiftTitle => '你收到了一份奖励';

  @override
  String get myChallengeEntriesEmpty => '你还没有参加任何挑战。发布作品时添加挑战标签即可参加。';

  @override
  String get myChallengeEntriesLoadFailed => '无法加载你的投稿';

  @override
  String get challengeCompetition => '比赛';

  @override
  String get challengeRuleCompetition => '比赛：结束后评选获奖者';

  @override
  String get challengeRuleNoWinners => '不设名次：每幅通过审核的作品都能获得奖励';

  @override
  String get challengeRuleJustForFun => '不设名次也没有奖励，纯属娱乐';

  @override
  String get challengeAcceptedEntryReward => '每幅通过审核的作品';

  @override
  String get challengeYourReward => '你的奖励';

  @override
  String get challengeClaimReward => '领取';

  @override
  String get challengeRewardClaimed => '已领取';

  @override
  String get challengeRewardPrize => '奖品';

  @override
  String get challengeRewardAfterReview => '作品通过审核后即可获得';

  @override
  String get challengeRewardAfterResults => '公布获奖者后发放';

  @override
  String get challengeRewardSoon => '正在发放，请一分钟后再来看看';

  @override
  String get challengeRewardClaimFailed => '领取奖励失败，请重试。';

  @override
  String get feedback_chat_title => '你的反馈';

  @override
  String get feedback_chat_new_feedback => '新反馈';

  @override
  String get feedback_chat_submitted => '反馈已发送';

  @override
  String get feedback_chat_intro => '谢谢！还想补充什么吗？请在这里留言。我们会阅读每条消息并在此聊天中回复。';

  @override
  String get feedback_chat_hint => '输入消息…';

  @override
  String get feedback_chat_send => '发送';

  @override
  String get feedback_chat_closed => '此对话已关闭。发送新消息会重新打开它。';

  @override
  String get feedback_chat_load_failed => '无法加载消息';

  @override
  String get feedback_chat_send_failed => '无法发送消息，请重试。';

  @override
  String get feedback_chat_team => 'Picell 团队';

  @override
  String get feedback_reply_toast => '你的反馈有新回复';

  @override
  String get feedback_reply_open => '打开';

  @override
  String get deleteAlsoFromCloud => '同时从社区删除';

  @override
  String get deleteAlsoFromCloudHint => '已发布的版本及其点赞和评论将一并删除。';

  @override
  String questFillUsed(int count) {
    return '使用填充工具 $count 次';
  }

  @override
  String questShapeDrawn(int count) {
    return '绘制 $count 个形状';
  }

  @override
  String questProjectLiked(int count) {
    return '为社区中的 $count 个项目点赞';
  }

  @override
  String questChallengeEntered(int count) {
    return '参加 $count 个挑战';
  }

  @override
  String questOldProjectStroke(int count) {
    return '回到一周前的项目：绘制 $count 笔';
  }

  @override
  String get questTierEasy => '简单';

  @override
  String get questTierMedium => '中等';

  @override
  String get questTierHard => '困难';

  @override
  String get questBonusTitle => '奖励任务';

  @override
  String get questBonusHint => '可选：多一点努力，多一点奖励';

  @override
  String get dailyBonusTitle => '三项全部完成';

  @override
  String get dailyBonusHint => '领取当天全部三个任务即可获得奖励';

  @override
  String get questReroll => '更换任务';

  @override
  String questRerollsLeft(int count) {
    return '今天还可更换 $count 次';
  }

  @override
  String loginCycleTomorrow(int coins) {
    return '明天：+$coins 宝石';
  }

  @override
  String get loginCycleGrace => '错过一天？每周一次不会中断连续记录。';

  @override
  String questDailyQuestClaimed(int count) {
    return '完成 $count 个每日任务';
  }

  @override
  String get weeklyQuestsTitle => '每周任务';

  @override
  String weeklyResetsIn(int days) {
    return '$days 天后刷新任务';
  }

  @override
  String get weeklyBonusTitle => '每周任务全部完成';

  @override
  String get weeklyBonusHint => '领取本周全部三个任务即可获得奖励';

  @override
  String get welcomeBackTitle => '欢迎回来！';

  @override
  String get welcomeBackHint => '今天每日任务奖励翻倍。';

  @override
  String savingsGoalTitle(String pack) {
    return '正在为 $pack 攒宝石';
  }

  @override
  String savingsGoalEta(int days) {
    return '按你的速度约 $days 天';
  }

  @override
  String get savingsGoalReady => '宝石够了——去解锁吧！';

  @override
  String get savingsGoalNoPace => '完成几个任务即可看到预计时间';

  @override
  String get savingsGoalPick => '选择一个要攒的扩展包';

  @override
  String get savingsGoalPickAction => '选择';

  @override
  String get savingsGoalSet => '为这个扩展包攒宝石';

  @override
  String get savingsGoalActive => '你的攒钱目标';

  @override
  String packPriceCredit(int coins) {
    return '已拥有的效果抵扣 −$coins';
  }

  @override
  String get packFirstDiscount => '首个扩展包 −40%';

  @override
  String get featured => '精选';

  @override
  String get forks => '分支';

  @override
  String forksCount(int count) {
    return '分支 ($count)';
  }

  @override
  String moreByUser(String username) {
    return '$username 的更多作品';
  }

  @override
  String get unknownArtist => '未知艺术家';

  @override
  String shareProjectMessage(String title, String author) {
    return '快来看看这个精彩的像素画作品：$title\n作者：$author';
  }

  @override
  String relativeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月前',
    );
    return '$_temp0';
  }

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
    );
    return '$_temp0';
  }

  @override
  String relativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 小时前',
    );
    return '$_temp0';
  }

  @override
  String relativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 分钟前',
    );
    return '$_temp0';
  }

  @override
  String get remixProject => '改编';

  @override
  String get previousProject => '上一个作品';

  @override
  String get nextProject => '下一个作品';

  @override
  String get effectApplyingToLayers => '应用到图层';

  @override
  String get effectAddLayer => '添加图层';

  @override
  String get effectLayersCombined => '合并';

  @override
  String get effectLayersSeparate => '分别';

  @override
  String get effectLayersCombinedHint => '将图层作为一张图像一起变换，结果会合并到最上层图层。';

  @override
  String get effectLayersSeparateHint => '每个图层使用相同设置单独变换。';

  @override
  String get effectPrimaryLayerLocked => '无法移除正在编辑的图层。';

  @override
  String get effectLayersCombinedKeepHint => '图层像一张图像一样一起运动，并保留在各自的图层上。';

  @override
  String rigBoneCount(int count) {
    return '$count 根骨骼';
  }

  @override
  String rigLayerCount(int count) {
    return '$count 个图层';
  }

  @override
  String get rigNothingKeyed => '请先摆放骨骼或移动 IK 目标：目前还没有关键帧。';

  @override
  String get rigPreviewFailed => '无法生成预览。';

  @override
  String get rigDiscardTitle => '放弃骨架更改？';

  @override
  String get rigDiscardBody => '您对此骨架所做的更改将不会保存。';

  @override
  String get rigKeepEditing => '继续编辑';

  @override
  String get rigDiscard => '放弃';

  @override
  String rigSkeletonAdded(String name, int bones, int bound) {
    String _temp0 = intl.Intl.pluralLogic(
      bound,
      locale: localeName,
      other: '，按名称绑定了 $bound 个图层',
      zero: '',
    );
    return '已添加 $name：$bones 根骨骼$_temp0。';
  }

  @override
  String rigNoBonesForMotion(String name, String examples) {
    return '没有适用于“$name”的骨骼。请将骨骼命名为 $examples 等，或在设置模式中添加现成骨架。';
  }

  @override
  String get rigSelectBoneFirst => '请先选择一根骨骼。';

  @override
  String get rigSelectBoneFirstShort => '请先选择骨骼';

  @override
  String rigMotionApplied(String name, int matched, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '（$missing 根未找到）',
      zero: '',
    );
    return '已将“$name”应用到 $matched 根骨骼$_temp0。撤销可恢复原动画。';
  }

  @override
  String get rigTitle => '骨架';

  @override
  String get rigBonesAndLayers => '骨骼和图层';

  @override
  String get rigModeSetup => '设置';

  @override
  String get rigModeAnimate => '动画';

  @override
  String get rigToolSelectAnimate => '选择骨骼 (V)';

  @override
  String get rigToolSelectSetup => '选择并移动骨骼 (V)';

  @override
  String get rigToolDraw => '绘制骨骼 (B)';

  @override
  String get rigToolPaint => '绘制所选骨骼控制的区域 (P)';

  @override
  String get rigAddSkeleton => '添加现成骨架';

  @override
  String get rigToolRotate => '旋转骨骼 (R)';

  @override
  String get rigToolMove => '移动骨骼 (M)';

  @override
  String get rigToolScale => '缩放骨骼 (S)';

  @override
  String get rigScaleLength => '长度 %';

  @override
  String get rigScaleWidth => '宽度 %';

  @override
  String get rigFlipV => '垂直翻转';

  @override
  String get rigFlipBoneVertical => '垂直翻转所选骨骼';

  @override
  String get rigRelative => '相对';

  @override
  String get rigRelativeHint => '输入的数值会加到每根所选骨骼的姿势上';

  @override
  String rigBonesSelected(int count) {
    return '$count 根骨骼';
  }

  @override
  String get rigLayerRotation => '按图层';

  @override
  String get rigLayerRotationHint => '让部分图层使用不同的绘制方式，例如脸部保持清晰、四肢平滑转动';

  @override
  String get rigRotationAsRig => '跟随骨架设置';

  @override
  String get rigRotationNearest => '最近邻';

  @override
  String get rigRotationRotSprite => 'RotSprite';

  @override
  String get rigFlipBone => '翻转所选骨骼';

  @override
  String get rigSelectMultiple => '选择多根骨骼';

  @override
  String get rigSnapping => '关节吸附（按 Alt 跳过）';

  @override
  String get rigFit => '适应屏幕';

  @override
  String rigNextBoneMoves(String layer) {
    return '下一根骨骼将移动“$layer”';
  }

  @override
  String get rigDontBindLayer => '不绑定图层';

  @override
  String get rigPaintErasing => '擦除：像素保持不动';

  @override
  String get rigPaintSelectBone => '请选择要绘制的骨骼';

  @override
  String rigPaintingFor(String bone) {
    return '正在为 $bone 绘制';
  }

  @override
  String get rigErase => '擦除';

  @override
  String get rigAnyVisibleLayer => '任意可见图层';

  @override
  String rigPlacePrompt(String name) {
    return '放置“$name”：拖动方框可移动，拖动边缘可拉伸。';
  }

  @override
  String get rigMirror => '镜像';

  @override
  String get rigWithIk => '带 IK';

  @override
  String rigAttachTo(String bone) {
    return '附加到 $bone';
  }

  @override
  String get rigAddSkeletonButton => '添加骨架';

  @override
  String get rigPreviewTitle => '动画预览';

  @override
  String get rigSaveGif => '保存 GIF';

  @override
  String get rigSkeletonsTitle => '现成骨架';

  @override
  String get rigSkeletonsHint => '选择一个，然后在添加前将其移动并拉伸到您的作品上。';

  @override
  String get rigWholeFigures => '完整角色';

  @override
  String get rigPartsToAdd => '可添加到骨骼的部件';

  @override
  String rigPresetBones(String name, int count) {
    return '$name · $count 根骨骼';
  }

  @override
  String get rigAnimationsTitle => '现成动画';

  @override
  String rigBonesFound(int matched, int total) {
    return '找到 $matched/$total 根骨骼';
  }

  @override
  String rigNoBonesNamedLike(String examples) {
    return '没有名为 $examples 之类的骨骼';
  }

  @override
  String get rigSelectedBoneAndBelow => '所选骨骼及其子级';

  @override
  String get rigSelectedBone => '所选骨骼';

  @override
  String rigMotionMeta(int frames, int fps) {
    return '$frames 帧 · $fps fps';
  }

  @override
  String rigMotionMetaOnce(int frames, int fps) {
    return '$frames 帧 · $fps fps · 单次';
  }

  @override
  String rigUnmappedRoles(String roles) {
    return '未映射的角色：$roles。请在“骨骼角色映射”中选择骨骼。';
  }

  @override
  String get rigStrength => '强度';

  @override
  String get rigFrames => '帧数';

  @override
  String get rigFrameRate => '帧率';

  @override
  String get rigLoop => '循环';

  @override
  String get rigFaceOther => '朝向另一侧';

  @override
  String get rigFaceOtherHint => '交换左右并反转摆动方向。';

  @override
  String get rigScaleMotion => '按身体比例缩放动作';

  @override
  String get rigKeepPosition => '保持当前位置';

  @override
  String get rigAlignFeet => '将脚对齐地面';

  @override
  String get rigGroundY => '地面 Y';

  @override
  String get rigRoleMapping => '骨骼角色映射';

  @override
  String get rigAutomaticByName => '自动（按名称）';

  @override
  String get rigPlantFeet => '固定脚部';

  @override
  String get rigPlantFeetHint => '让脚部接触点保持在地面上。';

  @override
  String get rigLockLegs => '锁定腿部关节';

  @override
  String get rigLockLegsHint => '让大腿、小腿和脚保持原位。';

  @override
  String get rigPlayPreview => '播放预览';

  @override
  String get rigPausePreview => '暂停预览';

  @override
  String rigConfigure(String name) {
    return '配置 $name';
  }

  @override
  String get rigCloseConfig => '关闭配置';

  @override
  String rigNoMatchingBones(String examples) {
    return '没有匹配的骨骼。请将骨骼命名为 $examples 等。';
  }

  @override
  String get rigSelectBoneBeforePreset => '请先选择骨骼，再选择此预设。';

  @override
  String rigFpsValue(int fps) {
    return '$fps fps';
  }

  @override
  String get rigAddBonesHint => '请先在设置模式中添加骨骼，然后开始摆姿势。';

  @override
  String get rigNewClip => '新建动画片段';

  @override
  String get rigRenameClip => '重命名动画片段';

  @override
  String get rigClipName => '片段名称';

  @override
  String get rigClipActions => '动画片段操作';

  @override
  String get rigDuplicateClip => '复制片段';

  @override
  String get rigRenameClipItem => '重命名片段';

  @override
  String get rigDeleteClip => '删除片段';

  @override
  String get rigUnfreezeRange => '解冻关节（所选帧或整个片段）';

  @override
  String get rigFreezeRange => '冻结关节（所选帧或整个片段）';

  @override
  String get rigAutoKeyOn => '自动关键帧已开启：摆姿势会记录关键帧 (A)';

  @override
  String get rigAutoKeyOff => '自动关键帧已关闭：摆姿势仅预览 (A)';

  @override
  String get rigKeyPose => '记录姿势';

  @override
  String get rigDiscardUnkeyed => '放弃未记录的姿势';

  @override
  String get rigPrevFrame => '上一帧';

  @override
  String get rigNextFrame => '下一帧';

  @override
  String get rigLooping => '循环播放';

  @override
  String get rigPlaysOnce => '仅播放一次';

  @override
  String get rigMirrorFramePose => '镜像此帧的姿势';

  @override
  String get rigSwapLeftRight => '交换左右（相反相位）';

  @override
  String get rigMirrorCentre => '沿中线镜像';

  @override
  String get rigFixLoop => '修复循环';

  @override
  String get rigCopyPose => '复制此帧的姿势';

  @override
  String get rigPastePose => '在此粘贴姿势';

  @override
  String get rigClearAll => '清除所有动画和帧';

  @override
  String get rigSelectRange => '选择帧范围（按住 Shift 点击或长按帧）';

  @override
  String get rigFrom => '从';

  @override
  String get rigTo => '到';

  @override
  String get rigMoveKeysLeftReplace => '将所选关键帧左移（替换目标位置的关键帧）';

  @override
  String get rigMoveKeysRightReplace => '将所选关键帧右移（替换目标位置的关键帧）';

  @override
  String get rigDuplicateFrames => '复制所选帧';

  @override
  String get rigDeleteFrames => '删除所选帧';

  @override
  String get rigPlantFoot => '在所选帧中固定所选的脚（当前接触点）';

  @override
  String get rigReleaseFoot => '解除所选帧中的脚部固定';

  @override
  String get rigPreviewGif => '以 GIF 预览';

  @override
  String rigFewer(String label) {
    return '减少$label';
  }

  @override
  String rigMore(String label) {
    return '增加$label';
  }

  @override
  String get rigSelectedTracks => '所选轨道';

  @override
  String get rigAllTracks => '所有轨道';

  @override
  String get rigCopyKeys => '复制范围内的关键帧';

  @override
  String get rigPasteKeys => '在当前帧粘贴关键帧';

  @override
  String get rigMoveKeysLeft => '左移关键帧';

  @override
  String get rigMoveKeysRight => '右移关键帧';

  @override
  String get rigDeleteKeys => '删除关键帧但保留帧';

  @override
  String get rigSetEasing => '设置所选关键帧的缓动';

  @override
  String get rigRippleOn => '波纹粘贴：开';

  @override
  String get rigRippleOff => '波纹粘贴：关';

  @override
  String get rigEasingLinear => '线性';

  @override
  String get rigEasingIn => '缓入';

  @override
  String get rigEasingOut => '缓出';

  @override
  String get rigEasingInOut => '缓入缓出';

  @override
  String get rigEasingStepped => '保持后跳变';

  @override
  String rigSelectionTitle(int count) {
    return '选择 · $count 根骨骼';
  }

  @override
  String get rigSelectDescendants => '选择子级';

  @override
  String get rigMoveX => '移动 X';

  @override
  String get rigMoveY => '移动 Y';

  @override
  String get rigRotateGroup => '旋转组';

  @override
  String get rigRotateAboutActive => '绕活动关节旋转';

  @override
  String get rigLockSelected => '锁定所选关节';

  @override
  String get rigUnlockSelected => '解锁所选关节';

  @override
  String get rigNumericPose => '数值姿势';

  @override
  String get rigPoseRotation => '姿势旋转';

  @override
  String get rigOffsetX => '偏移 X';

  @override
  String get rigOffsetY => '偏移 Y';

  @override
  String get rigPoseGhosting => '姿势残影';

  @override
  String get rigSkeletonGhosts => '骨架残影';

  @override
  String get rigArtworkGhosts => '图稿残影';

  @override
  String get rigOpacity => '不透明度';

  @override
  String get rigFrameSpacing => '帧间隔';

  @override
  String get rigPinPose => '固定当前姿势';

  @override
  String get rigUnpinPose => '取消固定参考姿势';

  @override
  String get rigAttachmentPoints => '附着点';

  @override
  String get rigSocketHint => '将脚部插槽命名为 foot_contact 即可用作固定锚点。偏移会跟随骨骼。';

  @override
  String get rigAddToBone => '添加到所选骨骼';

  @override
  String get rigMissingBone => '骨骼缺失';

  @override
  String get rigSocketName => '插槽名称';

  @override
  String get rigLocalX => '局部 X';

  @override
  String get rigLocalY => '局部 Y';

  @override
  String get rigSocketAngle => '插槽角度';

  @override
  String rigArtworkPivot(String layer) {
    return '图稿轴心 · $layer';
  }

  @override
  String get rigArtworkX => '图稿 X';

  @override
  String get rigArtworkY => '图稿 Y';

  @override
  String get rigDeleteAttachment => '删除附着点';

  @override
  String get rigSectionBones => '骨骼';

  @override
  String get rigSectionLayers => '图层';

  @override
  String get rigSectionBone => '骨骼';

  @override
  String rigSectionPose(int frame) {
    return '姿势 · 第 $frame 帧';
  }

  @override
  String get rigSectionPoses => '姿势';

  @override
  String get rigSectionCheck => '检查';

  @override
  String get rigEmptyHint => '选择骨骼工具并在画布上拖动，绘制第一根骨骼。';

  @override
  String get rigOrAddSkeleton => '或添加现成骨架';

  @override
  String rigUnfreezeBone(String bone) {
    return '解冻 $bone';
  }

  @override
  String rigFreezeBone(String bone) {
    return '冻结 $bone';
  }

  @override
  String get rigBoneActions => '骨骼操作';

  @override
  String get rigUnfreezeJoint => '解冻关节';

  @override
  String get rigFreezeJoint => '冻结关节';

  @override
  String get rigConnectJoints => '连接关节…';

  @override
  String get rigInheritMotion => '仅继承运动…';

  @override
  String get rigImplicitNote => '隐式：仅运动';

  @override
  String get rigExplicitNote => '显式：关节与继承的图层';

  @override
  String get rigDisconnect => '断开连接';

  @override
  String rigConnectTo(String bone) {
    return '将 $bone 连接到';
  }

  @override
  String get rigNoOtherBones => '没有其他可连接的骨骼。';

  @override
  String get rigRenameBone => '重命名骨骼';

  @override
  String get rigNoLayers => '此动画没有图层。';

  @override
  String get rigStaysStill => '保持不动';

  @override
  String rigChooseBoneFor(String layer) {
    return '选择移动“$layer”的骨骼';
  }

  @override
  String rigOrderLabel(String state) {
    return '图层顺序：$state';
  }

  @override
  String get rigOrderNormal => '正常';

  @override
  String rigOrderFront(int count) {
    return '靠前 $count 层';
  }

  @override
  String rigOrderBehind(int count) {
    return '靠后 $count 层';
  }

  @override
  String get rigSendBehind => '从此帧起再下移一层';

  @override
  String get rigBringFront => '从此帧起再上移一层';

  @override
  String get rigRemoveOrderKey => '移除此帧的顺序关键帧';

  @override
  String get rigMoveConnected => '移动相连的链';

  @override
  String get rigLength => '长度';

  @override
  String get rigAngle => '角度';

  @override
  String get rigEnterHint => '按 Enter 应用 · 步长 0.5 px';

  @override
  String get rigLimitRotation => '限制旋转';

  @override
  String get rigRange => '范围';

  @override
  String rigRangeValue(int min, int max) {
    return '$min° 至 $max°';
  }

  @override
  String get rigMinAngle => '最小角度';

  @override
  String get rigMaxAngle => '最大角度';

  @override
  String get rigInvalidValue => '无效值';

  @override
  String get rigJointFrozen => '关节在此片段中已冻结，父级运动和 IK 都无法移动它。';

  @override
  String get rigRotation => '旋转';

  @override
  String get rigOffset => '偏移';

  @override
  String get rigSteeredByIk => '由 IK 控制：在画布上拖动其圆环来摆姿势。';

  @override
  String get rigFlipH => '水平翻转';

  @override
  String get rigBetweenKeys => '关键帧之间';

  @override
  String get rigKeyedHere => '此帧有关键帧';

  @override
  String get rigAddKey => '添加关键帧';

  @override
  String get rigUpdateKey => '更新关键帧';

  @override
  String get rigRemoveKey => '移除关键帧';

  @override
  String rigIkPartOf(String name) {
    return '属于 IK 链“$name”。';
  }

  @override
  String get rigEditChain => '编辑该链';

  @override
  String get rigIkAttachHint => '将此骨骼连接到父级，以组成可弯向目标的链。';

  @override
  String get rigIkBendHint => '弯曲此骨骼及其上级以够到目标，例如手或脚。';

  @override
  String get rigAddIkToBone => '为此骨骼添加 IK';

  @override
  String get rigAddIkChain => '添加 IK 链';

  @override
  String get rigChain => '链';

  @override
  String get rigFewerBones => '减少链中的骨骼';

  @override
  String get rigMoreBones => '增加链中的骨骼';

  @override
  String get rigFoldOther => '反向弯折';

  @override
  String get rigFootPlanted => '脚在此帧已固定';

  @override
  String get rigIkOff => '关闭：拖动圆环放置目标';

  @override
  String get rigTargetBetween => '目标位于关键帧之间';

  @override
  String get rigTargetKeyed => '此帧有目标关键帧';

  @override
  String get rigKeyTarget => '记录目标';

  @override
  String get rigRemoveTargetKey => '移除目标关键帧';

  @override
  String get rigRemoveIk => '移除 IK';

  @override
  String get rigPoseSaveHint => '保存此帧的姿势，以便在其他帧上重复使用。';

  @override
  String rigPutPose(String name, int frame) {
    return '将“$name”应用到第 $frame 帧';
  }

  @override
  String get rigPoseActions => '姿势操作';

  @override
  String get rigRenamePose => '重命名姿势';

  @override
  String get rigSavePose => '保存姿势';

  @override
  String rigPoseDefault(int n) {
    return '姿势 $n';
  }

  @override
  String rigSaveFrameAsPose(int frame) {
    return '将第 $frame 帧保存为姿势';
  }

  @override
  String get rigTailX => '末端 X';

  @override
  String get rigTailY => '末端 Y';

  @override
  String get rigSectionRotation => '像素旋转';

  @override
  String get rigRotSprite => '保边旋转 (RotSprite)';

  @override
  String get rigRotSpriteHint => '部件旋转时保持细线和斜线完整，绘制稍慢。';

  @override
  String get rigSnapAngle => '角度吸附';

  @override
  String get rigSnapDefault => '默认角度吸附';

  @override
  String get rigSnapRigDefault => '跟随骨架默认';

  @override
  String get rigSnapOff => '关闭';

  @override
  String rigSnapDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get rigEasingCustom => '自定义曲线';

  @override
  String get rigEditCurve => '编辑缓动曲线';

  @override
  String get rigCurveTitle => '缓动曲线';

  @override
  String get rigCurveHint => '拖动两个手柄来调整关键帧之间的运动加速方式。';

  @override
  String get rigCurveOvershoot => '过冲';

  @override
  String get rigCurveAnticipate => '预备';

  @override
  String get rigCurveStrongOut => '强缓出';

  @override
  String get rigCurveStrongInOut => '强缓入缓出';

  @override
  String get rigExperimental => '实验性';

  @override
  String get rigExperimentalHint => '骨骼绑定是实验性功能，可能会有变化。请在依赖它之前备份你的项目。';

  @override
  String get whatsNew => '最新动态';

  @override
  String get whatsNewEmpty => '暂无新内容，请稍后再来看看！';

  @override
  String get whatsNewLoadFailed => '无法加载最新消息。';

  @override
  String get whatsNewBoneRigTitle => '骨骼绑定';

  @override
  String get whatsNewBoneRigBody => '用骨骼为像素画绑定骨架，并通过姿势、片段和缓动曲线制作动画。在任意项目的动画工具中即可体验。';

  @override
  String get whatsNewOpenExample => '打开示例';

  @override
  String get continueWhereYouLeftOff => '从上次的位置继续';

  @override
  String get resumeProject => '继续';

  @override
  String get noProjectsSubtitle => '你的像素作品会保存在这里。从空白画布或模板开始吧。';

  @override
  String get createFirstProject => '创建你的第一个项目';

  @override
  String get newBadge => '新';

  @override
  String get rigCoachTitle => '为精灵绑定骨骼';

  @override
  String get rigCoachPreset => '选择骨架预设';

  @override
  String get rigCoachDraw => '绘制骨骼';

  @override
  String get rigCoachBind => '将图层绑定到骨骼';

  @override
  String get startSomethingNew => '开始新作品';

  @override
  String get pickCanvasSize => '选择画布尺寸';

  @override
  String get importImageOrProject => '导入图片或项目文件';

  @override
  String get searchProjectsAndCommunity => '搜索项目和社区';

  @override
  String get untitledProject => '未命名';

  @override
  String get planOneTime => '一次性';

  @override
  String get planCurrentChip => '当前';

  @override
  String get planCurrentPlanLabel => '当前方案';

  @override
  String get planSelectedLabel => '已选择';

  @override
  String get planUpgradeToLabel => '升级到';

  @override
  String get planUpgradeNote => '升级，一次性';

  @override
  String get planProcessing => '处理中';

  @override
  String get planConfirmingWithStore => '正在与商店确认，请保持此页面打开。';

  @override
  String get planOwnEverything => '您已拥有全部内容';

  @override
  String get planUnlocksWithPro => 'Pro 解锁';

  @override
  String get planUnlockedWithYourPlan => '已随您的方案解锁';

  @override
  String get planStoreUnavailableTitle => '此处无法使用商店。';

  @override
  String get planStoreUnavailableBody => '请在 Android、iOS 或桌面版 PixelVerse 应用中购买，您的方案会自动同步。';

  @override
  String get planOpenAppToPurchase => '请打开应用购买，价格仅供参考。';

  @override
  String get planRetry => '重试';

  @override
  String get planRestorePurchases => '恢复购买';

  @override
  String get gradient => '渐变';

  @override
  String get gradientLinear => '线性';

  @override
  String get gradientRadial => '径向';

  @override
  String get gradientBands => '色带';

  @override
  String get gradientSmooth => '平滑';

  @override
  String gradientStepsCount(int count) {
    return '$count 级';
  }

  @override
  String get gradientDitherNone => '无抖动';

  @override
  String gradientDitherBayer(String size) {
    return '拜耳 $size';
  }

  @override
  String get gradientDitherWidth => '抖动宽度';

  @override
  String get gradientTargetLayer => '整个图层';

  @override
  String get gradientTargetArea => '同色区域';

  @override
  String get gradientBlendOver => '叠加混合';

  @override
  String get gradientBlendReplace => '替换像素';

  @override
  String get gradientBlendLockAlpha => '保留透明度';

  @override
  String get gradientEndSecondary => '渐变到次要颜色';

  @override
  String get gradientEndTransparent => '渐变到透明';

  @override
  String get secondaryColorSwap => '次要颜色（点击交换，X）';

  @override
  String get gradientReflected => '对称';

  @override
  String get gradientDiamond => '菱形';

  @override
  String get gradientAngle => '角度';

  @override
  String get gradientRamp => '色阶';

  @override
  String get gradientRampEdit => '编辑色阶';

  @override
  String get gradientRampHint => '每种颜色成为一个色带，因此只会使用这些颜色。点击颜色可将其移除。';

  @override
  String get gradientRampEmpty => '还没有颜色';

  @override
  String get gradientRampAddCurrent => '添加当前颜色';

  @override
  String get gradientRampAddSecondary => '添加次要颜色';

  @override
  String get gradientRampFromPalette => '使用导入的调色板';

  @override
  String get gradientRampReverse => '反转';

  @override
  String get gradientRampClear => '清除';

  @override
  String get whatsNewGradientTitle => '渐变工具';

  @override
  String get whatsNewGradientBody => '五种形状的像素风渐变，通过色带和抖动只使用你的颜色，也支持自定义色阶。拖动、调整控制点，按 Enter 确认。快捷键：Shift+G。';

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
  String get homeStudio => '工作室';

  @override
  String get homeNew => '新建';

  @override
  String get homeDuplicate => '创建副本';

  @override
  String homeCopyName(String name) {
    return '$name 副本';
  }

  @override
  String get homeContinue => '继续';

  @override
  String get homeLibrary => '项目库';

  @override
  String get homeCloudSynced => '已云同步';

  @override
  String get homeOnDevice => '本设备';

  @override
  String get homeSortName => '按名称';

  @override
  String get homeSortSize => '按画布大小';

  @override
  String get homeFilterSort => '筛选和排序';

  @override
  String homeToClaim(int count) {
    return '$count 项可领取';
  }

  @override
  String get homeTileset => '图块集';

  @override
  String get homePresetTileset => '程序化图块';

  @override
  String get homePresetIcons => '图标和道具';

  @override
  String get homePresetCharacters => '角色';

  @override
  String get homePresetDetailed => '精细精灵';

  @override
  String get homePresetScenes => '大型场景';

  @override
  String get homeCustomSize => '自定义尺寸…';

  @override
  String get homeImportFormats => '图片、.aseprite 或 .pxv';

  @override
  String get homeFirstTitle => '第一个精灵从这里开始';

  @override
  String get homeFirstBody => '选择画布尺寸开始创作，或导入已画好的作品。';

  @override
  String get homeStartCanvas => '新建画布';

  @override
  String get homeRigExampleTitle => '打开骨骼绑定示例';

  @override
  String get homeRigExampleBody => '查看绑定精灵的动画效果';

  @override
  String get homeQuickCreate => '快速创建';

  @override
  String get homeDropFiles => '拖入图片、.aseprite 或 .pxv 文件';

  @override
  String get homeSearchCommunity => '搜索社区';

  @override
  String get homeFeaturedPick => '精选作品';

  @override
  String get homeRefresh => '刷新';

  @override
  String get homeAllProjects => '全部项目';

  @override
  String get homeChallengesAndQuests => '挑战与任务';

  @override
  String get editorBackToProjects => '返回项目';

  @override
  String get editorMore => '更多';

  @override
  String get editorUnsavedChanges => '有未保存的更改';

  @override
  String get editorSaved => '已保存';

  @override
  String get editorSwitchProject => '切换项目';

  @override
  String get editorTextureFill => '纹理填充';

  @override
  String get editorTimeline => '时间轴';

  @override
  String get editorShapes => '形状';

  @override
  String get editorSwapColors => '交换颜色';

  @override
  String get editorSymmetry => '对称';

  @override
  String get editorIntensity => '强度';

  @override
  String get editorOutline => '描边';

  @override
  String get editorPenPath => '钢笔路径';

  @override
  String get editorLock => '锁定';

  @override
  String get editorColor => '颜色';

  @override
  String get editorBoneRig => '骨骼绑定';

  @override
  String get editorTrialBadge => '试用';

  @override
  String get editorProBadge => 'Pro';

  @override
  String get editorFocusMode => '专注模式';

  @override
  String get editorExitFocus => '退出专注模式';
}
