import 'package:isar_community/isar.dart';
import '../../models/book.dart';

class BookRepository {
  final Isar _isar;

  BookRepository(this._isar);

  Future<List<Book>> getAllBooks() async {
    return await _isar.books.where().findAll();
  }

  Future<Book?> getBook(int id) async {
    return await _isar.books.get(id);
  }

  Future<void> saveBook(Book book) async {
    await _isar.writeTxn(() async {
      await _isar.books.put(book);
    });
  }

  Future<void> deleteBook(int id) async {
    await _isar.writeTxn(() async {
      await _isar.books.delete(id);
    });
  }

  Future<void> markAsRead(int id) async {
    final book = await getBook(id);
    if (book == null) return;

    book.lastRead = DateTime.now();
    await saveBook(book);
  }

  Future<void> setFavorite(int id, bool isFavorite) async {
    final book = await getBook(id);
    if (book == null) return;

    book.isFavorite = isFavorite;
    await saveBook(book);
  }
}
