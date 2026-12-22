part of 'rig_editor_controller.dart';

/// Skeleton preset placement and motion preset application for [RigEditorController].
extension RigPresetOps on RigEditorController {
  /// The preset being placed, if any. While there is one the canvas is
  /// showing a box to move and stretch.
  PresetPlacement? get placement => _placement;

  /// Whether the selected bone could be a placement's parent.
  bool get canAttachPlacement => selectedBone != null;

  /// Starts placing [preset] (setup mode). It begins fitted to the artwork,
  /// or, for an add-on such as a tail or a limb, small and at the end of the
  /// selected bone, attached to it.
  void beginPlacement(BonePreset preset) {
    if (_mode != RigMode.setup) return;
    final attach = preset.addOn && selectedBone != null;
    _placement = PresetPlacement(preset: preset, box: _suggestedBox(preset, attach), attach: attach);
    _notifyWorkflow();
  }

  void cancelPlacement() {
    if (_placement == null) return;
    _placement = null;
    _notifyWorkflow();
  }

  void setPlacementFlip(bool flip) => _updatePlacement((p) => p.copyWith(flip: flip));
  void setPlacementIk(bool withIk) => _updatePlacement((p) => p.copyWith(withIk: withIk));
  void setPlacementAttach(bool attach) {
    if (attach && selectedBone == null) return;
    _updatePlacement((p) => p.copyWith(attach: attach));
  }

  void _updatePlacement(PresetPlacement Function(PresetPlacement) change) {
    final current = _placement;
    if (current == null) return;
    final next = change(current);
    if (next.box == current.box &&
        next.flip == current.flip &&
        next.withIk == current.withIk &&
        next.attach == current.attach) {
      return;
    }
    _placement = next;
    _notifyWorkflow();
  }

  /// Moves the whole box by [delta], to whole pixels.
  void movePlacement(Offset delta) {
    final d = Offset(delta.dx.roundToDouble(), delta.dy.roundToDouble());
    if (d == Offset.zero) return;
    _updatePlacement((p) => p.copyWith(box: p.box.shift(d)));
  }

  /// Pulls the edge or corner [handle] to [pointer], to whole pixels. The box
  /// stops at [RigEditorController.minPlacementSize]; it never turns inside out.
  void dragPlacementHandle(PlacementHandle handle, Offset pointer) {
    final p = _placement;
    if (p == null || handle == PlacementHandle.move) return;
    var l = p.box.left, t = p.box.top, r = p.box.right, b = p.box.bottom;
    final x = pointer.dx.roundToDouble(), y = pointer.dy.roundToDouble();

    final left =
        handle == PlacementHandle.left || handle == PlacementHandle.topLeft || handle == PlacementHandle.bottomLeft;
    final right =
        handle == PlacementHandle.right || handle == PlacementHandle.topRight || handle == PlacementHandle.bottomRight;
    final top =
        handle == PlacementHandle.top || handle == PlacementHandle.topLeft || handle == PlacementHandle.topRight;
    final bottom = handle == PlacementHandle.bottom ||
        handle == PlacementHandle.bottomLeft ||
        handle == PlacementHandle.bottomRight;

    if (left) l = math.min(x, r - RigEditorController.minPlacementSize);
    if (right) r = math.max(x, l + RigEditorController.minPlacementSize);
    if (top) t = math.min(y, b - RigEditorController.minPlacementSize);
    if (bottom) b = math.max(y, t + RigEditorController.minPlacementSize);
    _updatePlacement((p) => p.copyWith(box: Rect.fromLTRB(l, t, r, b)));
  }

  /// The part of the placement box at [point], or null. Corners first, then
  /// edges, then the inside (which moves the whole box).
  PlacementHandle? placementHandleAt(Offset point, double tolerance) {
    final box = _placement?.box;
    if (box == null) return null;
    bool near(double a, double b) => (a - b).abs() <= tolerance;
    final inX = point.dx >= box.left - tolerance && point.dx <= box.right + tolerance;
    final inY = point.dy >= box.top - tolerance && point.dy <= box.bottom + tolerance;

    if (near(point.dx, box.left) && near(point.dy, box.top)) return PlacementHandle.topLeft;
    if (near(point.dx, box.right) && near(point.dy, box.top)) return PlacementHandle.topRight;
    if (near(point.dx, box.left) && near(point.dy, box.bottom)) return PlacementHandle.bottomLeft;
    if (near(point.dx, box.right) && near(point.dy, box.bottom)) return PlacementHandle.bottomRight;
    if (near(point.dx, box.left) && inY) return PlacementHandle.left;
    if (near(point.dx, box.right) && inY) return PlacementHandle.right;
    if (near(point.dy, box.top) && inX) return PlacementHandle.top;
    if (near(point.dy, box.bottom) && inX) return PlacementHandle.bottom;
    if (box.contains(point)) return PlacementHandle.move;
    return null;
  }

