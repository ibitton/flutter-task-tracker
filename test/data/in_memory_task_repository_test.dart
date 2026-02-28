import 'package:flutter_test/flutter_test.dart';

import 'package:task_tracker/data/tasks/in_memory_task_repository.dart';
import 'package:task_tracker/domain/tasks/task.dart';

void main() {
  Task task({
    required String id,
    required String title,
    DateTime? createdAt,
    DateTime? dueAt,
    DateTime? activeFrom,
    DateTime? completedAt,
    List<String> tags = const [],
    String? description,
  }) {
    final now = DateTime(2026, 2, 16, 12, 0);
    return Task(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt ?? now,
      dueAt: dueAt,
      activeFrom: activeFrom,
      completedAt: completedAt,
      tags: tags,
    );
  }

  group('InMemoryTaskRepository', () {
    test('watchAll emits initial snapshot immediately on listen', () async {
      final repo = InMemoryTaskRepository(seed: [
        task(id: '1', title: 'A'),
        task(id: '2', title: 'B'),
      ]);

      final first = await repo.watchAll().first;

      expect(first.map((t) => t.id).toList(), ['1', '2']);

      await repo.dispose();
    });

    test('watchAll emits again after add()', () async {
      final repo = InMemoryTaskRepository(seed: [task(id: '1', title: 'A')]);

      final emitted = <List<Task>>[];
      final sub = repo.watchAll().listen(emitted.add);

      repo.add(task(id: '2', title: 'B'));

      // Wait for stream microtasks
      await Future<void>.delayed(Duration.zero);

      expect(emitted.length, greaterThanOrEqualTo(2));
      expect(emitted.last.map((t) => t.id).toList(), ['1', '2']);

      await sub.cancel();
      await repo.dispose();
    });

    test('toggleComplete flips completedAt and emits update', () async {
      final now = DateTime(2026, 2, 16, 12, 0);
      final repo = InMemoryTaskRepository(seed: [task(id: '1', title: 'A')]);

      final emitted = <List<Task>>[];
      final sub = repo.watchAll().listen(emitted.add);

      repo.toggleComplete('1', now);
      await Future<void>.delayed(Duration.zero);

      expect(emitted.last.single.completedAt, now);

      repo.toggleComplete('1', now);
      await Future<void>.delayed(Duration.zero);

      expect(emitted.last.single.completedAt, isNull);

      await sub.cancel();
      await repo.dispose();
    });
  });
}
