import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/app/theme/theme.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/rig/rig.dart';
import 'package:picell/l10n/strings.dart';
import 'package:picell/pixel/rig/rig_editor_controller.dart';
import 'package:picell/ui/screens/rig_editor/rig_canvas.dart';
import 'package:picell/ui/screens/rig_editor/rig_editor_screen.dart';
import 'package:picell/ui/screens/rig_editor/rig_panels.dart';

void main() {
  Layer makeLayer(String key, String name, {int color = 0xFF33AAFF}) {
    final pixels = Uint32List(16 * 16);
    for (var y = 4; y < 12; y++) {
      for (var x = 4; x < 12; x++) {
        pixels[y * 16 + x] = color;
      }
    }
    return Layer(layerId: key.hashCode, id: 'id-$key', stableKey: key, name: name, pixels: pixels);
  }

  Rig sampleRig() => const Rig(
        id: 'rig_redesign',
        stateId: 1,
        bones: [
          Bone(id: 'spine', name: 'Spine', head: Offset(8, 12), length: 5, restAngle: -90),
          Bone(id: 'arm_l', name: 'arm_l', parentId: 'spine', head: Offset(8, 7), length: 4, restAngle: 180),
          Bone(id: 'hand_l', name: 'hand_l', parentId: 'arm_l', head: Offset(4, 7), length: 3, restAngle: 180),
        ],
        parts: [
          RigPart(id: 'p1', boneId: 'spine', layerKey: 'body', drawOrder: 0),
          RigPart(id: 'p2', boneId: 'arm_l', layerKey: 'arm', drawOrder: 1),
        ],
        ikChains: [
          IkChain(id: 'ik1', name: 'hand_l_ik', tipBoneId: 'hand_l', boneCount: 2),
        ],
        clips: [
          RigClip(
            id: 'c1',
            name: 'Idle',
            length: 6,
            fps: 12,
            keyframes: [
              RigKeyframe(time: 0, boneId: 'spine', rotation: 0),
              RigKeyframe(time: 3, boneId: 'spine', rotation: 15),
            ],
            ikKeyframes: [
              IkKeyframe(time: 0, chainId: 'ik1', target: Offset(3, 6), mix: 0.75),
            ],
            orderKeyframes: [
              DrawOrderKeyframe(time: 2, boneId: 'arm_l', offset: 1),
            ],
            swapKeyframes: [
              SlotSwapKeyframe(time: 4, boneId: 'arm_l', layerKey: 'alt'),
            ],
          ),
        ],
      );

  Future<void> pumpEditor(
    WidgetTester tester, {
    required Rig rig,
    Size screen = const Size(1440, 900),
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      theme: theme ?? AppTheme.defaultTheme.themeData,
      home: RigEditorScreen(
        rig: rig,
        restLayers: [
          makeLayer('body', 'Body', color: 0xFF44AAFF),
          makeLayer('arm', 'Arm', color: 0xFFFF8844),
          makeLayer('alt', 'Arm Open', color: 0xFF44FF88),
        ],
        width: 16,
        height: 16,
        title: 'Hero',
      ),
    ));
    await tester.pumpAndSettle();
  }

  RigEditorController controllerOf(WidgetTester tester) =>
      tester.widget<RigCanvas>(find.byType(RigCanvas)).controller;

  group('Phase 3 Studio Redesign & Pro Controls', () {
    testWidgets('renders cleanly on Desktop (1440×900) and Mobile (390×844) in Dark and Cherry Blossom themes',
        (tester) async {
      final themes = [
        AppTheme.defaultTheme.themeData,
        AppTheme.fromType(ThemeType.cherryBlossom).themeData,
      ];
      final sizes = [const Size(1440, 900), const Size(390, 844)];

      for (final theme in themes) {
        for (final size in sizes) {
          await pumpEditor(tester, rig: sampleRig(), screen: size, theme: theme);
          expect(tester.takeException(), isNull);

          // Switch to Animate mode and verify zero layout overflow.
          await tester.tap(find.byKey(const ValueKey('rig-mode-animate')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('Setup 3-tab inspector wires Mirror, Hide/Lock, Auto-weight, and Pixel Quality toggles',
        (tester) async {
      await pumpEditor(tester, rig: sampleRig());
      final c = controllerOf(tester);

      // Tab 0: Bones — select arm_l, mirror it, hide/lock spine.
      expect(find.byKey(const ValueKey('rig-tab-bones')), findsOneWidget);
      await tester.tap(find.text('arm_l'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('rig-mirror-selected-bones')));
      await tester.pump();
      expect(c.rig.bones.any((b) => b.name == 'arm_r'), isTrue);

      await tester.tap(find.byKey(const ValueKey('hide-bone-spine')));
      await tester.pump();
      expect(c.isBoneHidden('spine'), isTrue);
      expect(find.byKey(const ValueKey('rig-unhide-all-bones')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rig-unhide-all-bones')));
      await tester.pump();
      expect(c.isBoneHidden('spine'), isFalse);

      await tester.tap(find.byKey(const ValueKey('lock-bone-spine')));
      await tester.pump();
      expect(c.isBoneLocked('spine'), isTrue);

      // Tab 1: Layers — Heatmap toggle & Auto-weight button.
      await tester.tap(find.byKey(const ValueKey('rig-tab-layers')));
      await tester.pump();
      expect(find.text('Rigid'), findsAtLeastNWidgets(1));
      await tester.tap(find.byKey(const ValueKey('rig-layers-heatmap')));
      await tester.pump();
      expect(c.showInfluenceOverlay, isTrue);
      await tester.tap(find.byKey(const ValueKey('rig-layers-autoweight')));
      await tester.pump();
      expect(find.text('Weights'), findsAtLeastNWidgets(1));

      // Tab 2: Rigging — Pixel quality switches.
      await tester.tap(find.byKey(const ValueKey('rig-tab-rigging')));
      await tester.pump();
      final list = find.descendant(of: find.byType(RigSidePanel), matching: find.byType(Scrollable)).first;
      for (final key in const ['rig-bridge-gaps', 'rig-snap-grid', 'rig-clean-orphans']) {
        final target = find.byKey(ValueKey(key));
        await tester.scrollUntilVisible(target, 120, scrollable: list);
        await tester.tap(target);
        await tester.pump();
      }
      expect(c.rig.settings.bridgeJointGaps, isTrue);
      expect(c.rig.settings.snapJointsToPixelGrid, isTrue);
      expect(c.rig.settings.cleanOrphanPixels, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Animate 3-tab inspector wires Sprite Swap, Follow-Through, IK Mix, Bake IK→FK, and Pose Grid',
        (tester) async {
      await pumpEditor(tester, rig: sampleRig());
      final c = controllerOf(tester);

      // Tab key toggles Setup → Animate!
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(c.mode, RigMode.animate);

      // Tab 0: Pose — select arm_l and verify deduplicated Pose section, Sprite Swap, Follow-through dialog.
      await tester.tap(find.text('arm_l').first);
      await tester.pump();
      expect(find.text('Numeric pose'), findsNothing);

      final followBtn = find.byKey(const ValueKey('rig-follow-through'));
      final list = find.descendant(of: find.byType(RigSidePanel), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(followBtn, 120, scrollable: list);
      await tester.ensureVisible(followBtn);
      await tester.pump();
      expect(find.byKey(const ValueKey('rig-slot-swap')), findsOneWidget);

      await tester.tap(followBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rig-follow-through-apply')));
      await tester.pumpAndSettle();
      expect(c.activeClip.keyframes.where((k) => k.boneId == 'arm_l'), isNotEmpty);

      // Tab 1: IK — shows FK/IK Mix slider and Bake IK → FK button.
      await tester.tap(find.byKey(const ValueKey('rig-tab-ik')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ik-chain-row-ik1')));
      await tester.pump();
      expect(find.byKey(const ValueKey('rig-ik-mix')), findsOneWidget);
      expect(find.byKey(const ValueKey('rig-bake-ik-fk')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rig-bake-ik-fk')));
      await tester.pump();
      expect(c.activeClip.ikKeyframes, isEmpty);

      // Tab 2: Poses — save a pose and verify thumbnail card renders.
      await tester.tap(find.byKey(const ValueKey('rig-tab-poses')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('save-pose')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(c.savedPoses, hasLength(1));
      expect(find.byKey(ValueKey('pose-${c.savedPoses.single.id}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Top bar validation pill displays issues and Auto-fix resolves safe errors in one tap',
        (tester) async {
      const broken = Rig(
        id: 'broken',
        stateId: 1,
        bones: [
          Bone(id: 'b1', name: 'Spine', head: Offset(8, 8), length: 4, minAngle: 45, maxAngle: -45),
        ],
      );
      await pumpEditor(tester, rig: broken);
      final c = controllerOf(tester);
      expect(c.issues, isNotEmpty);
      expect(find.byKey(const ValueKey('rig-issues-pill')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('rig-issues-pill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('rig-autofix-issues')));
      await tester.pumpAndSettle();

      expect(c.bone('b1')!.minAngle, -45);
      expect(c.bone('b1')!.maxAngle, 45);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Timeline renders draw-order/swap markers, inline curve drawer, and mobile scrubber collapse',
        (tester) async {
      await pumpEditor(tester, rig: sampleRig());
      await tester.tap(find.byKey(const ValueKey('rig-mode-animate')));
      await tester.pumpAndSettle();

      // Draw order and sprite swap indicator markers on bone track.
      expect(find.byKey(const ValueKey('orderkey-arm_l-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('swapkey-arm_l-4')), findsOneWidget);

      // Inline curve drawer toggles cleanly.
      expect(find.byKey(const ValueKey('rig-inline-curve-drawer')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('rig-curve-drawer-toggle')));
      await tester.pump();
      expect(find.byKey(const ValueKey('rig-inline-curve-drawer')), findsOneWidget);

      // Keyboard shortcut G toggles onion skin ghosting.
      final c = controllerOf(tester);
      expect(c.ghostSkeleton, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
      await tester.pump();
      expect(c.ghostSkeleton, isTrue);
      expect(tester.takeException(), isNull);

      // Mobile viewport collapses timeline to one-thumb scrubber and expands on tap.
      await pumpEditor(tester, rig: sampleRig(), screen: const Size(390, 844));
      await tester.tap(find.byKey(const ValueKey('rig-mode-animate')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rig-mobile-scrubber')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rig-timeline-expand')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rig-mobile-scrubber')), findsNothing);
      expect(find.byKey(const ValueKey('rig-timeline-collapse')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('rig-timeline-collapse')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('rig-mobile-scrubber')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Upgraded GIF preview dialog shows scale chips, backdrop options, and Sprite sheet export',
        (tester) async {
      await pumpEditor(tester, rig: sampleRig());
      await tester.tap(find.byKey(const ValueKey('rig-mode-animate')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Preview as GIF'));
      await tester.runAsync(() async {
        for (var i = 0; i < 40; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          await tester.pump();
          if (find.byKey(const ValueKey('save-rig-sheet')).evaluate().isNotEmpty) break;
        }
      });
      await tester.pump();

      expect(find.text('1×'), findsOneWidget);
      expect(find.text('2×'), findsOneWidget);
      expect(find.text('4×'), findsOneWidget);
      expect(find.text('8×'), findsOneWidget);
      expect(find.text('Auto'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.byKey(const ValueKey('save-rig-sheet')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
