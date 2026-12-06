import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/project_model.dart';
import '../../../providers/projects_provider.dart';
import '../capture/screen_capture_engine.dart';
import '../checks/studio_checks.dart';
import '../export/studio_exporter.dart';
import '../models/studio_models.dart';
import '../providers/studio_provider.dart';
import '../render/studio_renderer.dart';

// Palette matching studio/studio.css
const _kCanvasBg = Color(0xFFF5F4F0);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E2DD);
const _kInputBorder = Color(0xFFDDD9E1);
const _kInk = Color(0xFF29283D);
const _kInkMuted = Color(0xFF77717E);
const _kInkSoft = Color(0xFF827B8C);
const _kAccent = Color(0xFF7663B5);
const _kAccentSoft = Color(0xFFEEE9FB);
const _kQualityBg = Color(0xFFFFF8E5);
const _kQualityBorder = Color(0xFFE7D8AA);

/// Debug-only promotional Screenshot Studio matching `studio/studio.css` with
/// automatic offscreen live capture of real Picell screens.
class ScreenshotStudioScreen extends ConsumerStatefulWidget {
  const ScreenshotStudioScreen({super.key});

  /// Opens the Screenshot Studio. Strictly a no-op outside [kDebugMode].
  static Future<void> open(BuildContext context) async {
    if (!kDebugMode) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ScreenshotStudioScreen(),
      ),
    );
  }

  @override
  ConsumerState<ScreenshotStudioScreen> createState() => _ScreenshotStudioScreenState();
}

class _ScreenshotStudioScreenState extends ConsumerState<ScreenshotStudioScreen> {
  late final StudioRenderer _renderer;
  late final ScreenCaptureEngine _captureEngine;
  late final StudioExporter _exporter;

  final _headlineController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _badgeController = TextEditingController();
  String _lastCopyKey = '';
  String _autoCapturedKey = '';

  Project? _selectedCaptureProject;
  bool _busy = false;
  int _progressDone = 0;
  int _progressTotal = 1;
  String _progressLabel = '';
  String? _notice;
  String? _error;

  CaptureCancelToken? _captureCancel;
  ExportCancelToken? _exportCancel;

  List<StudioCheckIssue> _selectedIssues = const [];
  ScreenSource _selectedSource = ScreenSource.sample;

  static const _accentPresets = <Color>[
    Color(0xFFC6F135),
    Color(0xFF7CF0FF),
    Color(0xFFFFC857),
    Color(0xFFFF879F),
    Color(0xFFE1A9FF),
    Color(0xFF9DFFE0),
    Color(0xFFFF7AC6),
    Color(0xFF7BBEFF),
  ];

  @override
  void initState() {
    super.initState();
    final storage = ref.read(studioStorageProvider);
    _renderer = StudioRenderer(storage);
    _captureEngine = ScreenCaptureEngine(storage);
    _exporter = StudioExporter(_renderer);
  }

  @override
  void dispose() {
    _captureCancel?.cancel();
    _exportCancel?.cancel();
    _headlineController.dispose();
    _subtitleController.dispose();
    _badgeController.dispose();
    super.dispose();
  }

