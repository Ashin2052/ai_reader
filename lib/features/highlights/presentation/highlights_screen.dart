import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/highlight.dart';
import '../../../../providers/book_provider.dart';
import '../../../../providers/highlight_provider.dart';

class HighlightsScreen extends ConsumerWidget {
  const HighlightsScreen({super.key});

  Future<void> _addHighlight(BuildContext context, WidgetRef ref) async {
    final books = await ref.read(bookRepositoryProvider).getAllBooks();
    if (!context.mounted) return;
    if (books.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Import a PDF before creating a highlight.'),
        ),
      );
      return;
    }

    final pageController = TextEditingController(text: '1');
    final textController = TextEditingController();
    final noteController = TextEditingController();
    var selectedBook = books.first;
    var colorHex = '#FFF59D';
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New highlight'),
          content: SingleChildScrollView(
            child: Column(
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
                  controller: textController,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Highlighted text',
                  ),
                ),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children:
                      {
                        '#FFF59D': Colors.yellow.shade200,
                        '#A5D6A7': Colors.green.shade200,
                        '#90CAF9': Colors.blue.shade200,
                        '#F48FB1': Colors.pink.shade200,
                      }.entries.map((entry) {
                        return GestureDetector(
                          onTap: () =>
                              setDialogState(() => colorHex = entry.key),
                          child: CircleAvatar(
                            backgroundColor: entry.value,
                            child: colorHex == entry.key
                                ? const Icon(Icons.check)
                                : null,
                          ),
                        );
                      }).toList(),
                ),
              ],
            ),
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
    final selectedText = textController.text.trim();
    final noteText = noteController.text.trim();
    pageController.dispose();
    textController.dispose();
    noteController.dispose();
    if (result != true) return;

    final page = int.tryParse(pageText);
    if (page == null || page < 1 || selectedText.isEmpty) return;
    final highlight = Highlight()
      ..pageNumber = page
      ..selectedText = selectedText
      ..colorHex = colorHex
      ..note = noteText.isEmpty ? null : noteText
      ..book.value = selectedBook;
    await ref.read(highlightRepositoryProvider).save(highlight);
    ref.invalidate(allHighlightsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlights = ref.watch(allHighlightsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Highlights')),
      body: highlights.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: OutlinedButton(
            onPressed: () => ref.invalidate(allHighlightsProvider),
            child: const Text('Retry loading highlights'),
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No highlights yet'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final highlight = items[index];
                  final book = highlight.book.value;
                  return Card(
                    color: _colorFor(highlight.colorHex),
                    child: ListTile(
                      title: Text(
                        highlight.selectedText,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${book?.title ?? 'Unknown document'} • Page ${highlight.pageNumber}',
                      ),
                      onTap: book == null
                          ? null
                          : () => context.push(
                              '/reader/${book.id}?page=${highlight.pageNumber}',
                            ),
                      trailing: IconButton(
                        tooltip: 'Delete highlight',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await ref
                              .read(highlightRepositoryProvider)
                              .delete(highlight.id);
                          ref.invalidate(allHighlightsProvider);
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addHighlight(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New highlight'),
      ),
    );
  }

  Color _colorFor(String value) {
    final hex = value.replaceFirst('#', '');
    final parsed = int.tryParse('FF$hex', radix: 16);
    return parsed == null ? Colors.yellow.shade100 : Color(parsed);
  }
}
