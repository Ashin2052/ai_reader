import 'package:isar_community/isar.dart';
import '../../models/reading_progress.dart';

class ReadingProgressRepository {
  final Isar _isar;

  ReadingProgressRepository(this._isar);

  Future<ReadingProgress?> getProgress(int bookId) async {
    final progressEntries = await _isar.readingProgress.where().findAll();
    for (final progress in progressEntries) {
      await progress.book.load();
      if (progress.book.value?.id == bookId) return progress;
    }
    return null;
  }

  Future<List<ReadingProgress>> getAllProgress() async {
    return await _isar.readingProgress.where().findAll();
  }

  Future<void> saveProgress(ReadingProgress progress) async {
    await _isar.writeTxn(() async {
      await _isar.readingProgress.put(progress);
    });
  }

  Future<void> deleteProgress(int bookId) async {
    final progress = await getProgress(bookId);
    if (progress != null) {
      await _isar.writeTxn(() async {
        await _isar.readingProgress.delete(progress.id);
      });
    }
  }
}
