import 'package:isar_community/isar.dart';
import 'book.dart';

part 'note.g.dart';

/// Represents a note associated with a book or a specific page.
///
/// Notes support markdown content and can be created at the book level
/// or the page level. They are searchable and exportable.
@collection
class Note {
  Id id = Isar.autoIncrement;

  /// The book this note belongs to.
  final book = IsarLink<Book>();

  /// The page number this note is associated with, if page-specific.
  int? pageNumber;

  /// The content of the note in markdown format.
  late String content;

  /// The date and time when this note was created.
  DateTime createdAt = DateTime.now();

  /// The date and time when this note was last updated.
  DateTime updatedAt = DateTime.now();
}
