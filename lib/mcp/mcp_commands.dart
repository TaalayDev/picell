import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:mcp_server/mcp_server.dart' as mcp;

import '../data/models/project_model.dart';
import '../pixel/gradient/gradient_mask.dart';
import '../pixel/gradient/gradient_options.dart';
import '../pixel/gradient/gradient_renderer.dart';
import '../pixel/pixel_canvas_state.dart';
import '../pixel/pixel_utils.dart';
import '../pixel/providers/pixel_controller_provider.dart';
import '../pixel/services/drawing_service.dart';
import '../pixel/services/effect_stack_service.dart';
import '../providers/editor_workspace_provider.dart';
import '../providers/projects_provider.dart';
import '../providers/providers.dart';
import 'package:flutter/painting.dart';

class McpCommandError implements Exception {
  const McpCommandError(this.code, this.message);
  final String code;
  final String message;
}

int mcpInt(Map<String, dynamic> args, String key, {int min = 0, int max = 0x7fffffff}) {
  final value = args[key];
  if (value is! int || value < min || value > max) {
    throw McpCommandError('invalid_arguments', '$key must be an integer in $min..$max');
  }
  return value;
}

String mcpString(Map<String, dynamic> args, String key, {int max = 120}) {
  final value = args[key];
  if (value is! String || value.trim().isEmpty || value.length > max) {
    throw McpCommandError('invalid_arguments', '$key must be a nonempty string, at most $max characters');
  }
  return value.trim();
}

double mcpNumber(Map<String, dynamic> args, String key, {double min = -4096, double max = 4096}) {
  final value = args[key];
  if (value is! num || !value.isFinite || value < min || value > max) {
    throw McpCommandError('invalid_arguments', '$key must be a number in $min..$max');
  }
  return value.toDouble();
}

T mcpEnum<T extends Enum>(Map<String, dynamic> args, String key, List<T> values, T fallback) {
  if (!args.containsKey(key)) return fallback;
  for (final v in values) {
    if (v.name == args[key]) return v;
  }
  throw McpCommandError('invalid_arguments', '$key must be one of ${values.map((v) => v.name).join(', ')}');
}

int mcpColor(Object? value) {
  if (value is! String || !RegExp(r'^#[0-9a-fA-F]{8}$').hasMatch(value)) {
    throw const McpCommandError('invalid_arguments', 'Colors must use #AARRGGBB');
  }
  return int.parse(value.substring(1), radix: 16);
}

/// A pinned editor session shares the very same provider as an open workspace.
class _Session {
  _Session(this.project, this.subscription);
  final Project project;
  final ProviderSubscription<PixelCanvasState> subscription;
  int revision = 0;
}

class McpCommands {
  McpCommands(this.container, {required this.onOpen, this.commandTimeout = const Duration(seconds: 20)});
  final ProviderContainer container;
  final Future<void> Function(Project project) onOpen;
  final Duration commandTimeout;
  final _sessions = <int, _Session>{};
  final _created = <String, ({String signature, Project project})>{};
  Future<void> _tail = Future.value();
  int _pending = 0;
  bool _closed = false;

  static const tools = {
    'list_projects': 'List local projects with pagination.',
    'get_project': 'Inspect live project frames, layers and revision.',
    'create_project': 'Create a local pixel-art project. operationId deduplicates retries for this connection.',
    'open_project': 'Open or activate a pixel-art project in the workspace.',
    'get_preview': 'Return the live composite as a PNG image.',
    'set_pixels': 'Atomically replace explicit pixels, including transparent pixels. Ignores UI tool and selection.',
    'fill_region': 'Flood fill a layer from x,y. Ignores UI tool and selection.',
    'apply_gradient': 'Paint a gradient from start to end (canvas pixels; pixel x,y spans x..x+1) through the given '
        'colors. steps defaults to the number of colors, so only those colors are used; 0 = smooth. '
        'target contiguous limits it to the same-color area under the start. Ignores UI tool and selection.',
    'save_project': 'Flush pending local project changes to storage.',
    'undo': 'Undo one editor operation.',
    'redo': 'Redo one editor operation.',
    'add_frame': 'Add a new animation frame to a project (optionally copying an existing frame, with custom name, '
        'duration in ms, and animation stateId).',
    'duplicate_frame': 'Duplicate an existing animation frame right after it.',
    'delete_frame': 'Delete an animation frame by frameId. Cannot delete the only remaining frame in a state.',
    'update_frame': 'Update an animation frame name and/or duration in milliseconds (10..60000).',
    'reorder_frames': 'Move frameId to the position of targetFrameId within the same animation state.',
    'add_animation_state': 'Create a new animation state (clip) with a starting frame and optional frameRate (1..60).',
    'delete_animation_state': 'Delete an animation state by stateId. Cannot delete the only remaining state.',
    'set_active_frame': 'Select frameId (and its animation state) as the active frame in the editor.',
  };

