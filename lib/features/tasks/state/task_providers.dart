import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/tasks/drift_task_repository.dart';
import '../../../domain/tasks/task.dart';
import '../../../domain/tasks/task_predicates.dart';
import '../../../domain/tasks/task_repository.dart';
import 'task_filter_notifier.dart';

part 'task_providers.g.dart';

@riverpod
DateTime clock(Ref ref) => DateTime.now();

@riverpod
TaskRepository taskRepository(Ref ref) {
  final db = ref.watch(databaseProvider);
  final repo = DriftTaskRepository(db);
  ref.onDispose(repo.dispose);
  return repo;
}

@riverpod
Stream<List<Task>> allTasks(Ref ref) async* {
  final repo = ref.watch(taskRepositoryProvider);
  await for (final tasks in repo.watchAll()) {
    yield tasks;
  }
}

@riverpod
AsyncValue<List<Task>> filteredTasks(Ref ref) {
  final tasksAsync = ref.watch(allTasksProvider);
  final filter = ref.watch(taskFilterProvider);
  final now = ref.watch(clockProvider);

  if (tasksAsync.hasError) {
    return AsyncError(
        tasksAsync.error!, tasksAsync.stackTrace ?? StackTrace.current);
  }
  if (tasksAsync.isLoading) {
    return const AsyncLoading<List<Task>>();
  }
  final tasks = tasksAsync.requireValue;
  final filtered = applyFilter(tasks, filter, now);
  return AsyncData(filtered);
}
