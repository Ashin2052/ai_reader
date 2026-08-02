import 'package:isar_community/isar.dart';
import 'book.dart';

part 'bookmark.g.dart';

/// Represents a named bookmark at a specific page in a book.
///
/// Bookmarks allow users to quickly navigate to important pages
/// within a PDF document.
@collection
class Bookmark {
  Id id = Isar.autoIncrement;

  /// The book this bookmark belongs to.
  final book = IsarLink<Book>();

  /// The page number where this bookmark points to.
  late int pageNumber;

  /// An optional name for the bookmark.
  String? name;

  /// The date and time when this bookmark was created.
  DateTime createdAt = DateTime.now();
}
