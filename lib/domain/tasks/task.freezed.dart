// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Task {
  @Assert('id.isNotEmpty', 'ID must not be empty')
  String get id;
  @Assert('title.isNotEmpty', 'Title must not be empty')
  String get title;
  String? get description;
  DateTime get createdAt;
  DateTime? get activeFrom;
  DateTime? get dueAt;
  DateTime? get completedAt;
  List<String> get tags;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TaskCopyWith<Task> get copyWith =>
      _$TaskCopyWithImpl<Task>(this as Task, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Task &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.activeFrom, activeFrom) ||
                other.activeFrom == activeFrom) &&
            (identical(other.dueAt, dueAt) || other.dueAt == dueAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            const DeepCollectionEquality().equals(other.tags, tags));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      title,
      description,
      createdAt,
      activeFrom,
      dueAt,
      completedAt,
      const DeepCollectionEquality().hash(tags));

  @override
  String toString() {
    return 'Task(id: $id, title: $title, description: $description, createdAt: $createdAt, activeFrom: $activeFrom, dueAt: $dueAt, completedAt: $completedAt, tags: $tags)';
  }
}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res> {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) =
      _$TaskCopyWithImpl;
  @useResult
  $Res call(
      {@Assert('id.isNotEmpty', 'ID must not be empty') String id,
      @Assert('title.isNotEmpty', 'Title must not be empty') String title,
      String? description,
      DateTime createdAt,
      DateTime? activeFrom,
      DateTime? dueAt,
      DateTime? completedAt,
      List<String> tags});
}

/// @nodoc
class _$TaskCopyWithImpl<$Res> implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? createdAt = null,
    Object? activeFrom = freezed,
    Object? dueAt = freezed,
    Object? completedAt = freezed,
    Object? tags = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      activeFrom: freezed == activeFrom
          ? _self.activeFrom
          : activeFrom // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      dueAt: freezed == dueAt
          ? _self.dueAt
          : dueAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _self.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tags: null == tags
          ? _self.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Task value)? internal,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Task() when internal != null:
        return internal(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Task value) internal,
  }) {
    final _that = this;
    switch (_that) {
      case _Task():
        return internal(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Task value)? internal,
  }) {
    final _that = this;
    switch (_that) {
      case _Task() when internal != null:
        return internal(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(
            @Assert('id.isNotEmpty', 'ID must not be empty') String id,
            @Assert('title.isNotEmpty', 'Title must not be empty') String title,
            String? description,
            DateTime createdAt,
            DateTime? activeFrom,
            DateTime? dueAt,
            DateTime? completedAt,
            List<String> tags)?
        internal,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Task() when internal != null:
        return internal(
            _that.id,
            _that.title,
            _that.description,
            _that.createdAt,
            _that.activeFrom,
            _that.dueAt,
            _that.completedAt,
            _that.tags);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(
            @Assert('id.isNotEmpty', 'ID must not be empty') String id,
            @Assert('title.isNotEmpty', 'Title must not be empty') String title,
            String? description,
            DateTime createdAt,
            DateTime? activeFrom,
            DateTime? dueAt,
            DateTime? completedAt,
            List<String> tags)
        internal,
  }) {
    final _that = this;
    switch (_that) {
      case _Task():
        return internal(
            _that.id,
            _that.title,
            _that.description,
            _that.createdAt,
            _that.activeFrom,
            _that.dueAt,
            _that.completedAt,
            _that.tags);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(
            @Assert('id.isNotEmpty', 'ID must not be empty') String id,
            @Assert('title.isNotEmpty', 'Title must not be empty') String title,
            String? description,
            DateTime createdAt,
            DateTime? activeFrom,
            DateTime? dueAt,
            DateTime? completedAt,
            List<String> tags)?
        internal,
  }) {
    final _that = this;
    switch (_that) {
      case _Task() when internal != null:
        return internal(
            _that.id,
            _that.title,
            _that.description,
            _that.createdAt,
            _that.activeFrom,
            _that.dueAt,
            _that.completedAt,
            _that.tags);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _Task extends Task {
  const _Task(
      {@Assert('id.isNotEmpty', 'ID must not be empty') required this.id,
      @Assert('title.isNotEmpty', 'Title must not be empty')
      required this.title,
      this.description,
      required this.createdAt,
      this.activeFrom,
      this.dueAt,
      this.completedAt,
      final List<String> tags = const []})
      : _tags = tags,
        super._();

  @override
  @Assert('id.isNotEmpty', 'ID must not be empty')
  final String id;
  @override
  @Assert('title.isNotEmpty', 'Title must not be empty')
  final String title;
  @override
  final String? description;
  @override
  final DateTime createdAt;
  @override
  final DateTime? activeFrom;
  @override
  final DateTime? dueAt;
  @override
  final DateTime? completedAt;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TaskCopyWith<_Task> get copyWith =>
      __$TaskCopyWithImpl<_Task>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Task &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.activeFrom, activeFrom) ||
                other.activeFrom == activeFrom) &&
            (identical(other.dueAt, dueAt) || other.dueAt == dueAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            const DeepCollectionEquality().equals(other._tags, _tags));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      title,
      description,
      createdAt,
      activeFrom,
      dueAt,
      completedAt,
      const DeepCollectionEquality().hash(_tags));

  @override
  String toString() {
    return 'Task.internal(id: $id, title: $title, description: $description, createdAt: $createdAt, activeFrom: $activeFrom, dueAt: $dueAt, completedAt: $completedAt, tags: $tags)';
  }
}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) =
      __$TaskCopyWithImpl;
  @override
  @useResult
  $Res call(
      {@Assert('id.isNotEmpty', 'ID must not be empty') String id,
      @Assert('title.isNotEmpty', 'Title must not be empty') String title,
      String? description,
      DateTime createdAt,
      DateTime? activeFrom,
      DateTime? dueAt,
      DateTime? completedAt,
      List<String> tags});
}

/// @nodoc
class __$TaskCopyWithImpl<$Res> implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? createdAt = null,
    Object? activeFrom = freezed,
    Object? dueAt = freezed,
    Object? completedAt = freezed,
    Object? tags = null,
  }) {
    return _then(_Task(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      activeFrom: freezed == activeFrom
          ? _self.activeFrom
          : activeFrom // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      dueAt: freezed == dueAt
          ? _self.dueAt
          : dueAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      completedAt: freezed == completedAt
          ? _self.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tags: null == tags
          ? _self._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
