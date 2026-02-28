import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../domain/tasks/task_filter.dart';
part 'task_filter_notifier.g.dart';

@riverpod
class TaskFilterNotifier extends _$TaskFilterNotifier {
  @override
  TaskFilter build() => const TaskFilter(lifecycle: LifecycleFilter.active);

  void setLifecycle(LifecycleFilter? value) {
    state = state.copyWith(lifecycle: value);
  }

  void setDueBucket(DueBucket? value) {
    state = state.copyWith(dueBucket: value);
  }

  void setSearchQuery(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void addTag(String tag) {
    if (state.tags.contains(tag)) return;
    state = state.copyWith(tags: [...state.tags, tag]);
  }

  void removeTag(String tag) {
    state = state.copyWith(tags: state.tags.where((t) => t != tag).toList());
  }

  void clearTags() {
    state = state.copyWith(tags: []);
  }

  void clearAll() {
    state = const TaskFilter(lifecycle: LifecycleFilter.active);
  }
}
