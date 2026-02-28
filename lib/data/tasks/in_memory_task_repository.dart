import 'dart:async';
import '../../domain/tasks/task.dart';
import '../../domain/tasks/task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  final List<Task> _tasks;
  late final StreamController<List<Task>> _controller;

  List<Task> get tasksForDebug => _tasks;

  InMemoryTaskRepository({List<Task>? seed})
      : _tasks = List<Task>.from(seed ?? const []) {
    _controller = StreamController<List<Task>>.broadcast(
      onListen: () {
        _controller.add(List.unmodifiable(_tasks));
      },
    );
  }

  @override
  Stream<List<Task>> watchAll() => _controller.stream;

  @override
  Future<void> add(Task task) async {
    _tasks.add(task);
    _emit();
  }

  @override
  Future<void> update(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    _emit();
  }

  @override
  Future<void> toggleComplete(String id, DateTime now) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) return;

    final t = _tasks[idx];
    final isDone = t.completedAt != null;

    _tasks[idx] = t.copyWith(
      completedAt: isDone ? null : now,
    );

    _emit();
  }

  void _emit() {
    if (_controller.isClosed) return;
    _controller.add(List.unmodifiable(_tasks));
  }

  @override
  Future<void> dispose() => _controller.close();
}
