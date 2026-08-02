import 'package:isar_community/isar.dart';

part 'reading_statistic.g.dart';

/// Tracks reading statistics for analytics and insights.
///
/// Records daily reading activity including time spent and pages read,
/// enabling streak tracking and reading goal monitoring.
@collection
class ReadingStatistic {
  Id id = Isar.autoIncrement;

  /// The date for which this statistic is recorded.
  DateTime date = DateTime.now();

  /// The total reading time in seconds for this date.
  int readingTimeSeconds = 0;

  /// The number of pages read on this date.
  int pagesRead = 0;
}
