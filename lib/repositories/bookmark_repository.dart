import 'package:isar_community/isar.dart';

import '../models/bookmark.dart';

class BookmarkRepository {
  final Isar _isar;

  BookmarkRepository(this._isar);

  Future<List<Bookmark>> getAll() async {
    final items = await _isar.bookmarks.where().sortByCreatedAtDesc().findAll();
    for (final item in items) {
      await item.book.load();
    }
    return items;
  }

  Future<void> save(Bookmark bookmark) async {
    await _isar.writeTxn(() async {
      await _isar.bookmarks.put(bookmark);
      await bookmark.book.save();
    });
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.bookmarks.delete(id));
  }
}
