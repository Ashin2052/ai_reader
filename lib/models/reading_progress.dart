import 'package:isar_community/isar.dart';
import 'book.dart';

part 'reading_progress.g.dart';

/// Tracks the reading progress for a specific book.
///
/// Stores the current page, scroll position, and last updated timestamp
/// to enable resume-reading functionality.
@collection
class ReadingProgress {
  Id id = Isar.autoIncrement;

  /// The book this progress entry belongs to.
  final book = IsarLink<Book>();

  /// The current page number the user is on.
  int currentPage = 0;

  /// The scroll position within the current page (0.0 to 1.0).
  double scrollPosition = 0.0;

  /// The date and time when this progress was last updated.
  DateTime lastUpdated = DateTime.now();
}
