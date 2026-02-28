import 'dart:async';
import 'task.dart';

/// Abstract repository interface for task persistence.
/// Implementations can be in-memory, local database, remote API, etc.
abstract class TaskRepository {
  /// Stream of all tasks. Emits current snapshot immediately on subscribe,
  /// then subsequent updates.
  Stream<List<Task>> watchAll();

  /// Adds a new task.
  Future<void> add(Task task);

  /// Updates an existing task by ID.
  Future<void> update(Task updated);

  /// Deletes a task by ID.
  Future<void> delete(String id);

  /// Toggles completion status for a task by ID.
  /// If currently incomplete, marks as completed at [now].
  /// If currently completed, marks as incomplete.
  Future<void> toggleComplete(String id, DateTime now);

  /// Disposes any resources held by the repository.
  Future<void> dispose();
}