  void _syncStateSideEffects(StudioState state) {
    if (!state.initialized) return;
    final copyKey = '${state.variantId.id}:${state.locale.code}:${state.selectedScene.id}';
    if (_lastCopyKey != copyKey) {
      _lastCopyKey = copyKey;
      _headlineController.text = state.currentCopy.headline;
      _subtitleController.text = state.currentCopy.subtitle;
      _badgeController.text = state.currentCopy.badge ?? '';
      unawaited(_refreshSelectedChecks(state));
    }

    // Automatically capture real Picell screens for any scene that only has a sample!
    final captureKey = '${state.locale.code}:${state.preset.id}';
    if (_autoCapturedKey != captureKey && !_busy) {
      _autoCapturedKey = captureKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _busy) return;
        unawaited(_runCaptureAllScenes(ref.read(studioProvider), onlyMissing: true));
      });
    }
  }

  Future<void> _refreshSelectedChecks(StudioState state) async {
    if (!state.initialized) return;
    final spec = state.selectedSpec;
    final rendered = await _renderer.renderShot(spec, fullSize: false, captureBackdrop: true);
    if (!mounted) return;
    final issues = StudioChecks.evaluate(
      spec: spec,
      englishCopy: state.currentVariant.copy[StudioLanguage.en]![spec.scene]!,
      rendered: rendered,
    );
    setState(() {
      _selectedIssues = issues;
      _selectedSource = rendered.source;
    });
  }

  Future<void> _runCaptureOne(StudioState state, {StudioSceneId? scene}) async {
    if (_busy) return;
    final target = scene ?? state.selectedScene;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _progressDone = 0;
      _progressTotal = 1;
      _progressLabel = 'Capturing live ${target.label} screen…';
    });
    try {
      await _captureEngine.captureOne(
        context,
        scene: target,
        locale: state.locale,
        preset: state.preset,
        userProject: _selectedCaptureProject,
      );
      ref.read(studioProvider.notifier).bumpRevision();
      await _refreshSelectedChecks(ref.read(studioProvider));
      if (mounted) {
        setState(() => _notice = 'Captured live ${target.label} (${state.locale.code}) screen.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Auto-capture failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runCaptureAllScenes(StudioState state, {bool onlyMissing = false}) async {
    if (_busy) return;
    final cancel = CaptureCancelToken();
    _captureCancel = cancel;
    setState(() {
      _busy = true;
      _error = null;
      if (!onlyMissing) _notice = null;
      _progressDone = 0;
      _progressTotal = StudioSceneId.values.length;
      _progressLabel = onlyMissing ? 'Auto-capturing real app screens…' : 'Capturing all 7 real app screens…';
    });
    try {
      final count = await _captureEngine.captureAllScenes(
        context,
        locale: state.locale,
        preset: state.preset,
        userProject: _selectedCaptureProject,
        onlyMissing: onlyMissing,
        cancelToken: cancel,
        onProgress: (done, total, label) {
          if (mounted) {
            setState(() {
              _progressDone = done;
              _progressTotal = total;
              _progressLabel = label;
            });
          }
        },
      );
      if (count > 0) {
        ref.read(studioProvider.notifier).bumpRevision();
        await _refreshSelectedChecks(ref.read(studioProvider));
      }
      if (mounted && (count > 0 || !onlyMissing)) {
        setState(() => _notice = cancel.isCancelled
            ? 'Auto-capture cancelled after $count screens.'
            : 'Captured $count live app screens for ${state.locale.label} · ${state.preset.label}.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Batch auto-capture failed: $e');
    } finally {
      _captureCancel = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runCaptureAllLocales(StudioState state) async {
    if (_busy) return;
    final cancel = CaptureCancelToken();
    _captureCancel = cancel;
    final total = StudioLanguage.values.length * StudioSceneId.values.length;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _progressDone = 0;
      _progressTotal = total;
      _progressLabel = 'Capturing all 12 languages…';
    });
    try {
      final count = await _captureEngine.captureAllLocales(
        context,
        preset: state.preset,
        userProject: _selectedCaptureProject,
        cancelToken: cancel,
        onProgress: (done, total, label) {
          if (mounted) {
            setState(() {
              _progressDone = done;
              _progressTotal = total;
              _progressLabel = label;
            });
          }
        },
      );
      ref.read(studioProvider.notifier).bumpRevision();
      if (mounted) {
        setState(() => _notice = cancel.isCancelled
            ? 'Cancelled after $count captures.'
            : 'Captured $count live screens across all 12 locales.');
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'All-locales capture failed: $e');
    } finally {
      _captureCancel = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _runExport(String scope, StudioState state, {StudioSceneId? scene}) async {
    if (_busy) return;
    final cancel = ExportCancelToken();
    _exportCancel = cancel;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
      _progressDone = 0;
      _progressTotal = 1;
      _progressLabel = 'Preparing export…';
    });
    void onProgress(int done, int total, String label) {
      if (mounted) {
        setState(() {
          _progressDone = done;
          _progressTotal = total;
          _progressLabel = label;
        });
      }
    }

    try {
      String? savedPath;
      switch (scope) {
        case 'one':
          final targetScene = scene ?? state.selectedScene;
          final spec = buildShotSpec(state.currentVariant, targetScene, state.locale, state.preset);
          savedPath = await _exporter.exportSinglePng(
            spec: spec,
            variantId: state.variantId,
            onProgress: onProgress,
            cancelToken: cancel,
          );
        case 'locale':
          savedPath = await _exporter.exportZip(
            locales: [state.locale],
            preset: state.preset,
            variant: state.currentVariant,
            variantId: state.variantId,
            onProgress: onProgress,
            cancelToken: cancel,
          );
        case 'all':
          savedPath = await _exporter.exportZip(
            locales: StudioLanguage.values,
            preset: state.preset,
            variant: state.currentVariant,
            variantId: state.variantId,
            onProgress: onProgress,
            cancelToken: cancel,
          );
        case 'abc':
          savedPath = await _exporter.exportAbcZip(
            locale: state.locale,
            preset: state.preset,
            variants: state.variants,
            onProgress: onProgress,
            cancelToken: cancel,
          );
        case 'feature':
          final isAppStore = state.preset.isBanner;
          savedPath = await _exporter.exportFeatureGraphic(
            isAppStore: isAppStore,
            locale: state.locale,
            screenPreset: isAppStore ? StudioPreset.iphone : StudioPreset.play,
            words: state.featureWords[state.locale] ?? const ['Create,', 'Animate', 'Pro effects & filters'],
            slots: state.featureSlots,
            onProgress: onProgress,
          );
      }
      if (mounted) {
        setState(() {
          if (cancel.isCancelled) {
            _notice = 'Export cancelled.';
          } else if (savedPath != null) {
            _notice = 'Saved to $savedPath';
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Export failed: $e');
    } finally {
      _exportCancel = null;
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const Scaffold(body: Center(child: Text('Debug only')));
    }

    final state = ref.watch(studioProvider);
    final notifier = ref.read(studioProvider.notifier);
    final userProjects = ref.watch(projectsProvider).valueOrNull ?? const <Project>[];
    _syncStateSideEffects(state);

    // Self-contained clean light editorial theme matching studio/studio.css
    final studioTheme = ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: _kCanvasBg,
      colorScheme: const ColorScheme.light(
        primary: _kAccent,
        onPrimary: Colors.white,
        secondary: _kInk,
        surface: _kSurface,
        onSurface: _kInk,
        outline: _kInputBorder,
        outlineVariant: _kBorder,
      ),
      dividerColor: _kBorder,
      sliderTheme: const SliderThemeData(
        activeTrackColor: _kAccent,
        thumbColor: _kAccent,
        inactiveTrackColor: _kBorder,
        trackHeight: 3,
      ),
    );

    if (!state.initialized) {
      return Theme(
        data: studioTheme,
        child: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= 960;

    return Theme(
      data: studioTheme,
      child: Scaffold(
        backgroundColor: _kCanvasBg,
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(state),
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 300,
                            child: _buildSidebar(state, notifier, userProjects),
                          ),
                          const VerticalDivider(width: 1, thickness: 1, color: _kBorder),
                          Expanded(child: _buildWorkspace(state, notifier)),
                        ],
                      )
                    : DefaultTabController(
                        length: 2,
                        child: Column(
                          children: [
                            Container(
                              color: _kSurface,
                              child: const TabBar(
                                labelColor: _kInk,
                                indicatorColor: _kAccent,
                                tabs: [
                                  Tab(text: 'Screenshots'),
                                  Tab(text: 'Customize'),
                                ],
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  _buildWorkspace(state, notifier),
                                  _buildSidebar(state, notifier, userProjects),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(StudioState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: _kSurface,
        border: Border(bottom: BorderSide(color: _kBorder)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back to Picell',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: _kInk),
          ),
          const SizedBox(width: 6),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF0D0F21),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(5),
            child: Image.asset('assets/images/logo_cat.png', filterQuality: FilterQuality.none),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Picell',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _kInk, height: 1.1),
              ),
              Text(
                'SCREENSHOT STUDIO · DEBUG',
                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1.6, color: _kInkSoft),
              ),
            ],
          ),
          const Spacer(),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _topButton(
                    icon: Icons.camera_enhance_rounded,
                    label: 'Re-capture 7',
                    primary: false,
                    onTap: _busy ? null : () => _runCaptureAllScenes(state, onlyMissing: false),
                  ),
                  const SizedBox(width: 8),
                  _topButton(
                    icon: Icons.translate_rounded,
                    label: 'Capture all 12',
                    primary: false,
                    onTap: _busy ? null : () => _runCaptureAllLocales(state),
                  ),
                  const SizedBox(width: 8),
                  _topButton(
                    icon: Icons.layers_outlined,
                    label: 'Export all',
                    count: '${StudioLanguage.values.length * StudioSceneId.values.length}',
                    primary: false,
                    onTap: _busy ? null : () => _runExport('all', state),
                  ),
                  const SizedBox(width: 8),
                  _topButton(
                    icon: Icons.download_rounded,
                    label: 'Export ${state.locale.code.toUpperCase()}',
                    count: '${StudioSceneId.values.length}',
                    primary: true,
                    onTap: _busy ? null : () => _runExport('locale', state),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topButton({
    required IconData icon,
    required String label,
    String? count,
    required bool primary,
    VoidCallback? onTap,
  }) {
    final bg = primary ? _kInk : _kSurface;
    final fg = primary ? Colors.white : _kInk;
    return Material(
      color: onTap == null ? bg.withValues(alpha: 0.45) : bg,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: primary ? _kInk : _kInputBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: fg)),
              if (count != null) ...[
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: primary ? Colors.white.withValues(alpha: 0.16) : _kAccentSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    count,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: primary ? Colors.white : _kAccent),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(StudioState state, StudioNotifier notifier, List<Project> userProjects) {
    final style = state.currentStyle;
    final portrait = state.preset.isPortrait;

    return Container(
      color: _kSurface,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _fieldLabel('TEST VERSION'),
          Row(
            children: [
              for (final v in VariantId.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: v == VariantId.c ? 0 : 6),
                    child: _pillChoice(
                      label: v.id,
                      sublabel: v.label,
                      selected: state.variantId == v,
                      onTap: _busy ? null : () => notifier.setVariantId(v),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            children: [
              _textLink('Reset ${state.variantId.id}', _busy ? null : notifier.resetCurrentVariant),
              for (final other in VariantId.values.where((v) => v != state.variantId))
                _textLink('Copy ${other.id} → ${state.variantId.id}', _busy ? null : () => notifier.copyVariantFrom(other)),
            ],
          ),
          const Divider(height: 28),

          _fieldLabel('SCREENSHOT LANGUAGE'),
          _studioDropdown<StudioLanguage>(
            value: state.locale,
            icon: Icons.public_rounded,
            items: [for (final l in StudioLanguage.values) (l, '${l.label} (${l.code})')],
            onChanged: _busy ? null : (v) => notifier.setLocale(v),
          ),

          _fieldLabel('STORE FORMAT'),
          _studioDropdown<StudioPreset>(
            value: state.preset,
            icon: Icons.devices_rounded,
            items: [for (final p in StudioPreset.values) (p, p.label)],
            onChanged: _busy ? null : (v) => notifier.setPreset(v),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${state.preset.width} × ${state.preset.height} px · Opaque RGB PNG',
              style: const TextStyle(fontSize: 11.5, color: _kInkSoft, fontWeight: FontWeight.w600),
            ),
          ),

          _fieldLabel('CAPTURE SOURCE PROJECT'),
          _studioDropdown<int>(
            value: _selectedCaptureProject?.id ?? 0,
            icon: Icons.folder_open_rounded,
            items: [
              const (0, 'Curated pixel-art templates'),
              for (final p in userProjects.take(15)) (p.id, 'My project: ${p.name}'),
            ],
            onChanged: _busy
                ? null
                : (id) {
                    setState(() {
                      _selectedCaptureProject = id == 0
                          ? null
                          : userProjects.where((p) => p.id == id).firstOrNull;
                    });
                  },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _topButton(
                  icon: Icons.camera_alt_rounded,
                  label: 'Capture Scene',
                  primary: false,
                  onTap: _busy ? null : () => _runCaptureOne(state),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                tooltip: 'Import PNG file',
                onPressed: _busy
                    ? null
                    : () async {
                        final ok = await _captureEngine.importManual(
                          scene: state.selectedScene,
                          locale: state.locale,
                          preset: state.preset,
                        );
                        if (ok) {
                          notifier.bumpRevision();
                          await _refreshSelectedChecks(ref.read(studioProvider));
                        }
                      },
                icon: const Icon(Icons.upload_file_rounded, size: 18),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Current screen: ${_selectedSource.label}',
              style: const TextStyle(fontSize: 11.5, color: _kInkSoft, fontWeight: FontWeight.w700),
            ),
          ),

          const Divider(height: 28),
          _fieldLabel('ART DIRECTION'),
          Row(
            children: [
              for (final t in StudioTheme.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: t == StudioTheme.playful ? 8 : 0),
                    child: _themeCard(
                      theme: t,
                      selected: state.currentVariant.theme == t,
                      onTap: _busy ? null : () => notifier.setTheme(t),
                    ),
                  ),
                ),
            ],
          ),
          if (portrait)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: CheckboxListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Connect shots 1–3 into panorama', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                value: state.currentVariant.panorama,
                onChanged: _busy ? null : (v) => notifier.setPanorama(v ?? false),
              ),
            ),

          const Divider(height: 28),
          _fieldLabel('BACKGROUND'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.65,
            children: [
              for (final bg in BackgroundId.values)
                _backgroundSwatchCard(
                  bg: bg,
                  selected: style.background == bg,
                  onTap: _busy ? null : () => notifier.updateStyle((s) => s.copyWith(background: bg)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          _textLink(
            'Apply background to all 7 shots',
            _busy ? null : () => notifier.applyBackgroundToAll(style.background),
          ),
          _sliderRow('Detail', style.motif, 0, 1, (v) => notifier.updateStyle((s) => s.copyWith(motif: v))),

          if (portrait) ...[
            const Divider(height: 24),
            _fieldLabel('COMPOSITION'),
            _studioDropdown<PortraitLayoutId>(
              value: style.layout,
              icon: Icons.dashboard_customize_outlined,
              items: [for (final l in PortraitLayoutId.values) (l, l.label)],
              onChanged: _busy ? null : (v) => notifier.updateStyle((s) => s.copyWith(layout: v)),
            ),
            const SizedBox(height: 10),
            _studioDropdown<DeviceChoice>(
              value: style.device,
              icon: Icons.smartphone_rounded,
              items: [for (final d in DeviceChoice.values) (d, d.label)],
              onChanged: _busy ? null : (v) => notifier.updateStyle((s) => s.copyWith(device: v)),
            ),
            const SizedBox(height: 8),
            _sliderRow('Scale', style.scale, 0.7, 1.25, (v) => notifier.updateStyle((s) => s.copyWith(scale: v))),
            _sliderRow('Offset Y', style.offsetY, -200, 200, (v) => notifier.updateStyle((s) => s.copyWith(offsetY: v))),
            if (style.layout != PortraitLayoutId.art && style.layout != PortraitLayoutId.fullscreen)
              _sliderRow('Tilt', style.tilt ?? 0, -12, 12, (v) => notifier.updateStyle((s) => s.copyWith(tilt: v))),
            if (style.layout == PortraitLayoutId.art) ...[
              _fieldLabel('FEATURED ARTWORK'),
              _studioDropdown<String>(
                value: style.art,
                icon: Icons.auto_awesome_outlined,
                items: [for (final a in kStudioArtTemplates) (a, a.replaceAll('_', ' '))],
                onChanged: _busy ? null : (v) => notifier.updateStyle((s) => s.copyWith(art: v)),
              ),
            ],
            if (style.layout == PortraitLayoutId.duo) ...[
              _fieldLabel('BACKGROUND SCREEN'),
              _studioDropdown<StudioSceneId>(
                value: style.duoScene,
                icon: Icons.layers_outlined,
                items: [for (final sc in StudioSceneId.values) (sc, sc.label)],
                onChanged: _busy ? null : (v) => notifier.updateStyle((s) => s.copyWith(duoScene: v)),
              ),
            ],
          ],

          _fieldLabel('ACCENT COLOR'),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final col in _accentPresets)
                InkWell(
                  onTap: _busy ? null : () => notifier.setAccentColor(col),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (style.accent ?? state.selectedScene.color) == col ? _kInk : _kBorder,
                        width: (style.accent ?? state.selectedScene.color) == col ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const Divider(height: 28),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: _kAccentSoft, borderRadius: BorderRadius.circular(7)),
                child: Text(
                  (state.selectedScene.index + 1).toString().padLeft(2, '0'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: _kAccent),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                state.selectedScene.label,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: _kInk),
              ),
            ],
          ),
          _fieldLabel('HEADLINE (*ACCENT*)'),
          _studioTextField(_headlineController, maxLines: 3, onChanged: (v) => notifier.updateCopy(headline: v)),
          _fieldLabel('SUPPORTING LINE'),
          _studioTextField(_subtitleController, maxLines: 3, onChanged: (v) => notifier.updateCopy(subtitle: v)),
          if (portrait) ...[
            _fieldLabel('BADGE STICKER'),
            _studioTextField(
              _badgeController,
              maxLines: 1,
              maxLength: kMaxBadgeLength,
              hint: 'e.g. 190+ or NEW',
              onChanged: (v) => notifier.updateCopy(badge: v, clearBadge: v.trim().isEmpty),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              _textLink('Reset copy', _busy ? null : () {
                notifier.resetCurrentCopy();
                _lastCopyKey = '';
              }),
              const Spacer(),
              _topButton(
                icon: Icons.download_rounded,
                label: 'Export PNG',
                primary: true,
                onTap: _busy ? null : () => _runExport('one', state),
              ),
            ],
          ),

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _kQualityBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _kQualityBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SCREENSHOT CHECKS',
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: _kInk),
                ),
                const SizedBox(height: 6),
                if (_selectedIssues.isEmpty)
                  const Row(
                    children: [
                      Icon(Icons.check_circle, size: 15, color: Color(0xFF2F7A50)),
                      SizedBox(width: 6),
                      Text('Looks great — no issues.', style: TextStyle(fontSize: 12, color: _kInk)),
                    ],
                  )
                else
                  for (final issue in _selectedIssues)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            issue.level == CheckLevel.error ? Icons.error : Icons.warning_amber_rounded,
                            size: 15,
                            color: issue.level == CheckLevel.error ? const Color(0xFF9F3B2F) : const Color(0xFF9C6B16),
                          ),
                          const SizedBox(width: 6),
                          Expanded(child: Text(issue.message, style: const TextStyle(fontSize: 11.5, color: _kInk))),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkspace(StudioState state, StudioNotifier notifier) {
    final showFeatureGraphic = state.preset == StudioPreset.play || state.preset.isBanner;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Intro header matching studio/studio.css
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PIXEL ART · ANIMATION · LIVE AUTO-CAPTURE',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.4, color: _kInkSoft),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Your next great store listing.',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: _kInk, letterSpacing: -0.5),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: _kSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _kBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(color: Color(0xFF6AAF93), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${state.locale.label} · ${state.preset.width} × ${state.preset.height}',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _kInkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_busy || _notice != null || _error != null) ...[
            _buildStatusBanner(),
            const SizedBox(height: 16),
          ],

          // View toggle & A/B/C controls
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: _kAccentSoft, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _viewTab(
                      'All 7 shots · ${state.locale.label}',
                      !state.showAllLanguages,
                      () => notifier.setShowAllLanguages(false),
                    ),
                    _viewTab(
                      '${state.selectedScene.label} · 12 languages',
                      state.showAllLanguages,
                      () => notifier.setShowAllLanguages(true),
                    ),
                  ],
                ),
              ),
              _topButton(
                icon: Icons.compare_rounded,
                label: state.compareVariants ? 'Hide A/B/C' : 'Compare A/B/C',
                primary: false,
                onTap: () => notifier.setCompareVariants(!state.compareVariants),
              ),
              _topButton(
                icon: Icons.archive_outlined,
                label: 'Export A/B/C · 21 PNGs',
                primary: false,
                onTap: _busy ? null : () => _runExport('abc', state),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (showFeatureGraphic) ...[
            _buildFeatureGraphicCard(state, notifier),
            const SizedBox(height: 20),
          ],

          if (state.compareVariants) ...[
            _buildAbcComparison(state),
            const SizedBox(height: 20),
          ],

          LayoutBuilder(
            builder: (context, constraints) {
              final isPortrait = state.preset.isPortrait;
              final targetCardW = isPortrait ? 250.0 : 420.0;
              final cols = (constraints.maxWidth / targetCardW).floor().clamp(1, isPortrait ? 4 : 2);
              final cardW = (constraints.maxWidth - (cols - 1) * 18) / cols;

              final items = !state.showAllLanguages
                  ? [
                      for (final scene in StudioSceneId.values)
                        _ShotPreviewCard(
                          renderer: _renderer,
                          spec: buildShotSpec(state.currentVariant, scene, state.locale, state.preset),
                          revision: state.revision,
                          selected: scene == state.selectedScene,
                          number: (scene.index + 1).toString().padLeft(2, '0'),
                          title: scene.label,
                          cardWidth: cardW,
                          onTap: () => notifier.setSelectedScene(scene),
                          onCapture: _busy
                              ? null
                              : () {
                                  notifier.setSelectedScene(scene);
                                  _runCaptureOne(ref.read(studioProvider), scene: scene);
                                },
                          onExport: _busy ? null : () => _runExport('one', state, scene: scene),
                        ),
                    ]
                  : [
                      for (final lang in StudioLanguage.values)
                        _ShotPreviewCard(
                          renderer: _renderer,
                          spec: buildShotSpec(state.currentVariant, state.selectedScene, lang, state.preset),
                          revision: state.revision,
                          selected: lang == state.locale,
                          number: lang.code.toUpperCase(),
                          title: lang.label,
                          cardWidth: cardW,
                          onTap: () => notifier.setLocale(lang),
                        ),
                    ];

              return Wrap(spacing: 18, runSpacing: 18, children: items);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final isErr = _error != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isErr ? const Color(0xFFFFF0EC) : const Color(0xFFFCFAFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isErr ? const Color(0xFFEDC7BD) : const Color(0xFFDED6EC)),
      ),
      child: Row(
        children: [
          if (_busy) ...[
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _kAccent)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_progressLabel, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: _kInk)),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progressTotal > 0 ? _progressDone / _progressTotal : null,
                      backgroundColor: _kAccentSoft,
                      color: _kAccent,
                      minHeight: 5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text('$_progressDone / $_progressTotal', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _kInkMuted)),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                _captureCancel?.cancel();
                _exportCancel?.cancel();
              },
              child: const Text('Cancel'),
            ),
          ] else ...[
            Icon(
              isErr ? Icons.error_outline : Icons.check_circle_outline,
              size: 18,
              color: isErr ? const Color(0xFF9F5147) : const Color(0xFF2F7A50),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _error ?? _notice ?? '',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isErr ? const Color(0xFF9F5147) : _kInk,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: () => setState(() {
                _error = null;
                _notice = null;
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAbcComparison(StudioState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('A / B / C Comparison (Search-Result Trio)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: _kInk)),
          const SizedBox(height: 12),
          for (final v in VariantId.values) ...[
            Text('${v.id} — ${v.label}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: _kInkMuted)),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final scene in StudioSceneId.values.take(3))
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _ShotPreviewCard(
                        renderer: _renderer,
                        spec: buildShotSpec(state.variants[v]!, scene, state.locale, state.preset),
                        revision: state.revision,
                        selected: v == state.variantId && scene == state.selectedScene,
                        number: (scene.index + 1).toString().padLeft(2, '0'),
                        title: scene.label,
                        cardWidth: 185,
                        onTap: () {
                          ref.read(studioProvider.notifier)
                            ..setVariantId(v)
                            ..setSelectedScene(scene);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildFeatureGraphicCard(StudioState state, StudioNotifier notifier) {
    final isAppStore = state.preset.isBanner;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isAppStore
                    ? 'App Store Header + Search Results (5244 × 2950)'
                    : 'Play Store Feature Graphic (1024 × 500)',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _kInk),
              ),
              const Spacer(),
              _topButton(
                icon: Icons.download_rounded,
                label: 'Export Graphic PNG',
                primary: true,
                onTap: _busy ? null : () => _runExport('feature', state),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        const ['LEFT PHONE', 'CENTRE PHONE', 'RIGHT PHONE'][i],
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _kInkMuted),
                      ),
                      const SizedBox(height: 4),
                      _studioDropdown<StudioSceneId>(
                        value: state.featureSlots[i],
                        icon: Icons.smartphone_rounded,
                        items: [for (final sc in StudioSceneId.values) (sc, sc.label)],
                        onChanged: _busy ? null : (v) => notifier.setFeatureSlot(i, v),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _viewTab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? _kSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: active ? const [BoxShadow(color: Color(0x1829283D), blurRadius: 3, offset: Offset(0, 1))] : null,
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: active ? _kInk : _kInkMuted),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 7),
        child: Text(
          text,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.9, color: _kInkMuted),
        ),
      );

  Widget _textLink(String label, VoidCallback? onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: onTap == null ? _kInkSoft.withValues(alpha: 0.4) : _kAccent,
            ),
          ),
        ),
      );

  Widget _pillChoice({required String label, required String sublabel, required bool selected, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF7F3FF) : _kSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? _kAccent : _kInputBorder, width: selected ? 1.8 : 1),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: selected ? _kAccent : _kInk)),
            Text(
              sublabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: _kInkSoft),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studioDropdown<T>({
    required T value,
    required IconData icon,
    required List<(T, String)> items,
    ValueChanged<T>? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _kInputBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _kInkSoft),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isExpanded: true,
                isDense: true,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: _kInk),
                items: [
                  for (final (v, label) in items)
                    DropdownMenuItem(value: v, child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: onChanged == null ? null : (v) => v != null ? onChanged(v) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeCard({required StudioTheme theme, required bool selected, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF7F3FF) : _kSurface,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? _kAccent : _kInputBorder, width: selected ? 2 : 1),
        ),
        child: Column(
          children: [
            Container(
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: theme == StudioTheme.playful
                    ? const LinearGradient(colors: [Color(0xFF1A2552), Color(0xFF53338E), Color(0xFF1F7A7A)])
                    : const LinearGradient(colors: [Color(0xFF18192E), Color(0xFF232645)]),
              ),
            ),
            const SizedBox(height: 6),
            Text(theme.label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _kInk)),
          ],
        ),
      ),
    );
  }

  Widget _backgroundSwatchCard({required BackgroundId bg, required bool selected, VoidCallback? onTap}) {
    final gradient = switch (bg) {
      BackgroundId.scene => const LinearGradient(colors: [Color(0xFF080D24), Color(0xFF5678BE), Color(0xFFFFA89A)]),
      BackgroundId.synthgrid => const LinearGradient(colors: [Color(0xFF070718), Color(0xFFFF4D8D), Color(0xFF120C2B)]),
      BackgroundId.aurora => const LinearGradient(colors: [Color(0xFF060B22), Color(0xFF4CE0FF), Color(0xFF8A55F7)]),
      BackgroundId.spotlight => const LinearGradient(colors: [Color(0xFF060814), Color(0xFF3E6B42), Color(0xFF050712)]),
      BackgroundId.prism => const LinearGradient(colors: [Color(0xFF120B2E), Color(0xFF44428B), Color(0xFF24536A)]),
      BackgroundId.flat => const LinearGradient(colors: [Color(0xFF0B1438), Color(0xFF1E3B8A)]),
      BackgroundId.retro => const LinearGradient(colors: [Color(0xFF0A0622), Color(0xFF64228C), Color(0xFFD4477B)]),
      BackgroundId.blueprint => const LinearGradient(colors: [Color(0xFF071226), Color(0xFF1C3F66)]),
      BackgroundId.gallery => const LinearGradient(colors: [Color(0xFF070A1C), Color(0xFF1E2D5E)]),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: selected ? _kAccent : _kInputBorder, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), gradient: gradient),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bg.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: _kInk),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studioTextField(
    TextEditingController controller, {
    required int maxLines,
    int? maxLength,
    String? hint,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _kInk),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFFCFBFE),
        isDense: true,
        contentPadding: const EdgeInsets.all(10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _kInputBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _kInputBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: const BorderSide(color: _kAccent, width: 1.8)),
      ),
      onChanged: onChanged,
    );
  }

  Widget _sliderRow(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(width: 58, child: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _kInkMuted))),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: _busy ? null : onChanged,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text(
            value.toStringAsFixed(value.abs() >= 10 ? 0 : 2),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _kInkMuted),
          ),
        ),
      ],
    );
  }
}

