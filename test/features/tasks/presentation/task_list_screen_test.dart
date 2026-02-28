import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_tracker/domain/tags/tag_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_repository.dart';
import 'package:task_tracker/features/tags/state/tag_providers.dart';
import 'package:task_tracker/features/tasks/presentation/task_list_screen.dart';
import 'package:task_tracker/features/tasks/state/task_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class FakeTaskRepository implements TaskRepository {
  final List<Task> _tasks = [];
  final _controller = StreamController<List<Task>>.broadcast();

  FakeTaskRepository({List<Task>? seed}) {
    if (seed != null) {
      _tasks.addAll(seed);
    }
    _emit();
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
    if (idx != -1) {
      _tasks[idx] = updated;
      _emit();
    }
  }

  @override
  Future<void> delete(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    _emit();
  }

  @override
  Future<void> toggleComplete(String id, DateTime now) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx != -1) {
      final t = _tasks[idx];
      final isDone = t.completedAt != null;
      _tasks[idx] = t.copyWith(completedAt: isDone ? null : now);
      _emit();
    }
  }

  @override
  Future<void> dispose() => _controller.close();

  void _emit() => _controller.add(List.unmodifiable(_tasks));

  List<Task> get tasks => List.unmodifiable(_tasks);
}

class FakeTagRepository implements TagRepository {
  final Set<String> _tags = {};
  final _controller = StreamController<Set<String>>.broadcast();

  FakeTagRepository({Set<String>? seed}) {
    if (seed != null) {
      _tags.addAll(seed);
    }
    _emit();
  }

  void _emit() => _controller.add(Set.unmodifiable(_tags));

  @override
  Future<void> add(String tag) async {
    if (_tags.add(tag.trim())) {
      _emit();
    }
  }

  @override
  Future<void> addAll(Iterable<String> tags) async {
    var changed = false;
    for (final tag in tags) {
      final trimmed = tag.trim();
      if (trimmed.isNotEmpty && _tags.add(trimmed)) {
        changed = true;
      }
    }
    if (changed) {
      _emit();
    }
  }

  @override
  Future<void> delete(String tag) async {
    if (_tags.remove(tag.trim())) {
      _emit();
    }
  }

  @override
  Future<void> dispose() async => _controller.close();

  @override
  Future<Set<String>> getAll() async => Set.unmodifiable(_tags);

  @override
  Future<bool> hasTag(String tag) async => _tags.contains(tag.trim());

  @override
  Future<List<String>> search(String query) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];
    return _tags
        .where((tag) => tag.toLowerCase().contains(trimmed))
        .toList()
      ..sort();
  }

  @override
  Stream<Set<String>> watchAll() => _controller.stream;
}

Widget wrapWithRouterAndOverrides({
  required Widget child,
  required TaskRepository taskRepo,
  required TagRepository tagRepo,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => child),
      GoRoute(path: '/tasks/new', builder: (_, __) => const Scaffold(body: Text('New Task'))),
      GoRoute(
        path: '/tasks/:id/edit',
        builder: (_, state) => Scaffold(body: Text('Edit ${state.pathParameters['id']}')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      taskRepositoryProvider.overrideWithValue(taskRepo),
      tagRepositoryProvider.overrideWithValue(tagRepo),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('TaskListScreen', () {
    testWidgets('displays app bar with title', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();

      await tester.pumpWidget(
        wrapWithRouterAndOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: const TaskListScreen(),
        ),
      );

      expect(find.text('Tasks'), findsOneWidget);
    });

    testWidgets('displays search field', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();

      await tester.pumpWidget(
        wrapWithRouterAndOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: const TaskListScreen(),
        ),
      );

      expect(find.text('Search tasks...'), findsOneWidget);
      // Both task search field and tag input field use Icons.search
      expect(find.byIcon(Icons.search), findsNWidgets(2));
    });

    testWidgets('displays FAB', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();

      await tester.pumpWidget(
        wrapWithRouterAndOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: const TaskListScreen(),
        ),
      );

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}
