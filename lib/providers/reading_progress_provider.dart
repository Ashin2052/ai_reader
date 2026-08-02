import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database.dart';
import '../repositories/reading_progress_repository.dart';
import '../core/services/reading_progress_service.dart';
import '../models/reading_progress.dart';

final readingProgressRepositoryProvider = Provider<ReadingProgressRepository>(
  (ref) => ReadingProgressRepository(isar),
);

final readingProgressServiceProvider = Provider<ReadingProgressService>(
  (ref) => ReadingProgressService(ref.watch(readingProgressRepositoryProvider)),
);

final readingProgressProvider = FutureProvider.autoDispose
    .family<ReadingProgress?, int>((ref, int bookId) async {
      final service = ref.watch(readingProgressServiceProvider);
      return await service.getProgressForBook(bookId);
    });

final recentReadingProgressProvider =
    FutureProvider.autoDispose<List<ReadingProgress>>((ref) async {
      final service = ref.watch(readingProgressServiceProvider);
      return await service.getRecentProgress();
    });