  static Map<String, dynamic> schema(String name) {
    const integer = {'type': 'integer', 'minimum': 0};
    const color = {'type': 'string', 'pattern': r'^#[0-9a-fA-F]{8}$'};
    final properties = <String, dynamic>{};
    final required = <String>[];
    void field(String key, Map<String, dynamic> spec, [bool mandatory = true]) {
      properties[key] = spec;
      if (mandatory) required.add(key);
    }

    if (name == 'list_projects') {
      field('offset', integer, false);
      field('limit', {'type': 'integer', 'minimum': 1, 'maximum': 100}, false);
    } else if (name == 'create_project') {
      field('name', {'type': 'string', 'minLength': 1, 'maxLength': 120});
      for (final key in ['width', 'height']) {
        field(key, {'type': 'integer', 'minimum': 1, 'maximum': 512});
      }
      field('operationId', {'type': 'string', 'minLength': 1, 'maxLength': 120});
    } else {
      field('projectId', integer);
      if ([
        'set_pixels',
        'fill_region',
        'apply_gradient',
        'undo',
        'redo',
        'add_frame',
        'duplicate_frame',
        'delete_frame',
        'update_frame',
        'reorder_frames',
        'add_animation_state',
        'delete_animation_state',
      ].contains(name)) {
        field('expectedRevision', integer);
      }
      if (['set_pixels', 'fill_region', 'apply_gradient'].contains(name)) {
        field('frameId', integer);
        field('layerId', {'type': 'string', 'minLength': 1});
      }
      if (name == 'get_preview') field('frameId', integer, false);
      if (['duplicate_frame', 'delete_frame', 'update_frame', 'reorder_frames', 'set_active_frame'].contains(name)) {
        field('frameId', integer);
      }
      if (name == 'add_frame') {
        field('name', {'type': 'string', 'minLength': 1, 'maxLength': 120}, false);
        field('copyFrameId', integer, false);
        field('stateId', integer, false);
        field('duration', {'type': 'integer', 'minimum': 10, 'maximum': 60000}, false);
      }
      if (name == 'update_frame') {
        field('name', {'type': 'string', 'minLength': 1, 'maxLength': 120}, false);
        field('duration', {'type': 'integer', 'minimum': 10, 'maximum': 60000}, false);
      }
      if (name == 'reorder_frames') {
        field('targetFrameId', integer);
      }
      if (name == 'add_animation_state') {
        field('name', {'type': 'string', 'minLength': 1, 'maxLength': 120});
        field('frameRate', {'type': 'integer', 'minimum': 1, 'maximum': 60}, false);
      }
      if (name == 'delete_animation_state') {
        field('stateId', integer);
      }
      if (name == 'set_pixels') {
        field('pixels', {
          'type': 'array',
          'minItems': 1,
          'maxItems': 65536,
          'items': {
            'type': 'object',
            'additionalProperties': false,
            'properties': {'x': integer, 'y': integer, 'color': color},
            'required': ['x', 'y', 'color']
          },
        });
      }
      if (name == 'fill_region') {
        field('x', integer);
        field('y', integer);
        field('color', color);
      }
      if (name == 'apply_gradient') {
        for (final key in ['startX', 'startY', 'endX', 'endY']) {
          field(key, {'type': 'number'});
        }
        field('colors', {'type': 'array', 'minItems': 1, 'maxItems': 16, 'items': color});
        List<String> names(List<Enum> values) => [for (final v in values) v.name];
        field('type', {'type': 'string', 'enum': names(GradientType.values)}, false);
        field('steps', {'type': 'integer', 'minimum': 0, 'maximum': 32}, false);
        field('dither', {'type': 'string', 'enum': names(GradientDither.values)}, false);
        field('ditherSpread', {'type': 'number', 'minimum': 0, 'maximum': 1}, false);
        field('blend', {'type': 'string', 'enum': names(GradientBlend.values)}, false);
        field('target', {'type': 'string', 'enum': names(GradientTarget.values)}, false);
      }
    }
    return {'type': 'object', 'properties': properties, 'required': required, 'additionalProperties': false};
  }

