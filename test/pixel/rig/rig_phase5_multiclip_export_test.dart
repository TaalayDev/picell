import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:picell/data.dart';
import 'package:picell/pixel/rig/presets/motion_catalog.dart';
import 'package:picell/pixel/rig/rig_bake.dart';
import 'package:picell/pixel/rig/rig_gif.dart';

import 'fake_project_repo.dart';
import 'rig_test_support.dart';

void main() {
  const w = 8, h = 8;
  const source = AnimationStateModel(id: 1, name: 'Hero', frameRate: 12);

  final restPixels = parseGrid([
    '........',
    '........',
    '..W.....',
    '........',
    '........',
    '........',
    '........',
    '........',
  ]);

  AnimationFrame restFrame() => AnimationFrame(
        id: 10,
        name: 'Frame 1',
        stateId: 1,
        duration: 100,
        layers: [Layer(layerId: 5, id: 'l', name: 'Body', pixels: restPixels, stableKey: 'body')],
      );

  Rig multiClipRig() => const Rig(
        id: 'r',
        stateId: 1,
        activeClipId: 'walk',
        bones: [Bone(id: 'root', name: 'root', head: Offset(4.5, 4.5), length: 2)],
        parts: [RigPart(id: 'p', boneId: 'root', layerKey: 'body')],
        clips: [
          RigClip(
            id: 'idle',
            name: 'Idle',
            length: 2,
            fps: 8,
            keyframes: [RigKeyframe(time: 0, boneId: 'root', translation: Offset(0, 1))],
          ),
          RigClip(
            id: 'walk',
            name: 'Walk',
            length: 3,
            fps: 12,
            keyframes: [
              RigKeyframe(time: 0, boneId: 'root'),
              RigKeyframe(time: 2, boneId: 'root', translation: Offset(2, 0)),
            ],
          ),
        ],
      );

  group('Phase 5 — Multi-clip independent baking', () {
    test('bakeAllClips creates separate output states per clip and preserves each on re-bake', () async {
      final repo = FakeProjectRepo();
      final service = RigBakeService(repo);
      final progress = <double>[];

      final res = await service.bakeAllClips(
        projectId: 1,
        rig: multiClipRig(),
        states: [source],
        frames: [restFrame()],
        width: w,
        height: h,
        onProgress: progress.add,
      );

      expect(res.states, hasLength(3), reason: 'source + Idle + Walk');
      final idleClip = res.rig.clips.firstWhere((c) => c.id == 'idle');
      final walkClip = res.rig.clips.firstWhere((c) => c.id == 'walk');
      expect(idleClip.outputStateId, isNotNull);
      expect(walkClip.outputStateId, isNotNull);
      expect(idleClip.outputStateId, isNot(walkClip.outputStateId));
      expect(res.outputState.id, walkClip.outputStateId, reason: 'active clip is focused');

      final idleState = res.states.firstWhere((s) => s.id == idleClip.outputStateId);
      final walkState = res.states.firstWhere((s) => s.id == walkClip.outputStateId);
      expect(idleState.name, 'Hero · Idle');
      expect(walkState.name, 'Hero · Walk');
      expect(res.frames.where((f) => f.stateId == idleState.id), hasLength(2));
      expect(res.frames.where((f) => f.stateId == walkState.id), hasLength(3));
      expect(progress.last, closeTo(1.0, 1e-6));

      // Re-baking updates the same two states without creating duplicates.
      final res2 = await service.bakeAllClips(
        projectId: 1,
        rig: res.rig,
        states: res.states,
        frames: res.frames,
        width: w,
        height: h,
      );
      expect(res2.states, hasLength(3));

      // RigDocument.remapStateIds remaps per-clip outputStateIds as well.
      final encoded = RigDocument.encode([res.rig]);
      final remapped = RigDocument.decode(
        RigDocument.remapStateIds(encoded, {1: 100, idleState.id: 200, walkState.id: 300}),
      ).single;
      expect(remapped.stateId, 100);
      expect(remapped.outputStateId, 300);
      expect(remapped.clips.firstWhere((c) => c.id == 'idle').outputStateId, 200);
      expect(remapped.clips.firstWhere((c) => c.id == 'walk').outputStateId, 300);
    });
  });

  group('Phase 5 — Sprite sheet & matte GIF export', () {
    test('renderSpriteSheet exports crisp multi-clip PNG rows at chosen scale', () async {
      final layer = Layer(layerId: 0, id: 'l', name: 'Body', pixels: restPixels, stableKey: 'body');
      final pngBytes = await RigGif.renderSpriteSheet(
        rig: multiClipRig(),
        restLayers: [layer],
        width: w,
        height: h,
        scale: 2,
        allClips: true,
      );
      final decoded = img.decodePng(pngBytes)!;
      // 2 clips (rows), max 3 frames (cols), each 16x16 at 2x scale.
      expect(decoded.width, 3 * w * 2);
      expect(decoded.height, 2 * h * 2);
    });

    test('render supports explicit scale and opaque matteColor', () async {
      final layer = Layer(layerId: 0, id: 'l', name: 'Body', pixels: restPixels, stableKey: 'body');
      final gifBytes = await RigGif.render(
        rig: multiClipRig(),
        restLayers: [layer],
        width: w,
        height: h,
        scale: 2,
        matteColor: 0xFF102030,
      );
      final gif = img.decodeGif(gifBytes)!;
      expect((gif.width, gif.height), (16, 16));
      final bg = gif.frames.first.getPixel(0, 0);
      expect(bg.a, 255);
      expect(bg.b, greaterThan(bg.r));
    });
  });

  group('Phase 5 — Expanded motion preset catalog', () {
    test('wind_flutter, hop, and collapse are registered and lookup cleanly', () {
      expect(MotionPresets.byId('wind_flutter'), isNotNull);
      expect(MotionPresets.byId('hop'), isNotNull);
      expect(MotionPresets.byId('collapse'), isNotNull);
    });
  });
}
