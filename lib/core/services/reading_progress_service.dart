import '../../models/book.dart';
import '../../models/reading_progress.dart';
import '../../repositories/reading_progress_repository.dart';

class ReadingProgressService {
  final ReadingProgressRepository _repository;

  ReadingProgressService(this._repository);

  Future<ReadingProgress?> getProgressForBook(int bookId) async {
    return await _repository.getProgress(bookId);
  }

  Future<void> saveReadingProgress({
    required int bookId,
    required int currentPage,
    required double scrollPosition,
  }) async {
    final existing = await _repository.getProgress(bookId);
    final progress = existing ?? ReadingProgress();
    final book = Book()..id = bookId;
    progress.book.value = book;
    progress.currentPage = currentPage;
    progress.scrollPosition = scrollPosition;
    progress.lastUpdated = DateTime.now();
    await _repository.saveProgress(progress);
  }

  Future<void> clearProgress(int bookId) async {
    await _repository.deleteProgress(bookId);
  }

  Future<List<ReadingProgress>> getRecentProgress() async {
    final all = await _repository.getAllProgress();
    for (final p in all) {
      await p.book.load();
    }
    all.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    return all;
  }
}
