import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_tracker/features/tasks/state/task_providers.dart';
import 'package:task_tracker/features/tasks/state/task_filter_notifier.dart';
import 'package:task_tracker/data/tasks/in_memory_task_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_filter.dart';

void main() {
  group('Task providers', () {
    test('allTasksProvider emits seeded tasks immediately', () async {
      final now = DateTime.now();
      final activeTask = Task(
        id: '1',
        title: 'Active task',
        createdAt: now,
        completedAt: null,
      );
      final completedTask = Task(
        id: '2',
        title: 'Completed task',
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now,
      );
      final repo = InMemoryTaskRepository(seed: [activeTask, completedTask]);
      final container = ProviderContainer(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(repo.dispose);

      final completer = Completer<List<Task>>();
      final sub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (previous, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (!completer.isCompleted) {
              completer.complete(value);
            }
          }
        },
        fireImmediately: true,
      );
      addTearDown(sub.close);

      final tasks = await completer.future.timeout(const Duration(seconds: 5));
      final ids = tasks.map((t) => t.id).toList();
      expect(ids, containsAll(['1', '2']));
    });

    test('filteredTasksProvider respects lifecycle filter changes', () async {
      final now = DateTime.now();
      final activeTask = Task(
        id: '1',
        title: 'Active task',
        createdAt: now,
        completedAt: null,
      );
      final completedTask = Task(
        id: '2',
        title: 'Completed task',
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now,
      );
      final repo = InMemoryTaskRepository(seed: [activeTask, completedTask]);
      final container = ProviderContainer(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(now),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(repo.dispose);

      // Wait for initial data
      final readyCompleter = Completer<void>();
      final readySub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (_, next) {
          if (next is AsyncData && !readyCompleter.isCompleted) {
            readyCompleter.complete();
          }
        },
        fireImmediately: true,
      );
      addTearDown(readySub.close);
      await readyCompleter.future.timeout(const Duration(seconds: 5));

      // Verify initial filter (active) only shows task 1
      final initialFiltered = container.read(filteredTasksProvider);
      expect(initialFiltered, isA<AsyncData<List<Task>>>());
      final initialIds = initialFiltered.requireValue.map((t) => t.id).toList();
      expect(initialIds, contains('1'));
      expect(initialIds, isNot(contains('2')));

      // Change filter to completed and wait for update
      final filterUpdateCompleter = Completer<void>();
      final filterSub = container.listen<AsyncValue<List<Task>>>(
        filteredTasksProvider,
        (prev, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (value.any((t) => t.id == '2') && !filterUpdateCompleter.isCompleted) {
              filterUpdateCompleter.complete();
            }
          }
        },
        fireImmediately: false,
      );
      addTearDown(filterSub.close);

      container
          .read(taskFilterProvider.notifier)
          .setLifecycle(LifecycleFilter.completed);

      await filterUpdateCompleter.future.timeout(const Duration(seconds: 5));

      // Verify filtered results now show only completed task
      final filteredAfter = container.read(filteredTasksProvider);
      final afterIds = filteredAfter.requireValue.map((t) => t.id).toList();
      expect(afterIds, contains('2'));
      expect(afterIds, isNot(contains('1')));
    });

    test('allTasksProvider updates when repository changes', () async {
      final now = DateTime.now();
      final activeTask = Task(
        id: '1',
        title: 'Active task',
        createdAt: now,
        completedAt: null,
      );
      final completedTask = Task(
        id: '2',
        title: 'Completed task',
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now,
      );
      final repo = InMemoryTaskRepository(seed: [activeTask, completedTask]);
      final container = ProviderContainer(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(now),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(repo.dispose);

      // Wait for initial data
      final initialCompleter = Completer<List<Task>>();
      final initialSub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (_, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (!initialCompleter.isCompleted) {
              initialCompleter.complete(value);
            }
          }
        },
        fireImmediately: true,
      );
      addTearDown(initialSub.close);

      final initial = await initialCompleter.future.timeout(const Duration(seconds: 5));
      expect(initial.map((t) => t.id), containsAll(['1', '2']));

      // Listen for update after adding a new task
      final updateCompleter = Completer<void>();
      final updateSub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (prev, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (value.any((t) => t.id == '3') && !updateCompleter.isCompleted) {
              updateCompleter.complete();
            }
          }
        },
        fireImmediately: false,
      );
      addTearDown(updateSub.close);

      repo.add(Task(id: '3', title: 'New', createdAt: now));

      await updateCompleter.future.timeout(const Duration(seconds: 5));

      final updated = container.read(allTasksProvider);
      expect(updated.requireValue.map((t) => t.id), contains('3'));
    });

    test('filteredTasksProvider reacts when task completion changes', () async {
      final now = DateTime.now();
      final activeTask = Task(
        id: '1',
        title: 'Active task',
        createdAt: now,
        completedAt: null,
      );
      final completedTask = Task(
        id: '2',
        title: 'Completed task',
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now,
      );
      final repo = InMemoryTaskRepository(seed: [activeTask, completedTask]);
      final container = ProviderContainer(
        overrides: [
          taskRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(now),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(repo.dispose);

      // Wait for initial data
      final readyCompleter = Completer<void>();
      final readySub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (_, next) {
          if (next is AsyncData && !readyCompleter.isCompleted) {
            readyCompleter.complete();
          }
        },
        fireImmediately: true,
      );
      addTearDown(readySub.close);
      await readyCompleter.future.timeout(const Duration(seconds: 5));

      // Set filter to active and wait for filtered results
      container.read(taskFilterProvider.notifier).setLifecycle(LifecycleFilter.active);

      final activeFilterCompleter = Completer<void>();
      final activeSub = container.listen<AsyncValue<List<Task>>>(
        filteredTasksProvider,
        (_, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (value.any((t) => t.id == '1') && !value.any((t) => t.id == '2') && !activeFilterCompleter.isCompleted) {
              activeFilterCompleter.complete();
            }
          }
        },
        fireImmediately: true,
      );
      addTearDown(activeSub.close);
      await activeFilterCompleter.future.timeout(const Duration(seconds: 5));

      // Complete task 1 and wait for it to disappear from active filter
      final taskCompletedCompleter = Completer<void>();
      final completedSub = container.listen<AsyncValue<List<Task>>>(
        filteredTasksProvider,
        (_, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (!value.any((t) => t.id == '1') && !taskCompletedCompleter.isCompleted) {
              taskCompletedCompleter.complete();
            }
          }
        },
        fireImmediately: true,
      );
      addTearDown(completedSub.close);

      repo.toggleComplete('1', now);

      await taskCompletedCompleter.future.timeout(const Duration(seconds: 5));

      // Switch filter to completed and wait for both tasks to appear
      final bothVisibleCompleter = Completer<void>();
      final bothSub = container.listen<AsyncValue<List<Task>>>(
        filteredTasksProvider,
        (_, next) {
          if (next case AsyncData<List<Task>>(:final value)) {
            if (value.any((t) => t.id == '1') && value.any((t) => t.id == '2') && !bothVisibleCompleter.isCompleted) {
              bothVisibleCompleter.complete();
            }
          }
        },
        fireImmediately: true,
      );
      addTearDown(bothSub.close);

      container.read(taskFilterProvider.notifier).setLifecycle(LifecycleFilter.completed);

      await bothVisibleCompleter.future.timeout(const Duration(seconds: 5));
    });

    test('filteredTasksProvider is loading while allTasksProvider is loading',
        () async {
      final controller = StreamController<List<Task>>.broadcast();
      addTearDown(controller.close);

      final container = ProviderContainer(
        overrides: [
          allTasksProvider.overrideWith((ref) {
            ref.onDispose(controller.close);
            return controller.stream;
          }),
        ],
      );
      addTearDown(container.dispose);

      final filtered = container.read(filteredTasksProvider);
      expect(filtered, isA<AsyncLoading<List<Task>>>());
    });

    test('filteredTasksProvider propagates error from allTasksProvider',
        () async {
      final boom = Exception('test error: boom');
      final errorController = StreamController<List<Task>>.broadcast();
      addTearDown(errorController.close);

      final container = ProviderContainer(
        overrides: [
          allTasksProvider.overrideWith((ref) {
            ref.onDispose(errorController.close);
            return errorController.stream;
          }),
        ],
      );
      addTearDown(container.dispose);

      // Start both providers by listening
      final allErr = Completer<Object>();
      final filteredErr = Completer<Object>();

      final allSub = container.listen<AsyncValue<List<Task>>>(
        allTasksProvider,
        (_, next) {
          if (next.hasError && !allErr.isCompleted) {
            allErr.complete(next.error!);
          }
        },
        fireImmediately: true,
      );
      addTearDown(allSub.close);

      final filteredSub = container.listen<AsyncValue<List<Task>>>(
        filteredTasksProvider,
        (_, next) {
          if (next.hasError && !filteredErr.isCompleted) {
            filteredErr.complete(next.error!);
          }
        },
        fireImmediately: true,
      );
      addTearDown(filteredSub.close);

      // Verify both start in loading state
      expect(container.read(allTasksProvider).isLoading, isTrue);
      expect(container.read(allTasksProvider).hasError, isFalse);
      expect(container.read(filteredTasksProvider).isLoading, isTrue);
      expect(container.read(filteredTasksProvider).hasError, isFalse);

      // Emit the error
      errorController.addError(boom);

      final allCaptured = await allErr.future.timeout(const Duration(seconds: 5));
      final filteredCaptured = await filteredErr.future.timeout(const Duration(seconds: 5));

      expect(allCaptured.toString(), contains('test error: boom'));
      expect(filteredCaptured.toString(), contains('test error: boom'));

      // Final state checks
      expect(container.read(allTasksProvider).hasError, isTrue);
      expect(container.read(filteredTasksProvider).hasError, isTrue);
    });
  });
}
