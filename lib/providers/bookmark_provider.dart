import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database.dart';
import '../models/bookmark.dart';
import '../repositories/bookmark_repository.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(isar),
);

final allBookmarksProvider = FutureProvider.autoDispose<List<Bookmark>>((ref) {
  return ref.watch(bookmarkRepositoryProvider).getAll();
});
