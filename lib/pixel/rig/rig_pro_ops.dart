part of 'rig_editor_controller.dart';

/// Pro rigging & animation operations: setup symmetry mirroring, sprite/layer
/// swapping, FK/IK blending & baking, secondary follow-through motion, bone
/// visibility/lock, and one-click validation auto-fixes.
extension RigProOps on RigEditorController {
  // ── Bone visibility & lock (editor-only state) ───────────────────────────

  bool isBoneHidden(String id) => _hiddenBoneIds.contains(id);
  bool isBoneLocked(String id) => _lockedBoneIds.contains(id);

  void toggleBoneHidden(String id) {
    if (bone(id) == null) return;
    if (!_hiddenBoneIds.remove(id)) {
      _hiddenBoneIds.add(id);
      if (_selectedBoneId == id) _selectedBoneId = null;
      _selectedBoneIds.remove(id);
    }
    _notifyWorkflow();
  }

  void toggleBoneLocked(String id) {
    if (bone(id) == null) return;
    if (!_lockedBoneIds.remove(id)) _lockedBoneIds.add(id);
    _notifyWorkflow();
  }

  void unhideAllBones() {
    if (_hiddenBoneIds.isEmpty) return;
    _hiddenBoneIds.clear();
    _notifyWorkflow();
  }

  // ── Setup Symmetry: Mirror Selected Bones ────────────────────────────────

  /// Mirrors the selected bone(s) and their descendants across [axisX]
  /// (defaults to canvas center `width / 2`), renaming `_l` ↔ `_r` /
  /// `left` ↔ `right`, flipping rest angles and rotation limits, and
  /// optionally mirroring matching IK chains with reversed bend. Single undo step.
  List<String> mirrorSelectedBones({double? axisX, bool includeIk = true}) {
    if (_mode != RigMode.setup) return const [];
    final roots = selectionRoots;
    if (roots.isEmpty) return const [];

    final pivotX = axisX ?? width / 2.0;
    final toMirrorIds = <String>{
      for (final r in roots) ...{r, ..._descendants(r)},
    };
    // Keep original rig order so parents are created before children.
    final sourceBones = [
      for (final b in _rig.bones)
        if (toMirrorIds.contains(b.id)) b,
    ];
    if (sourceBones.isEmpty) return const [];

    final takenNames = {for (final b in _rig.bones) b.name};
    final idMap = <String, String>{};
    final createdBones = <Bone>[];

    String mirroredName(String original) {
      String candidate;
      if (original.endsWith('_l')) {
        candidate = '${original.substring(0, original.length - 2)}_r';
      } else if (original.endsWith('_r')) {
        candidate = '${original.substring(0, original.length - 2)}_l';
      } else if (original.toLowerCase().startsWith('left ')) {
        candidate = 'Right ${original.substring(5)}';
      } else if (original.toLowerCase().startsWith('right ')) {
        candidate = 'Left ${original.substring(6)}';
      } else if (original.toLowerCase().startsWith('left_')) {
        candidate = 'right_${original.substring(5)}';
      } else if (original.toLowerCase().startsWith('right_')) {
        candidate = 'left_${original.substring(6)}';
      } else {
        candidate = '${original}_mirror';
      }
      if (!takenNames.contains(candidate)) {
        takenNames.add(candidate);
        return candidate;
      }
      for (var i = 2;; i++) {
        final numbered = '${candidate}_$i';
        if (!takenNames.contains(numbered)) {
          takenNames.add(numbered);
          return numbered;
        }
      }
    }

    for (final b in sourceBones) {
      final newId = _newId();
      idMap[b.id] = newId;
      final head = snapToPixel(Offset(2 * pivotX - b.head.dx, b.head.dy));
      final tail = snapToPixel(Offset(2 * pivotX - b.tail.dx, b.tail.dy));
      final delta = tail - head;
      final angle = delta.distance < 1e-6 ? (180 - b.restAngle) : RigEditorController._degrees(delta);
      final length = delta.distance < 0.5 ? b.length : delta.distance;

      // Mirror rotation limits: [min, max] becomes [-max, -min].
      final newMin = b.maxAngle == null ? null : -b.maxAngle!;
      final newMax = b.minAngle == null ? null : -b.minAngle!;

      // Parent maps to mirrored parent if inside selection, otherwise stays on
      // the shared centre parent (e.g. spine/hips).
      final newParent = b.parentId == null ? null : (idMap[b.parentId!] ?? b.parentId);

      createdBones.add(Bone(
        id: newId,
        name: mirroredName(b.name),
        parentId: newParent,
        connection: b.connection,
        head: head,
        length: length,
        restAngle: angle,
        minAngle: newMin,
        maxAngle: newMax,
        snapAngle: b.snapAngle,
      ));
    }

    final createdChains = <IkChain>[];
    if (includeIk) {
      final takenIk = {for (final c in _rig.ikChains) c.name};
      for (final chain in _rig.ikChains) {
        final mappedTip = idMap[chain.tipBoneId];
        if (mappedTip == null) continue;
        var name = chain.name.endsWith('_l_ik')
            ? '${chain.name.substring(0, chain.name.length - 5)}_r_ik'
            : chain.name.endsWith('_r_ik')
                ? '${chain.name.substring(0, chain.name.length - 5)}_l_ik'
                : '${chain.name}_mirror';
        for (var i = 2; takenIk.contains(name); i++) {
          name = '${chain.name}_mirror_$i';
        }
        takenIk.add(name);
        createdChains.add(IkChain(
          id: _newId(),
          name: name,
          tipBoneId: mappedTip,
          boneCount: chain.boneCount,
          bend: -chain.bend,
        ));
      }
    }

    _commit(_rig.copyWith(
      bones: [..._rig.bones, ...createdBones],
      ikChains: [..._rig.ikChains, ...createdChains],
    ));
    _selectedBoneIds
      ..clear()
      ..addAll(idMap.values);
    _selectedBoneId = createdBones.first.id;
    _selectedIkChainId = null;
    _notifyWorkflow();
    return [for (final b in createdBones) b.id];
  }

