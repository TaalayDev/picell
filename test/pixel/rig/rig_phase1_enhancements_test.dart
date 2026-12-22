import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/rig/rig.dart';
import 'package:picell/pixel/rig/affine2.dart';
import 'package:picell/pixel/rig/rig_baker.dart';
import 'package:picell/pixel/rig/rig_editor_controller.dart';
import 'package:picell/pixel/rig/rig_solver.dart';
import 'package:picell/pixel/rig/rotsprite.dart';

void main() {
  group('Phase 1 — Solver evaluation memoization', () {
    test('repeated reads on the same frame evaluate FK/IK only once', () {
      const upper = Bone(id: 'upper', name: 'upper', head: Offset(4.5, 8.5), length: 4);
      const lower = Bone(id: 'lower', name: 'lower', parentId: 'upper', head: Offset(8.5, 8.5), length: 4);
      const chain = IkChain(id: 'ik', tipBoneId: 'lower');
      final rig = Rig(
        id: 'r',
        stateId: 1,
        bones: const [upper, lower],
        ikChains: const [chain],
        clips: const [
          RigClip(
            id: 'c',
            name: 'c',
            length: 4,
            ikKeyframes: [IkKeyframe(time: 0, chainId: 'ik', target: Offset(8.5, 4.5))],
          ),
        ],
      );
      final c = RigEditorController(rig: rig, restLayers: const [], width: 16, height: 16)..mode = RigMode.animate;
      c.debugSolveCount = 0;

      for (var i = 0; i < 20; i++) {
        c.poses;
        c.displayBones;
        c.shownPoseOf('upper');
        c.shownPoseOf('lower');
        c.ikHandle(chain);
        c.isIkDriven('lower');
      }
      expect(c.debugSolveCount, 1);

      c.setTime(1);
      c.displayBones;
      expect(c.debugSolveCount, 2);
    });
  });

  group('Phase 1 — Porter-Duff alpha compositing in RigBaker', () {
    test('semi-transparent top layer blends over opaque bottom layer instead of replacing it', () {
      const w = 4, h = 4;
      final bgPixels = Uint32List(w * h)..fillRange(0, w * h, 0xFF0000FF); // opaque blue
      final fgPixels = Uint32List(w * h)..fillRange(0, w * h, 0x80FF0000); // ~50% alpha red
      final bg = Layer(layerId: 0, id: 'bg', name: 'BG', pixels: bgPixels, stableKey: 'bg');
      final fg = Layer(layerId: 0, id: 'fg', name: 'FG', pixels: fgPixels, stableKey: 'fg');

      final rig = Rig(
        id: 'r',
        stateId: 1,
        bones: const [Bone(id: 'root', name: 'root', head: Offset(2, 2), length: 2)],
        parts: const [
          RigPart(id: 'p0', boneId: 'root', layerKey: 'bg', drawOrder: 0),
          RigPart(id: 'p1', boneId: 'root', layerKey: 'fg', drawOrder: 1),
        ],
      );
      final out = RigBaker(rig: rig, width: w, height: h, layers: [bg, fg])
          .bakeFrame(const RigClip(id: 'c', name: 'c'), 0);
      final px = out[0];
      final a = (px >> 24) & 0xFF;
      final r = (px >> 16) & 0xFF;
      final g = (px >> 8) & 0xFF;
      final b = px & 0xFF;
      expect(a, 255);
      expect(r, inInclusiveRange(120, 136), reason: 'half red');
      expect(g, 0);
      expect(b, inInclusiveRange(120, 136), reason: 'half blue shows through');
    });

    test('layer opacity < 1 blends over lower layers', () {
      const w = 4, h = 4;
      final bgPixels = Uint32List(w * h)..fillRange(0, w * h, 0xFF00FF00); // opaque green
      final fgPixels = Uint32List(w * h)..fillRange(0, w * h, 0xFFFF0000); // opaque red, layer opacity 0.5
      final bg = Layer(layerId: 0, id: 'bg', name: 'BG', pixels: bgPixels, stableKey: 'bg');
      final fg = Layer(layerId: 0, id: 'fg', name: 'FG', pixels: fgPixels, stableKey: 'fg', opacity: 0.5);

      final rig = Rig(
        id: 'r',
        stateId: 1,
        bones: const [Bone(id: 'root', name: 'root', head: Offset(2, 2), length: 2)],
        parts: const [
          RigPart(id: 'p0', boneId: 'root', layerKey: 'bg', drawOrder: 0),
          RigPart(id: 'p1', boneId: 'root', layerKey: 'fg', drawOrder: 1),
        ],
      );
      final px = RigBaker(rig: rig, width: w, height: h, layers: [bg, fg])
          .bakeFrame(const RigClip(id: 'c', name: 'c'), 0)[0];
      expect((px >> 24) & 0xFF, 255);
      expect((px >> 16) & 0xFF, inInclusiveRange(120, 136));
      expect((px >> 8) & 0xFF, inInclusiveRange(120, 136));
    });
  });

  group('Phase 1 — Tight-crop RotSpriteSource', () {
    test('empty buffer fast-paths cleanly', () {
      final sprite = RotSpriteSource(Uint32List(16 * 16), 16, 16);
      final out = sprite.rasterize(Affine2.rotationAbout(30, const Offset(8, 8)));
      expect(out.every((p) => p == 0), isTrue);
    });

    test('small limb on a 256x256 canvas preserves 8x RotSprite factor via tight crop', () {
      const w = 256, h = 256;
      final src = Uint32List(w * h);
      for (var y = 120; y < 136; y++) {
        for (var x = 124; x < 128; x++) {
          src[y * w + x] = 0xFFFF0000;
        }
      }
      final sprite = RotSpriteSource(src, w, h);
      expect(sprite.factor, 8, reason: 'cropped limb is small, keeping full 8x quality');
      final out = sprite.rasterize(Affine2.rotationAbout(35, const Offset(126, 128)));
      expect(out.where((p) => p != 0).length, greaterThan(40));
      expect(out.toSet().difference({0, 0xFFFF0000}), isEmpty);
    });
  });

  group('Phase 1 — Scaled 2-bone IK', () {
    const upper = Bone(id: 'upper', name: 'upper', head: Offset(4.5, 8.5), length: 4);
    const lower = Bone(id: 'lower', name: 'lower', parentId: 'upper', head: Offset(8.5, 8.5), length: 4);
    const chain = IkChain(id: 'ik', tipBoneId: 'lower', boneCount: 2);
    const rig = Rig(id: 'r', stateId: 1, bones: [upper, lower], ikChains: [chain]);

    test('reaches target when lower bone is stretched along its length', () {
      final solved = RigSolver.solveIk(
        rig,
        const {'lower': BonePose(scaleX: 1.5, scaleY: 1.0)},
        const {'ik': Offset(12.5, 4.5)},
      );
      final tip = solved.world['lower']!.apply(lower.tail);
      expect((tip - const Offset(12.5, 4.5)).distance, lessThan(0.1));
    });

    test('reaches target when upper bone is scaled uniformly or non-uniformly', () {
      for (final pose in const [
        BonePose(scaleX: 1.5, scaleY: 1.5),
        BonePose(scaleX: 1.5, scaleY: 0.75),
      ]) {
        final solved = RigSolver.solveIk(rig, {'upper': pose}, const {'ik': Offset(10.5, 4.5)});
        final tip = solved.world['lower']!.apply(lower.tail);
        expect((tip - const Offset(10.5, 4.5)).distance, lessThan(0.15), reason: 'pose $pose');
      }
    });
  });

  group('Phase 1 — Loop seam & IK key drag fixes', () {
    test('hasLoopSeamIssue does not treat keys differing in scale or flipY as duplicates', () {
      final c = RigEditorController(rig: const Rig(id: 'r', stateId: 1), restLayers: const [], width: 16, height: 16);
      final id = c.addBone(head: const Offset(4, 4), tail: const Offset(4, 10))!;
      c.mode = RigMode.animate;
      c.setClipLength(4);
      c.setTime(0);
      c.setPose(id, rotation: 10, scaleX: 1.0);
      c.setTime(3);
      c.setPose(id, rotation: 10, scaleX: 1.5);
      expect(c.hasLoopSeamIssue, isFalse);

      c.setPose(id, rotation: 10, scaleX: 1.0, flipY: true);
      expect(c.hasLoopSeamIssue, isFalse);
    });

    test('moveIkKey moves only the IK target keyframe without moving bone keys', () {
      const upper = Bone(id: 'u', name: 'u', head: Offset(2, 4), length: 4);
      const lower = Bone(id: 'l', name: 'l', parentId: 'u', head: Offset(6, 4), length: 4);
      const chain = IkChain(id: 'ik', tipBoneId: 'l');
      final rig = Rig(
        id: 'r',
        stateId: 1,
        bones: const [upper, lower],
        ikChains: const [chain],
        clips: const [
          RigClip(
            id: 'c',
            name: 'c',
            length: 6,
            keyframes: [RigKeyframe(time: 1, boneId: 'l', rotation: 25)],
            ikKeyframes: [IkKeyframe(time: 1, chainId: 'ik', target: Offset(8, 2))],
          ),
        ],
      );
      final c = RigEditorController(rig: rig, restLayers: const [], width: 16, height: 16)..mode = RigMode.animate;
      c.moveIkKey('ik', 1, 2);
      expect(c.ikKeyAt('ik', 1), isNull);
      expect(c.ikKeyAt('ik', 3), isNotNull);
      expect(c.keyAt('l', 1), isNotNull, reason: 'bone key on tip bone was untouched');
    });
  });
}
