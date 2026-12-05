// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class StringsRu extends Strings {
  StringsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Picell';

  @override
  String get aboutTitle => 'О программе Picell';

  @override
  String get welcome => 'Добро пожаловать в Picell!';

  @override
  String get aboutAppDescription =>
      'Picell - это ваш путь к созданию потрясающего пиксельного искусства. Независимо от того, являетесь ли вы опытным художником или только начинаете, наше приложение предоставляет все необходимые инструменты для воплощения ваших пиксельных идей в жизнь.';

  @override
  String version(String version) {
    return 'Версия $version';
  }

  @override
  String get features =>
      'Интуитивные инструменты для редактирования пикселей, \nПользовательские цветовые палитры, \nПоддержка слоев для сложных работ, \nВременная шкала анимации для создания GIF, \nЭкспорт в различных форматах, \nОбмен работами в сообществе';

  @override
  String get featuresTitle => 'Основные возможности:';

  @override
  String get visitWebsite => 'Посетите мой сайт для получения дополнительной информации:';

  @override
  String get pickAColor => 'Выберите цвет';

  @override
  String get colorPicker => 'Выбор цвета';

  @override
  String get gotIt => 'Понятно';

  @override
  String get undo => 'Отменить';

  @override
  String get redo => 'Повторить';

  @override
  String get clear => 'Очистить';

  @override
  String get save => 'Сохранить';

  @override
  String get saveAs => 'Сохранить как';

  @override
  String get open => 'Открыть';

  @override
  String get export => 'Экспорт';

  @override
  String get import => 'Импорт';

  @override
  String get share => 'Поделиться';

  @override
  String get close => 'Закрыть';

  @override
  String get projects => 'Проекты';

  @override
  String get lineTool => 'Линия';

  @override
  String get rectangleTool => 'Прямоугольник';

  @override
  String get circleTool => 'Круг';

  @override
  String get about => 'О программе';

  @override
  String get invalidFileContent => 'Неверное содержимое файла';

  @override
  String get anErrorOccurred => 'Произошла ошибка';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get creatingProject => 'Создание проекта...';

  @override
  String get openingProject => 'Открытие проекта...';

  @override
  String get noProjectsFound => 'Проекты не найдены';

  @override
  String get createNewProject => 'Создать новый';

  @override
  String get rename => 'Переименовать';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Редактировать';

  @override
  String get cancel => 'Отмена';

  @override
  String get deleteProject => 'Удалить проект';

  @override
  String get areYouSureWantToDeleteProject => 'Вы уверены, что хотите удалить этот проект?';

  @override
  String get renameProject => 'Переименовать проект';

  @override
  String get projectName => 'Название проекта';

  @override
  String timeAgo(String time) {
    return '$time назад';
  }

  @override
  String get justNow => 'Только что';

  @override
  String frameCount(int current, int total) {
    return 'Кадр $current/$total';
  }

  @override
  String get playbackSpeed => 'Скорость:';

  @override
  String duration(int ms) {
    return 'Длительность: $msмс';
  }

  @override
  String get animationPreview => 'Предпросмотр анимации';

  @override
  String get colorPalette => 'Цветовая палитра';

  @override
  String get currentColor => 'Текущий цвет';

  @override
  String get add => 'Добавить';

  @override
  String get layers => 'Слои';

  @override
  String get deleteLayer => 'Удалить слой';

  @override
  String get areYouSureWantToDeleteLayer => 'Вы уверены, что хотите удалить этот слой?';

  @override
  String get newProject => 'Новый проект';

  @override
  String get template => 'Шаблон';

  @override
  String get category => 'Категория';

  @override
  String get width => 'Ширина';

  @override
  String get height => 'Высота';

  @override
  String get create => 'Создать';

  @override
  String get subscriptions => 'Подписки';

  @override
  String get fileMenu => 'Файл';

  @override
  String get profile => 'Профиль';

  @override
  String get logout => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get signInToContinue => 'Войдите, чтобы продолжить';

  @override
  String get signInToSyncProjects => 'Войдите, чтобы синхронизировать ваши проекты.';

  @override
  String get signingIn => 'Вход...';

  @override
  String get continueWithApple => 'Продолжить через Apple';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get skipForNow => 'Пропустить';

  @override
  String get noEmail => 'Нет почты';

  @override
  String get feedback_title => 'Обратная связь';

  @override
  String get feedback_thank_you => 'Спасибо за ваш отзыв!';

  @override
  String get feedback_thank_you_message => 'Ваше мнение очень важно для нас и поможет сделать приложение лучше.';

  @override
  String get feedback_return => 'Вернуться';

  @override
  String get feedback_help_us => 'Помогите нам стать лучше';

  @override
  String get feedback_intro =>
      'Ваше мнение очень важно для развития проекта. Пожалуйста, ответьте на несколько вопросов.';

  @override
  String feedback_answered(int count, int total) {
    return 'Отвечено: $count из $total';
  }

  @override
  String get feedback_required => 'Обязательно';

  @override
  String get feedback_sending => 'Отправка...';

  @override
  String get feedback_send => 'Отправить';

  @override
  String get feedback_validation_error => 'Пожалуйста, ответьте на все обязательные вопросы';

  @override
  String get feedback_very_poor => 'Очень плохо';

  @override
  String get feedback_excellent => 'Отлично';

  @override
  String get feedback_yes => 'Да';

  @override
  String get feedback_no => 'Нет';

  @override
  String get feedback_text_placeholder => 'Введите ваш ответ...';

  @override
  String get feedback_q_satisfaction => 'Насколько вы довольны приложением?';

  @override
  String get feedback_q_missing_features => 'Какие функциональности вам не хватают?';

  @override
  String get feedback_q_missing_features_placeholder => 'Опишите функции, которые вы хотели бы видеть...';

  @override
  String get feedback_q_bug_reports => 'Столкнулись ли вы с какими-либо ошибками или сбоями?';

  @override
  String get feedback_q_bug_reports_placeholder => 'Опишите проблемы, с которыми вы столкнулись...';

  @override
  String get feedback_q_price_satisfaction => 'Устраивает ли вас текущая цена приложения?';

  @override
  String get feedback_q_price_feedback => 'Если нет, какую цену вы считаете справедливой?';

  @override
  String get feedback_q_price_free => 'Бесплатно';

  @override
  String get feedback_q_price_up_to_5 => 'До \$5';

  @override
  String get feedback_q_price_5_to_10 => '\$5 - \$10';

  @override
  String get feedback_q_price_10_to_20 => '\$10 - \$20';

  @override
  String get feedback_q_price_more_20 => 'Больше \$20';

  @override
  String get feedback_q_usage_frequency => 'Как часто вы используете приложение?';

  @override
  String get feedback_q_usage_daily => 'Каждый день';

  @override
  String get feedback_q_usage_several_week => 'Несколько раз в неделю';

  @override
  String get feedback_q_usage_once_week => 'Раз в неделю';

  @override
  String get feedback_q_usage_several_month => 'Несколько раз в месяц';

  @override
  String get feedback_q_usage_rarely => 'Реже';

  @override
  String get feedback_q_main_use_case => 'Для чего вы в основном используете приложение?';

  @override
  String get feedback_q_use_pixel_art => 'Создание pixel art';

  @override
  String get feedback_q_use_game_design => 'Дизайн игр';

  @override
  String get feedback_q_use_animation => 'Анимация';

  @override
  String get feedback_q_use_hobby => 'Хобби/развлечение';

  @override
  String get feedback_q_use_professional => 'Профессиональная работа';

  @override
  String get feedback_q_use_learning => 'Обучение';

  @override
  String get feedback_q_additional_feedback => 'Дополнительные комментарии и пожелания';

  @override
  String get feedback_q_additional_feedback_placeholder => 'Поделитесь своими мыслями о приложении...';

  @override
  String get feedback_q_recommend => 'Порекомендуете ли вы это приложение друзьям?';

  @override
  String get firstFrame => 'Первый кадр';

  @override
  String get previousFrame => 'Предыдущий кадр';

  @override
  String get pause => 'Пауза';

  @override
  String get play => 'Воспроизвести';

  @override
  String get nextFrame => 'Следующий кадр';

  @override
  String get lastFrame => 'Последний кадр';

  @override
  String get feedback_dialog_title => 'Нам важен ваш отзыв!';

  @override
  String get feedback_dialog_description =>
      'Ваше мнение важно! Поделитесь им, чтобы помочь нам сделать приложение лучше.';

  @override
  String get feedback_dialog_benefit_1 => 'Делитесь идеями новых функций';

  @override
  String get feedback_dialog_benefit_2 => 'Сообщайте о багах и проблемах';

  @override
  String get feedback_dialog_benefit_3 => 'Помогайте формировать будущее приложения';

  @override
  String get feedback_dialog_leave_feedback => 'Оставить отзыв';

  @override
  String get feedback_dialog_maybe_later => 'Позже';

  @override
  String get feedback_dialog_dont_ask => 'Больше не спрашивать';

  @override
  String get paletteBasic => 'Базовая';

  @override
  String get paletteShades => 'Оттенки';

  @override
  String get paletteComplementary => 'Комплиментарная';

  @override
  String get paletteAnalogous => 'Аналогичная';

  @override
  String get paletteTriadic => 'Триадная';

  @override
  String get paletteMonochromatic => 'Монохроматическая';

  @override
  String get paletteCustom => 'Пользовательская';

  @override
  String get paletteImported => 'Импортированная';

  @override
  String get paletteImportedCount => 'цветов';

  @override
  String get addToCustomPalette => 'Добавить в пользовательскую палитру';

  @override
  String get noCustomColors => 'Пользовательские цвета еще не добавлены.\nДобавьте цвета с помощью кнопки + выше.';

  @override
  String get effects => 'Эффекты';

  @override
  String get effectWorkspaceFilters => 'Фильтры';

  @override
  String get effectWorkspaceTextures => 'Текстуры';

  @override
  String get effectWorkspaceGenerators => 'Генераторы';

  @override
  String get effectWorkspaceAnimation => 'Анимация';

  @override
  String get animationTransformers => 'Трансформаторы';

  @override
  String get animationSpecialEffects => 'Спецэффекты';

  @override
  String get effectWorkspaceLighting => 'Освещение';

  @override
  String get effectWorkspaceDistortions => 'Искажения';

  @override
  String get effectIconGeneratorTitle => 'Генератор иконок эффектов';

  @override
  String get effectIconGeneratorSubtitle =>
      'Для эффектов используется smiley, для генераторов — пустой слой. Статичные ассеты экспортируются в JPG, а анимированные — в GIF.';

  @override
  String get effectIconExportVisible => 'Экспортировать видимые';

  @override
  String get effectIconExporting => 'Экспорт иконок эффектов';

  @override
  String get effectIconSmileySource => 'Источник: smiley';

  @override
  String get effectIconEmptySource => 'Источник: пустой слой';

  @override
  String get effectIconExportComplete => 'Экспорт иконок завершён';

  @override
  String get effectIconExportFailed => 'Не удалось экспортировать иконки';

  @override
  String get effectIconOutputSize => 'Размер результата';

  @override
  String get effectRequiresPixels => 'Для этого эффекта нужны видимые пиксели или генератор на слое.';

  @override
  String get effectRequiresEmptyLayer => 'Генератор можно добавить только на пустой слой.';

  @override
  String get effectGeneratorAlreadyAdded => 'На этом слое уже есть генератор.';

  @override
  String get convertToPixels => 'Преобразовать в пиксели';

  @override
  String get convertProceduralLayerTitle => 'Преобразовать процедурный слой?';

  @override
  String get convertProceduralLayerMessage =>
      'Генератор и все следующие эффекты будут запечены в редактируемые пиксели. Действие можно отменить.';

  @override
  String get proceduralLayerDrawingBlocked => 'Перед рисованием преобразуйте процедурный слой в пиксели.';

  @override
  String get proceduralLayerConverted => 'Процедурный слой преобразован в редактируемые пиксели.';

  @override
  String get editorSettings => 'Настройки редактора';

  @override
  String get resetToDefaults => 'Сбросить по умолчанию';

  @override
  String get revertChanges => 'Revert changes';

  @override
  String get effectResultLabel => 'Result';

  @override
  String get input => 'Ввод';

  @override
  String get display => 'Отображение';

  @override
  String get showGrid => 'Показать сетку';

  @override
  String get showGridSubtitle => 'Отображать линии сетки на холсте';

  @override
  String get pixelGridOverlay => 'Пиксельная сетка';

  @override
  String get pixelGridSubtitle => 'Показывать границы пикселей при увеличении';

  @override
  String get gridOpacity => 'Прозрачность сетки';

  @override
  String get selectionTransforms => 'Трансформации выделения';

  @override
  String get transformInterpolation => 'Интерполяция';

  @override
  String get transformInterpolationSubtitle => 'Используется при изменении размера и вращении выделения';

  @override
  String get nearestNeighbor => 'Ближайший сосед';

  @override
  String get bilinear => 'Билинейная';

  @override
  String get zoomNavigation => 'Масштаб и навигация';

  @override
  String get zoomSensitivity => 'Чувствительность масштаба';

  @override
  String get zoomSensitivitySubtitle => 'Как быстро реагирует щипок для масштабирования';

  @override
  String get minZoom => 'Мин. масштаб';

  @override
  String get maxZoom => 'Макс. масштаб';

  @override
  String get gestures => 'Жесты';

  @override
  String get twoFingerUndo => 'Отмена касанием двумя пальцами';

  @override
  String get twoFingerUndoSubtitle => 'Быстрое касание двумя пальцами для отмены';

  @override
  String get done => 'Готово';

  @override
  String get stylusMode => 'Режим стилуса';

  @override
  String get stylusModeSubtitleOn => 'Рисование только стилусом • Касание для навигации';

  @override
  String get stylusModeSubtitleOff => 'Рисование и пальцем, и стилусом';

  @override
  String get importImage => 'Импортировать изображение';

  @override
  String get selectImportOption => 'Выберите способ импорта изображения:';

  @override
  String get convertToPixelArt => 'Преобразовать в Pixel Art';

  @override
  String get convertToPixelArtDescription => 'Импорт и автоматическое преобразование в пиксельный стиль на новом слое.';

  @override
  String get importAsBackground => 'Импортировать как фон';

  @override
  String get importAsBackgroundDescription => 'Импорт как есть для использования в качестве фонового слоя.';

  @override
  String get conversionSettings => 'Настройки конвертации';

  @override
  String get paletteColors => 'Цвета палитры';

  @override
  String get fullColor => 'Полный цвет';

  @override
  String get dithering => 'Дизеринг';

  @override
  String get noDithering => 'Нет';

  @override
  String get alphaThreshold => 'Порог прозрачности';

  @override
  String get chooseImage => 'Выбрать изображение';

  @override
  String get tinyIcon => 'Маленькая иконка';

  @override
  String get smallSprite => 'Небольшой спрайт';

  @override
  String get mediumCharacter => 'Средний персонаж';

  @override
  String get largeScene => 'Большая сцена';

  @override
  String get projectNameRequired => 'Введите название проекта';

  @override
  String get templateRequired => 'Выберите шаблон';

  @override
  String planLimitError(int limit) {
    return 'Ваш план ограничен $limit пикселями';
  }

  @override
  String get widthRequired => 'Введите ширину';

  @override
  String get heightRequired => 'Введите высоту';

  @override
  String widthRangeError(int max) {
    return 'Ширина: 1-$max';
  }

  @override
  String heightRangeError(int max) {
    return 'Высота: 1-$max';
  }

  @override
  String get saveImage => 'Сохранить изображение';

  @override
  String get png => 'PNG';

  @override
  String get animatedGif => 'Анимированный GIF';

  @override
  String get proPlanRequired => 'Требуется план Pro';

  @override
  String get spriteSheet => 'Спрайтовый лист';

  @override
  String get transparentBackground => 'Прозрачный фон';

  @override
  String get transparent => 'Прозрачный';

  @override
  String get spriteSheetOptions => 'Настройки спрайтового листа';

  @override
  String get columnsLabel => 'Колонки';

  @override
  String get spacingPx => 'Отступ (px)';

  @override
  String get exportSize => 'Размер экспорта';

  @override
  String scaleWithValues(String scale) {
    return 'Масштаб: ${scale}x';
  }

  @override
  String get format => 'Формат';

  @override
  String get options => 'Опции';

  @override
  String editEffect(String name) {
    return 'Редактировать эффект $name';
  }

  @override
  String get applyChanges => 'Применить изменения';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get quickPresets => 'Быстрые пресеты';

  @override
  String get parameters => 'Параметры';

  @override
  String get previewNotAvailable => 'Предпросмотр недоступен';

  @override
  String get tapToChange => 'Нажмите, чтобы изменить';

  @override
  String get enable => 'Включить';

  @override
  String get uiFieldTap => 'Нажмите';

  @override
  String get uiFieldEnabled => 'Включено';

  @override
  String get uiFieldDisabled => 'Выключено';

  @override
  String get presetDarker => 'Темнее';

  @override
  String get presetNormal => 'Нормально';

  @override
  String get presetBrighter => 'Ярче';

  @override
  String get presetVeryBright => 'Очень ярко';

  @override
  String get presetLow => 'Низкий';

  @override
  String get presetHigh => 'Высокий';

  @override
  String get presetVeryHigh => 'Очень высокий';

  @override
  String get presetSubtle => 'Слабо';

  @override
  String get presetSoft => 'Мягко';

  @override
  String get presetMedium => 'Средне';

  @override
  String get presetStrong => 'Сильно';

  @override
  String get effectBrightness => 'Яркость';

  @override
  String get effectContrast => 'Контраст';

  @override
  String get effectBlur => 'Размытие';

  @override
  String get effectVignette => 'Виньетка';

  @override
  String get effectInvert => 'Инверсия';

  @override
  String get effectGrayscale => 'Оттенки серого';

  @override
  String get effectSepia => 'Сепия';

  @override
  String get effectThreshold => 'Порог';

  @override
  String get effectPixelate => 'Пикселизация';

  @override
  String get effectSharpen => 'Резкость';

  @override
  String get effectNoise => 'Шум';

  @override
  String get effectGlow => 'Свечение';

  @override
  String get effectGlitch => 'Глитч';

  @override
  String get effectSparkle => 'Искры';

  @override
  String get effectFire => 'Огонь';

  @override
  String get effectRain => 'Дождь';

  @override
  String get selectEffect => 'Выбор эффекта';

  @override
  String get searchEffects => 'Поиск эффектов...';

  @override
  String get categoryAll => 'Все';

  @override
  String get categoryColorTone => 'Цвет и Тон';

  @override
  String get categoryBlurSharpen => 'Размытие и Резкость';

  @override
  String get categoryArtistic => 'Художественные';

  @override
  String get categoryAnimation => 'Анимация';

  @override
  String get categoryNature => 'Природа';

  @override
  String get categoryParticles => 'Частицы';

  @override
  String get categoryDistortion => 'Искажение';

  @override
  String get categoryTextures => 'Текстуры';

  @override
  String get categorySpecialFx => 'Спецэффекты';

  @override
  String get noEffectsMatch => 'Нет эффектов, соответствующих поиску';

  @override
  String get premiumEffect => 'Премиум эффект';

  @override
  String get proVersionStatus => 'Этот эффект доступен в Pro версии.';

  @override
  String get proFeaturesInclude => 'Функции Pro включают:';

  @override
  String get featureAdvancedEffects => 'Продвинутые эффекты и инструменты';

  @override
  String get featureUnlimitedProjects => 'Неограниченное количество проектов';

  @override
  String get featureCloudBackup => 'Облачное резервное копирование';

  @override
  String get featurePrioritySupport => 'Приоритетная поддержка';

  @override
  String get maybeLater => 'Возможно позже';

  @override
  String get upgradeToPro => 'Перейти на Pro';

  @override
  String get effectsPanelRemoveEffectTitle => 'Удалить эффект';

  @override
  String effectsPanelRemoveEffectMessage(String effectName) {
    return 'Вы уверены, что хотите удалить эффект $effectName?';
  }

  @override
  String get effectsPanelClearAllEffectsTitle => 'Очистить все эффекты';

  @override
  String get effectsPanelClearAllEffectsMessage => 'Вы уверены, что хотите удалить все эффекты с этого слоя?';

  @override
  String get effectsPanelClearAll => 'Очистить все';

  @override
  String effectsPanelAppliedToLayerMessage(String effectName) {
    return 'Эффект $effectName применен к слою';
  }

  @override
  String get effectsPanelActionApply => 'Применить';

  @override
  String get effectsPanelActionRemove => 'Удалить';

  @override
  String get effectsPanelActionMore => 'Еще';

  @override
  String get effectsPanelMoreActionsTitle => 'Другие действия';

  @override
  String get effectsPanelApplyAll => 'Применить все';

  @override
  String get ellipseSelection => 'Овальное выделение';

  @override
  String get ellipseSelectionTooltip => 'Выделить овальную область';

  @override
  String get autoSelectLayer => 'Авто-выделение';

  @override
  String get autoSelectLayerTooltip => 'Выделить все непустые пиксели текущего слоя';

  @override
  String get selectionAnchor => 'Якорь выделения';

  @override
  String get feedback => 'Обратная связь';

  @override
  String get createNewProjectTooltip => 'Создать новый проект';

  @override
  String failedToProcessFile(String fileName) {
    return 'Не удалось обработать $fileName';
  }

  @override
  String importingFile(String fileName) {
    return 'Импорт $fileName...';
  }

  @override
  String importedProjectSuccessfully(String projectName) {
    return '«$projectName» успешно импортирован';
  }

  @override
  String failedToImport(String error) {
    return 'Не удалось импортировать: $error';
  }

  @override
  String unsupportedFileType(String fileName) {
    return 'Неподдерживаемый тип файла: $fileName';
  }

  @override
  String get pleaseSignInToUploadProjects => 'Войдите, чтобы загружать проекты';

  @override
  String get pleaseSignInToUpdateProjects => 'Войдите, чтобы обновлять проекты';

  @override
  String get projectNotSyncedToCloud => 'Проект не синхронизирован с облаком';

  @override
  String get pleaseSignInToRemoveCloudProjects => 'Войдите, чтобы удалять проекты из облака';

  @override
  String get removingFromCloud => 'Удаление из облака...';

  @override
  String get projectRemovedFromCloudSuccessfully => 'Проект успешно удалён из облака';

  @override
  String failedToRemoveFromCloud(String error) {
    return 'Не удалось удалить из облака: $error';
  }

  @override
  String get search => 'Поиск...';

  @override
  String get myProjects => 'Мои проекты';

  @override
  String get noProjectsYet => 'Пока нет проектов';

  @override
  String get createOne => 'Создать';

  @override
  String get searchProjects => 'Искать проекты...';

  @override
  String get discoverAmazingPixelArt => 'Откройте для себя пиксель-арт';

  @override
  String get sortBy => 'Сортировать';

  @override
  String get mostRecent => 'Сначала новые';

  @override
  String get mostPopular => 'Популярные';

  @override
  String get mostViewed => 'Самые просматриваемые';

  @override
  String get mostLiked => 'Больше лайков';

  @override
  String get titleAZ => 'Название А-Я';

  @override
  String get all => 'Все';

  @override
  String get featuredProjects => 'Избранные проекты';

  @override
  String get errorLoadingProjects => 'Ошибка загрузки проектов';

  @override
  String get deletingProject => 'Удаление проекта...';

  @override
  String get projectDeletedSuccessfully => 'Проект успешно удалён';

  @override
  String get failedToDeleteProject => 'Не удалось удалить проект';

  @override
  String failedToDeleteProjectWithError(String error) {
    return 'Не удалось удалить проект: $error';
  }

  @override
  String get unlike => 'Убрать лайк';

  @override
  String get like => 'Лайк';

  @override
  String get editProject => 'Редактировать проект';

  @override
  String get public => 'Публичный';

  @override
  String get private => 'Приватный';

  @override
  String get analytics => 'Аналитика';

  @override
  String get stats => 'Статистика';

  @override
  String likeCountLabel(String count) {
    return '$count лайков';
  }

  @override
  String commentCountLabel(String count) {
    return '$count комментариев';
  }

  @override
  String get download => 'Скачать';

  @override
  String get openProject => 'Открыть проект';

  @override
  String get downloadProject => 'Скачать проект';

  @override
  String get localProjectNotFound => 'Локальный проект не найден';

  @override
  String get comments => 'Комментарии';

  @override
  String get addComment => 'Добавить комментарий';

  @override
  String get noCommentsYet => 'Комментариев пока нет';

  @override
  String get beFirstToComment => 'Оставьте первый комментарий!';

  @override
  String get failedToLoadComments => 'Не удалось загрузить комментарии';

  @override
  String get edited => 'Изменено';

  @override
  String get makeProjectPublic => 'Сделать проект публичным';

  @override
  String get makeProjectPrivate => 'Сделать проект приватным';

  @override
  String get makeProjectPublicMessage =>
      'Проект станет видимым для всего сообщества. Все смогут просматривать, лайкать и комментировать его.';

  @override
  String get makeProjectPrivateMessage => 'Проект будет скрыт от сообщества. Видеть его сможете только вы.';

  @override
  String get projectWillBePublic => 'Проект будет виден публично';

  @override
  String get projectWillBePrivate => 'Проект будет приватным';

  @override
  String get projectIsNowPublic => 'Проект теперь публичный';

  @override
  String get projectIsNowPrivate => 'Проект теперь приватный';

  @override
  String failedToUpdateVisibility(String error) {
    return 'Не удалось изменить видимость: $error';
  }

  @override
  String get makePublic => 'Сделать публичным';

  @override
  String get makePrivate => 'Сделать приватным';

  @override
  String get deleteProjectCannotBeUndone => 'Вы уверены, что хотите удалить этот проект? Это действие нельзя отменить.';

  @override
  String get thisWillPermanentlyDelete => 'Будет удалено навсегда:';

  @override
  String get deleteProjectConsequences => '• Данные и арт проекта\n• Все комментарии и лайки\n• Статистика скачиваний';

  @override
  String typeProjectTitleToConfirmDeletion(String title) {
    return 'Введите «$title» для подтверждения удаления:';
  }

  @override
  String get enterProjectTitle => 'Введите название проекта...';

  @override
  String get deleteForever => 'Удалить навсегда';

  @override
  String get openingProjectEditor => 'Открытие редактора проекта...';

  @override
  String get projectLinkCopied => 'Ссылка на проект скопирована!';

  @override
  String get addedToFavorites => 'Добавлено в избранное!';

  @override
  String nowFollowingUser(String username) {
    return 'Вы подписались на $username!';
  }

  @override
  String get reportProject => 'Пожаловаться на проект';

  @override
  String get reportProjectMessage =>
      'Вы уверены, что хотите пожаловаться на этот проект? Пожалуйста, сообщайте только о контенте, нарушающем правила сообщества.';

  @override
  String get reportThanks => 'Спасибо за жалобу. Мы скоро её рассмотрим.';

  @override
  String get report => 'Пожаловаться';

  @override
  String get premiumRequiredToDownloadProjects => 'Для скачивания проектов нужна Premium-подписка';

  @override
  String get upgrade => 'Улучшить';

  @override
  String get downloadProjectRewardSubtitle => 'Чтобы скачать проект, вы можете:';

  @override
  String get thankYouWatchingDownloadStarting => 'Спасибо за просмотр! Скачивание начинается...';

  @override
  String get pleaseSignInToAddComments => 'Войдите, чтобы добавлять комментарии';

  @override
  String get writeYourComment => 'Напишите комментарий...';

  @override
  String get commentAddedSuccessfully => 'Комментарий добавлен!';

  @override
  String failedToAddComment(String error) {
    return 'Не удалось добавить комментарий: $error';
  }

  @override
  String get post => 'Опубликовать';

  @override
  String get chooseTheme => 'Выберите тему';

  @override
  String get importFile => 'Импорт файла';

  @override
  String get theme => 'Тема';

  @override
  String get getPro => 'Получить Pro';

  @override
  String get supportOnKofi => 'Поддержать на Ko-fi';

  @override
  String get copyLink => 'Копировать ссылку';

  @override
  String get size => 'Размер';

  @override
  String get views => 'Просмотры';

  @override
  String get downloads => 'Скачивания';

  @override
  String get published => 'Опубликовано!';

  @override
  String get forkedFrom => 'Форк от ';

  @override
  String byUser(String username) {
    return ' от $username';
  }

  @override
  String get projectAnalytics => 'Аналитика проекта';

  @override
  String get totalViews => 'Всего просмотров';

  @override
  String get totalLikes => 'Всего лайков';

  @override
  String get detailedAnalytics => 'Подробная аналитика';

  @override
  String get advancedAnalyticsSoon => 'Расширенная аналитика скоро будет доступна.';

  @override
  String get details => 'Детали';

  @override
  String get title => 'Название';

  @override
  String get projectTitleHint => 'Дайте проекту название';

  @override
  String get description => 'Описание';

  @override
  String get projectDescriptionHint => 'Расскажите сообществу об этом проекте (необязательно)';

  @override
  String get visibility => 'Видимость';

  @override
  String get tags => 'Теги';

  @override
  String get searchTags => 'Искать теги…';

  @override
  String get failedToLoadTags => 'Не удалось загрузить теги';

  @override
  String get pleaseEnterTitle => 'Введите название';

  @override
  String get removeFromCloudQuestion => 'Удалить из облака?';

  @override
  String get removeFromCommunityMessage => 'Проект будет удалён из сообщества. Локальная копия останется.';

  @override
  String get remove => 'Удалить';

  @override
  String get updateProject => 'Обновить проект';

  @override
  String get publishToCommunity => 'Опубликовать в сообществе';

  @override
  String get synced => 'Синхронизировано';

  @override
  String get visibleToEveryone => 'Видно всем';

  @override
  String get onlyVisibleToYou => 'Видно только вам';

  @override
  String get maximumTagsAllowed => 'Можно выбрать не более 5 тегов';

  @override
  String frameCountSimple(int count) {
    return '$count кадр.';
  }

  @override
  String layerCountSimple(int count) {
    return '$count слоёв';
  }

  @override
  String get cloudManagement => 'Управление облаком';

  @override
  String cloudId(String id) {
    return 'Cloud ID: $id';
  }

  @override
  String get preparingUpdate => 'Подготовка обновления…';

  @override
  String get preparingProject => 'Подготовка проекта…';

  @override
  String get generatingThumbnail => 'Создание миниатюры…';

  @override
  String get updatingOnCloud => 'Обновление в облаке…';

  @override
  String get uploadingToCloud => 'Загрузка в облако…';

  @override
  String get finalizing => 'Завершение…';

  @override
  String get updated => 'Обновлено!';

  @override
  String get updating => 'Обновление…';

  @override
  String get publishing => 'Публикация…';

  @override
  String get update => 'Обновить';

  @override
  String get publish => 'Опубликовать';

  @override
  String get downloadingProject => 'Скачивание проекта';

  @override
  String get downloadingProjectData => 'Скачивание данных проекта...';

  @override
  String get downloadComplete => 'Скачивание завершено!';

  @override
  String get projectSavedLocal => 'Проект сохранён в локальные проекты';

  @override
  String get downloadFailed => 'Скачивание не удалось';

  @override
  String get resyncWithCloud => 'Синхронизировать заново';

  @override
  String get syncToCloud => 'Синхронизировать с облаком';

  @override
  String get removeFromCloud => 'Удалить из облака';

  @override
  String get removeFromCloudMessage =>
      'Проект будет удалён из облака и станет только локальным. Локальная копия останется без изменений. Вы уверены?';

  @override
  String get syncedCloudDeleteWarning =>
      'Этот проект синхронизирован с облаком. Локальное удаление не повлияет на облачную версию.';

  @override
  String get openLocalProject => 'Открыть локальный проект';

  @override
  String get premiumRequired => 'Нужен Premium';

  @override
  String byUserInline(String username) {
    return 'от $username';
  }

  @override
  String get createTemplate => 'Создать шаблон';

  @override
  String layerNameLabel(String name) {
    return 'Имя: $name';
  }

  @override
  String layerSizeLabel(int width, int height) {
    return 'Размер: $width×$height';
  }

  @override
  String nonTransparentPixels(int count) {
    return 'Пикселей: $count непрозрачных';
  }

  @override
  String get templateName => 'Название шаблона';

  @override
  String get descriptionOptional => 'Описание (необязательно)';

  @override
  String get saveOptions => 'Параметры сохранения';

  @override
  String get saveLocally => 'Сохранить локально';

  @override
  String get storeOnDeviceOnly => 'Только на этом устройстве';

  @override
  String get uploadToCloud => 'Загрузить в облако';

  @override
  String get shareWithCommunity => 'Поделиться с сообществом';

  @override
  String get privateCloudStorage => 'Приватное облачное хранилище';

  @override
  String get otherUsersCanDiscoverTemplate => 'Другие пользователи смогут найти и использовать этот шаблон';

  @override
  String get onlyYouCanAccessTemplate => 'Только вы сможете открыть этот шаблон';

  @override
  String get saveLocallyAndUpload => 'Сохранить локально и загрузить';

  @override
  String get bestOfBothWorlds => 'Лучшее из двух вариантов';

  @override
  String get signInToUploadTemplates => 'Войдите, чтобы загружать шаблоны';

  @override
  String get shareTemplatesWithCommunity => 'Делитесь шаблонами с сообществом';

  @override
  String get failedToConvertLayerToTemplate => 'Не удалось преобразовать слой в шаблон';

  @override
  String get failedToSaveTemplateLocally => 'Не удалось сохранить шаблон локально';

  @override
  String get failedToUploadTemplateToServer => 'Не удалось загрузить шаблон на сервер';

  @override
  String errorCreatingTemplate(String error) {
    return 'Ошибка создания шаблона: $error';
  }

  @override
  String get templateSavedLocally => 'Шаблон сохранён локально!';

  @override
  String get templateUploadedSuccessfully => 'Шаблон успешно загружен!';

  @override
  String get templateSavedAndUploaded => 'Шаблон сохранён локально и загружен!';

  @override
  String get templateSavedUploadFailed => 'Шаблон сохранён локально (загрузка не удалась)';

  @override
  String get templateUploadedLocalSaveFailed => 'Шаблон загружен (локальное сохранение не удалось)';

  @override
  String get templateCreationFailed => 'Не удалось создать шаблон';

  @override
  String get templateGallery => 'Галерея шаблонов';

  @override
  String get allTemplates => 'Все шаблоны';

  @override
  String get local => 'Локальные';

  @override
  String get community => 'Сообщество';

  @override
  String get failedTemplateDetailsCached => 'Не удалось загрузить детали шаблона. Используются кэшированные данные.';

  @override
  String errorLoadingTemplate(String error) {
    return 'Ошибка загрузки шаблона: $error';
  }

  @override
  String get loadingTemplate => 'Загрузка шаблона...';

  @override
  String get deleteTemplate => 'Удалить шаблон';

  @override
  String deleteTemplateQuestion(String name) {
    return 'Удалить шаблон «$name»?';
  }

  @override
  String get deleteLocalTemplateWarning => 'Этот шаблон будет навсегда удалён из локального хранилища.';

  @override
  String get deleteCloudTemplateWarning => 'Этот шаблон будет удалён из облака без возможности восстановления.';

  @override
  String templateDeletedSuccessfully(String name) {
    return 'Шаблон «$name» удалён';
  }

  @override
  String failedToDeleteTemplate(String name) {
    return 'Не удалось удалить шаблон «$name»';
  }

  @override
  String get searchTemplates => 'Искать шаблоны...';

  @override
  String get loadingTemplates => 'Загрузка шаблонов...';

  @override
  String get premiumTemplate => 'Premium-шаблон';

  @override
  String get templateAvailableInPro => 'Этот шаблон доступен в версии Pro.';

  @override
  String get premiumTemplatesFeature => '• Premium-шаблоны';

  @override
  String get advancedEffectsToolsFeature => '• Продвинутые эффекты и инструменты';

  @override
  String get unlimitedProjectsFeature => '• Неограниченные проекты';

  @override
  String get cloudBackupFeature => '• Облачное резервное копирование';

  @override
  String get prioritySupportFeature => '• Приоритетная поддержка';

  @override
  String get noLocalTemplates => 'Локальные шаблоны не найдены.\nСоздайте первый шаблон из слоя!';

  @override
  String get noCommunityTemplates => 'Шаблоны сообщества не найдены.\nПопробуйте изменить поиск или фильтры.';

  @override
  String get noUploadedTemplates => 'Вы ещё не загрузили шаблоны.\nПоделитесь своими работами с сообществом!';

  @override
  String get noTemplatesFoundAdjust => 'Шаблоны не найдены.\nПопробуйте изменить поиск или фильтры.';

  @override
  String showingTemplates(int displayed, String total) {
    String _temp0 = intl.Intl.selectLogic(
      total,
      {
        'none': '',
        'other': ' из $total',
      },
    );
    return 'Показано $displayed$_temp0 шаблонов';
  }

  @override
  String get clickTemplateToApply => 'Нажмите шаблон, чтобы применить';

  @override
  String get pro => 'PRO';

  @override
  String get pleaseEnterTemplateName => 'Введите название шаблона';

  @override
  String get signInToUploadTemplatesTitle => 'Войдите, чтобы загружать шаблоны';

  @override
  String get signInToUploadTemplatesSubtitle => 'Создайте аккаунт, чтобы делиться шаблонами с сообществом.';

  @override
  String get myTemplates => 'Мои шаблоны';

  @override
  String get cloud => 'Облако';

  @override
  String get tapToUnlock => 'Нажмите, чтобы открыть';

  @override
  String get layerTemplateDefaultName => 'Шаблон слоя';

  @override
  String get undoHistoryTitle => 'История';

  @override
  String undoHistoryStepCount(int total) {
    return '($total шагов)';
  }

  @override
  String get undoHistoryRevertAll => 'Откатить всё';

  @override
  String get undoHistoryCurrentState => 'Текущее состояние';

  @override
  String undoHistoryFrameLayer(int frame, int layer) {
    return 'Кадр $frame, слой $layer';
  }

  @override
  String get keyboardShortcuts => 'Горячие клавиши';

  @override
  String get copySelection => 'Копировать выделение';

  @override
  String get cutSelection => 'Вырезать выделение';

  @override
  String get paste => 'Вставить';

  @override
  String get duplicateLayer => 'Дублировать слой';

  @override
  String get selection => 'Выделение';

  @override
  String get selectAll => 'Выделить всё';

  @override
  String get deselect => 'Снять выделение';

  @override
  String get closePenPath => 'Закрыть контур пера';

  @override
  String get tools => 'Инструменты';

  @override
  String get pencil => 'Карандаш';

  @override
  String get eraser => 'Ластик';

  @override
  String get eyedropper => 'Пипетка';

  @override
  String get fill => 'Заливка';

  @override
  String get selectMarquee => 'Выделение / рамка';

  @override
  String get moveDrag => 'Перемещение / перетаскивание';

  @override
  String get pen => 'Перо';

  @override
  String get sprayPaint => 'Аэрозоль';

  @override
  String get panHold => 'Панорама (удерживать)';

  @override
  String get eyedropperHold => 'Пипетка (удерживать)';

  @override
  String get brush => 'Кисть';

  @override
  String get increaseSize => 'Увеличить размер';

  @override
  String get decreaseSize => 'Уменьшить размер';

  @override
  String get colors => 'Цвета';

  @override
  String get swapColors => 'Поменять цвета';

  @override
  String get defaultColors => 'Цвета по умолчанию';

  @override
  String get view => 'Вид';

  @override
  String get zoomIn => 'Приблизить';

  @override
  String get zoomOut => 'Отдалить';

  @override
  String get zoomToFit => 'По размеру окна';

  @override
  String get zoomOneToOne => 'Масштаб 1:1';

  @override
  String get toggleUi => 'Показать/скрыть UI';

  @override
  String get selectLayerOneToNine => 'Выбрать слой 1-9';

  @override
  String get newLayer => 'Новый слой';

  @override
  String get deleteAccountCannotBeUndone => 'Это действие нельзя отменить';

  @override
  String get deleteAccountPermanentDataWarning => 'Удаление аккаунта навсегда удалит все ваши данные.';

  @override
  String get deleteAccountItemsIntro => 'Будет навсегда удалено:';

  @override
  String get deleteAccountPreferencesTitle => 'Настройки приложения';

  @override
  String get deleteAccountPreferencesSubtitle => 'Параметры и персонализация';

  @override
  String get deleteAccountInfoTitle => 'Информация аккаунта';

  @override
  String get deleteAccountInfoSubtitle => 'Профиль и данные входа';

  @override
  String get deleteAccountTypeConfirm => 'Введите \"DELETE\" для подтверждения:';

  @override
  String get deleteAccountTypeHint => 'Введите DELETE здесь...';

  @override
  String get deleteAccountIrreversibleImmediate => 'Это действие необратимо и вступит в силу сразу.';

  @override
  String get deleteAccountQuickConfirm => 'Вы уверены, что хотите навсегда удалить аккаунт?';

  @override
  String get deleteAccountQuickWarningList =>
      '• Все ваши проекты будут потеряны\n• Облачные резервные копии будут удалены\n• Это действие нельзя отменить';

  @override
  String failedToDeleteAccount(String error) {
    return 'Не удалось удалить аккаунт: $error';
  }

  @override
  String get proAccessActive => 'Pro доступ активен';

  @override
  String proAccessRemaining(String time) {
    return 'У вас осталось $time Pro-доступа.';
  }

  @override
  String get buyPro => 'Купить Pro';

  @override
  String get rewardUpgradeBullets =>
      '• Неограниченный доступ ко всем функциям\n• Разовая покупка\n• Без рекламы\n• Приоритетная поддержка';

  @override
  String get tryProOneHour => 'Попробовать Pro на 1 час';

  @override
  String get rewardAdReadyBullets => '• Посмотрите короткую видеорекламу\n• Получите 1 час Pro-доступа';

  @override
  String get rewardAdLoadingBullets => '• Видеореклама загружается...\n• Попробуйте ещё раз через минуту';

  @override
  String get watchAd => 'Смотреть рекламу';

  @override
  String get loadingEllipsis => 'Загрузка...';

  @override
  String get loadingVideoAd => 'Загрузка видеорекламы...';

  @override
  String get proAccessGrantedOneHour => '🎉 Pro доступ предоставлен на 1 час!';

  @override
  String get videoAdNotCompleted => 'Видеореклама не была досмотрена. Попробуйте ещё раз.';

  @override
  String failedToLoadVideoAd(String error) {
    return 'Не удалось загрузить видеорекламу: $error';
  }

  @override
  String get rewardTimeZeroMinutes => '0 минут';

  @override
  String rewardTimeMinutesSeconds(int minutes, int seconds) {
    return '$minutes мин $seconds с';
  }

  @override
  String rewardTimeSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String get selectionOptions => 'Параметры выделения';

  @override
  String get clearSelection => 'Очистить выделение';

  @override
  String get invertSelection => 'Инвертировать выделение';

  @override
  String get growSelectionOnePixel => 'Расширить (+1 px)';

  @override
  String get shrinkSelectionOnePixel => 'Сжать (-1 px)';

  @override
  String get rotate90 => 'Повернуть на 90°';

  @override
  String get rotate180 => 'Повернуть на 180°';

  @override
  String get flipHorizontal => 'Отразить по горизонтали';

  @override
  String get flipVertical => 'Отразить по вертикали';

  @override
  String get cutToNewLayer => 'Вырезать на новый слой';

  @override
  String get copyToNewLayer => 'Копировать на новый слой';

  @override
  String get cut => 'Вырезать';

  @override
  String get copy => 'Копировать';

  @override
  String get clearArea => 'Очистить область';

  @override
  String get replaceSelection => 'Заменить выделение';

  @override
  String get addToSelectionShift => 'Добавить к выделению (Shift)';

  @override
  String get subtractFromSelectionAlt => 'Вычесть из выделения (Alt)';

  @override
  String get textureBrush => 'Текстурная кисть';

  @override
  String get triangle => 'Треугольник';

  @override
  String get diamond => 'Ромб';

  @override
  String get hexagon => 'Шестиугольник';

  @override
  String get heart => 'Сердце';

  @override
  String get arrow => 'Стрелка';

  @override
  String get lightning => 'Молния';

  @override
  String get cross => 'Крест';

  @override
  String get spiral => 'Спираль';

  @override
  String get cloudShape => 'Облако';

  @override
  String get rectangleSelect => 'Прямоугольное выделение';

  @override
  String get lasso => 'Лассо';

  @override
  String get magicWand => 'Волшебная палочка';

  @override
  String get effectsPanelAllAppliedMessage => 'Все эффекты применены к слою и удалены из списка эффектов';

  @override
  String effectsForLayer(String layerName) {
    return 'Эффекты для $layerName';
  }

  @override
  String get effectsPanelAddEffect => 'Добавить эффект';

  @override
  String get appliedEffects => 'Применённые эффекты';

  @override
  String effectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count эффекта',
      many: '$count эффектов',
      few: '$count эффекта',
      one: '1 эффект',
      zero: '0 эффектов',
    );
    return '$_temp0';
  }

  @override
  String get effectsPreview => 'Предпросмотр эффектов';

  @override
  String get effectPreview => 'Предпросмотр эффекта';

  @override
  String get noEffectsApplied => 'Эффекты не применены';

  @override
  String get saveChanges => 'Сохранить изменения';

  @override
  String get finalResult => 'Итоговый результат';

  @override
  String get original => 'Оригинал';

  @override
  String get withEffect => 'С эффектом';

  @override
  String get withEffects => 'С эффектами';

  @override
  String effectsAppliedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count эффекта применено',
      many: '$count эффектов применено',
      few: '$count эффекта применено',
      one: '1 эффект применён',
      zero: '0 эффектов применено',
    );
    return '$_temp0';
  }

  @override
  String get effectsAppliedInOrder => 'Эффекты применяются по порядку';

  @override
  String get effectsReorderHint => 'Эффекты применяются сверху вниз. Перетащите, чтобы изменить порядок.';

  @override
  String get addYourFirstEffect => 'Добавьте первый эффект';

  @override
  String get layerEffects => 'Эффекты слоя';

  @override
  String get effectWatercolor => 'Акварель';

  @override
  String get effectHalftone => 'Полутон';

  @override
  String get effectOilPaint => 'Масляная краска';

  @override
  String get effectEmboss => 'Тиснение';

  @override
  String get ok => 'OK';

  @override
  String get staticEffect => 'Статический эффект';

  @override
  String effectNotAnimatedMessage(String effectName) {
    return 'Эффект $effectName не является анимированным. Генерация кадров доступна только для эффектов с поддержкой анимации.';
  }

  @override
  String get generateAnimation => 'Создать анимацию';

  @override
  String generateAnimationForEffect(String effectName) {
    return 'Создать кадры анимации для эффекта $effectName?';
  }

  @override
  String get animationDetails => 'Детали анимации';

  @override
  String animationDetailEffect(String effectName) {
    return '• Эффект: $effectName';
  }

  @override
  String animationDetailEstimatedFrames(int count) {
    return '• Примерно кадров: ~$count';
  }

  @override
  String animationDetailProcessingTime(int seconds) {
    return '• Время обработки: ~$seconds сек.';
  }

  @override
  String get generateAnimationTimelineNote =>
      'Будет создано несколько кадров анимации, которые можно добавить на таймлайн.';

  @override
  String get generateAnimationFrames => 'Создать кадры анимации';

  @override
  String effectNameLabel(String effectName) {
    return 'Эффект $effectName';
  }

  @override
  String framesGeneratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кадра создано',
      many: '$count кадров создано',
      few: '$count кадра создано',
      one: '1 кадр создан',
      zero: '0 кадров создано',
    );
    return '$_temp0';
  }

  @override
  String get generateFrames => 'Создать кадры';

  @override
  String get stop => 'Стоп';

  @override
  String get frameLabel => 'Кадр:';

  @override
  String get generatingFrames => 'Создание кадров...';

  @override
  String get noFramesGenerated => 'Кадры не созданы';

  @override
  String get animationSettings => 'Настройки анимации';

  @override
  String get durationSeconds => 'Длительность (секунды)';

  @override
  String get fps => 'FPS';

  @override
  String get totalFrames => 'Всего кадров:';

  @override
  String get pingPongAnimation => 'Пинг-понг анимация';

  @override
  String get playForwardThenBackward => 'Проигрывать вперёд, затем назад';

  @override
  String get frameGeneration => 'Генерация кадров';

  @override
  String get generateNewFrames => 'Создать новые кадры';

  @override
  String get createNewFramesForAnimation => 'Создать новые кадры для этой анимации';

  @override
  String get insertIntoTimeline => 'Вставить в таймлайн';

  @override
  String get addFramesToExistingTimeline => 'Добавить кадры в существующий таймлайн';

  @override
  String get insertPosition => 'Позиция вставки:';

  @override
  String afterFrame(int frame) {
    return 'После кадра $frame';
  }

  @override
  String get effectParameters => 'Параметры эффекта';

  @override
  String get editParameters => 'Редактировать параметры';

  @override
  String get effectParametersBaseNote => 'Текущие настройки эффекта будут использованы как основа анимации';

  @override
  String get editBaseParameters => 'Редактировать базовые параметры';

  @override
  String get applyAndRegenerate => 'Применить и пересоздать';

  @override
  String get animationFrameGenerator => 'Генератор кадров анимации';

  @override
  String get animationGeneratorHelpIntro =>
      'Этот инструмент создаёт несколько кадров анимации, применяя выбранный эффект с разными временными параметрами.\n';

  @override
  String get animationHelpDuration => '• Длительность: общая длина анимации в секундах';

  @override
  String get animationHelpFps => '• FPS: кадров в секунду (выше = плавнее, но больше кадров)';

  @override
  String get animationHelpPingPong => '• Пинг-понг: воспроизводит вперёд, затем назад';

  @override
  String get animationHelpInterpolation => '• Параметры эффекта интерполируются во времени для плавной анимации';

  @override
  String get tips => 'Советы:';

  @override
  String get animationTipLowerFps => '• Для тестов начинайте с меньшего FPS';

  @override
  String get animationTipUsePreview => '• Используйте предпросмотр перед генерацией';

  @override
  String get animationTipLongerDurations => '• Большая длительность лучше подходит для медленных эффектов';

  @override
  String effectFrameName(int index) {
    return 'Кадр эффекта $index';
  }

  @override
  String effectAnimationName(int index) {
    return 'Анимация эффекта $index';
  }

  @override
  String effectAnimationReturnName(int index) {
    return 'Анимация эффекта $index (возврат)';
  }

  @override
  String generatedAnimationFrames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создано $count кадра анимации',
      many: 'Создано $count кадров анимации',
      few: 'Создано $count кадра анимации',
      one: 'Создан 1 кадр анимации',
      zero: 'Создано 0 кадров анимации',
    );
    return '$_temp0!';
  }

  @override
  String get viewTimeline => 'Открыть таймлайн';

  @override
  String featureBullet(String feature) {
    return '• $feature';
  }

  @override
  String defaultLayerName(int index) {
    return 'Слой $index';
  }

  @override
  String get select => 'Выбрать';

  @override
  String get menu => 'Меню';

  @override
  String get adjustOpacity => 'Настроить прозрачность';

  @override
  String get adjustLayerOpacity => 'Настроить прозрачность слоя';

  @override
  String get addToTemplate => 'Добавить в шаблон';

  @override
  String get editLayer => 'Редактировать слой';

  @override
  String get layerName => 'Название слоя';

  @override
  String get backgroundShort => 'ФОН';

  @override
  String get reference => 'Референс';

  @override
  String get reset => 'Сброс';

  @override
  String get fit => 'Вписать';

  @override
  String get removeBackgroundImage => 'Удалить фоновое изображение';

  @override
  String get removeBackgroundImageMessage => 'Вы уверены, что хотите удалить фоновое изображение?';

  @override
  String get themeSelector => 'Выбор темы';

  @override
  String unlockThemeTitle(String themeName) {
    return 'Разблокировать тему $themeName';
  }

  @override
  String get watchAdToUnlockTheme => 'Посмотрите видеорекламу, чтобы разблокировать эту тему.';

  @override
  String themeUnlocked(String themeName) {
    return 'Тема $themeName разблокирована!';
  }

  @override
  String themeShowcaseTitle(String themeName) {
    return 'Тема: $themeName';
  }

  @override
  String get primaryColors => 'Основные цвета';

  @override
  String get primary => 'Основной';

  @override
  String get primaryVariant => 'Вариант основного';

  @override
  String get onPrimary => 'На основном';

  @override
  String get accent => 'Акцент';

  @override
  String get onAccent => 'На акценте';

  @override
  String get backgroundColors => 'Цвета фона';

  @override
  String get background => 'Фон';

  @override
  String get surface => 'Поверхность';

  @override
  String get surfaceVariant => 'Вариант поверхности';

  @override
  String get textColors => 'Цвета текста';

  @override
  String get textPrimary => 'Основной текст';

  @override
  String get textSecondary => 'Вторичный текст';

  @override
  String get textDisabled => 'Отключённый текст';

  @override
  String get utilityColors => 'Служебные цвета';

  @override
  String get error => 'Ошибка';

  @override
  String get success => 'Успех';

  @override
  String get warning => 'Предупреждение';

  @override
  String get uiElements => 'Элементы UI';

  @override
  String get elevated => 'Elevated';

  @override
  String get filled => 'Filled';

  @override
  String get outlined => 'Outlined';

  @override
  String get text => 'Text';

  @override
  String get inputField => 'Поле ввода';

  @override
  String get enterText => 'Введите текст';

  @override
  String previewingTheme(String themeName) {
    return 'Предпросмотр: $themeName';
  }

  @override
  String currentTheme(String themeName) {
    return 'Текущая: $themeName';
  }

  @override
  String get unlockPremiumThemes => 'Разблокируйте премиум-темы';

  @override
  String get getAccessToAllThemesWithPro => 'Получите доступ ко всем темам с Pro';

  @override
  String get flagship => 'Флагманские';

  @override
  String get free => 'Бесплатно';

  @override
  String get freeThemes => 'Бесплатные темы';

  @override
  String get premiumThemes => 'Премиум-темы';

  @override
  String get apply => 'Применить';

  @override
  String importedFileAsNewLayer(String fileName) {
    return 'Файл \"$fileName\" импортирован как новый слой';
  }

  @override
  String get importAsepriteFile => 'Импорт файла Aseprite';

  @override
  String howImportAsepriteFile(String fileName) {
    return 'Как импортировать \"$fileName\"?';
  }

  @override
  String importedFirstLayerFromFile(String fileName) {
    return 'Первый слой из \"$fileName\" импортирован';
  }

  @override
  String get importAsLayer => 'Импортировать как слой';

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
  String get openAsProject => 'Открыть как проект';

  @override
  String get copyFrame => 'Копировать кадр';

  @override
  String get addFrame => 'Добавить кадр';

  @override
  String get deleteFrame => 'Удалить кадр';

  @override
  String get collapse => 'Свернуть';

  @override
  String get expand => 'Развернуть';

  @override
  String get addState => 'Добавить состояние';

  @override
  String get copyState => 'Копировать состояние';

  @override
  String get addAnimationState => 'Добавить состояние анимации';

  @override
  String get stateName => 'Название состояния';

  @override
  String get columns => 'Столбцы';

  @override
  String get tileModeTooltip => 'Режим плитки - предпросмотр бесшовного повтора';

  @override
  String get settingsStylusMode => 'Настройки (режим стилуса)';

  @override
  String get onionSkinTooltip => 'Onion Skin (долгое нажатие для прозрачности)';

  @override
  String get sprayPaintToolDescription => 'Создаёт эффект аэрозоля с частицами';

  @override
  String get lineToolDescription => 'Рисует прямые линии между двумя точками';

  @override
  String get circleToolDescription => 'Рисует идеальные круги и эллипсы';

  @override
  String get rectangleToolDescription => 'Рисует прямоугольники и квадраты';

  @override
  String get triangleToolDescription => 'Рисует треугольники';

  @override
  String get diamondToolDescription => 'Рисует ромбы';

  @override
  String get hexagonToolDescription => 'Рисует шестиугольники';

  @override
  String get heartToolDescription => 'Рисует сердца';

  @override
  String get arrowToolDescription => 'Рисует стрелки';

  @override
  String get lightningToolDescription => 'Рисует молнии';

  @override
  String get crossToolDescription => 'Рисует кресты или плюсы';

  @override
  String get spiralToolDescription => 'Рисует спирали';

  @override
  String get cloudToolDescription => 'Рисует облака';

  @override
  String get penToolDescription => 'Продвинутый инструмент свободного рисования';

  @override
  String get rectangleSelectToolDescription => 'Выделяет прямоугольную область';

  @override
  String get ellipseSelectToolDescription => 'Выделяет эллиптическую область';

  @override
  String get lassoToolDescription => 'Свободное выделение';

  @override
  String get magicWandToolDescription => 'Выделяет смежные пиксели по цвету';

  @override
  String get curve => 'Кривая';

  @override
  String get curveToolDescription => 'Рисует плавные кривые линии';

  @override
  String get move => 'Перемещение';

  @override
  String get moveToolDescription => 'Перемещает и перетаскивает элементы';

  @override
  String get restore => 'Восстановить';

  @override
  String get purchaseFailed => 'Покупка не удалась';

  @override
  String get proAccessActiveExclaim => 'Pro доступ активен!';

  @override
  String temporaryProTimeRemaining(int minutes, int seconds) {
    return 'Осталось времени: $minutes мин $seconds сек';
  }

  @override
  String get tryProForFreeExclaim => 'Попробуйте Pro бесплатно!';

  @override
  String get watchAdUnlockProOneHour =>
      'Посмотрите рекламу, чтобы разблокировать функции Pro на 1 час. Вы сами решаете, когда начать каждый ролик.';

  @override
  String temporaryProAdsCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Пройдено: $completed/$total роликов',
      one: 'Пройдено: $completed/$total ролик',
    );
    return '$_temp0';
  }

  @override
  String get loadingNextAd => 'Загрузка следующей рекламы...';

  @override
  String adCompletedStartNext(int completed, int total) {
    return 'Ролик просмотрен: $completed/$total. Начните следующий, когда он будет готов.';
  }

  @override
  String get unlockPremiumPixelCreation => 'Откройте премиум-создание пиксель-арта';

  @override
  String get oneTimePurchaseTryAdsFirst => 'Разовая покупка • Без подписки • Сначала попробуйте с рекламой';

  @override
  String get featureProjects => 'Проекты';

  @override
  String get featureCanvasSize => 'Размер холста';

  @override
  String get featureToolsEffects => 'Инструменты и эффекты';

  @override
  String get featureExportFormats => 'Форматы экспорта';

  @override
  String get featureTryProFeatures => 'Попробовать функции Pro';

  @override
  String get featureAds => 'Реклама';

  @override
  String freeProjectsCount(int count) {
    return '$count проектов';
  }

  @override
  String get unlimitedProjects => 'Неограниченное количество проектов';

  @override
  String freeCanvasSizeUpTo(int size) {
    return 'До $size×$size пикселей';
  }

  @override
  String get proCanvasSizeUpTo => 'До 1024×1024 пикселей';

  @override
  String get basicTools => 'Базовые инструменты';

  @override
  String get advancedToolsEffectsTemplates => 'Продвинутые инструменты, эффекты и шаблоны';

  @override
  String get pngJpegFormats => 'PNG, JPEG';

  @override
  String get allFormatsVideoGif => 'Все форматы, включая видео и GIF';

  @override
  String get watchAdsForTemporaryAccess => 'Смотрите рекламу для временного доступа';

  @override
  String get unlimitedAccess => 'Неограниченный доступ';

  @override
  String get watchAdsForProFeatures => 'Смотрите рекламу для функций Pro';

  @override
  String get noAds => 'Без рекламы';

  @override
  String get freeVsProFeatures => 'Free и Pro: сравнение функций';

  @override
  String get featureColumnHeader => 'Функция';

  @override
  String get proColumnHeader => 'Pro';

  @override
  String get chooseYourPlan => 'Выберите план';

  @override
  String get agreeToTermsAndPrivacy =>
      'Продолжая, вы соглашаетесь с Условиями использования и Политикой конфиденциальности.';

  @override
  String get termsOfService => 'Условия использования';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get oneTimePurchaseLifetimeAccess => 'Разовая покупка • Без повторных списаний • Пожизненный доступ';

  @override
  String get continueWithFree => 'Продолжить бесплатно';

  @override
  String get bestValue => 'ВЫГОДНО';

  @override
  String get unlockUnlimitedProjects => 'Разблокировать неограниченные проекты';

  @override
  String get unlockLargerCanvasSizes => 'Разблокировать больший размер холста';

  @override
  String get unlockAllExportFormats => 'Разблокировать все форматы экспорта';

  @override
  String get unlockAdvancedTools => 'Разблокировать продвинутые инструменты';

  @override
  String get enableCloudBackup => 'Включить облачное резервное копирование';

  @override
  String get removeWatermark => 'Убрать водяной знак';

  @override
  String get getPrioritySupport => 'Получить приоритетную поддержку';

  @override
  String get unlockSpecialEffects => 'Разблокировать специальные эффекты';

  @override
  String get unlockTemplates => 'Разблокировать шаблоны';

  @override
  String get unlockProTheme => 'Разблокировать Pro тему';

  @override
  String get upgradePromptMaxProjectsSubtitle =>
      'Вы достигли лимита проектов бесплатного плана • Посмотрите рекламу для временного доступа или купите Pro';

  @override
  String get upgradePromptMaxCanvasSizeSubtitle =>
      'Создавайте пиксель-арт в более высоком разрешении • Сначала попробуйте с рекламой';

  @override
  String get upgradePromptExportFormatsSubtitle =>
      'Экспортируйте работы в большем количестве форматов • Посмотрите рекламу для временного доступа';

  @override
  String get upgradePromptAdvancedToolsSubtitle =>
      'Доступ к премиум-инструментам и эффектам • Попробуйте с видеорекламой';

  @override
  String get upgradePromptCloudBackupSubtitle => 'Никогда не теряйте свои пиксельные работы';

  @override
  String get upgradePromptNoWatermarkSubtitle => 'Экспортируйте чистые работы без водяных знаков';

  @override
  String get upgradePromptPrioritySupportSubtitle => 'Получайте более быструю поддержку по любым вопросам';

  @override
  String get plansTitle => 'Тарифы';

  @override
  String get planPro => 'Pro';

  @override
  String get planUltimate => 'Ultimate';

  @override
  String get freePlanDescription => 'Базовое создание пиксель-арта';

  @override
  String get proPlanDescription => 'Все инструменты и функции, разовая покупка';

  @override
  String get ultimatePlanDescription => 'Всё навсегда, включая будущие паки эффектов';

  @override
  String get ultimateUpgradeDescription => 'Улучшите Pro и откройте всё навсегда';

  @override
  String get offerStarterEffects => 'Стартовые эффекты из каждой категории';

  @override
  String get offerAllToolsTemplates => 'Все инструменты и шаблоны';

  @override
  String get offerBasicFiltersPack => 'Пак эффектов «Базовые фильтры»';

  @override
  String get offerNoWatermarks => 'Без водяных знаков';

  @override
  String get offerEverythingInPro => 'Всё, что есть в Pro';

  @override
  String get offerAllEffectPacks => 'Все паки эффектов — текущие и будущие';

  @override
  String get offerCloudSync => 'Облачная синхронизация и бэкап';

  @override
  String getPlan(String plan) {
    return 'Получить $plan';
  }

  @override
  String get upgradeToUltimate => 'Перейти на Ultimate';

  @override
  String currentPlan(String plan) {
    return 'Ваш тариф: $plan';
  }

  @override
  String get ultimateOwnedSubtitle => 'Всё открыто. Спасибо за поддержку!';

  @override
  String get proOwnedSubtitle => 'Перейдите на Ultimate, чтобы получить все паки эффектов и облачную синхронизацию.';

  @override
  String get planComparisonTitle => 'Сравнение тарифов';

  @override
  String get featureEffectPacks => 'Паки эффектов';

  @override
  String get effectsStarterSet => 'Стартовый набор';

  @override
  String get effectsPlusBasicFilters => '+ Базовые фильтры';

  @override
  String get effectsAllIncludingFuture => 'Все, включая будущие';

  @override
  String get cloudAddonAvailable => 'Дополнение';

  @override
  String get effectIncludedInPro => 'Этот эффект входит в Pro и Ultimate.';

  @override
  String get effectIncludedInUltimate =>
      'Этот эффект входит в премиум-пак. Ultimate открывает все паки, включая будущие.';

  @override
  String get viewPlans => 'Посмотреть тарифы';

  @override
  String get promoBannerSubtitle => 'Все инструменты, безлимитные проекты и паки эффектов';

  @override
  String get effectStoreTitle => 'Магазин эффектов';

  @override
  String get effectPackOwned => 'Куплено';

  @override
  String get effectPackIncludedInPro => 'В Pro';

  @override
  String effectPackBuyFor(String price) {
    return 'Купить за $price';
  }

  @override
  String get effectPackUnavailable => 'Пока недоступно';

  @override
  String get effectStoreUltimateTitle => 'Все паки сразу — в Ultimate';

  @override
  String get effectStoreUltimateSubtitle => 'Включая будущие паки, облачную синхронизацию и все функции Pro';

  @override
  String get effectStoreAllUnlocked => 'Все паки эффектов открыты';

  @override
  String effectPackPurchased(String pack) {
    return 'Пак «$pack» открыт!';
  }

  @override
  String get getPack => 'Получить пак';

  @override
  String get browseEffectPacks => 'Или купите отдельные паки эффектов';

  @override
  String effectLockedTooltip(String pack) {
    return 'Закрыто: получите пак «$pack», чтобы редактировать';
  }

  @override
  String get packNameFree => 'Бесплатный набор';

  @override
  String get packDescFree => 'Понемногу из каждой категории';

  @override
  String get packNameBasicFilters => 'Базовые фильтры';

  @override
  String get packDescBasicFilters => 'Размытие, резкость, дизеринг, палитры и ретро-экраны';

  @override
  String get packNameArtistic => 'Художественные стили';

  @override
  String get packDescArtistic => 'Акварель, масло, гравюра, комиксы и печатные техники';

  @override
  String get packNameMaterials => 'Материалы и текстуры';

  @override
  String get packDescMaterials => 'Дерево, металл, камень, лёд, ржавчина и другие поверхности';

  @override
  String get packNameWorldGenerators => 'Генераторы миров';

  @override
  String get packDescWorldGenerators => 'Горы, леса, океаны, города и подземелья в одно касание';

  @override
  String get packNameLightingDistortion => 'Свет и искажения';

  @override
  String get packDescLightingDistortion => 'Лучи света, сияния, ореолы, глитчи и размытие движения';

  @override
  String get packNameMotion => 'Движение';

  @override
  String get packDescMotion => 'Пульсация, волна, парение, тряска, растворение и другие анимации';

  @override
  String get packNameVfxNature => 'VFX: природа и погода';

  @override
  String get packDescVfxNature => 'Огонь, дождь, снег, водопады, светлячки и слизь';

  @override
  String get packNameVfxMagic => 'VFX: магия и тёмное фэнтези';

  @override
  String get packDescVfxMagic => 'Ауры, порталы, руны, духи и древние ужасы';

  @override
  String get packNameVfxAction => 'VFX: экшен и фантастика';

  @override
  String get packDescVfxAction => 'Взрывы, молнии, щиты, двигатели и эффекты ударов';

  @override
  String get storeTabPacks => 'Паки';

  @override
  String get storeTabQuests => 'Задания';

  @override
  String get dailyQuestsTitle => 'Ежедневные задания';

  @override
  String get starterQuestsTitle => 'Первые шаги';

  @override
  String get questClaim => 'Забрать';

  @override
  String get questClaimed => 'Готово';

  @override
  String questRewardEffect(String effect) {
    return '+ $effect';
  }

  @override
  String streakTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Серия: $days дня',
      many: 'Серия: $days дней',
      few: 'Серия: $days дня',
      one: 'Серия: $days день',
    );
    return '$_temp0';
  }

  @override
  String streakNextReward(int days, int coins) {
    return 'Следующая награда на $days-й день: +$coins крист.';
  }

  @override
  String watchAdForCoins(int coins) {
    return 'Посмотреть рекламу: +$coins крист.';
  }

  @override
  String adsLeftToday(int count) {
    return 'Осталось сегодня: $count';
  }

  @override
  String unlockForCoins(int coins) {
    return 'Открыть за $coins крист.';
  }

  @override
  String get notEnoughCoins => 'Недостаточно кристаллов. Выполняйте задания, чтобы заработать.';

  @override
  String unlockEffectConfirm(String effect, int coins) {
    return 'Открыть «$effect» за $coins крист.?';
  }

  @override
  String get tryPackForAnHour => 'Попробовать 1 час (реклама)';

  @override
  String get packTrialActive => 'Пробный доступ';

  @override
  String questCompletedToast(String quest) {
    return 'Задание выполнено: $quest';
  }

  @override
  String streakRewardToast(int days, int coins) {
    return 'Серия $days дн.! +$coins крист.';
  }

  @override
  String effectUnlocked(String effect) {
    return 'Эффект «$effect» открыт!';
  }

  @override
  String get openAction => 'Открыть';

  @override
  String get unlockAction => 'Открыть';

  @override
  String get walletTooltip => 'Ваши кристаллы — зарабатывайте их, выполняя задания';

  @override
  String questProjectCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создайте $count проекта',
      many: 'Создайте $count проектов',
      few: 'Создайте $count проекта',
      one: 'Создайте $count проект',
    );
    return '$_temp0';
  }

  @override
  String questStrokeCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нарисуйте $count штриха',
      many: 'Нарисуйте $count штрихов',
      few: 'Нарисуйте $count штриха',
      one: 'Нарисуйте $count штрих',
    );
    return '$_temp0';
  }

  @override
  String questLayerAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавьте $count слоя',
      many: 'Добавьте $count слоёв',
      few: 'Добавьте $count слоя',
      one: 'Добавьте $count слой',
    );
    return '$_temp0';
  }

  @override
  String questFrameAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавьте $count кадра анимации',
      many: 'Добавьте $count кадров анимации',
      few: 'Добавьте $count кадра анимации',
      one: 'Добавьте $count кадр анимации',
    );
    return '$_temp0';
  }

  @override
  String questEffectAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Примените $count эффекта',
      many: 'Примените $count эффектов',
      few: 'Примените $count эффекта',
      one: 'Примените $count эффект',
    );
    return '$_temp0';
  }

  @override
  String questAnimationGenerated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сгенерируйте $count анимации эффектов',
      many: 'Сгенерируйте $count анимаций эффектов',
      few: 'Сгенерируйте $count анимации эффектов',
      one: 'Сгенерируйте $count анимацию эффекта',
    );
    return '$_temp0';
  }

  @override
  String questImageExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспортируйте $count изображения',
      many: 'Экспортируйте $count изображений',
      few: 'Экспортируйте $count изображения',
      one: 'Экспортируйте $count изображение',
    );
    return '$_temp0';
  }

  @override
  String questAnimationExported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспортируйте $count анимации',
      many: 'Экспортируйте $count анимаций',
      few: 'Экспортируйте $count анимации',
      one: 'Экспортируйте $count анимацию',
    );
    return '$_temp0';
  }

  @override
  String questProjectImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортируйте $count проекта',
      many: 'Импортируйте $count проектов',
      few: 'Импортируйте $count проекта',
      one: 'Импортируйте $count проект',
    );
    return '$_temp0';
  }

  @override
  String questProjectPublished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Опубликуйте $count проекта',
      many: 'Опубликуйте $count проектов',
      few: 'Опубликуйте $count проекта',
      one: 'Опубликуйте $count проект',
    );
    return '$_temp0';
  }

  @override
  String gemsReward(int count) {
    return '+$count крист.';
  }

  @override
  String get managePurchases => 'Управление покупками';

  @override
  String get achievementsTitle => 'Достижения';

  @override
  String questTemplateUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используйте $count шаблона',
      many: 'Используйте $count шаблонов',
      few: 'Используйте $count шаблона',
      one: 'Используйте $count шаблон',
    );
    return '$_temp0';
  }

  @override
  String questImageImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортируйте $count изображения',
      many: 'Импортируйте $count изображений',
      few: 'Импортируйте $count изображения',
      one: 'Импортируйте $count изображение',
    );
    return '$_temp0';
  }

  @override
  String questAnimationStateAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Создайте $count состояния анимации',
      many: 'Создайте $count состояний анимации',
      few: 'Создайте $count состояния анимации',
      one: 'Создайте $count состояние анимации',
    );
    return '$_temp0';
  }

  @override
  String get challengesTitle => 'Челленджи';

  @override
  String get challengeCadenceDaily => 'Ежедневный';

  @override
  String get challengeCadenceWeekly => 'Еженедельный';

  @override
  String get challengeCadenceMonthly => 'Ежемесячный';

  @override
  String get challengeCadenceSeasonal => 'Сезонный';

  @override
  String challengeEndsIn(String time) {
    return 'До конца: $time';
  }

  @override
  String durationDaysHours(int days, int hours) {
    return '$days д $hours ч';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String challengeEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count работы',
      many: '$count работ',
      few: '$count работы',
      one: '$count работа',
      zero: 'Пока нет работ',
    );
    return '$_temp0';
  }

  @override
  String get challengeJoined => 'Вы участвуете';

  @override
  String get challengeTopPrize => 'Главный приз';

  @override
  String get challengeHowToJoin => 'Как участвовать';

  @override
  String get challengeJoinSteps => 'Нарисуйте работу на тему и опубликуйте её в сообществе с этим тегом.';

  @override
  String get challengeCopyTag => 'Скопировать тег';

  @override
  String get challengeTagCopied => 'Тег скопирован';

  @override
  String get challengeRewards => 'Награды';

  @override
  String get challengeParticipationReward => 'За участие';

  @override
  String challengePlace(int place) {
    return '$place место';
  }

  @override
  String get challengeEffectPackReward => '+ пак эффектов';

  @override
  String get challengeStartDrawing => 'Начать рисовать';

  @override
  String get challengeTagsLabel => 'Участвовать в челлендже';

  @override
  String get challengeEntryPublicOnly => 'Участвовать в челленджах могут только публичные проекты.';

  @override
  String get challengeEntryOldProjectHint => 'Проекты, впервые опубликованные до начала челленджа, в нём не участвуют.';

  @override
  String challengeStartsIn(String time) {
    return 'Начало через $time';
  }

  @override
  String get challengeStatusJudging => 'Выбираем победителей';

  @override
  String challengeResultsBy(String date) {
    return 'Итоги до $date';
  }

  @override
  String get challengeStatusCompleted => 'Завершён';

  @override
  String get challengeStatusCancelled => 'Отменён';

  @override
  String get challengeRulesTitle => 'Правила';

  @override
  String challengeRuleMaxEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До $count работ на человека',
      many: 'До $count работ на человека',
      few: 'До $count работ на человека',
      one: 'До $count работы на человека',
    );
    return '$_temp0';
  }

  @override
  String get challengeRuleStartsAfter => 'Только проекты, впервые опубликованные после начала челленджа';

  @override
  String challengeRuleRequiredPack(String pack) {
    return 'Используйте хотя бы один эффект из пака «$pack»';
  }

  @override
  String get challengeYourEntries => 'Ваши работы';

  @override
  String challengeEntryNumber(int number) {
    return 'Работа $number';
  }

  @override
  String get challengeEntryPending => 'На проверке';

  @override
  String get challengeEntryAccepted => 'Принята';

  @override
  String get challengeEntryRejected => 'Отклонена';

  @override
  String get challengeEntryWithdrawn => 'Отозвана';

  @override
  String get challengeEntryWinner => 'Победитель';

  @override
  String get challengeWinnersTitle => 'Победители';

  @override
  String get challengeMention => 'Почётное упоминание';

  @override
  String get challengeEntriesTitle => 'Работы участников';

  @override
  String get challengeSortRecent => 'Новые';

  @override
  String get challengeNoEntriesYet => 'Работ пока нет. Будьте первым!';

  @override
  String get challengeLoadFailed => 'Не удалось загрузить челлендж';

  @override
  String get challengeEntriesLoadFailed => 'Не удалось загрузить работы';

  @override
  String challengeEnteredToast(String tags) {
    return 'Вы участвуете в $tags! Рисунок появится в галерее после быстрой проверки.';
  }

  @override
  String challengeWarningNotActive(String tag) {
    return '$tag сейчас не принимает работы.';
  }

  @override
  String challengeWarningNotPublic(String tag) {
    return 'Сделайте проект публичным, чтобы участвовать в $tag.';
  }

  @override
  String challengeWarningBeforeStart(String tag) {
    return 'В $tag участвуют только рисунки, опубликованные после его начала. Опубликуйте новый рисунок.';
  }

  @override
  String challengeWarningLimit(String tag) {
    return 'Вы достигли лимита работ для $tag.';
  }

  @override
  String get challengeWarningNotEligible => 'Ваш аккаунт сейчас не может участвовать в челленджах.';

  @override
  String serverRewardGems(int gems) {
    return '+$gems крист.';
  }

  @override
  String serverRewardParticipationTitle(String challenge) {
    return 'Спасибо за участие в $challenge!';
  }

  @override
  String serverRewardPlacementTitle(String challenge) {
    return 'Вы заняли место в $challenge!';
  }

  @override
  String serverRewardMentionTitle(String challenge) {
    return 'Почётное упоминание в $challenge!';
  }

  @override
  String get serverRewardGiftTitle => 'Вы получили награду';

  @override
  String get myChallengeEntriesEmpty =>
      'Вы ещё не участвовали в челленджах. Добавьте тег челленджа при публикации рисунка.';

  @override
  String get myChallengeEntriesLoadFailed => 'Не удалось загрузить ваши работы';

  @override
  String get challengeCompetition => 'Соревнование';

  @override
  String get challengeRuleCompetition => 'Соревнование: победителей выберут после окончания';

  @override
  String get challengeRuleNoWinners => 'Без победителей: награду получает каждая принятая работа';

  @override
  String get challengeRuleJustForFun => 'Без победителей и наград, просто для удовольствия';

  @override
  String get challengeAcceptedEntryReward => 'За принятую работу';

  @override
  String get challengeYourReward => 'Ваша награда';

  @override
  String get challengeClaimReward => 'Забрать';

  @override
  String get challengeRewardClaimed => 'Получено';

  @override
  String get challengeRewardPrize => 'Приз';

  @override
  String get challengeRewardAfterReview => 'Вы получите её, когда работу примут';

  @override
  String get challengeRewardAfterResults => 'Начислим, когда объявят победителей';

  @override
  String get challengeRewardSoon => 'Уже в пути, загляните через минуту';

  @override
  String get challengeRewardClaimFailed => 'Не удалось забрать награду. Попробуйте ещё раз.';

  @override
  String get feedback_chat_title => 'Ваш отзыв';

  @override
  String get feedback_chat_new_feedback => 'Новый отзыв';

  @override
  String get feedback_chat_submitted => 'Отзыв отправлен';

  @override
  String get feedback_chat_intro =>
      'Спасибо! Хотите что-то добавить? Пишите здесь. Мы читаем каждое сообщение и отвечаем в этом чате.';

  @override
  String get feedback_chat_hint => 'Напишите сообщение…';

  @override
  String get feedback_chat_send => 'Отправить';

  @override
  String get feedback_chat_closed => 'Этот разговор закрыт. Новое сообщение откроет его снова.';

  @override
  String get feedback_chat_load_failed => 'Не удалось загрузить сообщения';

  @override
  String get feedback_chat_send_failed => 'Не удалось отправить сообщение. Попробуйте ещё раз.';

  @override
  String get feedback_chat_team => 'Команда Picell';

  @override
  String get feedback_reply_toast => 'Новый ответ на ваш отзыв';

  @override
  String get feedback_reply_open => 'Открыть';

  @override
  String get deleteAlsoFromCloud => 'Удалить и из сообщества';

  @override
  String get deleteAlsoFromCloudHint => 'Опубликованная версия будет удалена вместе с лайками и комментариями.';

  @override
  String questFillUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используйте заливку $count раза',
      many: 'Используйте заливку $count раз',
      few: 'Используйте заливку $count раза',
      one: 'Используйте заливку $count раз',
    );
    return '$_temp0';
  }

  @override
  String questShapeDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нарисуйте $count фигуры',
      many: 'Нарисуйте $count фигур',
      few: 'Нарисуйте $count фигуры',
      one: 'Нарисуйте $count фигуру',
    );
    return '$_temp0';
  }

  @override
  String questProjectLiked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поставьте лайк $count проекта в сообществе',
      many: 'Поставьте лайк $count проектам в сообществе',
      few: 'Поставьте лайк $count проектам в сообществе',
      one: 'Поставьте лайк $count проекту в сообществе',
    );
    return '$_temp0';
  }

  @override
  String questChallengeEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Примите участие в $count челленджа',
      many: 'Примите участие в $count челленджах',
      few: 'Примите участие в $count челленджах',
      one: 'Примите участие в $count челлендже',
    );
    return '$_temp0';
  }

  @override
  String questOldProjectStroke(int count) {
    return 'Вернитесь к проекту старше недели: $count штрихов';
  }

  @override
  String get questTierEasy => 'Лёгкое';

  @override
  String get questTierMedium => 'Среднее';

  @override
  String get questTierHard => 'Сложное';

  @override
  String get questBonusTitle => 'Бонусное задание';

  @override
  String get questBonusHint => 'Необязательно: немного больше усилий — немного больше награды';

  @override
  String get dailyBonusTitle => 'Все три выполнены';

  @override
  String get dailyBonusHint => 'Заберите все три задания дня и получите бонус';

  @override
  String get questReroll => 'Заменить задание';

  @override
  String questRerollsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count замены на сегодня',
      many: 'Осталось $count замен на сегодня',
      few: 'Осталось $count замены на сегодня',
      one: 'Осталась $count замена на сегодня',
      zero: 'Замен на сегодня не осталось',
    );
    return '$_temp0';
  }

  @override
  String loginCycleTomorrow(int coins) {
    return 'Завтра: +$coins крист.';
  }

  @override
  String get loginCycleGrace => 'Пропустили день? Один пропуск в неделю не прервёт серию.';

  @override
  String questDailyQuestClaimed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выполните $count задания дня',
      many: 'Выполните $count заданий дня',
      few: 'Выполните $count задания дня',
      one: 'Выполните $count задание дня',
    );
    return '$_temp0';
  }

  @override
  String get weeklyQuestsTitle => 'Задания недели';

  @override
  String weeklyResetsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Новые задания через $days дня',
      many: 'Новые задания через $days дней',
      few: 'Новые задания через $days дня',
      one: 'Новые задания через $days день',
    );
    return '$_temp0';
  }

  @override
  String get weeklyBonusTitle => 'Все задания недели выполнены';

  @override
  String get weeklyBonusHint => 'Заберите все три задания недели и получите бонус';

  @override
  String get welcomeBackTitle => 'С возвращением!';

  @override
  String get welcomeBackHint => 'Сегодня задания дня дают вдвое больше.';

  @override
  String savingsGoalTitle(String pack) {
    return 'Копите на $pack';
  }

  @override
  String savingsGoalEta(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '≈ $days дня в вашем темпе',
      many: '≈ $days дней в вашем темпе',
      few: '≈ $days дня в вашем темпе',
      one: '≈ $days день в вашем темпе',
    );
    return '$_temp0';
  }

  @override
  String get savingsGoalReady => 'Хватает — открывайте!';

  @override
  String get savingsGoalNoPace => 'Выполните несколько заданий, чтобы увидеть срок';

  @override
  String get savingsGoalPick => 'Выберите пак, на который копить';

  @override
  String get savingsGoalPickAction => 'Выбрать';

  @override
  String get savingsGoalSet => 'Копить на этот пак';

  @override
  String get savingsGoalActive => 'Ваша цель накопления';

  @override
  String packPriceCredit(int coins) {
    return '−$coins за эффекты, которые у вас есть';
  }

  @override
  String get packFirstDiscount => 'Первый пак −40%';

  @override
  String get featured => 'Избранное';

  @override
  String get forks => 'Форки';

  @override
  String forksCount(int count) {
    return 'Форки ($count)';
  }

  @override
  String moreByUser(String username) {
    return 'Ещё от $username';
  }

  @override
  String get unknownArtist => 'Неизвестный автор';

  @override
  String shareProjectMessage(String title, String author) {
    return 'Посмотрите этот потрясающий проект пиксель-арта: $title\nАвтор: $author';
  }

  @override
  String relativeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String relativeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String relativeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String relativeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String get remixProject => 'Ремикс';

  @override
  String get previousProject => 'Предыдущий проект';

  @override
  String get nextProject => 'Следующий проект';

  @override
  String get effectApplyingToLayers => 'Применяется к слоям';

  @override
  String get effectAddLayer => 'Добавить слой';

  @override
  String get effectLayersCombined => 'Вместе';

  @override
  String get effectLayersSeparate => 'Раздельно';

  @override
  String get effectLayersCombinedHint =>
      'Слои преобразуются вместе как одно изображение. Результат объединяется на верхнем слое.';

  @override
  String get effectLayersSeparateHint => 'Каждый слой преобразуется отдельно с одинаковыми настройками.';

  @override
  String get effectPrimaryLayerLocked => 'Редактируемый слой нельзя убрать.';

  @override
  String get effectLayersCombinedKeepHint => 'Слои двигаются вместе как одно изображение и остаются на своих слоях.';

  @override
  String rigBoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count костей',
      many: '$count костей',
      few: '$count кости',
      one: '$count кость',
    );
    return '$_temp0';
  }

  @override
  String rigLayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слоя',
      many: '$count слоёв',
      few: '$count слоя',
      one: '$count слой',
    );
    return '$_temp0';
  }

  @override
  String get rigNothingKeyed => 'Сначала поверните кость или сдвиньте цель IK: ключей пока нет.';

  @override
  String get rigPreviewFailed => 'Не удалось создать предпросмотр.';

  @override
  String get rigDiscardTitle => 'Отменить изменения рига?';

  @override
  String get rigDiscardBody => 'Внесённые в риг изменения не будут сохранены.';

  @override
  String get rigKeepEditing => 'Продолжить';

  @override
  String get rigDiscard => 'Отменить';

  @override
  String rigSkeletonAdded(String name, int bones, int bound) {
    String _temp0 = intl.Intl.pluralLogic(
      bones,
      locale: localeName,
      other: '$bones костей',
      many: '$bones костей',
      few: '$bones кости',
      one: '$bones кость',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bound,
      locale: localeName,
      other: ', привязано $bound слоя по имени',
      many: ', привязано $bound слоёв по имени',
      few: ', привязано $bound слоя по имени',
      one: ', привязан $bound слой по имени',
      zero: '',
    );
    return '$name добавлен: $_temp0$_temp1.';
  }

  @override
  String rigNoBonesForMotion(String name, String examples) {
    return 'Нет костей для «$name». Назовите их как $examples или добавьте готовый скелет в режиме настройки.';
  }

  @override
  String get rigSelectBoneFirst => 'Сначала выберите кость.';

  @override
  String get rigSelectBoneFirstShort => 'Сначала выберите кость';

  @override
  String rigMotionApplied(String name, int matched, int missing) {
    String _temp0 = intl.Intl.pluralLogic(
      matched,
      locale: localeName,
      other: '$matched костей',
      many: '$matched костей',
      few: '$matched кости',
      one: '$matched кость',
    );
    String _temp1 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: ' (не найдено: $missing)',
      zero: '',
    );
    return '«$name» применена: $_temp0$_temp1. Отмена вернёт прежнюю анимацию.';
  }

  @override
  String get rigTitle => 'Риг';

  @override
  String get rigBonesAndLayers => 'Кости и слои';

  @override
  String get rigModeSetup => 'Настройка';

  @override
  String get rigModeAnimate => 'Анимация';

  @override
  String get rigToolSelectAnimate => 'Выбрать кость (V)';

  @override
  String get rigToolSelectSetup => 'Выбор и перемещение костей (V)';

  @override
  String get rigToolDraw => 'Нарисовать кость (B)';

  @override
  String get rigToolPaint => 'Закрасить, что двигает выбранная кость (P)';

  @override
  String get rigAddSkeleton => 'Добавить готовый скелет';

  @override
  String get rigToolRotate => 'Повернуть кость (R)';

  @override
  String get rigToolMove => 'Переместить кость (M)';

  @override
  String get rigToolScale => 'Масштабировать кость (S)';

  @override
  String get rigScaleLength => 'Длина %';

  @override
  String get rigScaleWidth => 'Ширина %';

  @override
  String get rigFlipV => 'Отразить по вертикали';

  @override
  String get rigFlipBoneVertical => 'Отразить выбранную кость по вертикали';

  @override
  String get rigRelative => 'Относительно';

  @override
  String get rigRelativeHint => 'Введённые значения добавляются к позе каждой выбранной кости';

  @override
  String rigBonesSelected(int count) {
    return 'Костей: $count';
  }

  @override
  String get rigLayerRotation => 'По слоям';

  @override
  String get rigLayerRotationHint => 'Рисовать некоторые слои иначе, например, лицо чётким, а конечности плавными';

  @override
  String get rigRotationAsRig => 'Как у рига';

  @override
  String get rigRotationNearest => 'Ближайший';

  @override
  String get rigRotationRotSprite => 'RotSprite';

  @override
  String get rigFlipBone => 'Отразить выбранную кость';

  @override
  String get rigSelectMultiple => 'Выбрать несколько костей';

  @override
  String get rigSnapping => 'Привязка суставов (Alt — отключить)';

  @override
  String get rigFit => 'По размеру экрана';

  @override
  String rigNextBoneMoves(String layer) {
    return 'Следующая кость двигает «$layer»';
  }

  @override
  String get rigDontBindLayer => 'Не привязывать слой';

  @override
  String get rigPaintErasing => 'Стирание: пиксели остаются неподвижными';

  @override
  String get rigPaintSelectBone => 'Выберите кость, для которой красить';

  @override
  String rigPaintingFor(String bone) {
    return 'Закраска для «$bone»';
  }

  @override
  String get rigErase => 'Стереть';

  @override
  String get rigAnyVisibleLayer => 'Любой видимый слой';

  @override
  String rigPlacePrompt(String name) {
    return 'Разместите «$name»: тяните рамку, чтобы переместить, и края, чтобы растянуть.';
  }

  @override
  String get rigMirror => 'Зеркало';

  @override
  String get rigWithIk => 'С IK';

  @override
  String rigAttachTo(String bone) {
    return 'Присоединить к «$bone»';
  }

  @override
  String get rigAddSkeletonButton => 'Добавить скелет';

  @override
  String get rigPreviewTitle => 'Предпросмотр анимации';

  @override
  String get rigSaveGif => 'Сохранить GIF';

  @override
  String get rigSkeletonsTitle => 'Готовые скелеты';

  @override
  String get rigSkeletonsHint =>
      'Выберите скелет, затем переместите и растяните его поверх рисунка, прежде чем добавить.';

  @override
  String get rigWholeFigures => 'Целые фигуры';

  @override
  String get rigPartsToAdd => 'Части для добавления к кости';

  @override
  String rigPresetBones(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count костей',
      many: '$count костей',
      few: '$count кости',
      one: '$count кость',
    );
    return '$name · $_temp0';
  }

  @override
  String get rigAnimationsTitle => 'Готовые анимации';

  @override
  String rigBonesFound(int matched, int total) {
    return 'Найдено костей: $matched из $total';
  }

  @override
  String rigNoBonesNamedLike(String examples) {
    return 'Нет костей с именами вроде $examples';
  }

  @override
  String get rigSelectedBoneAndBelow => 'Выбранная кость и дочерние';

  @override
  String get rigSelectedBone => 'Выбранная кость';

  @override
  String rigMotionMeta(int frames, int fps) {
    String _temp0 = intl.Intl.pluralLogic(
      frames,
      locale: localeName,
      other: '$frames кадра',
      many: '$frames кадров',
      few: '$frames кадра',
      one: '$frames кадр',
    );
    return '$_temp0 · $fps к/с';
  }

  @override
  String rigMotionMetaOnce(int frames, int fps) {
    String _temp0 = intl.Intl.pluralLogic(
      frames,
      locale: localeName,
      other: '$frames кадра',
      many: '$frames кадров',
      few: '$frames кадра',
      one: '$frames кадр',
    );
    return '$_temp0 · $fps к/с · один раз';
  }

  @override
  String rigUnmappedRoles(String roles) {
    return 'Роли без костей: $roles. Выберите кости в разделе «Сопоставление ролей».';
  }

  @override
  String get rigStrength => 'Сила';

  @override
  String get rigFrames => 'Кадры';

  @override
  String get rigFrameRate => 'Частота кадров';

  @override
  String get rigLoop => 'Зациклить';

  @override
  String get rigFaceOther => 'Повернуть в другую сторону';

  @override
  String get rigFaceOtherHint => 'Поменять левую и правую стороны и обратить взмахи.';

  @override
  String get rigScaleMotion => 'Подогнать движение под пропорции тела';

  @override
  String get rigKeepPosition => 'Сохранить текущее положение';

  @override
  String get rigAlignFeet => 'Выровнять ступни по земле';

  @override
  String get rigGroundY => 'Уровень земли (Y)';

  @override
  String get rigRoleMapping => 'Сопоставление ролей костей';

  @override
  String get rigAutomaticByName => 'Автоматически (по имени)';

  @override
  String get rigPlantFeet => 'Фиксировать ступни';

  @override
  String get rigPlantFeetHint => 'Удерживать точки контакта ступней на земле.';

  @override
  String get rigLockLegs => 'Заблокировать суставы ног';

  @override
  String get rigLockLegsHint => 'Удерживать бёдра, голени и ступни на месте.';

  @override
  String get rigPlayPreview => 'Запустить предпросмотр';

  @override
  String get rigPausePreview => 'Пауза предпросмотра';

  @override
  String rigConfigure(String name) {
    return 'Настройка «$name»';
  }

  @override
  String get rigCloseConfig => 'Закрыть настройки';

  @override
  String rigNoMatchingBones(String examples) {
    return 'Подходящих костей нет. Назовите кости как $examples.';
  }

  @override
  String get rigSelectBoneBeforePreset => 'Выберите кость перед выбором этого пресета.';

  @override
  String rigFpsValue(int fps) {
    return '$fps к/с';
  }

  @override
  String get rigAddBonesHint => 'Добавьте кости в режиме настройки, чтобы начать анимировать.';

  @override
  String get rigNewClip => 'Новый клип анимации';

  @override
  String get rigRenameClip => 'Переименовать клип анимации';

  @override
  String get rigClipName => 'Название клипа';

  @override
  String get rigClipActions => 'Действия с клипом';

  @override
  String get rigDuplicateClip => 'Дублировать клип';

  @override
  String get rigRenameClipItem => 'Переименовать клип';

  @override
  String get rigDeleteClip => 'Удалить клип';

  @override
  String get rigUnfreezeRange => 'Разморозить сустав (выбранные кадры или весь клип)';

  @override
  String get rigFreezeRange => 'Заморозить сустав (выбранные кадры или весь клип)';

  @override
  String get rigAutoKeyOn => 'Автоключи включены: поза записывает ключи (A)';

  @override
  String get rigAutoKeyOff => 'Автоключи выключены: поза только для просмотра (A)';

  @override
  String get rigKeyPose => 'Записать позу';

  @override
  String get rigDiscardUnkeyed => 'Отбросить незаписанную позу';

  @override
  String get rigPrevFrame => 'Предыдущий кадр';

  @override
  String get rigNextFrame => 'Следующий кадр';

  @override
  String get rigLooping => 'Зациклено';

  @override
  String get rigPlaysOnce => 'Играет один раз';

  @override
  String get rigMirrorFramePose => 'Отразить позу этого кадра';

  @override
  String get rigSwapLeftRight => 'Поменять лево и право (противофаза)';

  @override
  String get rigMirrorCentre => 'Отразить относительно центра';

  @override
  String get rigFixLoop => 'Исправить цикл';

  @override
  String get rigCopyPose => 'Копировать позу этого кадра';

  @override
  String get rigPastePose => 'Вставить позу сюда';

  @override
  String get rigClearAll => 'Очистить все анимации и кадры';

  @override
  String get rigSelectRange => 'Выбрать диапазон кадров (Shift-клик или долгое нажатие)';

  @override
  String get rigFrom => 'С';

  @override
  String get rigTo => 'По';

  @override
  String get rigMoveKeysLeftReplace => 'Сдвинуть выбранные ключи влево (заменяет ключи в месте назначения)';

  @override
  String get rigMoveKeysRightReplace => 'Сдвинуть выбранные ключи вправо (заменяет ключи в месте назначения)';

  @override
  String get rigDuplicateFrames => 'Дублировать выбранные кадры';

  @override
  String get rigDeleteFrames => 'Удалить выбранные кадры';

  @override
  String get rigPlantFoot => 'Зафиксировать выбранную ступню на выбранных кадрах (текущая точка контакта)';

  @override
  String get rigReleaseFoot => 'Снять фиксацию ступни на выбранных кадрах';

  @override
  String get rigPreviewGif => 'Предпросмотр в виде GIF';

  @override
  String rigFewer(String label) {
    return 'Меньше: $label';
  }

  @override
  String rigMore(String label) {
    return 'Больше: $label';
  }

  @override
  String get rigSelectedTracks => 'Выбранные дорожки';

  @override
  String get rigAllTracks => 'Все дорожки';

  @override
  String get rigCopyKeys => 'Копировать ключи диапазона';

  @override
  String get rigPasteKeys => 'Вставить ключи в текущий кадр';

  @override
  String get rigMoveKeysLeft => 'Сдвинуть ключи влево';

  @override
  String get rigMoveKeysRight => 'Сдвинуть ключи вправо';

  @override
  String get rigDeleteKeys => 'Удалить ключи, не удаляя кадры';

  @override
  String get rigSetEasing => 'Задать плавность выбранных ключей';

  @override
  String get rigRippleOn => 'Вставка со сдвигом: вкл.';

  @override
  String get rigRippleOff => 'Вставка со сдвигом: выкл.';

  @override
  String get rigEasingLinear => 'Линейная';

  @override
  String get rigEasingIn => 'Плавное начало';

  @override
  String get rigEasingOut => 'Плавное завершение';

  @override
  String get rigEasingInOut => 'Плавное начало и завершение';

  @override
  String get rigEasingStepped => 'Удержание, затем скачок';

  @override
  String rigSelectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count костей',
      many: '$count костей',
      few: '$count кости',
      one: '$count кость',
    );
    return 'Выбор · $_temp0';
  }

  @override
  String get rigSelectDescendants => 'Выбрать дочерние';

  @override
  String get rigMoveX => 'Сдвиг X';

  @override
  String get rigMoveY => 'Сдвиг Y';

  @override
  String get rigRotateGroup => 'Повернуть группу';

  @override
  String get rigRotateAboutActive => 'Вращать вокруг активного сустава';

  @override
  String get rigLockSelected => 'Заблокировать выбранные суставы';

  @override
  String get rigUnlockSelected => 'Разблокировать выбранные суставы';

  @override
  String get rigNumericPose => 'Числовая поза';

  @override
  String get rigPoseRotation => 'Поворот позы';

  @override
  String get rigOffsetX => 'Смещение X';

  @override
  String get rigOffsetY => 'Смещение Y';

  @override
  String get rigPoseGhosting => 'Призраки поз';

  @override
  String get rigSkeletonGhosts => 'Призраки скелета';

  @override
  String get rigArtworkGhosts => 'Призраки рисунка';

  @override
  String get rigOpacity => 'Непрозрачность';

  @override
  String get rigFrameSpacing => 'Шаг кадров';

  @override
  String get rigPinPose => 'Закрепить текущую позу';

  @override
  String get rigUnpinPose => 'Открепить опорную позу';

  @override
  String get rigAttachmentPoints => 'Точки крепления';

  @override
  String get rigSocketHint =>
      'Назовите гнездо стопы foot_contact, чтобы использовать его как точку фиксации. Смещения следуют за костью.';

  @override
  String get rigAddToBone => 'Добавить к выбранной кости';

  @override
  String get rigMissingBone => 'Кость отсутствует';

  @override
  String get rigSocketName => 'Имя гнезда';

  @override
  String get rigLocalX => 'Локальный X';

  @override
  String get rigLocalY => 'Локальный Y';

  @override
  String get rigSocketAngle => 'Угол гнезда';

  @override
  String rigArtworkPivot(String layer) {
    return 'Опорная точка рисунка · $layer';
  }

  @override
  String get rigArtworkX => 'Рисунок X';

  @override
  String get rigArtworkY => 'Рисунок Y';

  @override
  String get rigDeleteAttachment => 'Удалить крепление';

  @override
  String get rigSectionBones => 'Кости';

  @override
  String get rigSectionLayers => 'Слои';

  @override
  String get rigSectionBone => 'Кость';

  @override
  String rigSectionPose(int frame) {
    return 'Поза · кадр $frame';
  }

  @override
  String get rigSectionPoses => 'Позы';

  @override
  String get rigSectionCheck => 'Проверка';

  @override
  String get rigEmptyHint => 'Выберите инструмент «Кость» и проведите по холсту, чтобы нарисовать первую кость.';

  @override
  String get rigOrAddSkeleton => 'Или добавьте готовый скелет';

  @override
  String rigUnfreezeBone(String bone) {
    return 'Разморозить «$bone»';
  }

  @override
  String rigFreezeBone(String bone) {
    return 'Заморозить «$bone»';
  }

  @override
  String get rigBoneActions => 'Действия с костью';

  @override
  String get rigUnfreezeJoint => 'Разморозить сустав';

  @override
  String get rigFreezeJoint => 'Заморозить сустав';

  @override
  String get rigConnectJoints => 'Соединить суставы…';

  @override
  String get rigInheritMotion => 'Наследовать только движение…';

  @override
  String get rigImplicitNote => 'Неявная: только движение';

  @override
  String get rigExplicitNote => 'Явная: сустав и унаследованный слой';

  @override
  String get rigDisconnect => 'Отсоединить';

  @override
  String rigConnectTo(String bone) {
    return 'Соединить «$bone» с';
  }

  @override
  String get rigNoOtherBones => 'Больше нет костей, к которым можно присоединить.';

  @override
  String get rigRenameBone => 'Переименовать кость';

  @override
  String get rigNoLayers => 'В этой анимации нет слоёв.';

  @override
  String get rigStaysStill => 'Неподвижен';

  @override
  String rigChooseBoneFor(String layer) {
    return 'Выберите кость, двигающую «$layer»';
  }

  @override
  String rigOrderLabel(String state) {
    return 'Порядок слоёв: $state';
  }

  @override
  String get rigOrderNormal => 'обычный';

  @override
  String rigOrderFront(int count) {
    return 'на $count выше';
  }

  @override
  String rigOrderBehind(int count) {
    return 'на $count ниже';
  }

  @override
  String get rigSendBehind => 'Опустить ещё на один слой начиная с этого кадра';

  @override
  String get rigBringFront => 'Поднять ещё на один слой начиная с этого кадра';

  @override
  String get rigRemoveOrderKey => 'Удалить ключ порядка этого кадра';

  @override
  String get rigMoveConnected => 'Двигать связанную цепь';

  @override
  String get rigLength => 'Длина';

  @override
  String get rigAngle => 'Угол';

  @override
  String get rigEnterHint => 'Enter — применить · шаг 0,5 px';

  @override
  String get rigLimitRotation => 'Ограничить вращение';

  @override
  String get rigRange => 'Диапазон';

  @override
  String rigRangeValue(int min, int max) {
    return 'от $min° до $max°';
  }

  @override
  String get rigMinAngle => 'Мин. угол';

  @override
  String get rigMaxAngle => 'Макс. угол';

  @override
  String get rigInvalidValue => 'Неверное значение';

  @override
  String get rigJointFrozen => 'Сустав заморожен в этом клипе. Движение родителя и IK его не двигают.';

  @override
  String get rigRotation => 'Поворот';

  @override
  String get rigOffset => 'Смещение';

  @override
  String get rigSteeredByIk => 'Управляется IK: перетащите его кольцо на холсте, чтобы задать позу.';

  @override
  String get rigFlipH => 'Отразить по горизонтали';

  @override
  String get rigBetweenKeys => 'Между ключами';

  @override
  String get rigKeyedHere => 'Ключ на этом кадре';

  @override
  String get rigAddKey => 'Добавить ключ';

  @override
  String get rigUpdateKey => 'Обновить ключ';

  @override
  String get rigRemoveKey => 'Удалить ключ';

  @override
  String rigIkPartOf(String name) {
    return 'Входит в цепь IK «$name».';
  }

  @override
  String get rigEditChain => 'Изменить эту цепь';

  @override
  String get rigIkAttachHint => 'Присоедините эту кость к родителю, чтобы получить цепь, которая сгибается к цели.';

  @override
  String get rigIkBendHint => 'Сгибайте эту кость и вышестоящие, чтобы дотянуться до цели, например рукой или ногой.';

  @override
  String get rigAddIkToBone => 'Добавить IK к этой кости';

  @override
  String get rigAddIkChain => 'Добавить цепь IK';

  @override
  String get rigChain => 'Цепь';

  @override
  String get rigFewerBones => 'Меньше костей в цепи';

  @override
  String get rigMoreBones => 'Больше костей в цепи';

  @override
  String get rigFoldOther => 'Сгибать в другую сторону';

  @override
  String get rigFootPlanted => 'Ступня зафиксирована на этом кадре';

  @override
  String get rigIkOff => 'Выкл.: перетащите кольцо, чтобы поставить цель';

  @override
  String get rigTargetBetween => 'Цель между ключами';

  @override
  String get rigTargetKeyed => 'Ключ цели на этом кадре';

  @override
  String get rigKeyTarget => 'Ключ цели';

  @override
  String get rigRemoveTargetKey => 'Удалить ключ цели';

  @override
  String get rigRemoveIk => 'Удалить IK';

  @override
  String get rigPoseSaveHint => 'Сохраните позу этого кадра, чтобы использовать её на других кадрах.';

  @override
  String rigPutPose(String name, int frame) {
    return 'Поставить «$name» на кадр $frame';
  }

  @override
  String get rigPoseActions => 'Действия с позой';

  @override
  String get rigRenamePose => 'Переименовать позу';

  @override
  String get rigSavePose => 'Сохранить позу';

  @override
  String rigPoseDefault(int n) {
    return 'Поза $n';
  }

  @override
  String rigSaveFrameAsPose(int frame) {
    return 'Сохранить кадр $frame как позу';
  }

  @override
  String get rigTailX => 'Конец X';

  @override
  String get rigTailY => 'Конец Y';

  @override
  String get rigSectionRotation => 'Вращение пикселей';

  @override
  String get rigRotSprite => 'Вращение с сохранением краёв (RotSprite)';

  @override
  String get rigRotSpriteHint => 'Сохраняет тонкие линии и диагонали при повороте частей. Рисуется медленнее.';

  @override
  String get rigSnapAngle => 'Привязка угла';

  @override
  String get rigSnapDefault => 'Привязка угла по умолчанию';

  @override
  String get rigSnapRigDefault => 'Как у рига';

  @override
  String get rigSnapOff => 'Выкл.';

  @override
  String rigSnapDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get rigEasingCustom => 'Своя кривая';

  @override
  String get rigEditCurve => 'Изменить кривую easing';

  @override
  String get rigCurveTitle => 'Кривая easing';

  @override
  String get rigCurveHint => 'Перетащите две точки, чтобы задать ускорение движения между ключами.';

  @override
  String get rigCurveOvershoot => 'Перелёт';

  @override
  String get rigCurveAnticipate => 'Замах';

  @override
  String get rigCurveStrongOut => 'Сильное замедление';

  @override
  String get rigCurveStrongInOut => 'Сильный разгон и торможение';

  @override
  String get rigExperimental => 'Экспериментально';

  @override
  String get rigExperimentalHint =>
      'Костная анимация экспериментальная и может измениться. Сохраните копию проекта, прежде чем полагаться на неё.';

  @override
  String get whatsNew => 'Что нового';

  @override
  String get whatsNewEmpty => 'Пока ничего нового. Загляните позже!';

  @override
  String get whatsNewLoadFailed => 'Не удалось загрузить новости.';

  @override
  String get whatsNewBoneRigTitle => 'Костный риггер';

  @override
  String get whatsNewBoneRigBody =>
      'Создавайте скелет для пиксель-арта и анимируйте его позами, клипами и кривыми плавности. Попробуйте в инструментах анимации любого проекта.';

  @override
  String get whatsNewOpenExample => 'Открыть пример';

  @override
  String get continueWhereYouLeftOff => 'Продолжить с того же места';

  @override
  String get resumeProject => 'Продолжить';

  @override
  String get noProjectsSubtitle => 'Здесь будет жить ваш пиксель-арт. Начните с чистого холста или шаблона.';

  @override
  String get createFirstProject => 'Создайте первый проект';

  @override
  String get newBadge => 'НОВОЕ';

  @override
  String get rigCoachTitle => 'Риг для спрайта';

  @override
  String get rigCoachPreset => 'Выберите готовый скелет';

  @override
  String get rigCoachDraw => 'Рисуйте кости';

  @override
  String get rigCoachBind => 'Привяжите слои к костям';

  @override
  String get startSomethingNew => 'Начать новое';

  @override
  String get pickCanvasSize => 'Выберите размер холста';

  @override
  String get importImageOrProject => 'Импорт изображения или проекта';

  @override
  String get searchProjectsAndCommunity => 'Поиск по проектам и сообществу';

  @override
  String get untitledProject => 'Без названия';

  @override
  String get planOneTime => 'разовая оплата';

  @override
  String get planCurrentChip => 'Текущий';

  @override
  String get planCurrentPlanLabel => 'Текущий план';

  @override
  String get planSelectedLabel => 'Выбрано';

  @override
  String get planUpgradeToLabel => 'Улучшить до';

  @override
  String get planUpgradeNote => 'апгрейд, разовая оплата';

  @override
  String get planProcessing => 'Обработка';

  @override
  String get planConfirmingWithStore => 'Подтверждаем покупку в магазине. Не закрывайте экран.';

  @override
  String get planOwnEverything => 'У вас есть всё';

  @override
  String get planUnlocksWithPro => 'Открывается в Pro';

  @override
  String get planUnlockedWithYourPlan => 'Открыто вашим планом';

  @override
  String get planStoreUnavailableTitle => 'Магазин здесь недоступен.';

  @override
  String get planStoreUnavailableBody =>
      'Покупки совершаются в приложении PixelVerse для Android, iOS или компьютера. План синхронизируется автоматически.';

  @override
  String get planOpenAppToPurchase => 'Откройте приложение для покупки. Цены указаны для справки.';

  @override
  String get planRetry => 'Повторить';

  @override
  String get planRestorePurchases => 'Восстановить покупки';

  @override
  String get gradient => 'Градиент';

  @override
  String get gradientLinear => 'Линейный';

  @override
  String get gradientRadial => 'Радиальный';

  @override
  String get gradientBands => 'Цветовые полосы';

  @override
  String get gradientSmooth => 'Плавный';

  @override
  String gradientStepsCount(int count) {
    return 'Ступеней: $count';
  }

  @override
  String get gradientDitherNone => 'Без дизеринга';

  @override
  String gradientDitherBayer(String size) {
    return 'Байер $size';
  }

  @override
  String get gradientDitherWidth => 'Ширина дизеринга';

  @override
  String get gradientTargetLayer => 'Весь слой';

  @override
  String get gradientTargetArea => 'Область того же цвета';

  @override
  String get gradientBlendOver => 'Наложение';

  @override
  String get gradientBlendReplace => 'Замена пикселей';

  @override
  String get gradientBlendLockAlpha => 'Сохранять прозрачность';

  @override
  String get gradientEndSecondary => 'К дополнительному цвету';

  @override
  String get gradientEndTransparent => 'К прозрачному';

  @override
  String get secondaryColorSwap => 'Дополнительный цвет (нажмите, чтобы поменять, X)';

  @override
  String get gradientReflected => 'Зеркальный';

  @override
  String get gradientDiamond => 'Ромб';

  @override
  String get gradientAngle => 'Угловой';

  @override
  String get gradientRamp => 'Цветовая шкала';

  @override
  String get gradientRampEdit => 'Изменить цветовую шкалу';

  @override
  String get gradientRampHint =>
      'Каждый цвет становится одной полосой, поэтому используются только эти цвета. Нажмите на цвет, чтобы удалить его.';

  @override
  String get gradientRampEmpty => 'Цветов пока нет';

  @override
  String get gradientRampAddCurrent => 'Добавить текущий цвет';

  @override
  String get gradientRampAddSecondary => 'Добавить дополнительный цвет';

  @override
  String get gradientRampFromPalette => 'Взять импортированную палитру';

  @override
  String get gradientRampReverse => 'Обратить';

  @override
  String get gradientRampClear => 'Очистить';

  @override
  String get whatsNewGradientTitle => 'Инструмент «Градиент»';

  @override
  String get whatsNewGradientBody =>
      'Пиксельные градиенты пяти форм: полосы и дизеринг используют только ваши цвета, включая собственные цветовые шкалы. Протяните, подправьте ручки и нажмите Enter. Сочетание клавиш: Shift+G.';

  @override
  String trialStartPlan(int days) {
    return 'Попробовать бесплатно $days дн.';
  }

  @override
  String get trialSignInTitle => 'Войдите, чтобы начать пробный период';

  @override
  String get trialSignInSubtitle =>
      'Пробный период привязан к аккаунту, поэтому его можно использовать только один раз.';

  @override
  String get trialStarted => 'Пробный период начался';

  @override
  String get trialAlreadyUsed => 'Вы уже использовали этот пробный период';

  @override
  String get trialUnavailable => 'Пробные периоды сейчас недоступны';

  @override
  String get trialRigTitle => 'Попробуйте риг бесплатно';

  @override
  String get trialRigBody =>
      'Используйте его на одном проекте по выбору. Пример Friendly Robot всегда бесплатен, а готовые анимации остаются у вас после пробного периода.';

  @override
  String get trialOnThisProject => 'Попробовать бесплатно на этом проекте';

  @override
  String get trialPackNote => 'Бесплатно только на этом проекте';

  @override
  String get trialSeePlans => 'Смотреть тарифы';

  @override
  String trialBannerDaysLeft(String plan, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'осталось $days дня',
      many: 'осталось $days дней',
      few: 'осталось $days дня',
      one: 'остался $days день',
    );
    return 'Пробный $plan · $_temp0';
  }

  @override
  String trialBannerEndsToday(String plan) {
    return 'Пробный $plan заканчивается сегодня';
  }

  @override
  String get homeStudio => 'Студия';

  @override
  String get homeNew => 'Создать';

  @override
  String get homeDuplicate => 'Дублировать';

  @override
  String homeCopyName(String name) {
    return '$name (копия)';
  }

  @override
  String get homeContinue => 'Продолжить';

  @override
  String get homeLibrary => 'Библиотека';

  @override
  String get homeCloudSynced => 'В облаке';

  @override
  String get homeOnDevice => 'На этом устройстве';

  @override
  String get homeSortName => 'По названию';

  @override
  String get homeSortSize => 'По размеру холста';

  @override
  String get homeFilterSort => 'Фильтр и сортировка';

  @override
  String homeToClaim(int count) {
    return 'Наград: $count';
  }

  @override
  String get homeTileset => 'Тайлсет';

  @override
  String get homePresetTileset => 'Процедурные тайлы';

  @override
  String get homePresetIcons => 'Иконки и предметы';

  @override
  String get homePresetCharacters => 'Персонажи';

  @override
  String get homePresetDetailed => 'Детальные спрайты';

  @override
  String get homePresetScenes => 'Большие сцены';

  @override
  String get homeCustomSize => 'Свой размер…';

  @override
  String get homeImportFormats => 'Изображение, .aseprite или .pxv';

  @override
  String get homeFirstTitle => 'Здесь начинается ваш первый спрайт';

  @override
  String get homeFirstBody => 'Выберите размер холста или импортируйте то, что уже нарисовали.';

  @override
  String get homeStartCanvas => 'Новый холст';

  @override
  String get homeRigExampleTitle => 'Открыть пример костной анимации';

  @override
  String get homeRigExampleBody => 'Посмотрите спрайт со скелетом в движении';

  @override
  String get homeQuickCreate => 'Быстрое создание';

  @override
  String get homeDropFiles => 'Перетащите изображения, .aseprite или .pxv';

  @override
  String get homeSearchCommunity => 'Поиск в сообществе';

  @override
  String get homeFeaturedPick => 'Выбор редакции';

  @override
  String get homeRefresh => 'Обновить';

  @override
  String get homeAllProjects => 'Все проекты';

  @override
  String get homeChallengesAndQuests => 'Испытания и задания';

  @override
  String get editorBackToProjects => 'К проектам';

  @override
  String get editorMore => 'Ещё';

  @override
  String get editorUnsavedChanges => 'Есть несохранённые изменения';

  @override
  String get editorSaved => 'Сохранено';

  @override
  String get editorSwitchProject => 'Сменить проект';

  @override
  String get editorTextureFill => 'Заливка текстурой';

  @override
  String get editorTimeline => 'Таймлайн';

  @override
  String get editorShapes => 'Фигуры';

  @override
  String get editorSwapColors => 'Поменять цвета';

  @override
  String get editorSymmetry => 'Симметрия';

  @override
  String get editorIntensity => 'Интенсивность';

  @override
  String get editorOutline => 'Обводка';

  @override
  String get editorPenPath => 'Контур пера';

  @override
  String get editorLock => 'Заблокировать';

  @override
  String get editorColor => 'Цвет';

  @override
  String get editorBoneRig => 'Костный риг';

  @override
  String get editorTrialBadge => 'Пробная';

  @override
  String get editorProBadge => 'Pro';

  @override
  String get editorFocusMode => 'Режим фокуса';

  @override
  String get editorExitFocus => 'Выйти из режима фокуса';
}
