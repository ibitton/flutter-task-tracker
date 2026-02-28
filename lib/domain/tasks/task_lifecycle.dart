import 'task.dart';

enum TaskLifecycle { active, scheduled, completed }

TaskLifecycle lifecycleOf(Task task, DateTime now) {
  if (task.completedAt != null) return TaskLifecycle.completed;

  final activeFrom = task.activeFrom;
  if (activeFrom != null && activeFrom.isAfter(now)) {
    return TaskLifecycle.scheduled;
  }

  return TaskLifecycle.active;
}

bool isActive(Task task, DateTime now) =>
    lifecycleOf(task, now) == TaskLifecycle.active;

bool isScheduled(Task task, DateTime now) =>
    lifecycleOf(task, now) == TaskLifecycle.scheduled;

bool isCompleted(Task task) => task.completedAt != null;