  BuiltPreset _buildPlacement(PresetPlacement p, {required String Function() newId, required Set<String> takenNames}) {
    return BonePresetBuilder.build(
      p.preset,
      box: p.box,
      snap: snapToPixel,
      newId: newId,
      flip: p.flip,
      withIk: p.withIk,
      attachTo: p.attach ? _selectedBoneId : null,
      takenNames: takenNames,
    );
  }

  /// The bones of the placement as they would land, for drawing a preview.
  List<({Offset head, Offset tail})> get placementGhost {
    final p = _placement;
    if (p == null) return const [];
    var i = 0;
    final built = _buildPlacement(p, newId: () => '${i++}', takenNames: const {});
    return [for (final b in built.bones) (head: b.head, tail: b.tail)];
  }

  /// Adds the preset to the rig as one undo step, selects its first bone,
  /// and binds any layer that has no bone yet and is named like one of the
  /// new bones ("Head", "Left Arm"...). Does nothing without a placement.
  PlacedPreset? commitPlacement() {
    final p = _placement;
    if (p == null) return null;

    final taken = {for (final b in _rig.bones) b.name};
    final built = _buildPlacement(p, newId: _newId, takenNames: taken);

    // Layers waiting for a bone, matched to the new bones by name.
    final parts = [..._rig.parts];
    final boundKeys = {for (final part in parts) part.layerKey};
    final claimed = <String>{};
    var bound = 0;
    for (final (index, layer) in restLayers.indexed) {
      final key = layer.stableKey;
      if (key == null || boundKeys.contains(key)) continue;
      for (final b in built.bones) {
        if (claimed.contains(b.id) || !NameTokens.sameThing(layer.name, b.name)) continue;
        claimed.add(b.id);
        parts.add(RigPart(id: _newId(), boneId: b.id, layerKey: key, drawOrder: index));
        bound++;
        break;
      }
    }

    _placement = null;
    _commit(_rig.copyWith(
      bones: [..._rig.bones, ...built.bones],
      ikChains: [..._rig.ikChains, ...built.chains],
      parts: parts,
    ));
    if (built.bones.isNotEmpty) {
      _selectedBoneIds
        ..clear()
        ..add(built.bones.first.id);
    }
    _selectedBoneId = built.bones.isEmpty ? _selectedBoneId : built.bones.first.id;
    _selectedIkChainId = null;
    _notifyWorkflow();
    return PlacedPreset(boneIds: [for (final b in built.bones) b.id], boundLayers: bound);
  }

  /// The box around what is drawn on the visible rest layers, if anything.
  Rect? _artBounds() {
    var minX = width, minY = height, maxX = -1, maxY = -1;
    for (final layer in restLayers) {
      if (!layer.isVisible || layer.opacity <= 0) continue;
      final px = layer.pixels;
      if (px.length != width * height) continue;
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          if (px[y * width + x] >> 24 == 0) continue;
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }
    if (maxX < 0) return null;
    return Rect.fromLTRB(minX.toDouble(), minY.toDouble(), maxX + 1.0, maxY + 1.0);
  }