  // ── Sprite / Layer Swap Keyframes ────────────────────────────────────────

  /// The active swapped layer key for [boneId] on the current frame, or null
  /// when the bone uses its default bound layer.
  String? slotSwapOf(String boneId) => PoseInterpolator.sampleSwaps(activeClip, time.toDouble())[boneId];

  SlotSwapKeyframe? swapKeyAt(String boneId, int frame) {
    for (final k in _storedClip.swapKeyframes) {
      if (k.boneId == boneId && k.time == frame) return k;
    }
    return null;
  }

  Set<int> swapKeyTimes(String boneId) => {
        for (final k in _storedClip.swapKeyframes)
          if (k.boneId == boneId) k.time,
      };

  /// Keys a sprite/layer swap for [boneId] on the current frame. Pass null for
  /// [layerKey] to return to the bone's default bound layer from this frame on.
  void setSlotSwap(String boneId, String? layerKey) {
    if (bone(boneId) == null || _mode != RigMode.animate) return;
    if (layerKey != null && restLayers.indexWhere((l) => l.stableKey == layerKey) < 0) return;
    final key = SlotSwapKeyframe(time: time, boneId: boneId, layerKey: layerKey);
    if (swapKeyAt(boneId, time) == key) return;
    _updateClip((clip) => clip.copyWith(swapKeyframes: [
          for (final k in clip.swapKeyframes)
            if (!(k.boneId == boneId && k.time == time)) k,
          key,
        ]));
  }

  void deleteSwapKey(String boneId, int frame) {
    if (swapKeyAt(boneId, frame) == null) return;
    _updateClip((clip) => clip.copyWith(swapKeyframes: [
          for (final k in clip.swapKeyframes)
            if (!(k.boneId == boneId && k.time == frame)) k,
        ]));
  }

  // ── IK Mix & Bake IK → FK ────────────────────────────────────────────────

  /// Effective FK/IK blend weight (`0..1`) of [chainId] on the current frame.
  double ikMix(String chainId) {
    _ensureEvalCache();
    return _evalIkMix[chainId] ?? 1.0;
  }

  /// Sets the FK/IK blend weight (`0..1`) of [chainId]'s keyframe at [frame].
  void setIkKeyMix(String chainId, int frame, double mix) {
    final key = ikKeyAt(chainId, frame);
    if (key == null) return;
    final clamped = mix.clamp(0.0, 1.0);
    if ((key.mix - clamped).abs() < 1e-6) return;
    _updateClip((clip) => _withIkKeys(clip, [key.copyWith(mix: clamped)]));
  }

  /// Bakes an IK chain's solved bone rotations into explicit FK [RigKeyframe]s
  /// across `[startFrame..endFrame]` (defaults to the whole clip) and removes
  /// the chain's IK keyframes in that range. Single undo step.
  int bakeIkToFk(String chainId, {int? startFrame, int? endFrame}) {
    final chain = ikChain(chainId);
    if (chain == null || _mode != RigMode.animate) return 0;
    final bones = _rig.chainBones(chain);
    if (bones.isEmpty) return 0;

    final clip = activeClip;
    final start = (startFrame ?? 0).clamp(0, clip.length - 1);
    final end = (endFrame ?? clip.length - 1).clamp(start, clip.length - 1);

    final bakedKeys = <RigKeyframe>[];
    for (var frame = start; frame <= end; frame++) {
      final solved = RigSolver.solveClip(_rig, clip, frame.toDouble());
      for (final b in bones) {
        final pose = solved.poses[b.id] ?? BonePose.rest;
        final existing = keyAt(b.id, frame);
        bakedKeys.add(RigKeyframe(
          time: frame,
          boneId: b.id,
          rotation: pose.rotation,
          translation: pose.translation,
          flipX: pose.flipX,
          flipY: pose.flipY,
          scaleX: pose.scaleX,
          scaleY: pose.scaleY,
          easing: existing?.easing ?? RigEasing.linear,
          curve: existing?.curve,
        ));
      }
    }

    _updateClip((c) {
      final stripped = c.copyWith(ikKeyframes: [
        for (final k in c.ikKeyframes)
          if (!(k.chainId == chainId && k.time >= start && k.time <= end)) k,
      ]);
      return _withKeys(stripped, bakedKeys);
    });
    return bakedKeys.length;
  }

