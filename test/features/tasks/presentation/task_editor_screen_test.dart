import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_tracker/domain/tags/tag_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_repository.dart';
import 'package:task_tracker/features/tags/state/tag_providers.dart';
import 'package:task_tracker/features/tasks/presentation/task_editor_screen.dart';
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

// Helper to wrap widgets with necessary overrides
Widget wrapWithOverrides({
  required Widget child,
  TaskRepository? taskRepo,
  TagRepository? tagRepo,
  DateTime? clock,
}) {
  final overrides = [
    if (taskRepo != null) taskRepositoryProvider.overrideWithValue(taskRepo),
    if (tagRepo != null) tagRepositoryProvider.overrideWithValue(tagRepo),
    if (clock != null) clockProvider.overrideWithValue(clock),
  ];

  return ProviderScope(
    overrides: overrides,
    child: child,
  );
}

void main() {
  group('TaskEditorScreen', () {
    testWidgets('create mode shows "New Task" title', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.create()),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      expect(find.text('New Task'), findsOneWidget);
      expect(find.text('Create Task'), findsOneWidget);
    });

    testWidgets('edit mode shows "Edit Task" title', (tester) async {
      final now = DateTime(2026, 2, 20, 12, 0);
      final taskRepo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Existing Task', createdAt: now),
      ]);
      final tagRepo = FakeTagRepository();

      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.edit(taskId: '1')),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          clock: now,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Edit Task'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('requires title field', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.create()),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      // Try to save without entering a title
      await tester.tap(find.text('Create Task'));
      await tester.pump();

      expect(find.text('Title is required'), findsOneWidget);
    });

    testWidgets('shows form fields', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.create()),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      // Verify all form sections exist
      expect(find.text('Title *'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Dates'), findsOneWidget);
      expect(find.text('Tags'), findsOneWidget);
      expect(find.text('Active from'), findsOneWidget);
      expect(find.text('Due at'), findsOneWidget);
      expect(find.byIcon(Icons.label_outline), findsOneWidget);
    });

    testWidgets('shows cancel button', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.create()),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('save button is in app bar', (tester) async {
      final taskRepo = FakeTaskRepository();
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.create()),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('edit mode shows delete button', (tester) async {
      final now = DateTime(2026, 2, 24, 12, 0);
      final taskRepo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Existing Task', createdAt: now),
      ]);
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.edit(taskId: '1')),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          clock: now,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('tapping delete shows confirmation dialog', (tester) async {
      final now = DateTime(2026, 2, 24, 12, 0);
      final taskRepo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Existing Task', createdAt: now),
      ]);
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.edit(taskId: '1')),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          clock: now,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Delete task?'), findsOneWidget);
      expect(find.text('This action cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsAtLeastNWidgets(1));
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('cancelling delete dialog does not remove task', (tester) async {
      final now = DateTime(2026, 2, 24, 12, 0);
      final taskRepo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Existing Task', createdAt: now),
      ]);
      final tagRepo = FakeTagRepository();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, __) => const TaskEditorScreen.edit(taskId: '1')),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          clock: now,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Tap Cancel inside the dialog specifically
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.text('Cancel')),
      );
      await tester.pumpAndSettle();

      // Task should still exist
      expect(taskRepo.tasks, hasLength(1));
    });

    testWidgets('confirming delete removes task from repository', (tester) async {
      final now = DateTime(2026, 2, 24, 12, 0);
      final taskRepo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Existing Task', createdAt: now),
      ]);
      final tagRepo = FakeTagRepository();
      // Nest the editor under a parent route so context.pop() has somewhere to go
      final router = GoRouter(
        initialLocation: '/tasks/1/edit',
        routes: [
          GoRoute(
            path: '/tasks',
            builder: (_, __) => const Scaffold(body: Text('Task List')),
            routes: [
              GoRoute(
                path: ':id/edit',
                builder: (_, state) =>
                    TaskEditorScreen.edit(taskId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        wrapWithOverrides(
          taskRepo: taskRepo,
          tagRepo: tagRepo,
          clock: now,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      // Open dialog
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Confirm deletion
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Task should be gone
      expect(taskRepo.tasks, isEmpty);
    });
  });
}
