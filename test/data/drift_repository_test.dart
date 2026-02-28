import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:task_tracker/data/database/database.dart';
import 'package:task_tracker/data/tags/drift_tag_repository.dart';
import 'package:task_tracker/data/tasks/drift_task_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DriftTaskRepository', () {
    late AppDatabase db;
    late DriftTaskRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(
        DatabaseConnection(NativeDatabase.memory()),
      );
      repo = DriftTaskRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    Task task({
      required String id,
      required String title,
      DateTime? createdAt,
      List<String> tags = const [],
      DateTime? dueAt,
      DateTime? activeFrom,
      DateTime? completedAt,
    }) {
      return Task(
        id: id,
        title: title,
        createdAt: createdAt ?? DateTime(2026, 2, 20, 12, 0),
        tags: tags,
        dueAt: dueAt,
        activeFrom: activeFrom,
        completedAt: completedAt,
      );
    }

    test('watchAll emits empty list initially', () async {
      final tasks = await repo.watchAll().first;
      expect(tasks, isEmpty);
    });

    test('add inserts task and emits update', () async {
      final newTask = task(id: '1', title: 'Test Task');

      await repo.add(newTask);

      final tasks = await repo.watchAll().first;
      expect(tasks.length, 1);
      expect(tasks.first.id, '1');
      expect(tasks.first.title, 'Test Task');
    });

    test('add with tags stores tags correctly', () async {
      final newTask = task(id: '1', title: 'Tagged Task', tags: ['work', 'urgent']);

      await repo.add(newTask);

      final tasks = await repo.watchAll().first;
      expect(tasks.first.tags, containsAll(['work', 'urgent']));
    });

    test('update modifies existing task', () async {
      final original = task(id: '1', title: 'Original');
      await repo.add(original);

      final updated = task(id: '1', title: 'Updated', createdAt: original.createdAt);
      await repo.update(updated);

      final tasks = await repo.watchAll().first;
      expect(tasks.first.title, 'Updated');
    });

    test('delete removes task', () async {
      final t = task(id: '1', title: 'To Delete');
      await repo.add(t);
      expect(await repo.watchAll().first, hasLength(1));

      await repo.delete('1');

      expect(await repo.watchAll().first, isEmpty);
    });

    test('toggleComplete marks task complete', () async {
      final now = DateTime(2026, 2, 20, 12, 0);
      final t = task(id: '1', title: 'Complete Me', createdAt: now);
      await repo.add(t);

      await repo.toggleComplete('1', now);

      final tasks = await repo.watchAll().first;
      expect(tasks.first.completedAt, now);
    });

    test('toggleComplete unmarks completed task', () async {
      final now = DateTime(2026, 2, 20, 12, 0);
      final t = task(id: '1', title: 'Done', createdAt: now, completedAt: now);
      await repo.add(t);

      await repo.toggleComplete('1', now);

      final tasks = await repo.watchAll().first;
      expect(tasks.first.completedAt, isNull);
    });
  });

  group('DriftTagRepository', () {
    late AppDatabase db;
    late DriftTagRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(
        DatabaseConnection(NativeDatabase.memory()),
      );
      repo = DriftTagRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('watchAll emits empty set initially', () async {
      final tags = await repo.watchAll().first;
      expect(tags, isEmpty);
    });

    test('add inserts new tag', () async {
      await repo.add('work');

      final tags = await repo.watchAll().first;
      expect(tags, contains('work'));
    });

    test('add ignores duplicate tags', () async {
      await repo.add('work');
      await repo.add('work'); // duplicate

      final tags = await repo.watchAll().first;
      expect(tags.length, 1);
    });

    test('addAll inserts multiple tags', () async {
      await repo.addAll(['work', 'personal', 'urgent']);

      final tags = await repo.watchAll().first;
      expect(tags.length, 3);
    });

    test('delete removes tag', () async {
      await repo.add('work');
      await repo.delete('work');

      final tags = await repo.watchAll().first;
      expect(tags, isEmpty);
    });

    test('hasTag returns true for existing tag', () async {
      await repo.add('work');

      expect(await repo.hasTag('work'), isTrue);
      expect(await repo.hasTag('personal'), isFalse);
    });

    test('search returns matching tags', () async {
      await repo.addAll(['work', 'workshop', 'personal', 'urgent']);

      final results = await repo.search('work');
      expect(results, containsAll(['work', 'workshop']));
      expect(results, isNot(contains('personal')));
    });
  });
}
