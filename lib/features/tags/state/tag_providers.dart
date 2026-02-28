import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/database_provider.dart';
import '../../../data/tags/drift_tag_repository.dart';
import '../../../domain/tags/tag_repository.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final db = ref.watch(databaseProvider);
  final repo = DriftTagRepository(db);
  ref.onDispose(repo.dispose);
  return repo;
});

final allTagsProvider = StreamProvider<Set<String>>((ref) {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.watchAll();
});

final tagSearchProvider = FutureProvider.family<List<String>, String>((ref, query) async {
  final repo = ref.watch(tagRepositoryProvider);
  return repo.search(query);
});
