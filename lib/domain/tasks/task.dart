import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

@freezed
abstract class Task with _$Task {
  const Task._();

  const factory Task({
    @Assert('id.isNotEmpty', 'ID must not be empty') required String id,
    @Assert('title.isNotEmpty', 'Title must not be empty')
    required String title,
    String? description,
    required DateTime createdAt,
    DateTime? activeFrom,
    DateTime? dueAt,
    DateTime? completedAt,
    @Default([]) List<String> tags,
  }) = _Task;

  bool get isCompleted => completedAt != null;

  bool get isScheduled =>
      !isCompleted && activeFrom != null && activeFrom!.isAfter(DateTime.now());

  bool get isActive =>
      !isCompleted &&
      (activeFrom == null || !activeFrom!.isAfter(DateTime.now()));
}
