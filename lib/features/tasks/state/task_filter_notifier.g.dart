// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_filter_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TaskFilterNotifier)
final taskFilterProvider = TaskFilterNotifierProvider._();

final class TaskFilterNotifierProvider
    extends $NotifierProvider<TaskFilterNotifier, TaskFilter> {
  TaskFilterNotifierProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'taskFilterProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$taskFilterNotifierHash();

  @$internal
  @override
  TaskFilterNotifier create() => TaskFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskFilter>(value),
    );
  }
}

String _$taskFilterNotifierHash() =>
    r'eba3e210c0f37b9840ba60e56509da22b3b56e2e';

abstract class _$TaskFilterNotifier extends $Notifier<TaskFilter> {
  TaskFilter build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<TaskFilter, TaskFilter>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<TaskFilter, TaskFilter>, TaskFilter, Object?, Object?>;
    element.handleCreate(ref, build);
  }
}
