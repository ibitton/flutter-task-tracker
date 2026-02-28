import 'dart:async';
import 'package:drift/drift.dart';
import '../../domain/tasks/task.dart';
import '../../domain/tasks/task_repository.dart';
import '../database/database.dart';

class DriftTaskRepository implements TaskRepository {
  final AppDatabase _db;

  DriftTaskRepository(this._db);

  @override
  Stream<List<Task>> watchAll() {
    return _db.select(_db.tasks).watch().asyncMap((taskRows) async {
      final tasks = <Task>[];
      for (final row in taskRows) {
        final tags = await _getTagsForTask(row.id);
        tasks.add(_mapToTask(row, tags));
      }
      return tasks;
    });
  }

  Future<List<String>> _getTagsForTask(String taskId) async {
    final tagRows = await (_db.select(_db.taskTags)
          ..where((t) => t.taskId.equals(taskId)))
        .get();
    return tagRows.map((t) => t.tagName).toList();
  }

  Task _mapToTask(TaskDb row, List<String> tags) {
    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      createdAt: row.createdAt,
      activeFrom: row.activeFrom,
      dueAt: row.dueAt,
      completedAt: row.completedAt,
      tags: tags,
    );
  }

  @override
  Future<void> add(Task task) async {
    await _db.transaction(() async {
      await _db.into(_db.tasks).insert(
            TasksCompanion(
              id: Value(task.id),
              title: Value(task.title),
              description: Value(task.description),
              createdAt: Value(task.createdAt),
              activeFrom: Value(task.activeFrom),
              dueAt: Value(task.dueAt),
              completedAt: Value(task.completedAt),
            ),
            mode: InsertMode.insertOrReplace,
          );

      for (final tag in task.tags) {
        await _db.into(_db.taskTags).insert(
              TaskTagsCompanion(
                taskId: Value(task.id),
                tagName: Value(tag),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  @override
  Future<void> update(Task updated) async {
    await _db.transaction(() async {
      await (_db.update(_db.tasks)
            ..where((t) => t.id.equals(updated.id)))
          .write(
            TasksCompanion(
              title: Value(updated.title),
              description: Value(updated.description),
              createdAt: Value(updated.createdAt),
              activeFrom: Value(updated.activeFrom),
              dueAt: Value(updated.dueAt),
              completedAt: Value(updated.completedAt),
            ),
          );

      // Delete existing tags and re-insert
      await (_db.delete(_db.taskTags)
            ..where((t) => t.taskId.equals(updated.id)))
          .go();

      for (final tag in updated.tags) {
        await _db.into(_db.taskTags).insert(
              TaskTagsCompanion(
                taskId: Value(updated.id),
                tagName: Value(tag),
              ),
              mode: InsertMode.insertOrReplace,
            );
      }
    });
  }

  @override
  Future<void> delete(String id) async {
    await _db.transaction(() async {
      await (_db.delete(_db.taskTags)
            ..where((t) => t.taskId.equals(id)))
          .go();
      await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
    });
  }

  @override
  Future<void> toggleComplete(String id, DateTime now) async {
    final task = await (_db.select(_db.tasks)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (task == null) return;

    final isDone = task.completedAt != null;
    final newCompletedAt = isDone ? null : now;

    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        completedAt: Value(newCompletedAt),
      ),
    );
  }

  @override
  Future<void> dispose() async {
    // Database is managed externally, repository doesn't close it
  }
}
