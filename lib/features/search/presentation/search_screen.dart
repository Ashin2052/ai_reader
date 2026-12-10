import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/book.dart';
import '../../../../models/highlight.dart';
import '../../../../models/note.dart';
import '../../../../providers/book_provider.dart';
import '../../../../providers/highlight_provider.dart';
import '../../../../providers/note_provider.dart';

enum _ResultType { book, note, highlight }

class _SearchResult {
  const _SearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.bookId,
    this.pageNumber,
  });

  final _ResultType type;
  final String title;
  final String subtitle;
  final int bookId;
  final int? pageNumber;

  IconData get icon => switch (type) {
        _ResultType.book => Icons.picture_as_pdf_rounded,
        _ResultType.note => Icons.note_alt_rounded,
        _ResultType.highlight => Icons.highlight_rounded,
      };

  String get typeLabel => switch (type) {
        _ResultType.book => 'Book',
        _ResultType.note => 'Note',
        _ResultType.highlight => 'Highlight',
      };
}

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(String value, String query) =>
      value.toLowerCase().contains(query.toLowerCase());

  List<_SearchResult> _search({
    required List<Book> books,
    required List<Note> notes,
    required List<Highlight> highlights,
    required String query,
  }) {
    final results = <_SearchResult>[];

    for (final book in books) {
      if (_matches('${book.title} ${book.author ?? ''} ${book.tags.join(' ')}', query)) {
        results.add(_SearchResult(
          type: _ResultType.book,
          title: book.title,
          subtitle: book.author?.isNotEmpty == true
              ? book.author!
              : '${book.totalPages > 0 ? book.totalPages : 'PDF'} pages',
          bookId: book.id,
        ));
      }
    }

    for (final note in notes) {
      final book = note.book.value;
      if (book != null && _matches(note.content, query)) {
        results.add(_SearchResult(
          type: _ResultType.note,
          title: note.content.replaceAll(RegExp(r'\\s+'), ' ').trim(),
          subtitle: '${book.title} • ${note.pageNumber == null ? 'Book note' : 'Page ${note.pageNumber}'}',
          bookId: book.id,
          pageNumber: note.pageNumber,
        ));
      }
    }

    for (final highlight in highlights) {
      final book = highlight.book.value;
      final searchableText = '${highlight.selectedText} ${highlight.note ?? ''}';
      if (book != null && _matches(searchableText, query)) {
        results.add(_SearchResult(
          type: _ResultType.highlight,
          title: highlight.selectedText,
          subtitle: '${book.title} • Page ${highlight.pageNumber}',
          bookId: book.id,
          pageNumber: highlight.pageNumber,
        ));
      }
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(allBooksProvider);
    final notesAsync = ref.watch(allNotesProvider);
    final highlightsAsync = ref.watch(allHighlightsProvider);
    final query = _searchController.text.trim();

    final hasData = booksAsync.hasValue || notesAsync.hasValue || highlightsAsync.hasValue;
    final isLoading = booksAsync.isLoading || notesAsync.isLoading || highlightsAsync.isLoading;
    final hasError = booksAsync.hasError || notesAsync.hasError || highlightsAsync.hasError;

    final results = query.isEmpty
        ? <_SearchResult>[]
        : _search(
            books: booksAsync.value ?? const [],
            notes: notesAsync.value ?? const [],
            highlights: highlightsAsync.value ?? const [],
            query: query,
          );

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search books, notes, highlights...',
            border: InputBorder.none,
            suffixIcon: query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      body: query.isEmpty
          ? const Center(
              child: Text('Search your books, notes and highlighted passages.'),
            )
          : !hasData && isLoading
              ? const Center(child: CircularProgressIndicator())
              : !hasData && hasError
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Could not load search data.'),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () {
                              ref.invalidate(allBooksProvider);
                              ref.invalidate(allNotesProvider);
                              ref.invalidate(allHighlightsProvider);
                            },
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    )
                  : results.isEmpty
                      ? const Center(child: Text('No matching results found.'))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: results.length + (hasError ? 1 : 0),
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            if (hasError && index == 0) {
                              return const Text(
                                'Some results may be unavailable because a section failed to load.',
                              );
                            }
                            final result = results[index - (hasError ? 1 : 0)];
                            return Card(
                              child: ListTile(
                                leading: Icon(result.icon),
                                title: Text(
                                  result.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${result.typeLabel} • ${result.subtitle}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push(
                                  '/reader/${result.bookId}'
                                  '${result.pageNumber == null ? '' : '?page=${result.pageNumber}'}',
                                ),
                              ),
                            );
                          },
                        ),
    );
  }
}
