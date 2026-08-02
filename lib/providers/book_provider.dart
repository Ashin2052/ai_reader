import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database.dart';
import '../models/book.dart';
import '../repositories/book_repository.dart';

final bookRepositoryProvider = Provider<BookRepository>(
  (ref) => BookRepository(isar),
);

final allBooksProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final repo = ref.watch(bookRepositoryProvider);
  return await repo.getAllBooks();
});

final bookProvider = FutureProvider.autoDispose.family<Book?, int>((ref, id) {
  return ref.watch(bookRepositoryProvider).getBook(id);
});
