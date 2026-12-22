import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:picell/data/models/layer.dart';
import 'package:picell/data/models/rig/rig.dart';
import 'package:picell/pixel/rig/rig_baker.dart';
import 'package:picell/pixel/rig/rig_editor_controller.dart';
import 'package:picell/pixel/rig/rig_influence_paint.dart';

void main() {
  group('Phase 2 — RigSettings quality flags', () {
    test('default to false, omitted from JSON when false, round-trip when true', () {
      const defaults = RigSettings();
      expect(defaults.bridgeJointGaps, isFalse);
      expect(defaults.snapJointsToPixelGrid, isFalse);
      expect(defaults.cleanOrphanPixels, isFalse);
      expect(defaults.toJson().containsKey('bridgeJointGaps'), isFalse);
      expect(defaults.toJson().containsKey('snapJointsToPixelGrid'), isFalse);
      expect(defaults.toJson().containsKey('cleanOrphanPixels'), isFalse);

      const enabled = RigSettings(
        bridgeJointGaps: true,
        snapJointsToPixelGrid: true,
        cleanOrphanPixels: true,
      );
      expect(RigSettings.fromJson(enabled.toJson()), enabled);
    });
  });

  group('Phase 2 — Joint gap bridging, pixel snapping, orphan cleanup', () {
    test('bridgeSplitGaps fills 1px seam between two distinct parts without touching outer edges', () {
      // 5x3 grid: part 1 on col 1, gap on col 2, part 2 on col 3 (middle row only).
      const w = 5, h = 3;
      final pixels = Uint32List(w * h);
      final owners = Int16List(w * h);
      pixels[1 * w + 1] = 0xFFFF0000;
      owners[1 * w + 1] = 1;
      pixels[1 * w + 3] = 0xFF00FF00;
      owners[1 * w + 3] = 2;

      RigBaker.bridgeSplitGaps(pixels, owners, w, h);

      expect(pixels[1 * w + 2], isNot(0), reason: 'interior seam pixel between part 1 and part 2 was filled');
      expect({0xFFFF0000, 0xFF00FF00}, contains(pixels[1 * w + 2]), reason: 'uses an existing palette colour only');
      expect(pixels[1 * w + 0], 0, reason: 'outer silhouette left untouched');
      expect(pixels[1 * w + 4], 0, reason: 'outer silhouette left untouched');
      expect(pixels[0 * w + 2], 0, reason: 'pixels not bridging two parts left untouched');
    });

    test('removeOrphanPixels removes isolated 1px speckles while preserving connected clusters', () {
      const w = 6, h = 6;
      final px = Uint32List(w * h);
      // 2x2 connected cluster at (1,1)
      px[1 * w + 1] = 0xFFFF0000;
      px[1 * w + 2] = 0xFFFF0000;
      px[2 * w + 1] = 0xFFFF0000;
      px[2 * w + 2] = 0xFFFF0000;
      // Isolated 1px speckle at (5,5)
      px[5 * w + 5] = 0xFFFF0000;

      final cleaned = RigBaker.removeOrphanPixels(px, w, h);
      expect(cleaned[5 * w + 5], 0, reason: 'isolated speckle removed');
      expect(cleaned[1 * w + 1], 0xFFFF0000, reason: 'connected cluster preserved');
      expect(cleaned[2 * w + 2], 0xFFFF0000);
    });

    test('snapJointsToPixelGrid keeps sub-pixel translation locked to whole pixels', () {
      const w = 8, h = 8;
      final px = Uint32List(w * h);
      px[3 * w + 3] = 0xFFFFFFFF;
      final layer = Layer(layerId: 0, id: 'l', name: 'L', pixels: px, stableKey: 'l');
      final rigSnapped = Rig(
        id: 'r',
        stateId: 1,
        bones: const [Bone(id: 'b', name: 'b', head: Offset(3.5, 3.5), length: 2)],
        parts: const [RigPart(id: 'p', boneId: 'b', layerKey: 'l')],
        settings: const RigSettings(snapJointsToPixelGrid: true),
      );
      final clip = const RigClip(
        id: 'c',
        name: 'c',
        keyframes: [RigKeyframe(time: 0, boneId: 'b', translation: Offset(0.2, 0.2))],
      );
      final out = RigBaker(rig: rigSnapped, width: w, height: h, layers: [layer]).bakeFrame(clip, 0);
      expect(out[3 * w + 3], 0xFFFFFFFF, reason: '0.2px shift snapped cleanly to 0px');
    });
  });

  group('Phase 2 — Smart pixel weighting (island flood + auto-weight)', () {
    const w = 12, h = 12;

    Layer twoIslandsLayer() {
      final px = Uint32List(w * h);
      // Left island: x in 1..3, y in 2..8
      for (var y = 2; y <= 8; y++) {
        for (var x = 1; x <= 3; x++) {
          px[y * w + x] = 0xFFFF0000;
        }
      }
      // Right island: x in 8..10, y in 2..8
      for (var y = 2; y <= 8; y++) {
        for (var x = 8; x <= 10; x++) {
          px[y * w + x] = 0xFF0000FF;
        }
      }
      return Layer(layerId: 0, id: 'l', name: 'Char', pixels: px, stableKey: 'char');
    }

    test('connectedIsland returns only the tapped contiguous opaque island', () {
      final layer = twoIslandsLayer();
      final left = RigInfluencePaint.connectedIsland(2.2, 5.1, layer.pixels, w, h);
      expect(left, hasLength(3 * 7));
      expect(left.every((i) => (i % w) <= 3), isTrue);

      final empty = RigInfluencePaint.connectedIsland(5.5, 5.5, layer.pixels, w, h);
      expect(empty, isEmpty);
    });

    test('floodAssignIsland assigns an entire limb island in one undo step', () {
      final c = RigEditorController(
        rig: const Rig(id: 'r', stateId: 1),
        restLayers: [twoIslandsLayer()],
        width: w,
        height: h,
      );
      final leftBone = c.addBone(head: const Offset(2, 2), tail: const Offset(2, 8), name: 'arm_l')!;
      final rightBone = c.addBone(head: const Offset(9, 2), tail: const Offset(9, 8), name: 'arm_r')!;
      c.selectBone(leftBone);
      c.paintMode = InfluencePaintMode.island;

      expect(c.floodAssignIsland(const Offset(2.5, 4.5)), isTrue);
      final leftPart = c.partsOfLayer('char').single;
      expect(leftPart.boneId, leftBone);
      expect(leftPart.mask!.where((v) => v != 0), hasLength(21));

      c.selectBone(rightBone);
      expect(c.floodAssignIsland(const Offset(9.5, 4.5)), isTrue);
      expect(c.partsOfLayer('char'), hasLength(2));

      c.undo();
      expect(c.partsOfLayer('char'), hasLength(1));
    });

    test('autoWeightLayers partitions a single layer across nearest bones in one undo step', () {
      final c = RigEditorController(
        rig: const Rig(id: 'r', stateId: 1),
        restLayers: [twoIslandsLayer()],
        width: w,
        height: h,
      );
      final leftBone = c.addBone(head: const Offset(2, 2), tail: const Offset(2, 8), name: 'arm_l')!;
      final rightBone = c.addBone(head: const Offset(9, 2), tail: const Offset(9, 8), name: 'arm_r')!;

      expect(c.autoWeightLayers(), isTrue);
      final parts = c.partsOfLayer('char');
      expect(parts.map((p) => p.boneId).toSet(), {leftBone, rightBone});
      expect(parts.firstWhere((p) => p.boneId == leftBone).mask!.where((v) => v != 0), hasLength(21));
      expect(parts.firstWhere((p) => p.boneId == rightBone).mask!.where((v) => v != 0), hasLength(21));

      c.undo();
      expect(c.partsOfLayer('char'), isEmpty);
    });
  });
}