class _ShotPreviewCard extends StatefulWidget {
  const _ShotPreviewCard({
    required this.renderer,
    required this.spec,
    required this.revision,
    required this.selected,
    required this.number,
    required this.title,
    required this.cardWidth,
    required this.onTap,
    this.onCapture,
    this.onExport,
  });

  final StudioRenderer renderer;
  final ShotSpec spec;
  final int revision;
  final bool selected;
  final String number;
  final String title;
  final double cardWidth;
  final VoidCallback onTap;
  final VoidCallback? onCapture;
  final VoidCallback? onExport;

  @override
  State<_ShotPreviewCard> createState() => _ShotPreviewCardState();
}

class _ShotPreviewCardState extends State<_ShotPreviewCard> {
  Uint8List? _bytes;
  ScreenSource? _source;
  Timer? _debounce;
  int _renderToken = 0;

  @override
  void initState() {
    super.initState();
    _scheduleRender();
  }

  @override
  void didUpdateWidget(covariant _ShotPreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec.cacheKey != widget.spec.cacheKey || oldWidget.revision != widget.revision) {
      _scheduleRender();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _scheduleRender() {
    _debounce?.cancel();
    final token = ++_renderToken;
    _debounce = Timer(const Duration(milliseconds: 140), () async {
      final res = await widget.renderer.renderShot(widget.spec, fullSize: false);
      if (!mounted || token != _renderToken) return;
      setState(() {
        _bytes = res.pngBytes;
        _source = res.source;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final preset = widget.spec.preset;
    final aspect = preset.width / preset.height;

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        width: widget.cardWidth,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: widget.selected ? const Color(0xFF9A8CD8) : _kBorder,
            width: widget.selected ? 2 : 1,
          ),
          boxShadow: widget.selected
              ? const [BoxShadow(color: Color(0x26A294E5), blurRadius: 0, spreadRadius: 2)]
              : const [BoxShadow(color: Color(0x0A332641), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  widget.number,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: _kInkSoft),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _kInk),
                  ),
                ),
                if (widget.selected)
                  const Text(
                    'Selected',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: _kAccent),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: AspectRatio(
                aspectRatio: aspect,
                child: _bytes != null
                    ? Image.memory(_bytes!, fit: BoxFit.cover, gaplessPlayback: true)
                    : Container(
                        color: widget.spec.scene.soft,
                        child: const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: _source == ScreenSource.autoCaptured
                        ? const Color(0xFFE3F4EA)
                        : _source == ScreenSource.imported
                            ? _kAccentSoft
                            : const Color(0xFFFFF1C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _source?.label ?? 'Rendering…',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: _source == ScreenSource.autoCaptured
                          ? const Color(0xFF2F7A50)
                          : _source == ScreenSource.imported
                              ? _kAccent
                              : const Color(0xFF8A6516),
                    ),
                  ),
                ),
                const Spacer(),
                if (widget.onCapture != null)
                  IconButton(
                    tooltip: 'Re-capture live screen',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    icon: const Icon(Icons.camera_alt_outlined, size: 15, color: _kInkMuted),
                    onPressed: widget.onCapture,
                  ),
                if (widget.onExport != null)
                  IconButton(
                    tooltip: 'Export PNG',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    icon: const Icon(Icons.download_rounded, size: 15, color: _kInkMuted),
                    onPressed: widget.onExport,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