  Future<mcp.CallToolResult> call(String name, Map<String, dynamic> args) async {
    if (_closed || _pending >= 8) return _error('busy', 'Connection stopped or command queue full');
    _pending++;
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    try {
      await previous;
      final spec = schema(name);
      if (!tools.containsKey(name) || args.keys.any((key) => !(spec['properties'] as Map).containsKey(key))) {
        throw const McpCommandError('invalid_arguments', 'Unknown tool or argument');
      }
      // Commands are serialized, so one that never finishes would block every
      // later call. Give up on it before the transport's own request timeout.
      return await _execute(name, args).timeout(commandTimeout,
          onTimeout: () => throw const McpCommandError(
              'timeout', 'The editor did not finish in time; bring PixelVerse to the front and retry'));
    } on McpCommandError catch (error) {
      return _error(error.code, error.message);
    } catch (_) {
      return _error('operation_failed', 'The editor could not complete this action');
    } finally {
      _pending--;
      done.complete();
    }
  }

  mcp.CallToolResult _error(String code, String message) => mcp.CallToolResult(
        isError: true,
        content: [
          mcp.TextContent(text: jsonEncode({'code': code, 'message': message}))
        ],
        structuredContent: {'code': code, 'message': message},
      );

  mcp.CallToolResult _result(Map<String, dynamic> data, [List<mcp.Content> extra = const []]) => mcp.CallToolResult(
        content: [mcp.TextContent(text: jsonEncode(data)), ...extra],
        structuredContent: data,
      );

  Future<_Session> _session(int id) async {
    final cached = _sessions[id];
    if (cached != null) return cached;
    if (_sessions.length >= 16) {
      throw const McpCommandError('limit_reached', 'At most 16 projects can be controlled per connection');
    }
    Project? project;
    for (final tab in container.read(editorWorkspaceProvider).tabs) {
      if (tab.projectId == id) project = tab.project;
    }
    project ??= await container.read(projectsProvider.notifier).getProject(id);
    if (project == null) throw const McpCommandError('not_found', 'Project not found');
    if (project.type != ProjectType.pixelArt) {
      throw const McpCommandError('unsupported_operation', 'MCP editing currently supports pixel-art projects');
    }
    if (project.width > 512 || project.height > 512) {
      throw const McpCommandError('unsupported_operation', 'MCP canvases are limited to 512×512');
    }
    final provider = pixelDrawControllerProvider(project);
    late _Session session;
    final subscription = container.listen(provider, (_, __) {
      session.revision++;
    });
    session = _Session(project, subscription);
    _sessions[id] = session;
    container.read(editorWorkspaceProvider.notifier).pinAutomationProject(project);
    return session;
  }

  PixelCanvasState _state(_Session s) => container.read(pixelDrawControllerProvider(s.project));
  PixelDrawController _controller(_Session s) => container.read(pixelDrawControllerProvider(s.project).notifier);

  Map<String, dynamic> _describe(_Session s) {
    final state = _state(s);
    return {
      'projectId': s.project.id,
      'name': s.project.name,
      'width': state.width,
      'height': state.height,
      'revision': s.revision,
      'canUndo': state.canUndo,
      'canRedo': state.canRedo,
      'activeStateId': state.currentAnimationState.id,
      'activeFrameId': state.currentFrame.id,
      'animationStates': [
        for (final animState in state.animationStates)
          {
            'stateId': animState.id,
            'name': animState.name,
            'frameRate': animState.frameRate,
          }
      ],
      'frames': [
        for (final frame in state.frames)
          {
            'frameId': frame.id,
            'stateId': frame.stateId,
            'name': frame.name,
            'duration': frame.duration,
            'layers': [
              for (final layer in frame.layers)
                {
                  'layerId': layer.id,
                  'name': layer.name,
                  'locked': layer.isLocked,
                  'visible': layer.isVisible,
                  'opacity': layer.opacity,
                }
            ],
          }
      ],
    };
  }

