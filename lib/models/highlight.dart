import 'package:isar_community/isar.dart';
import 'book.dart';

part 'highlight.g.dart';

/// Represents a highlighted passage of text in a book.
///
/// Highlights can be assigned multiple colors and optionally include
/// a note. They support export and search functionality.
@collection
class Highlight {
  Id id = Isar.autoIncrement;

  /// The book this highlight belongs to.
  final book = IsarLink<Book>();

  /// The page number where the highlight starts.
  late int pageNumber;

  /// The selected text that was highlighted.
  late String selectedText;

  /// The color of the highlight as a hex string.
  late String colorHex;

  /// An optional note attached to the highlight.
  String? note;

  /// The date and time when this highlight was created.
  DateTime createdAt = DateTime.now();
}
