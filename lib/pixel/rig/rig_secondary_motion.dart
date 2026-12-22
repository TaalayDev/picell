import 'dart:math' as math;
import 'dart:ui';

import '../../data/models/rig/rig.dart';
import 'affine2.dart';
import 'rig_solver.dart';

/// Parameters for generating damped-spring follow-through keyframes on a bone
/// chain (hair, cape, tail, scarf, weapon tassel).
class FollowThroughSettings {
  const FollowThroughSettings({
    this.stiffness = 0.32,
    this.damping = 0.72,
    this.drag = 0.65,
    this.wind = 0.0,
    this.maxAngle = 60.0,
  });

  /// Spring return strength toward the rest orientation (`0.05..0.95`).
  final double stiffness;

  /// Velocity retention per frame (`0.2..0.95`; lower settles faster).
  final double damping;

  /// How strongly parent motion whips the chain (`0.0..2.0`).
  final double drag;

  /// Constant directional breeze/gravity bias in degrees (`-45..45`).
  final double wind;

  /// Hard angular safety clamp in degrees (`5..180`).
  final double maxAngle;

  FollowThroughSettings copyWith({
    double? stiffness,
    double? damping,
    double? drag,
    double? wind,
    double? maxAngle,
  }) =>
      FollowThroughSettings(
        stiffness: stiffness ?? this.stiffness,
        damping: damping ?? this.damping,
        drag: drag ?? this.drag,
        wind: wind ?? this.wind,
        maxAngle: maxAngle ?? this.maxAngle,
      );
}

/// Pure physics-inspired follow-through solver that converts parent joint
/// motion in a [RigClip] into editable [RigKeyframe]s for a descendant bone
/// chain. Looping clips run pre-roll cycles so the seam closes smoothly.
abstract final class RigSecondaryMotion {
  static List<RigKeyframe> generate({
    required Rig rig,
    required RigClip clip,
    required String rootBoneId,
    FollowThroughSettings settings = const FollowThroughSettings(),
  }) {
    if (clip.length <= 1) return const [];
    final bonesById = {for (final b in rig.bones) b.id: b};
    final root = bonesById[rootBoneId];
    if (root == null) return const [];

    // Collect the chain starting at rootBoneId (BFS parent-before-child).
    final chain = <({Bone bone, int depth})>[(bone: root, depth: 0)];
    final seen = <String>{root.id};
    for (var i = 0; i < chain.length; i++) {
      final parentId = chain[i].bone.id;
      final depth = chain[i].depth;
      for (final child in rig.bones) {
        if (child.parentId == parentId && seen.add(child.id)) {
          chain.add((bone: child, depth: depth + 1));
        }
      }
    }

    final chainIds = {for (final e in chain) e.bone.id};
    // Solve the base clip with the chain's own keys cleared so we read the
    // driving parent motion cleanly.
    final baseClip = clip.copyWith(keyframes: [
      for (final k in clip.keyframes)
        if (!chainIds.contains(k.boneId)) k,
    ]);

    final n = clip.length;
    final worldFrames = [
      for (var t = 0; t < n; t++) RigSolver.solveClip(rig, baseClip, t.toDouble()).world,
    ];

    final stiffness = settings.stiffness.clamp(0.05, 0.95);
    final damping = settings.damping.clamp(0.15, 0.96);
    final drag = settings.drag.clamp(0.0, 2.5);
    final maxDeg = settings.maxAngle.clamp(5.0, 180.0);

    // Pre-roll 2 cycles when looping so initial velocity/angle matches the loop seam.
    final preRoll = clip.loop ? n * 2 : 0;
    final totalSteps = preRoll + n;

    final out = <RigKeyframe>[];

    // Track per-frame simulated angles per bone so deeper children feel their
    // parent's simulated swing too.
    final simulated = <String, List<double>>{};

    for (final entry in chain) {
      final bone = entry.bone;
      final depth = entry.depth;
      final parentId = bone.parentId;
      final depthGain = 1.0 + depth * 0.25;

      // Measure parent joint world position & angle per frame.
      Offset jointAt(int frame) {
        final w = worldFrames[frame % n];
        final m = parentId == null ? Affine2.identity : (w[parentId] ?? Affine2.identity);
        return m.apply(bone.head);
      }

      double parentAngleAt(int frame) {
        final f = frame % n;
        final w = worldFrames[f];
        final m = parentId == null ? Affine2.identity : (w[parentId] ?? Affine2.identity);
        final dir = m.applyVector(const Offset(1, 0));
        final worldDeg = math.atan2(dir.dy, dir.dx) * 180 / math.pi;
        final simParent = parentId != null ? simulated[parentId] : null;
        return worldDeg + (simParent == null ? 0.0 : simParent[f]);
      }

      final angles = List<double>.filled(n, 0.0);
      var angle = 0.0;
      var velocity = 0.0;
      var prevPos = jointAt(0);
      var prevParentAngle = parentAngleAt(0);

      final restRad = bone.restAngle * math.pi / 180;
      final restPerp = Offset(-math.sin(restRad), math.cos(restRad));

      for (var step = 0; step < totalSteps; step++) {
        final f = step % n;
        final pos = jointAt(f);
        final parentAngle = parentAngleAt(f);

        final move = pos - prevPos;
        var dParentAngle = parentAngle - prevParentAngle;
        while (dParentAngle > 180) {
          dParentAngle -= 360;
        }
        while (dParentAngle < -180) {
          dParentAngle += 360;
        }

        // Lateral displacement relative to bone rest axis induces angular drag.
        final lateral = move.dx * restPerp.dx + move.dy * restPerp.dy;
        final lengthScale = math.max(2.0, bone.length);
        final linearImpulse = -(lateral / lengthScale) * (180 / math.pi) * drag * depthGain;
        final angularImpulse = -dParentAngle * drag * 0.55 * depthGain;
        final breeze = settings.wind * (1.0 + depth * 0.2) * (1.0 + 0.15 * math.sin(2 * math.pi * f / n));

        final target = breeze;
        final springAccel = (target - angle) * stiffness;
        velocity = (velocity + springAccel + linearImpulse + angularImpulse) * damping;
        angle = (angle + velocity).clamp(-maxDeg, maxDeg);

        final lo = bone.minAngle, hi = bone.maxAngle;
        if (lo != null && angle < lo) {
          angle = lo;
          velocity = 0;
        }
        if (hi != null && angle > hi) {
          angle = hi;
          velocity = 0;
        }

        if (step >= preRoll) {
          angles[f] = double.parse(angle.toStringAsFixed(2));
        }
        prevPos = pos;
        prevParentAngle = parentAngle;
      }

      simulated[bone.id] = angles;
      for (var f = 0; f < n; f++) {
        out.add(RigKeyframe(time: f, boneId: bone.id, rotation: angles[f]));
      }
    }

    return out;
  }
}
