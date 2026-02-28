import 'dart:async';
import '../../../domain/tags/tag_repository.dart';

class InMemoryTagRepository implements TagRepository {
  final Set<String> _tags = {};
  final _controller = StreamController<Set<String>>.broadcast();

  InMemoryTagRepository({Set<String>? seed}) {
    if (seed != null) {
      _tags.addAll(seed);
    }
    _emit();
  }

  @override
  Future<Set<String>> getAll() async => Set.unmodifiable(_tags);

  @override
  Stream<Set<String>> watchAll() => _controller.stream;

  @override
  Future<void> add(String tag) async {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;

    if (_tags.add(trimmed)) {
      _emit();
    }
  }

  @override
  Future<void> addAll(Iterable<String> tags) async {
    var changed = false;
    for (final tag in tags) {
      final trimmed = tag.trim();
      if (trimmed.isNotEmpty && _tags.add(trimmed)) {
        changed = true;
      }
    }
    if (changed) {
      _emit();
    }
  }

  @override
  Future<void> delete(String tag) async {
    if (_tags.remove(tag.trim())) {
      _emit();
    }
  }

  @override
  Future<bool> hasTag(String tag) async => _tags.contains(tag.trim());

  @override
  Future<List<String>> search(String query) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];

    return _tags
        .where((t) => t.toLowerCase().contains(trimmed))
        .toList()
      ..sort();
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(Set.unmodifiable(_tags));
    }
  }

  @override
  Future<void> dispose() async => _controller.close();
}
