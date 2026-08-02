import 'package:isar_community/isar.dart';

import '../models/highlight.dart';

class HighlightRepository {
  final Isar _isar;

  HighlightRepository(this._isar);

  Future<List<Highlight>> getAll() async {
    final items = await _isar.highlights
        .where()
        .sortByCreatedAtDesc()
        .findAll();
    for (final item in items) {
      await item.book.load();
    }
    return items;
  }

  Future<void> save(Highlight highlight) async {
    await _isar.writeTxn(() async {
      await _isar.highlights.put(highlight);
      await highlight.book.save();
    });
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.highlights.delete(id));
  }
}