  Future<mcp.CallToolResult> _execute(String name, Map<String, dynamic> args) async {
    if (name == 'list_projects') {
      final offset = args.containsKey('offset') ? mcpInt(args, 'offset') : 0;
      final limit = args.containsKey('limit') ? mcpInt(args, 'limit', min: 1, max: 100) : 50;
      final projects = await container.read(projectRepo).fetchProjects().first;
      return _result({
        'projects': [
          for (final p in projects.skip(offset).take(limit))
            {
              'projectId': p.id,
              'name': p.name,
              'width': p.width,
              'height': p.height,
              'type': p.type.name,
            }
        ],
        'total': projects.length
      });
    }
    if (name == 'create_project') {
      final title = mcpString(args, 'name');
      final width = mcpInt(args, 'width', min: 1, max: 512);
      final height = mcpInt(args, 'height', min: 1, max: 512);
      final operationId = mcpString(args, 'operationId');
      final signature = jsonEncode([title, width, height]);
      final existing = _created[operationId];
      if (existing != null && existing.signature != signature) {
        throw const McpCommandError('operation_conflict', 'operationId already used with different arguments');
      }
      if (existing == null && _created.length >= 256) {
        throw const McpCommandError('limit_reached', 'Creation limit reached; restart the connection');
      }
      if (existing == null && _sessions.length >= 16) {
        throw const McpCommandError('limit_reached', 'Stop and restart the connection before creating more projects');
      }
      final now = DateTime.now();
      final project = existing?.project ??
          await container.read(projectsProvider.notifier).addProject(
                Project(id: 0, name: title, width: width, height: height, createdAt: now, editedAt: now),
                source: 'mcp',
              );
      _created[operationId] = (signature: signature, project: project);
      return _result(_describe(await _session(project.id)));
    }
    final session = await _session(mcpInt(args, 'projectId'));
    final controller = _controller(session);
    if (name == 'get_project') return _result(_describe(session));
    if (name == 'open_project') {
      await onOpen(session.project);
      if (container.read(editorWorkspaceProvider).activeProjectId != session.project.id) {
        throw const McpCommandError(
            'editor_busy', 'The workspace could not activate the project; retry when it is idle');
      }
      return _result(_describe(session));
    }
    if (name == 'save_project') {
      if (!await controller.flushPendingProjectSave()) {
        throw const McpCommandError('save_failed', 'Local persistence failed; changes remain in the editor');
      }
      return _result({..._describe(session), 'saved': !controller.hasPendingProjectSave});
    }
    if (name == 'get_preview') {
      final state = _state(session);
      final frameId = args.containsKey('frameId') ? mcpInt(args, 'frameId') : state.currentFrame.id;
      final frames = state.frames.where((frame) => frame.id == frameId);
      if (frames.isEmpty) throw const McpCommandError('not_found', 'Frame not found');
      final pixels =
          PixelUtils.mergeLayersPixels(width: state.width, height: state.height, layers: frames.first.layers);
      final image = img.Image(width: state.width, height: state.height, numChannels: 4);
      for (var i = 0; i < pixels.length; i++) {
        final c = pixels[i];
        image.setPixelRgba(i % state.width, i ~/ state.width, (c >> 16) & 255, (c >> 8) & 255, c & 255, c >> 24);
      }
      return _result({'projectId': session.project.id, 'frameId': frameId, 'revision': session.revision},
          [mcp.ImageContent(data: base64Encode(img.encodePng(image)), mimeType: 'image/png')]);
    }
    if (name == 'set_active_frame') {
      final state = _state(session);
      final frameId = mcpInt(args, 'frameId');
      final matches = state.frames.where((frame) => frame.id == frameId);
      if (matches.isEmpty) throw const McpCommandError('not_found', 'Frame not found');
      final frame = matches.first;
      controller.selectAnimationState(frame.stateId);
      controller.selectFrame(frameId);
      return _result(_describe(session));
    }
    if (mcpInt(args, 'expectedRevision') != session.revision) {
      throw const McpCommandError('stale_revision', 'Read get_project again before editing');
    }
    if (controller.automationBusy || _state(session).selectionState != null) {
      throw const McpCommandError('editor_busy', 'Finish the current gesture and clear the selection before editing');
    }
    if (name == 'undo' || name == 'redo') {
      if (name == 'undo') {
        controller.undo();
      } else {
        controller.redo();
      }
      return _result(_describe(session));
    }
    if (name == 'add_frame') {
      final state = _state(session);
      final stateId = args.containsKey('stateId') ? mcpInt(args, 'stateId') : state.currentAnimationState.id;
      if (!state.animationStates.any((s) => s.id == stateId)) {
        throw const McpCommandError('not_found', 'Animation state not found');
      }
      int? copyFrameId;
      if (args.containsKey('copyFrameId')) {
        copyFrameId = mcpInt(args, 'copyFrameId');
        if (!state.frames.any((f) => f.id == copyFrameId)) {
          throw const McpCommandError('not_found', 'copyFrameId not found');
        }
      }
      final existingIds = {for (final f in state.frames) f.id};
      final stateFrameCount = state.frames.where((f) => f.stateId == stateId).length;
      final frameName = args.containsKey('name') ? mcpString(args, 'name') : 'Frame ${stateFrameCount + 1}';
      await controller.addFrame(frameName, copyFrameId: copyFrameId, stateId: stateId);
      final after = _state(session);
      final created = after.frames.where((f) => !existingIds.contains(f.id)).lastOrNull;
      if (created != null && args.containsKey('duration')) {
        final duration = mcpInt(args, 'duration', min: 10, max: 60000);
        await controller.updateFramesDurationByIds({created.id}, duration);
      }
      return _result({
        ..._describe(session),
        if (created != null) 'createdFrameId': created.id,
        'saved': false,
      });
    }
    if (name == 'duplicate_frame') {
      final state = _state(session);
      final frameId = mcpInt(args, 'frameId');
      if (!state.frames.any((f) => f.id == frameId)) {
        throw const McpCommandError('not_found', 'Frame not found');
      }
      final existingIds = {for (final f in state.frames) f.id};
      await controller.duplicateFramesByIds({frameId});
      final created = _state(session).frames.where((f) => !existingIds.contains(f.id)).lastOrNull;
      return _result({
        ..._describe(session),
        if (created != null) 'createdFrameId': created.id,
        'saved': false,
      });
    }
    if (name == 'delete_frame') {
      final state = _state(session);
      final frameId = mcpInt(args, 'frameId');
      final matches = state.frames.where((f) => f.id == frameId);
      if (matches.isEmpty) throw const McpCommandError('not_found', 'Frame not found');
      final target = matches.first;
      final siblings = state.frames.where((f) => f.stateId == target.stateId).length;
      if (siblings <= 1) {
        throw const McpCommandError('unsupported_operation', 'Cannot delete the only frame in an animation state');
      }
      await controller.removeFramesByIds({frameId});
      return _result({..._describe(session), 'saved': false});
    }
    if (name == 'update_frame') {
      final state = _state(session);
      final frameId = mcpInt(args, 'frameId');
      if (!state.frames.any((f) => f.id == frameId)) {
        throw const McpCommandError('not_found', 'Frame not found');
      }
      if (!args.containsKey('name') && !args.containsKey('duration')) {
        throw const McpCommandError('invalid_arguments', 'Provide at least one of name or duration');
      }
      if (args.containsKey('name')) {
        controller.renameFrame(frameId, mcpString(args, 'name'));
      }
      if (args.containsKey('duration')) {
        await controller.updateFramesDurationByIds({frameId}, mcpInt(args, 'duration', min: 10, max: 60000));
      }
      return _result({..._describe(session), 'saved': false});
    }
    if (name == 'reorder_frames') {
      final state = _state(session);
      final frameId = mcpInt(args, 'frameId');
      final targetFrameId = mcpInt(args, 'targetFrameId');
      final src = state.frames.where((f) => f.id == frameId).firstOrNull;
      final dst = state.frames.where((f) => f.id == targetFrameId).firstOrNull;
      if (src == null || dst == null) {
        throw const McpCommandError('not_found', 'Frame not found');
      }
      if (src.stateId != dst.stateId) {
        throw const McpCommandError('invalid_arguments', 'Both frames must belong to the same animation state');
      }
      await controller.reorderFramesByIds({frameId}, targetFrameId);
      return _result({..._describe(session), 'saved': false});
    }
    if (name == 'add_animation_state') {
      final state = _state(session);
      final stateName = mcpString(args, 'name');
      final frameRate = args.containsKey('frameRate') ? mcpInt(args, 'frameRate', min: 1, max: 60) : 12;
      final existingIds = {for (final s in state.animationStates) s.id};
      await controller.addAnimationState(stateName, frameRate);
      final created = _state(session).animationStates.where((s) => !existingIds.contains(s.id)).lastOrNull;
      return _result({
        ..._describe(session),
        if (created != null) 'createdStateId': created.id,
        'saved': false,
      });
    }
    if (name == 'delete_animation_state') {
      final state = _state(session);
      final stateId = mcpInt(args, 'stateId');
      if (!state.animationStates.any((s) => s.id == stateId)) {
        throw const McpCommandError('not_found', 'Animation state not found');
      }
      if (state.animationStates.length <= 1) {
        throw const McpCommandError('unsupported_operation', 'Cannot delete the only animation state');
      }
      await controller.removeAnimationState(stateId);
      return _result({..._describe(session), 'saved': false});
    }
    final state = _state(session);
    final frameId = mcpInt(args, 'frameId');
    final layerId = mcpString(args, 'layerId');
    final frames = state.frames.where((frame) => frame.id == frameId);
    if (frames.isEmpty) throw const McpCommandError('not_found', 'Frame not found');
    final frame = frames.first;
    final layerIndex = frame.layers.indexWhere((layer) => layer.id == layerId);
    if (layerIndex < 0) throw const McpCommandError('not_found', 'Layer not found');
    final layer = frame.layers[layerIndex];
    if (layer.isLocked) throw const McpCommandError('locked_layer', 'Layer is locked');
    if (EffectStackService.isProcedural(layer)) {
      throw const McpCommandError('unsupported_operation', 'Cannot paint a procedural layer');
    }
    final pixels = Uint32List.fromList(layer.pixels);
    if (name == 'set_pixels') {
      final patch = args['pixels'];
      if (patch is! List || patch.isEmpty || patch.length > 65536) {
        throw const McpCommandError('invalid_arguments', 'pixels must contain 1..65536 entries');
      }
      for (final entry in patch) {
        if (entry is! Map<String, dynamic> || entry.keys.any((key) => !['x', 'y', 'color'].contains(key))) {
          throw const McpCommandError('invalid_arguments', 'Each pixel needs x, y, color');
        }
        final x = mcpInt(entry, 'x', max: state.width - 1);
        final y = mcpInt(entry, 'y', max: state.height - 1);
        pixels[y * state.width + x] = mcpColor(entry['color']);
      }
    } else if (name == 'apply_gradient') {
      pixels.setAll(0, _gradient(args, pixels, state.width, state.height));
    } else {
      final x = mcpInt(args, 'x', max: state.width - 1);
      final y = mcpInt(args, 'y', max: state.height - 1);
      final filled = DrawingService().floodFill(
          pixels: pixels,
          x: x,
          y: y,
          width: state.width,
          height: state.height,
          fillColor: Color(mcpColor(args['color'])));
      pixels.setAll(0, filled);
    }
    controller.selectAnimationState(frame.stateId);
    controller.selectFrame(frameId);
    controller.selectLayer(layerIndex);
    controller.applyAutomationPixels(pixels);
    return _result({..._describe(session), 'saved': false});
  }

