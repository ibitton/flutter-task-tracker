import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../domain/tasks/task_filter.dart';
part 'task_filter_notifier.g.dart';

@riverpod
class TaskFilterNotifier extends _$TaskFilterNotifier {
  Timer? _debounceTimer;
  static const _debounceDuration = Duration(milliseconds: 300);

  @override
  TaskFilter build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
    });
    return const TaskFilter(lifecycle: LifecycleFilter.active);
  }

  void setLifecycle(LifecycleFilter? value) {
    state = state.copyWith(lifecycle: value);
  }

  void setDueBucket(DueBucket? value) {
    state = state.copyWith(dueBucket: value);
  }

  void setSearchQuery(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      state = state.copyWith(searchQuery: value);
    });
  }

  /// Immediately set search query without debounce (for clear button)
  void clearSearchQuery() {
    _debounceTimer?.cancel();
    state = state.copyWith(searchQuery: '');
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
    _debounceTimer?.cancel();
    state = const TaskFilter(lifecycle: LifecycleFilter.active);
  }
}
