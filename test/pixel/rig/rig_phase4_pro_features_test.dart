import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/rig/rig.dart';
import 'package:picell/pixel/rig/rig_baker.dart';
import 'package:picell/pixel/rig/rig_editor_controller.dart';
import 'package:picell/pixel/rig/rig_solver.dart';

void main() {
  group('Phase 4 — Setup symmetry mirroring', () {
    test('mirrorSelectedBones mirrors a limb subtree, flips limits, renames _l to _r, and mirrors IK', () {
      final c = RigEditorController(
        rig: const Rig(id: 'r', stateId: 1),
        restLayers: const [],
        width: 32,
        height: 32,
      );
      final spine = c.addBone(head: const Offset(16, 16), tail: const Offset(16, 8), name: 'spine')!;
      final armL = c.addBone(head: const Offset(12, 10), tail: const Offset(8, 16), parentId: spine, name: 'arm_l')!;
      final foreL = c.addBone(head: const Offset(8, 16), tail: const Offset(6, 22), parentId: armL, name: 'forearm_l')!;
      c.setBoneLimits(armL, min: -30, max: 90);
      c.addIkChain(tipBoneId: foreL, boneCount: 2, bend: 1, name: 'arm_l_ik');

      c.selectBone(armL);
      final created = c.mirrorSelectedBones();
      expect(created, hasLength(2));

      final armR = c.rig.bones.firstWhere((b) => b.name == 'arm_r');
      final foreR = c.rig.bones.firstWhere((b) => b.name == 'forearm_r');
      expect(armR.parentId, spine, reason: 'keeps shared centre spine parent');
      expect(foreR.parentId, armR.id);
      expect(armR.head, const Offset(20, 10), reason: 'mirrored across x = 16');
      expect(foreR.tail, const Offset(26, 22));
      expect(armR.minAngle, -90, reason: 'limits mirrored');
      expect(armR.maxAngle, 30);

      final ikR = c.rig.ikChains.firstWhere((k) => k.name == 'arm_r_ik');
      expect(ikR.tipBoneId, foreR.id);
      expect(ikR.bend, -1, reason: 'IK bend direction flipped');

      c.undo();
      expect(c.rig.bones.where((b) => b.name == 'arm_r'), isEmpty);
      expect(c.rig.ikChains, hasLength(1));
    });
  });

  group('Phase 4 — Sprite / Layer Swap Keyframes', () {
    test('swaps rendered layer on keyed frames and suppresses swap variant as a static background layer', () {
      const w = 4, h = 4;
      final openEyes = Uint32List(w * h)..[1 * w + 1] = 0xFFFFFFFF;
      final closedEyes = Uint32List(w * h)..[1 * w + 1] = 0xFFFF0000;
      final layers = [
        Layer(layerId: 0, id: 'l1', name: 'Eyes Open', pixels: openEyes, stableKey: 'eyes_open'),
        Layer(layerId: 0, id: 'l2', name: 'Eyes Closed', pixels: closedEyes, stableKey: 'eyes_closed'),
      ];
      final c = RigEditorController(
        rig: const Rig(
          id: 'r',
          stateId: 1,
          bones: [Bone(id: 'head', name: 'head', head: Offset(2, 2), length: 2)],
          parts: [RigPart(id: 'p', boneId: 'head', layerKey: 'eyes_open', drawOrder: 0)],
        ),
        restLayers: layers,
        width: w,
        height: h,
      )..mode = RigMode.animate;

      c.setClipLength(4);
      c.setTime(1);
      c.setSlotSwap('head', 'eyes_closed');
      c.setTime(3);
      c.setSlotSwap('head', null);

      final baker = RigBaker(rig: c.rig, width: w, height: h, layers: layers);
      expect(baker.bakeFrame(c.activeClip, 0)[1 * w + 1], 0xFFFFFFFF, reason: 'frame 0 default open eyes');
      expect(baker.bakeFrame(c.activeClip, 1)[1 * w + 1], 0xFFFF0000, reason: 'frame 1 swapped to closed');
      expect(baker.bakeFrame(c.activeClip, 2)[1 * w + 1], 0xFFFF0000, reason: 'frame 2 holds stepped swap');
      expect(baker.bakeFrame(c.activeClip, 3)[1 * w + 1], 0xFFFFFFFF, reason: 'frame 3 returns to default');

      // JSON round-trip preserves swapKeyframes.
      final roundTrip = Rig.fromJson(c.rig.toJson());
      expect(roundTrip.activeClip!.swapKeyframes, hasLength(2));
    });
  });

  group('Phase 4 — FK/IK mix & Bake IK to FK', () {
    const upper = Bone(id: 'upper', name: 'upper', head: Offset(4.5, 8.5), length: 4);
    const lower = Bone(id: 'lower', name: 'lower', parentId: 'upper', head: Offset(8.5, 8.5), length: 4);
    const chain = IkChain(id: 'ik', name: 'arm_ik', tipBoneId: 'lower', boneCount: 2);

    test('IK mix blends smoothly between FK (0.0) and IK (1.0)', () {
      const rig = Rig(id: 'r', stateId: 1, bones: [upper, lower], ikChains: [chain]);
      final fullIk = RigSolver.solveIk(rig, const {}, const {'ik': Offset(8.5, 4.5)}, mix: const {'ik': 1.0});
      final halfIk = RigSolver.solveIk(rig, const {}, const {'ik': Offset(8.5, 4.5)}, mix: const {'ik': 0.5});
      final pureFk = RigSolver.solveIk(rig, const {}, const {'ik': Offset(8.5, 4.5)}, mix: const {'ik': 0.0});

      expect(pureFk.poses['upper']?.rotation ?? 0, 0);
      expect(halfIk.poses['upper']!.rotation, closeTo(fullIk.poses['upper']!.rotation * 0.5, 1e-6));
      expect(halfIk.poses['lower']!.rotation, closeTo(fullIk.poses['lower']!.rotation * 0.5, 1e-6));
    });

    test('bakeIkToFk writes solved FK keyframes and clears IK keys in one undo step', () {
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
            ikKeyframes: [
              IkKeyframe(time: 0, chainId: 'ik', target: Offset(12.5, 8.5)),
              IkKeyframe(time: 3, chainId: 'ik', target: Offset(8.5, 4.5)),
            ],
          ),
        ],
      );
      final c = RigEditorController(rig: rig, restLayers: const [], width: 16, height: 16)..mode = RigMode.animate;
      final beforePoses = [
        for (var t = 0; t < 4; t++) RigSolver.solveClip(c.rig, c.activeClip, t.toDouble()).world['lower']!.apply(lower.tail),
      ];

      final count = c.bakeIkToFk('ik');
      expect(count, 8, reason: '2 bones x 4 frames');
      expect(c.activeClip.ikKeyframes, isEmpty);
      expect(c.activeClip.keyframes, hasLength(8));

      for (var t = 0; t < 4; t++) {
        final afterTip = RigSolver.solveClip(c.rig, c.activeClip, t.toDouble()).world['lower']!.apply(lower.tail);
        expect((afterTip - beforePoses[t]).distance, lessThan(0.05), reason: 'frame $t matches pre-bake IK pose');
      }

      c.undo();
      expect(c.activeClip.ikKeyframes, hasLength(2));
      expect(c.activeClip.keyframes, isEmpty);
    });
  });

  group('Phase 4 — Secondary motion / follow-through', () {
    test('generates damped follow-through keyframes on a tail chain from animated hips', () {
      final rig = Rig(
        id: 'r',
        stateId: 1,
        bones: const [
          Bone(id: 'hips', name: 'hips', head: Offset(8, 8), length: 4),
          Bone(id: 'tail1', name: 'tail_1', parentId: 'hips', head: Offset(12, 8), length: 4),
          Bone(id: 'tail2', name: 'tail_2', parentId: 'tail1', head: Offset(16, 8), length: 4),
        ],
        clips: const [
          RigClip(
            id: 'c',
            name: 'Walk',
            length: 8,
            loop: true,
            keyframes: [
              RigKeyframe(time: 0, boneId: 'hips', translation: Offset(0, 0)),
              RigKeyframe(time: 4, boneId: 'hips', translation: Offset(0, -4)),
            ],
          ),
        ],
      );
      final c = RigEditorController(rig: rig, restLayers: const [], width: 32, height: 32)..mode = RigMode.animate;
      final created = c.applyFollowThrough('tail1', settings: const FollowThroughSettings(drag: 0.8));
      expect(created, 16, reason: '2 tail bones x 8 frames');
      final tailAngles = [
        for (final k in c.activeClip.keyframes)
          if (k.boneId == 'tail1' || k.boneId == 'tail2') k.rotation.abs(),
      ];
      expect(tailAngles.any((a) => a > 1.0), isTrue, reason: 'tail visibly reacts to hip bounce');
    });
  });

  group('Phase 4 — Bone hide/lock & validation auto-fix', () {
    test('hidden bones are skipped in hitTest and locked bones ignore pose edits', () {
      final c = RigEditorController(
        rig: const Rig(
          id: 'r',
          stateId: 1,
          bones: [Bone(id: 'b', name: 'b', head: Offset(4, 4), length: 4)],
        ),
        restLayers: const [],
        width: 16,
        height: 16,
      );
      c.toggleBoneHidden('b');
      expect(c.isBoneHidden('b'), isTrue);
      expect(c.hitTest(const Offset(4, 4), 2), isNull);
      c.unhideAllBones();
      expect(c.hitTest(const Offset(4, 4), 2), isNotNull);

      c.mode = RigMode.animate;
      c.toggleBoneLocked('b');
      c.setPose('b', rotation: 45);
      expect(c.poseOf('b').rotation, 0, reason: 'locked bone cannot be posed');
    });

    test('fixValidationIssues swaps inverted limits, prunes orphaned/late keys, and binds matching layers', () {
      final layer = Layer(layerId: 0, id: 'l', name: 'Head', pixels: Uint32List(16 * 16), stableKey: 'head_layer');
      final broken = Rig(
        id: 'r',
        stateId: 1,
        bones: const [
          Bone(id: 'head', name: 'head', parentId: 'ghost', head: Offset(8, 8), length: 4, minAngle: 45, maxAngle: -45),
        ],
        clips: const [
          RigClip(
            id: 'c',
            name: 'c',
            length: 4,
            keyframes: [
              RigKeyframe(time: 0, boneId: 'ghost', rotation: 10),
              RigKeyframe(time: 9, boneId: 'head', rotation: 10),
              RigKeyframe(time: 1, boneId: 'head', rotation: 20),
            ],
          ),
        ],
      );
      final c = RigEditorController(rig: broken, restLayers: [layer], width: 16, height: 16);
      expect(c.issues, isNotEmpty);

      final fixes = c.fixValidationIssues();
      expect(fixes, greaterThanOrEqualTo(4));
      final head = c.bone('head')!;
      expect(head.parentId, isNull);
      expect(head.minAngle, -45);
      expect(head.maxAngle, 45);
      expect(c.partOfLayer('head_layer')?.boneId, 'head');
      expect(c.activeClip.keyframes, hasLength(1));
      expect(c.issues, isEmpty);
    });
  });
}
