import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_filter.freezed.dart';

enum DueBucket { overdue, today, upcoming }

enum LifecycleFilter { active, scheduled, completed }

@freezed
abstract class TaskFilter with _$TaskFilter {
  const factory TaskFilter({
    LifecycleFilter? lifecycle,
    DueBucket? dueBucket,
    String? searchQuery,
    @Default([]) List<String> tags,
  }) = _TaskFilter;
}
