// Web-only entry point for the local Screenshot Studio server.
import 'dart:js_interop';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/models/project_model.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:web/web.dart' as web;

import '../app/theme/theme.dart';
import '../app/theme/mix/pv_mix_tokens.dart';
import '../core/services/analytics_service.dart';
import '../data/storage/local_storage.dart';
import '../l10n/strings.dart';
import '../main.dart' as app;
import '../providers/providers.dart';
import '../ui/widgets/theme_selector.dart';
import 'screenshot_studio/capture/scene_recipes.dart';
import 'screenshot_studio/capture/template_loader.dart';
import 'screenshot_studio/models/studio_models.dart';

Future<void> main() async {
  final query = Uri.base.queryParameters;
  final origin = query['studio'];
  if (origin == null) {
    app.main();
    return;
  }
  if (!const {'http://127.0.0.1:5173', 'http://127.0.0.1:5174', 'http://127.0.0.1:4173'}.contains(origin)) return;
  // A non-null assertion can trigger a forbidden toString read on a cross-origin Window.
  final parent = web.window.parent;
  void send(String type, [JSAny? data]) =>
      parent?.postMessage({'type': 'picell.$type', 'data': data}.jsify(), origin.toJS);

  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Future.wait([LocalStorage.init(), dotenv.load(fileName: '.env')]);
    final scene = StudioSceneId.values.byName(query['scene']!);
    final preset = StudioPreset.values.byName(query['preset']!);
    final language = StudioLanguage.values.byName(query['locale']!);
    final design = query['design'];
    if (design != null && !RegExp(r'^[a-z0-9_]+$').hasMatch(design)) {
      throw ArgumentError('Invalid design');
    }
    Project? project;
    if (design != null) {
      if (const {
        'pencil_scout',
        'ember_koi',
        'neon_noodles',
        'last_train_at_dusk',
        'wandering_lighthouse',
        'steam_robot',
        'alchemist_workshop',
        'victorian_clock',
        'mechanical_cat',
        'clockwork_owl',
        'brass_airship',
        'gearbox'
      }.contains(design)) {
        final data = await rootBundle.load('assets/data/$design.pxv');
        project = Project.fromBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
      } else {
        final template = await StudioTemplateLoader.load(design);
        if (template == null) throw StateError('Cannot open $design');
        project = template.toProject(id: -9100);
      }
    }
    final screen = await StudioSceneRecipes.buildSceneWidget(
      scene: scene,
      preset: preset,
      userProject: project,
    );
    final key = GlobalKey();
    runApp(ProviderScope(
      overrides: [
        if (query['theme'] == 'steampunk')
          themeProvider.overrideWith((_) => ThemeProvider.preview(AppTheme.fromType(ThemeType.steampunk))),
        analyticsProvider.overrideWithValue(AnalyticsService(LocalStorage()))
      ],
      child: Consumer(builder: (context, ref, _) {
        final theme = ref.watch(themeProvider).theme;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme.themeData,
          locale: language.flutterLocale,
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: screen,
          builder: (_, child) => PvMixScope(theme: theme, child: RepaintBoundary(key: key, child: child)),
        );
      }),
    ));
    await WidgetsBinding.instance.endOfFrame;
    var busy = false;
    web.window.addEventListener(
        'message',
        ((web.MessageEvent event) async {
          if (event.origin != origin || !identical(event.source, parent) || event.data != 'picell.capture'.toJS || busy) {
            return;
          }
          busy = true;
          try {
            await WidgetsBinding.instance.endOfFrame;
            final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: preset.capturePixelRatio);
            try {
              final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
              send('png', bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes).toJS);
            } finally {
              image.dispose();
            }
          } catch (error) {
            send('error', error.toString().toJS);
          } finally {
            busy = false;
          }
        }).toJS);
    send('ready');
  } catch (error) {
    send('error', error.toString().toJS);
  }
}
