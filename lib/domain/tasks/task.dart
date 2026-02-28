import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

@freezed
abstract class Task with _$Task {
  const Task._();

  const factory Task.internal({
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

  factory Task({
    required String id,
    required String title,
    String? description,
    required DateTime createdAt,
    DateTime? activeFrom,
    DateTime? dueAt,
    DateTime? completedAt,
    List<String> tags = const [],
  }) {
    assert(
      activeFrom == null || dueAt == null || !activeFrom.isAfter(dueAt),
      'activeFrom must be on or before dueAt',
    );

    return Task.internal(
      id: id,
      title: title,
      description: description,
      createdAt: createdAt,
      activeFrom: activeFrom,
      dueAt: dueAt,
      completedAt: completedAt,
      tags: tags,
    );
  }
}
