import 'package:isar_community/isar.dart';

part 'book.g.dart';

/// Represents a PDF book in the library.
///
/// Stores metadata about imported PDF documents including title, author,
/// file path, reading progress, and user annotations.
@collection
class Book {
  Id id = Isar.autoIncrement;

  /// The title of the book.
  late String title;

  /// The author of the book, if available.
  String? author;

  /// The absolute file path to the PDF document on disk.
  late String filePath;

  /// The total number of pages in the document.
  int totalPages = 0;

  /// The date when the book was added to the library.
  DateTime dateAdded = DateTime.now();

  /// The last date the user resumed reading this book.
  DateTime? lastRead;

  /// Whether this book is marked as a favorite.
  bool isFavorite = false;

  /// User-defined tags for categorizing the book.
  List<String> tags = [];
}
