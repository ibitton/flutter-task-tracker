import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_tracker/domain/tags/tag_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_repository.dart';
import 'package:task_tracker/features/tags/state/tag_providers.dart';
import 'package:task_tracker/features/tasks/presentation/task_detail_view.dart';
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

Widget buildDetailView({
  required Task task,
  required FakeTaskRepository taskRepo,
  DateTime? clock,
}) {
  final now = clock ?? DateTime(2026, 2, 24, 12, 0);

  // GoRouter needed so context.push(editTask) doesn't crash
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => TaskDetailView(task: task),
      ),
      GoRoute(
        path: '/tasks/:id/edit',
        builder: (_, state) =>
            Scaffold(body: Text('Edit ${state.pathParameters['id']}')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      taskRepositoryProvider.overrideWithValue(taskRepo),
      tagRepositoryProvider.overrideWithValue(FakeTagRepository()),
      clockProvider.overrideWithValue(now),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// ── Tests ──────────────────────────────────────────────────────────────────

void main() {
  final now = DateTime(2026, 2, 24, 12, 0);

  group('TaskDetailView', () {
    testWidgets('displays task title', (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      expect(find.text('Buy milk'), findsOneWidget);
    });

    testWidgets('shows edit button', (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    });

    testWidgets('shows circle_outlined icon for incomplete task', (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // The toggle button uses circle_outlined for incomplete tasks
      expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
    });

    testWidgets('shows check_circle icon for completed task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Buy milk',
        createdAt: now,
        completedAt: now,
      );
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // Both the status badge and the toggle button show check_circle for completed tasks
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    });

    testWidgets('shows "Mark complete" tooltip for incomplete task', (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      final button = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Mark complete',
      );
      expect(button, findsOneWidget);
    });

    testWidgets('shows "Mark incomplete" tooltip for completed task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Buy milk',
        createdAt: now,
        completedAt: now,
      );
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      final button = find.byWidgetPredicate(
        (w) => w is IconButton && w.tooltip == 'Mark incomplete',
      );
      expect(button, findsOneWidget);
    });

    testWidgets('tapping complete button calls toggleComplete on repository',
        (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // Tap the icon button specifically in the detail view (not the tooltip text)
      await tester.tap(find.widgetWithIcon(IconButton, Icons.circle_outlined));
      await tester.pump();

      expect(repo.tasks.first.completedAt, isNotNull);
    });

    testWidgets('tapping complete button twice reverts to incomplete',
        (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      // Build with the task passed directly
      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // First press: mark complete
      await tester.tap(find.widgetWithIcon(IconButton, Icons.circle_outlined));
      await tester.pump();
      expect(repo.tasks.first.completedAt, isNotNull);

      // Rebuild with the updated task
      await tester.pumpWidget(
        buildDetailView(task: repo.tasks.first, taskRepo: repo, clock: now),
      );
      await tester.pump();

      // Second press: revert to active
      await tester.tap(find.widgetWithIcon(IconButton, Icons.check_circle));
      await tester.pump();
      expect(repo.tasks.first.completedAt, isNull);
    });

    testWidgets('displays description when present', (tester) async {
      final task = Task(
        id: '1',
        title: 'Buy milk',
        description: 'Get organic whole milk',
        createdAt: now,
      );
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      expect(find.text('Get organic whole milk'), findsOneWidget);
    });

    testWidgets('displays tags when present', (tester) async {
      final task = Task(
        id: '1',
        title: 'Buy milk',
        createdAt: now,
        tags: ['shopping', 'errands'],
      );
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      expect(find.text('shopping'), findsOneWidget);
      expect(find.text('errands'), findsOneWidget);
    });

    testWidgets('shows Active status badge for active task', (tester) async {
      final task = Task(id: '1', title: 'Buy milk', createdAt: now);
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // The status badge shows "Active" in a container with a blue play_circle icon
      expect(find.text('Active'), findsOneWidget);
      expect(find.byIcon(Icons.play_circle), findsOneWidget);
    });

    testWidgets('shows Completed status badge for completed task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Buy milk',
        createdAt: now,
        completedAt: now,
      );
      final repo = FakeTaskRepository(seed: [task]);

      await tester.pumpWidget(buildDetailView(task: task, taskRepo: repo, clock: now));

      // The status badge shows "Completed" in a container with a green check_circle
      // (but there's also a "Completed" date label, so we verify the badge icon exists)
      // Both the status badge and the toggle button show check_circle for completed tasks
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    });
  });
}
