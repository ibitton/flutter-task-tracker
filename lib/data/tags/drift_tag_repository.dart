import 'dart:async';
import 'package:drift/drift.dart';
import '../../domain/tags/tag_repository.dart';
import '../database/database.dart';

class DriftTagRepository implements TagRepository {
  final AppDatabase _db;

  DriftTagRepository(this._db);

  @override
  Future<Set<String>> getAll() async {
    final tags = await _db.select(_db.tags).get();
    return tags.map((t) => t.name).toSet();
  }

  @override
  Stream<Set<String>> watchAll() {
    return _db
        .select(_db.tags)
        .watch()
        .map((rows) => rows.map((r) => r.name).toSet());
  }

  @override
  Future<void> add(String tag) async {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;

    await _db.into(_db.tags).insert(
          TagsCompanion(name: Value(trimmed)),
          mode: InsertMode.insertOrIgnore,
        );
  }

  @override
  Future<void> addAll(Iterable<String> tags) async {
    await _db.batch((batch) {
      for (final tag in tags) {
        final trimmed = tag.trim();
        if (trimmed.isNotEmpty) {
          batch.insert(
            _db.tags,
            TagsCompanion(name: Value(trimmed)),
            mode: InsertMode.insertOrIgnore,
          );
        }
      }
    });
  }

  @override
  Future<void> delete(String tag) async {
    await (_db.delete(_db.tags)..where((t) => t.name.equals(tag.trim()))).go();
  }

  @override
  Future<bool> hasTag(String tag) async {
    final result = await (_db.select(_db.tags)
          ..where((t) => t.name.equals(tag.trim())))
        .getSingleOrNull();
    return result != null;
  }

  @override
  Future<List<String>> search(String query) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];

    final allTags = await _db.select(_db.tags).get();
    return allTags
        .where((tag) => tag.name.toLowerCase().contains(trimmed))
        .map((tag) => tag.name)
        .toList()
      ..sort();
  }

  @override
  Future<void> dispose() async {
    // Database is managed externally
  }
}
