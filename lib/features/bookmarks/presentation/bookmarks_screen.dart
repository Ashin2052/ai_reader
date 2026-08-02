import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/bookmark.dart';
import '../../../../providers/book_provider.dart';
import '../../../../providers/bookmark_provider.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  Future<void> _addBookmark(BuildContext context, WidgetRef ref) async {
    final books = await ref.read(bookRepositoryProvider).getAllBooks();
    if (!context.mounted) return;
    if (books.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Import a PDF before creating a bookmark.'),
        ),
      );
      return;
    }

    final pageController = TextEditingController(text: '1');
    final nameController = TextEditingController();
    var selectedBook = books.first;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New bookmark'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: selectedBook.id,
                decoration: const InputDecoration(labelText: 'Document'),
                items: [
                  for (final book in books)
                    DropdownMenuItem(value: book.id, child: Text(book.title)),
                ],
                onChanged: (id) {
                  final book = books.firstWhere(
                    (book) => book.id == id,
                    orElse: () => books.first,
                  );
                  setDialogState(() => selectedBook = book);
                },
              ),
              TextField(
                controller: pageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Page'),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name (optional)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final pageText = pageController.text.trim();
    final nameText = nameController.text.trim();
    pageController.dispose();
    nameController.dispose();
    if (result != true) return;

    final page = int.tryParse(pageText);
    if (page == null || page < 1) return;
    final bookmark = Bookmark()
      ..pageNumber = page
      ..name = nameText.isEmpty ? null : nameText
      ..book.value = selectedBook;
    await ref.read(bookmarkRepositoryProvider).save(bookmark);
    ref.invalidate(allBookmarksProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(allBookmarksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: bookmarks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: OutlinedButton(
            onPressed: () => ref.invalidate(allBookmarksProvider),
            child: const Text('Retry loading bookmarks'),
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No bookmarks yet'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final bookmark = items[index];
                  final book = bookmark.book.value;
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text(
                        bookmark.name?.isNotEmpty == true
                            ? bookmark.name!
                            : 'Page ${bookmark.pageNumber}',
                      ),
                      subtitle: Text(
                        '${book?.title ?? 'Unknown document'} • Page ${bookmark.pageNumber}',
                      ),
                      onTap: book == null
                          ? null
                          : () => context.push(
                              '/reader/${book.id}?page=${bookmark.pageNumber}',
                            ),
                      trailing: IconButton(
                        tooltip: 'Delete bookmark',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await ref
                              .read(bookmarkRepositoryProvider)
                              .delete(bookmark.id);
                          ref.invalidate(allBookmarksProvider);
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addBookmark(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New bookmark'),
      ),
    );
  }
}
