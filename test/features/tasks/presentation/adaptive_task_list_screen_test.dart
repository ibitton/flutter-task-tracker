import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_tracker/core/routing/app_routes.dart';
import 'package:task_tracker/domain/tags/tag_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_filter.dart';
import 'package:task_tracker/domain/tasks/task_repository.dart';
import 'package:task_tracker/features/tags/state/tag_providers.dart';
import 'package:task_tracker/features/tasks/presentation/adaptive_task_list_screen.dart';
import 'package:task_tracker/features/tasks/presentation/task_detail_view.dart';
import 'package:task_tracker/features/tasks/state/task_filter_notifier.dart';
import 'package:task_tracker/features/tasks/state/task_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// ── Fakes ──────────────────────────────────────────────────────────────────

class FakeTaskRepository implements TaskRepository {
  final List<Task> _tasks = [];
  final _controller = StreamController<List<Task>>.broadcast();

  FakeTaskRepository({List<Task>? seed}) {
    if (seed != null) _tasks.addAll(seed);
    _emit();
  }

  @override
  // Emit current snapshot immediately on subscribe, then future changes
  Stream<List<Task>> watchAll() async* {
    yield List.unmodifiable(_tasks);
    yield* _controller.stream;
  }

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
      _tasks[idx] = t.copyWith(
        completedAt: t.completedAt != null ? null : now,
      );
      _emit();
    }
  }

  @override
  Future<void> dispose() => _controller.close();

  void _emit() => _controller.add(List.unmodifiable(_tasks));

  List<Task> get tasks => List.unmodifiable(_tasks);
}

class FakeTagRepository implements TagRepository {
  @override
  Future<void> add(String tag) async {}
  @override
  Future<void> addAll(Iterable<String> tags) async {}
  @override
  Future<void> delete(String tag) async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<Set<String>> getAll() async => {};
  @override
  Future<bool> hasTag(String tag) async => false;
  @override
  Future<List<String>> search(String query) async => [];
  @override
  Stream<Set<String>> watchAll() => const Stream.empty();
}

// ── Helper ─────────────────────────────────────────────────────────────────

Widget buildAdaptiveScreen({
  required FakeTaskRepository taskRepo,
  String? selectedTaskId,
  DateTime? clock,
  TaskFilter? initialFilter,
}) {
  final now = clock ?? DateTime(2026, 2, 24, 12, 0);

  final router = GoRouter(
    initialLocation: selectedTaskId != null
        ? AppRoutes.taskDetailPath(selectedTaskId)
        : AppRoutes.tasks,
    routes: [
      GoRoute(
        path: AppRoutes.tasks,
        builder: (_, __) => const AdaptiveTaskListScreen(),
      ),
      // taskNew MUST come before taskDetail (/tasks/:id) to avoid :id='new' match
      GoRoute(
        path: AppRoutes.taskNew,
        builder: (_, __) => const Scaffold(body: Text('New Task Screen')),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        builder: (_, state) =>
            AdaptiveTaskListScreen(selectedTaskId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.taskEdit,
        builder: (_, state) =>
            Scaffold(body: Text('Edit ${state.pathParameters['id']}')),
      ),
    ],
  );

  final overrides = [
    taskRepositoryProvider.overrideWithValue(taskRepo),
    tagRepositoryProvider.overrideWithValue(FakeTagRepository()),
    clockProvider.overrideWithValue(now),
  ];

  // Apply initial filter if specified
  if (initialFilter != null) {
    overrides.add(taskFilterProvider.overrideWithValue(initialFilter));
  }

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(routerConfig: router),
  );
}

// The default Flutter test viewport is 800×600 logical px.
// 800 >= 700 → wide layout by default.
// Narrow layout requires physicalSize < 700 with devicePixelRatio = 1.0.

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  final now = DateTime(2026, 2, 24, 12, 0);

  group('AdaptiveTaskListScreen – narrow layout (<700px)', () {
    testWidgets('shows task list with AppBar title "Tasks"', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository();

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();

      // Single-pane layout shows AppBar with "Tasks" title
      expect(find.text('Tasks'), findsOneWidget);
    });

    testWidgets('shows empty state message when no tasks', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository();

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();
      await tester.pump(); // second pump lets stream events settle

      // Default filter is active, so we see the active empty state
      expect(find.textContaining('No active tasks'), findsOneWidget);
    });

    testWidgets('shows task titles in the list', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Buy groceries', createdAt: now),
        Task(id: '2', title: 'Read book', createdAt: now),
      ]);

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();
      await tester.pump();

      expect(find.text('Buy groceries'), findsOneWidget);
      expect(find.text('Read book'), findsOneWidget);
    });

    testWidgets('does NOT show task detail pane (no TaskDetailView)', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Buy groceries', createdAt: now),
      ]);

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();
      await tester.pump();

      // TaskDetailView is only shown in wide/split layout
      expect(find.byType(TaskDetailView), findsNothing);
    });
  });

  group('AdaptiveTaskListScreen – wide layout (>=700px)', () {
    // Default Flutter test viewport is 800×600, which is >= 700 → wide layout

    testWidgets('shows "Select a task" hint in detail pane when nothing selected',
        (tester) async {
      final repo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Buy groceries', createdAt: now),
      ]);

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('Select a task to view details'), findsOneWidget);
    });

    testWidgets('shows task detail pane (TaskDetailView) when selectedTaskId set',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository(seed: [
        Task(id: '1', title: 'Buy groceries', createdAt: now),
      ]);

      await tester.pumpWidget(
        buildAdaptiveScreen(taskRepo: repo, selectedTaskId: '1', clock: now),
      );
      await tester.pump();
      await tester.pump();

      // TaskDetailView is the right-pane widget in split view
      expect(find.byType(TaskDetailView), findsOneWidget);
      // It shows the task title
      expect(find.text('Buy groceries'), findsAtLeastNWidgets(1));
      // And the edit + toggle buttons
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('shows "Create one to get started" prompt in detail pane when list is empty',
        (tester) async {
      final repo = FakeTaskRepository();

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();
      await tester.pump();

      expect(
        find.textContaining('Create one to get started'),
        findsOneWidget,
      );
    });

    testWidgets('does NOT show outer AppBar with "Tasks" title', (tester) async {
      final repo = FakeTaskRepository();

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();

      // In split view TaskListContent is rendered with showAppBar: false
      // so there is no "Tasks" AppBar title
      expect(find.text('Tasks'), findsNothing);
    });
  });

  group('AdaptiveTaskListScreen – routing', () {
    testWidgets('FAB navigates to new task screen', (tester) async {
      // Force narrow so FAB navigation uses context.push
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final repo = FakeTaskRepository();

      await tester.pumpWidget(buildAdaptiveScreen(taskRepo: repo, clock: now));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('New Task Screen'), findsOneWidget);
    });
  });
}
