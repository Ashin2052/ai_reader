import 'package:isar_community/isar.dart';
import '../models/reading_statistic.dart';

class ReadingStatisticRepository {
  final Isar isar;

  ReadingStatisticRepository(this.isar);

  Future<void> recordReadingSession(int seconds, int pagesRead) async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    await isar.writeTxn(() async {
      final existing = await isar.readingStatistics
          .filter()
          .dateBetween(todayStart, todayStart.add(const Duration(days: 1)))
          .findFirst();

      if (existing != null) {
        existing.readingTimeSeconds += seconds;
        existing.pagesRead += pagesRead;
        await isar.readingStatistics.put(existing);
      } else {
        final newStat = ReadingStatistic()
          ..date = todayStart
          ..readingTimeSeconds = seconds
          ..pagesRead = pagesRead;
        await isar.readingStatistics.put(newStat);
      }
    });
  }

  Future<List<ReadingStatistic>> getAllStatistics() async {
    return await isar.readingStatistics.where().sortByDateDesc().findAll();
  }
}
