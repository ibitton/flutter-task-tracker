import 'task.dart';
import 'task_filter.dart';
import 'task_lifecycle.dart';

typedef TaskPredicate = bool Function(Task task);

List<Task> applyFilter(List<Task> tasks, TaskFilter filter, DateTime now) {
  final predicates = buildPredicates(filter, now);
  if (predicates.isEmpty) return tasks;
  return tasks.where((t) => predicates.every((p) => p(t))).toList();
}

List<TaskPredicate> buildPredicates(TaskFilter filter, DateTime now) {
  final predicates = <TaskPredicate>[];

  final lifecycle = filter.lifecycle;
  if (lifecycle != null) {
    predicates.add(_lifecyclePredicate(lifecycle, now));
  }

  final dueBucket = filter.dueBucket;
  if (dueBucket != null) {
    predicates.add(_dueBucketPredicate(dueBucket, now)); // strict
  }

  final query = filter.searchQuery?.trim();
  if (query != null && query.isNotEmpty) {
    predicates.add(_searchPredicate(query));
  }

  // Multi-tag filtering: task must match ALL selected tags (AND logic)
  final tags = filter.tags;
  if (tags.isNotEmpty) {
    predicates.add(_tagsPredicate(tags));
  }

  return predicates;
}

TaskPredicate _lifecyclePredicate(LifecycleFilter lifecycle, DateTime now) {
  return (task) => switch (lifecycle) {
        LifecycleFilter.active => isActive(task, now),
        LifecycleFilter.scheduled => isScheduled(task, now),
        LifecycleFilter.completed => isCompleted(task),
      };
}

TaskPredicate _dueBucketPredicate(DueBucket bucket, DateTime now) {
  final startOfToday = DateTime(now.year, now.month, now.day);
  final startOfTomorrow = startOfToday.add(const Duration(days: 1));

  return (task) {
    final due = task.dueAt;
    if (due == null) return false;

    // For overdue/today: only active tasks
    // For upcoming: allow active OR scheduled tasks with future due dates
    final canShow = switch (bucket) {
      DueBucket.overdue || DueBucket.today => isActive(task, now),
      DueBucket.upcoming => isActive(task, now) || isScheduled(task, now),
    };

    if (!canShow) return false;

    return switch (bucket) {
      DueBucket.overdue => due.isBefore(now),
      DueBucket.today => due.isBefore(startOfTomorrow),
      DueBucket.upcoming => !due.isBefore(startOfTomorrow),
    };
  };
}

TaskPredicate _searchPredicate(String query) {
  final q = query.toLowerCase();
  return (task) =>
      task.title.toLowerCase().contains(q) ||
      (task.description ?? '').toLowerCase().contains(q);
}

/// Multi-tag predicate: task must contain ALL selected tags (AND logic)
TaskPredicate _tagsPredicate(List<String> tags) =>
    (task) => tags.every((tag) => task.tags.contains(tag));