  // ── Secondary Motion / Follow-Through ────────────────────────────────────

  /// Generates damped-spring follow-through keyframes on [rootBoneId] and all
  /// its descendants based on parent motion in the active clip. Single undo step.
  int applyFollowThrough(
    String rootBoneId, {
    FollowThroughSettings settings = const FollowThroughSettings(),
  }) {
    if (_mode != RigMode.animate || bone(rootBoneId) == null) return 0;
    final generated = RigSecondaryMotion.generate(
      rig: _rig,
      clip: activeClip,
      rootBoneId: rootBoneId,
      settings: settings,
    );
    if (generated.isEmpty) return 0;
    final affected = {for (final k in generated) k.boneId};
    _updateClip((clip) => clip.copyWith(keyframes: [
          for (final k in clip.keyframes)
            if (!affected.contains(k.boneId)) k,
          ...generated,
        ]));
    return generated.length;
  }

  // ── One-Click Validation Auto-Fix ────────────────────────────────────────

  /// Repairs safe, mechanical validation issues in one undo step:
  /// - Swaps inverted `minAngle > maxAngle` on bones.
  /// - Removes dangling `parentId` references.
  /// - Prunes orphaned keys for deleted bones/chains and keys past `clip.length`.
  /// - Auto-binds unbound layers whose names match a bone (`NameTokens.sameThing`).
  /// Returns the number of repairs made.
  int fixValidationIssues() {
    var fixes = 0;
    final boneIds = {for (final b in _rig.bones) b.id};
    final chainIds = {for (final c in _rig.ikChains) c.id};

    final fixedBones = <Bone>[];
    for (var b in _rig.bones) {
      if (b.parentId != null && !boneIds.contains(b.parentId)) {
        b = b.copyWith(parentId: () => null);
        fixes++;
      }
      if (b.minAngle != null && b.maxAngle != null && b.minAngle! > b.maxAngle!) {
        b = b.copyWith(minAngle: () => b.maxAngle, maxAngle: () => b.minAngle);
        fixes++;
      }
      fixedBones.add(b);
    }

    final validLayerKeys = {
      for (final l in restLayers)
        if (l.stableKey != null) l.stableKey!,
    };
    final fixedParts = <RigPart>[];
    for (final p in _rig.parts) {
      if (!boneIds.contains(p.boneId) || !validLayerKeys.contains(p.layerKey)) {
        fixes++;
        continue;
      }
      if (p.mask != null && p.mask!.length != width * height) {
        fixedParts.add(p.copyWith(mask: () => null));
        fixes++;
        continue;
      }
      fixedParts.add(p);
    }

    // Auto-bind matching unassigned layers.
    final boundKeys = {for (final p in fixedParts) p.layerKey};
    final claimedBones = {for (final p in fixedParts) p.boneId};
    for (final (index, layer) in restLayers.indexed) {
      final key = layer.stableKey;
      if (key == null || boundKeys.contains(key)) continue;
      for (final b in fixedBones) {
        if (claimedBones.contains(b.id) || !NameTokens.sameThing(layer.name, b.name)) continue;
        fixedParts.add(RigPart(id: _newId(), boneId: b.id, layerKey: key, drawOrder: index));
        boundKeys.add(key);
        claimedBones.add(b.id);
        fixes++;
        break;
      }
    }

    final fixedClips = <RigClip>[];
    for (final clip in _rig.clips) {
      final kf = [
        for (final k in clip.keyframes)
          if (boneIds.contains(k.boneId) && k.time >= 0 && k.time < clip.length) k
      ];
      final ik = [
        for (final k in clip.ikKeyframes)
          if (chainIds.contains(k.chainId) && k.time >= 0 && k.time < clip.length) k
      ];
      final ord = [
        for (final k in clip.orderKeyframes)
          if (boneIds.contains(k.boneId) && k.time >= 0 && k.time < clip.length) k
      ];
      final swp = [
        for (final k in clip.swapKeyframes)
          if (boneIds.contains(k.boneId) && k.time >= 0 && k.time < clip.length) k
      ];
      final frz = [
        for (final f in clip.freezes)
          if (boneIds.contains(f.boneId) && f.time >= 0 && f.time < clip.length) f
      ];
      fixes += (clip.keyframes.length - kf.length) +
          (clip.ikKeyframes.length - ik.length) +
          (clip.orderKeyframes.length - ord.length) +
          (clip.swapKeyframes.length - swp.length) +
          (clip.freezes.length - frz.length);
      fixedClips.add(clip.copyWith(
        keyframes: kf,
        ikKeyframes: ik,
        orderKeyframes: ord,
        swapKeyframes: swp,
        freezes: frz,
      ));
    }

    if (fixes == 0) return 0;
    _commit(_rig.copyWith(
      bones: fixedBones,
      parts: fixedParts,
      clips: fixedClips,
    ));
    return fixes;
  }
}
