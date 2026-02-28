import 'dart:async';

abstract class TagRepository {
  /// Stream of all tags
  Stream<Set<String>> watchAll();

  /// Get all tags as a Future
  Future<Set<String>> getAll();

  /// Add a new tag if it doesn't exist
  Future<void> add(String tag);

  /// Add multiple tags
  Future<void> addAll(Iterable<String> tags);

  /// Delete a tag
  Future<void> delete(String tag);

  /// Check if a tag exists
  Future<bool> hasTag(String tag);

  /// Search tags by partial match
  Future<List<String>> search(String query);

  /// Dispose any resources
  Future<void> dispose();
}