  Rect _suggestedBox(BonePreset preset, bool attach) {
    final canvas = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
    if (preset.alignedCanvasSize == Size(width.toDouble(), height.toDouble())) return canvas;
    final art = _artBounds() ?? canvas.deflate(math.min(width, height) * 0.1);

    Rect box;
    if (preset.addOn) {
      // A part, not a figure: about a third of the art, centred on the end of
      // the selected bone (or on the art).
      final longest = math.max(RigEditorController.minPlacementSize, math.max(art.width, art.height) * 0.4);
      final aspect = preset.aspect;
      var w = aspect >= 1 ? longest : longest * aspect;
      var h = aspect >= 1 ? longest / aspect : longest;
      w = math.max(RigEditorController.minPlacementSize, w);
      h = math.max(RigEditorController.minPlacementSize, h);
      final anchor = (attach ? selectedBone?.tail : null) ?? art.center;
      box = Rect.fromCenter(center: anchor, width: w, height: h);
    } else {
      box = art;
    }

    // Whole pixels, no smaller than the minimum, and on the canvas.
    var l = box.left.floorToDouble(), t = box.top.floorToDouble();
    var r = box.right.ceilToDouble(), b = box.bottom.ceilToDouble();
    if (r - l < RigEditorController.minPlacementSize) r = l + RigEditorController.minPlacementSize;
    if (b - t < RigEditorController.minPlacementSize) b = t + RigEditorController.minPlacementSize;
    final shift = Offset(
      l < 0 ? -l : (r > width ? width - r : 0),
      t < 0 ? -t : (b > height ? height - b : 0),
    );
    return Rect.fromLTRB(l, t, r, b).shift(shift);
  }

  // ── Animation presets ────────────────────────────────────────────────────

  /// How many of [preset]'s bones this rig has, for showing before applying.
  ({int matched, int total}) motionCoverage(MotionPreset preset, {bool mirror = false}) =>
      MotionBuilder.coverage(preset, _rig.bones,
          mirror: mirror, roleBindings: preset.roleBindings ?? _rig.roleBindings);

