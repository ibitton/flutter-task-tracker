import 'package:flutter_test/flutter_test.dart';

import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_filter.dart';
import 'package:task_tracker/domain/tasks/task_predicates.dart';

void main() {
  final now = DateTime(2026, 2, 16, 12, 0);
  final startOfToday = DateTime(now.year, now.month, now.day);
  final startOfTomorrow = startOfToday.add(const Duration(days: 1));

  Task task({
    required String id,
    required String title,
    String? description,
    DateTime? activeFrom,
    DateTime? dueAt,
    DateTime? completedAt,
    List<String> tags = const [],
  }) {
    return Task(
      id: id,
      title: title,
      description: description,
      createdAt: now.subtract(const Duration(days: 1)),
      activeFrom: activeFrom,
      dueAt: dueAt,
      completedAt: completedAt,
      tags: tags,
    );
  }

  group('Task filtering - lifecycle', () {
    test(
        'lifecycle=active returns tasks that are not completed and activeFrom <= now (or null)',
        () {
      final tasks = [
        task(id: '1', title: 'A', activeFrom: null),
        task(
            id: '2',
            title: 'B',
            activeFrom: now.subtract(const Duration(minutes: 1))),
        task(
            id: '3',
            title: 'C',
            activeFrom: now.add(const Duration(minutes: 1))), // scheduled
        task(id: '4', title: 'D', completedAt: now), // completed
      ];

      final filter = TaskFilter(lifecycle: LifecycleFilter.active);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['1', '2']);
    });

    test(
        'lifecycle=scheduled returns tasks with activeFrom > now and not completed',
        () {
      final tasks = [
        task(
            id: '1', title: 'A', activeFrom: now.add(const Duration(hours: 1))),
        task(
            id: '2',
            title: 'B',
            activeFrom: now.subtract(const Duration(hours: 1))), // active
        task(id: '3', title: 'C', completedAt: now), // completed
      ];

      final filter = TaskFilter(lifecycle: LifecycleFilter.scheduled);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['1']);
    });

    test('lifecycle=completed returns tasks where completedAt != null', () {
      final tasks = [
        task(id: '1', title: 'A', completedAt: now),
        task(id: '2', title: 'B', completedAt: null),
      ];

      final filter = TaskFilter(lifecycle: LifecycleFilter.completed);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['1']);
    });
  });

  group('Task filtering - due buckets (strict, active only)', () {
    test('overdue returns active tasks with dueAt < now', () {
      final tasks = [
        task(
            id: '1',
            title: 'overdue',
            dueAt: now.subtract(const Duration(minutes: 1))),
        task(
            id: '2',
            title: 'future today',
            dueAt: now.add(const Duration(hours: 1))),
        task(id: '3', title: 'no due', dueAt: null),
        task(
            id: '4',
            title: 'completed overdue',
            completedAt: now,
            dueAt: now.subtract(const Duration(days: 1))),
      ];

      final filter = TaskFilter(dueBucket: DueBucket.overdue);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['1']);
    });

    test('today includes overdue: dueAt < startOfTomorrow', () {
      final tasks = [
        task(
            id: '1',
            title: 'overdue',
            dueAt: now.subtract(const Duration(hours: 2))),
        task(
            id: '2',
            title: 'later today',
            dueAt: now.add(const Duration(hours: 2))),
        task(id: '3', title: 'tomorrow', dueAt: startOfTomorrow),
        task(
            id: '4',
            title: 'future',
            dueAt: startOfTomorrow.add(const Duration(hours: 1))),
        task(id: '5', title: 'no due', dueAt: null),
        task(
            id: '6',
            title: 'scheduled today',
            activeFrom: now.add(const Duration(hours: 1)),
            dueAt: now.add(const Duration(hours: 2))),
      ];

      final filter = TaskFilter(dueBucket: DueBucket.today);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['1', '2']);
    });

    test('upcoming returns active OR scheduled tasks with dueAt >= startOfTomorrow', () {
      final tasks = [
        task(
            id: '1',
            title: 'later today',
            dueAt: now.add(const Duration(hours: 2))),
        task(id: '2', title: 'tomorrow start', dueAt: startOfTomorrow),
        task(
            id: '3',
            title: 'tomorrow later',
            dueAt: startOfTomorrow.add(const Duration(hours: 3))),
        task(
            id: '4',
            title: 'scheduled tomorrow',
            activeFrom: now.add(const Duration(days: 1)),
            dueAt: startOfTomorrow.add(const Duration(days: 1))),
      ];

      final filter = TaskFilter(dueBucket: DueBucket.upcoming);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['2', '3', '4']);
    });
  });

  group('Task filtering - search and tag', () {
    test('search matches title or description (case-insensitive)', () {
      final tasks = [
        task(id: '1', title: 'Buy Milk', description: 'From Woolies'),
        task(id: '2', title: 'Call Dave', description: 'Airport pickup'),
        task(id: '3', title: 'Clean', description: null),
      ];

      final filter = TaskFilter(searchQuery: 'dave');
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['2']);
    });

    test('tag filter matches tasks containing tag', () {
      final tasks = [
        task(id: '1', title: 'A', tags: ['work']),
        task(id: '2', title: 'B', tags: ['home', 'urgent']),
        task(id: '3', title: 'C', tags: []),
      ];

      final filter = TaskFilter(tags: ['urgent']);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['2']);
    });

    test('multiple tags filter matches tasks with all tags (AND)', () {
      final tasks = [
        task(id: '1', title: 'A', tags: ['work']),
        task(id: '2', title: 'B', tags: ['work', 'urgent']),
        task(id: '3', title: 'C', tags: ['urgent']),
        task(id: '4', title: 'D', tags: ['work', 'urgent', 'today']),
      ];

      final filter = TaskFilter(tags: ['work', 'urgent']);
      final result = applyFilter(tasks, filter, now);

      // Only tasks with BOTH 'work' AND 'urgent'
      expect(result.map((t) => t.id), ['2', '4']);
    });

    test('multiple filters compose (AND)', () {
      final tasks = [
        task(id: '1', title: 'Buy Milk', tags: ['home']),
        task(id: '2', title: 'Buy Bread', tags: ['home', 'urgent']),
        task(id: '3', title: 'Email report', tags: ['work', 'urgent']),
      ];

      final filter = TaskFilter(searchQuery: 'buy', tags: ['urgent']);
      final result = applyFilter(tasks, filter, now);

      expect(result.map((t) => t.id), ['2']);
    });
  });
}