  Uint32List _gradient(Map<String, dynamic> args, Uint32List pixels, int width, int height) {
    final colors = args['colors'];
    if (colors is! List || colors.isEmpty || colors.length > 16) {
      throw const McpCommandError('invalid_arguments', 'colors must contain 1..16 entries');
    }
    final stops = [for (final c in colors) mcpColor(c)];
    final steps = args.containsKey('steps') ? mcpInt(args, 'steps', max: 32) : stops.length;
    final start = Offset(mcpNumber(args, 'startX'), mcpNumber(args, 'startY'));
    final end = Offset(mcpNumber(args, 'endX'), mcpNumber(args, 'endY'));
    final target = mcpEnum(args, 'target', GradientTarget.values, GradientTarget.layer);
    return GradientRenderer.render(
      base: pixels,
      width: width,
      height: height,
      spec: GradientSpec(
        type: mcpEnum(args, 'type', GradientType.values, GradientType.linear),
        start: start,
        end: end,
        stops: stops,
        steps: steps < 2 ? null : steps,
        dither: mcpEnum(args, 'dither', GradientDither.values, GradientDither.none),
        ditherSpread: args.containsKey('ditherSpread') ? mcpNumber(args, 'ditherSpread', min: 0, max: 1) : 1,
        blend: mcpEnum(args, 'blend', GradientBlend.values, GradientBlend.replace),
      ),
      mask: GradientMask.build(
        pixels: pixels,
        width: width,
        height: height,
        target: target,
        seedX: start.dx.floor(),
        seedY: start.dy.floor(),
      ),
    );
  }

  Future<void> close() async {
    _closed = true;
    await _tail;
    for (final session in _sessions.values) {
      if (!await _controller(session).flushPendingProjectSave()) {
        throw const McpCommandError('save_failed', 'Could not save; keep the connection open and retry');
      }
      if (_controller(session).hasPendingProjectSave) {
        throw const McpCommandError(
            'editor_busy', 'New edits arrived while saving; retry stopping when the editor is idle');
      }
    }
    for (final session in _sessions.values) {
      container.read(editorWorkspaceProvider.notifier).unpinAutomationProject(session.project.id);
      session.subscription.close();
    }
    _sessions.clear();
  }
}