  /// Puts an animation preset on the clip (animate mode): the bones it finds
  /// get its keyframes, replacing their own; the clip takes the preset's
  /// length, speed and looping. Other bones keep their keys. One undo step.
  ///
  /// Returns what was matched; when nothing was (a missing selection, bones
  /// named something else) the clip is left alone.
  MotionResult applyMotion(MotionPreset preset, {double intensity = 1, bool mirror = false}) {
    final bindings = preset.roleBindings ?? _rig.roleBindings;
    final legRoles = RoleMatcher.match(['thigh_l', 'thigh_r', 'shin_l', 'shin_r', 'foot_l', 'foot_r'], _rig.bones);
    for (final role in legRoles.keys.toList()) {
      final explicit = bone(bindings[role]);
      if (explicit != null) legRoles[role] = explicit;
    }
    for (final role in bindings.keys) {
      final explicit = bone(bindings[role]);
      if (explicit != null) legRoles[role] = explicit;
    }
    Offset contact(Bone foot) {
      final socket = _rig.attachments.where((a) => a.boneId == foot.id && a.name == 'foot_contact').firstOrNull;
      return socket == null ? foot.tail : RigSolver.attachmentTransform(_rig, socket, const {}).apply(Offset.zero);
    }

    final feet = [
      for (final side in ['l', 'r']) legRoles['foot_$side'] ?? legRoles['shin_$side']
    ].whereType<Bone>().toList();
    final ground = feet.isEmpty ? null : feet.map((b) => contact(b).dy).reduce(math.max);
    var root = bone(bindings['hips']) ?? RoleMatcher.match(['hips'], _rig.bones)['hips'];
    final seen = <String>{};
    while (root?.parentId != null && seen.add(root!.id)) {
      root = bone(root.parentId) ?? root;
    }
    final origin = preset.keepPosition && root != null
        ? (_world[root.id] ?? Affine2.identity).apply(root.head) - root.head
        : Offset.zero;
    final shift = preset.groundY != null && ground != null ? preset.groundY! - ground : origin.dy;
    final legs = [
      for (final side in ['l', 'r'])
        [legRoles['thigh_$side'], legRoles['shin_$side'], legRoles['foot_$side']]
            .whereType<Bone>()
            .fold<double>(0, (v, b) => v + b.length)
    ].where((v) => v > 0).toList();
    final motionHeight =
        preset.proportionScale && legs.isNotEmpty ? legs.reduce((a, b) => a + b) / legs.length / .4 : height.toDouble();
    final result = MotionBuilder.build(
      preset,
      bones: _mode == RigMode.animate ? _rig.bones : const [],
      canvasHeight: motionHeight,
      roleBindings: bindings,
      intensity: intensity,
      mirror: mirror,
      selectedBoneId: _selectedBoneId,
    );
    if (result.isEmpty) return result;

    // Respect the bones' rotation limits, as every other pose edit does.
    final keys = [
      for (final k in result.keyframes)
        k.copyWith(
            rotation: _limited(bone(k.boneId), k.rotation),
            translation: k.translation + (bone(k.boneId)?.parentId == null ? Offset(origin.dx, shift) : Offset.zero)),
    ];
    final animated = {for (final k in keys) k.boneId};
    final affectedBones = {
      for (final id in animated) ...{id, ..._descendants(id)}
    };

    // Contact keys from the previous preset must not pin a new walk/jump.
    final affectedChains = {
      for (final chain in _rig.ikChains)
        if (_rig.chainBones(chain).any((b) => animated.contains(b.id))) chain.id
    };
    var clip = activeClip.copyWith(
      length: result.frames,
      freezes: [
        for (final f in activeClip.freezes)
          if (f.time < result.frames && (f.sourcePresetId == null || !affectedBones.contains(f.boneId))) f
      ],
      fps: result.fps,
      loop: result.loop,
      keyframes: [
        for (final k in activeClip.keyframes)
          if (!animated.contains(k.boneId) && k.time < result.frames) k,
        ...keys,
      ],
      ikKeyframes: [
        for (final k in activeClip.ikKeyframes)
          if (k.time < result.frames && !(k.planted && affectedChains.contains(k.chainId))) k,
      ],
    );
    final chains = List<IkChain>.of(_rig.ikChains);
    if (preset.plantFeet) {
      // Feet are optional so the simple skeleton can plant its shin tips.
      final roles = legRoles;
      for (final side in ['l', 'r']) {
        final foot = roles['foot_$side'] ?? roles['shin_$side'];
        if (foot == null || _rig.maxChainLength(foot.id) < 2) continue;
        final count = math.min(roles['foot_$side'] != null ? 3 : 2, _rig.maxChainLength(foot.id));
        final existing = ikChainWithTip(foot.id);
        final socket = _rig.attachments.where((a) => a.boneId == foot.id && a.name == 'foot_contact').firstOrNull;
        final chain = existing?.copyWith(boneCount: count, tipSocketId: () => socket?.id) ??
            IkChain(
                id: _newId(),
                name: '${foot.name} contact',
                tipBoneId: foot.id,
                boneCount: count,
                tipSocketId: socket?.id);
        final leg = {for (final b in _rig.chainBones(chain)) b.id};
        // Replace old targets on this leg; independent arm targets stay intact.
        final conflicting = {
          for (final c in chains)
            if (_rig.chainBones(c).any((b) => leg.contains(b.id))) c.id
        };
        clip = clip.copyWith(ikKeyframes: [
          for (final k in clip.ikKeyframes)
            if (!conflicting.contains(k.chainId)) k,
          for (var frame = 0; frame < result.frames; frame++)
            IkKeyframe(
                time: frame,
                chainId: chain.id,
                target: contact(foot) + Offset(origin.dx, shift),
                planted: true,
                easing: RigEasing.stepped),
        ]);
        chains.removeWhere((c) => c.id == chain.id);
        chains.add(chain);
      }
    }
    if (preset.lockedRoles.isNotEmpty) {
      final locked = <String, Bone>{
        for (final role in preset.lockedRoles)
          if ((bone(bindings[role]) ?? RoleMatcher.match([role], _rig.bones)[role]) case final Bone b) b.id: b
      }.values;
      final existing = {for (final f in clip.freezes) (f.boneId, f.time)};
      clip = clip.copyWith(freezes: [
        ...clip.freezes,
        for (final joint in locked)
          for (var frame = 0; frame < result.frames; frame++)
            if (!existing.contains((joint.id, frame)))
              JointFreeze(
                  boneId: joint.id, time: frame, matrix: [1, 0, 0, 1, origin.dx, shift], sourcePresetId: preset.id),
      ]);
    }
    // Preset keys, automatic contacts and locks share the same undo step.
    _commit(_rig.copyWith(ikChains: chains, roleBindings: bindings, clips: _clipsReplacing(clip)));
    _time = _time.clamp(0, result.frames - 1);
    _notifyWorkflow();
    return result;
  }

  double _limited(Bone? bone, double rotation) {
    final lo = bone?.minAngle, hi = bone?.maxAngle;
    if (lo != null && rotation < lo) return lo;
    if (hi != null && rotation > hi) return hi;
    return rotation;
  }
}
