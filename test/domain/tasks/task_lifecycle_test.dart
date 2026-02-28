import 'package:flutter_test/flutter_test.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/domain/tasks/task_lifecycle.dart';

void main() {
  final now = DateTime(2026, 2, 16, 12, 0);

  Task task({
    required String id,
    required String title,
    DateTime? activeFrom,
    DateTime? completedAt,
  }) {
    return Task(
      id: id,
      title: title,
      createdAt: now.subtract(const Duration(days: 1)),
      activeFrom: activeFrom,
      completedAt: completedAt,
    );
  }

  group('lifecycleOf', () {
    test('returns completed when completedAt is set', () {
      final t = task(id: '1', title: 'A', completedAt: now);
      expect(lifecycleOf(t, now), TaskLifecycle.completed);
    });

    test('returns scheduled when activeFrom is in the future', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.add(const Duration(hours: 1)),
      );
      expect(lifecycleOf(t, now), TaskLifecycle.scheduled);
    });

    test('returns active when activeFrom is null and not completed', () {
      final t = task(id: '1', title: 'A', activeFrom: null);
      expect(lifecycleOf(t, now), TaskLifecycle.active);
    });

    test('returns active when activeFrom is in the past', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.subtract(const Duration(hours: 1)),
      );
      expect(lifecycleOf(t, now), TaskLifecycle.active);
    });

    test('returns active when activeFrom is exactly at now', () {
      final t = task(id: '1', title: 'A', activeFrom: now);
      expect(lifecycleOf(t, now), TaskLifecycle.active);
    });

    test('scheduled beats active - completed takes precedence', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.add(const Duration(hours: 1)),
        completedAt: now,
      );
      expect(lifecycleOf(t, now), TaskLifecycle.completed);
    });
  });

  group('isActive', () {
    test('returns true for active tasks', () {
      final t = task(id: '1', title: 'A');
      expect(isActive(t, now), isTrue);
    });

    test('returns false for scheduled tasks', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.add(const Duration(hours: 1)),
      );
      expect(isActive(t, now), isFalse);
    });

    test('returns false for completed tasks', () {
      final t = task(id: '1', title: 'A', completedAt: now);
      expect(isActive(t, now), isFalse);
    });
  });

  group('isScheduled', () {
    test('returns true for scheduled tasks', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.add(const Duration(hours: 1)),
      );
      expect(isScheduled(t, now), isTrue);
    });

    test('returns false for active tasks', () {
      final t = task(id: '1', title: 'A');
      expect(isScheduled(t, now), isFalse);
    });

    test('returns false for completed tasks even if scheduled', () {
      final t = task(
        id: '1',
        title: 'A',
        activeFrom: now.add(const Duration(hours: 1)),
        completedAt: now,
      );
      expect(isScheduled(t, now), isFalse);
    });
  });

  group('isCompleted', () {
    test('returns true when completedAt is set', () {
      final t = task(id: '1', title: 'A', completedAt: now);
      expect(isCompleted(t), isTrue);
    });

    test('returns false when completedAt is null', () {
      final t = task(id: '1', title: 'A');
      expect(isCompleted(t), isFalse);
    });
  });
}
