import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picell/core/utils/project_library.dart';
import 'package:picell/data.dart';
import 'package:picell/data/database/project_database.dart';

Project _project(int id, String name, {int size = 16, bool cloud = false, int day = 1}) => Project(
      id: id,
      name: name,
      width: size,
      height: size,
      isCloudSynced: cloud,
      remoteId: cloud ? 100 + id : null,
      createdAt: DateTime(2026),
      editedAt: DateTime(2026, 1, day),
    );

void main() {
  final projects = [
    _project(1, 'slime', size: 32, cloud: true, day: 1),
    _project(2, 'Sword', size: 16, day: 3),
    _project(3, 'cave', size: 64, day: 2),
  ];
  List<int> ids(List<Project> list) => [for (final project in list) project.id];

  test('sorts by recent, name and size', () {
    expect(ids(arrangeProjects(projects)), [2, 3, 1]);
    expect(ids(arrangeProjects(projects, sort: ProjectSort.name)), [3, 1, 2]);
    expect(ids(arrangeProjects(projects, sort: ProjectSort.size)), [3, 1, 2]);
  });

  test('filters by where the project lives and by name', () {
    expect(ids(arrangeProjects(projects, filter: ProjectFilter.cloud)), [1]);
    expect(ids(arrangeProjects(projects, filter: ProjectFilter.local)), [2, 3]);
    expect(ids(arrangeProjects(projects, query: ' SW ')), [2]);
    expect(arrangeProjects(projects, query: 'sw', filter: ProjectFilter.cloud), isEmpty);
  });

  test('a stored duplicate is independent of its original', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final original = await db.insertProject(_project(0, 'Hero', size: 2, cloud: true).copyWith(
      isExample: true,
      states: [const AnimationStateModel(id: 0, name: 'Idle', frameRate: 12)],
      frames: [
        AnimationFrame(id: 0, stateId: 0, name: 'Frame 1', duration: 100, layers: [
          Layer(layerId: 0, id: 'a', name: 'Layer 1', pixels: Uint32List.fromList([1, 2, 3, 4]), order: 0),
        ]),
      ],
    ));

    final source = (await db.getProject(original.id))!;
    final copy = await db.insertProject(duplicateOf(source, name: 'Hero copy', now: DateTime(2026, 5)));
    final stored = (await db.getProject(copy.id))!;

    expect(stored.id, isNot(original.id));
    expect(stored.name, 'Hero copy');
    expect(stored.isCloudSynced, isFalse);
    expect(stored.remoteId, isNull);
    expect(stored.isExample, isFalse);
    expect(stored.projectKey, isNot(source.projectKey));
    expect(stored.states.single.name, 'Idle');
    expect(stored.frames.single.stateId, stored.states.single.id);
    expect(stored.frames.single.layers.single.pixels, [1, 2, 3, 4]);
    expect((await db.getProject(original.id))!.name, 'Hero');
  });
}
