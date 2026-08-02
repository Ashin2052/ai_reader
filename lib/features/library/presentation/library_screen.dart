import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/book.dart';
import '../../../../models/reading_progress.dart';
import '../../../../providers/book_provider.dart';
import '../../../../providers/reading_progress_provider.dart';

enum _LibrarySort { recentlyAdded, title }

/// The local PDF library with a proper navigation drawer and icon-based menus.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _searchController = TextEditingController();
  _LibrarySort _sort = _LibrarySort.recentlyAdded;
  bool _favoritesOnly = false;
  bool _isImporting = false;
  bool _gridView = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _importPdf() async {
    setState(() => _isImporting = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      final path = result?.files.single.path;
      if (path == null || !mounted) return;

      final fileName = result!.files.single.name;
      final title = fileName.replaceFirst(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      );
      final book = Book()
        ..title = title.isEmpty ? 'Untitled PDF' : title
        ..filePath = path;
      await ref.read(bookRepositoryProvider).saveBook(book);
      ref.invalidate(allBooksProvider);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not import PDF: $error')));
      }
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
  }

  Future<void> _deleteBook(Book book) async {
    final shouldDelete =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete document?'),
            content: Text('Remove "${book.title}" from your library?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton.tonal(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
    if (!shouldDelete) return;

    await ref.read(bookRepositoryProvider).deleteBook(book.id);
    ref.invalidate(allBooksProvider);
  }

  List<Book> _visibleBooks(List<Book> books) {
    final query = _searchController.text.trim().toLowerCase();
    final visible = books.where((book) {
      final matchesQuery =
          query.isEmpty || book.title.toLowerCase().contains(query);
      return matchesQuery && (!_favoritesOnly || book.isFavorite);
    }).toList();
    visible.sort(
      (a, b) => _sort == _LibrarySort.title
          ? a.title.toLowerCase().compareTo(b.title.toLowerCase())
          : b.dateAdded.compareTo(a.dateAdded),
    );
    return visible;
  }

  @override
  Widget build(BuildContext context) {
    final books = ref.watch(allBooksProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      // ─── Navigation Drawer ───
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cs.primary, cs.tertiary],
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.auto_stories, color: Colors.white, size: 28),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'AI PDF Reader',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Smart reading assistant',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _DrawerItem(
              icon: Icons.menu_book_rounded,
              label: 'Library',
              selected: true,
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.bookmark_rounded,
              label: 'Bookmarks',
              onTap: () {
                Navigator.pop(context);
                context.push('/bookmarks');
              },
            ),
            _DrawerItem(
              icon: Icons.highlight_rounded,
              label: 'Highlights',
              onTap: () {
                Navigator.pop(context);
                context.push('/highlights');
              },
            ),
            _DrawerItem(
              icon: Icons.note_alt_rounded,
              label: 'Notes',
              onTap: () {
                Navigator.pop(context);
                context.push('/notes');
              },
            ),
            _DrawerItem(
              icon: Icons.smart_toy_rounded,
              label: 'AI Chat',
              onTap: () {
                Navigator.pop(context);
                context.push('/ai_chat');
              },
            ),
            _DrawerItem(
              icon: Icons.analytics_rounded,
              label: 'Analytics',
              onTap: () {
                Navigator.pop(context);
                context.push('/analytics');
              },
            ),
            _DrawerItem(
              icon: Icons.search_rounded,
              label: 'Global Search',
              onTap: () {
                Navigator.pop(context);
                context.push('/search');
              },
            ),
            const Divider(),
            _DrawerItem(
              icon: Icons.settings_rounded,
              label: 'Settings',
              onTap: () {
                Navigator.pop(context);
                context.push('/settings');
              },
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'v1.0.0',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      // ─── App Bar ───
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: 'Open menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text('My Library', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Filter button with icon
          IconButton(
            icon: Icon(
              _favoritesOnly ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _favoritesOnly ? Colors.redAccent : null,
            ),
            tooltip: _favoritesOnly ? 'Show all' : 'Show favorites',
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
          // Sort button with icon
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort',
            onPressed: () {
              setState(() {
                _sort = _sort == _LibrarySort.recentlyAdded
                    ? _LibrarySort.title
                    : _LibrarySort.recentlyAdded;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _sort == _LibrarySort.title
                        ? 'Sorted by title'
                        : 'Sorted by recent',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          // Grid/List toggle
          IconButton(
            icon: Icon(_gridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
            tooltip: _gridView ? 'List view' : 'Grid view',
            onPressed: () => setState(() => _gridView = !_gridView),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: books.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorState(
          message: 'Could not load your library.',
          onRetry: () => ref.invalidate(allBooksProvider),
        ),
        data: (allBooks) {
          final visibleBooks = _visibleBooks(allBooks);
          // Build a progress map keyed by bookId
          final progressAsync = ref.watch(recentReadingProgressProvider);
          final progressMap = <int, ReadingProgress>{};
          progressAsync.whenData((list) {
            for (final p in list) {
              if (p.book.value != null) progressMap[p.book.value!.id] = p;
            }
          });
          return Column(
            children: [
              // ─── Search Bar ───
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SearchBar(
                  controller: _searchController,
                  hintText: 'Search your books…',
                  leading: const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.search_rounded),
                  ),
                  trailing: [
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
                  ],
                  onChanged: (_) => setState(() {}),
                  elevation: WidgetStatePropertyAll(0),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
                    ),
                  ),
                ),
              ),
              // ─── Quick Actions Row ───
              if (visibleBooks.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _QuickChip(
                        icon: Icons.smart_toy_rounded,
                        label: 'AI Chat',
                        onTap: () => context.push('/ai_chat'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.bookmark_rounded,
                        label: 'Bookmarks',
                        onTap: () => context.push('/bookmarks'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.analytics_rounded,
                        label: 'Analytics',
                        onTap: () => context.push('/analytics'),
                      ),
                      const SizedBox(width: 8),
                      _QuickChip(
                        icon: Icons.settings_rounded,
                        label: 'Settings',
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              // ─── Book List / Grid ───
              Expanded(
                child: visibleBooks.isEmpty
                    ? _EmptyLibrary(hasBooks: allBooks.isNotEmpty)
                    : RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(allBooksProvider);
                          ref.invalidate(recentReadingProgressProvider);
                        },
                        child: _gridView
                            ? GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.75,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: visibleBooks.length,
                                itemBuilder: (context, index) {
                                  final book = visibleBooks[index];
                                  final prog = progressMap[book.id];
                                  return _BookGridCard(
                                    book: book,
                                    lastPage: prog?.currentPage,
                                    onOpen: () => context.push('/reader/${book.id}'),
                                    onResume: prog != null && (prog.currentPage) > 1
                                        ? () => context.push('/reader/${book.id}?page=${prog.currentPage}')
                                        : null,
                                    onFavorite: () async {
                                      await ref.read(bookRepositoryProvider).setFavorite(book.id, !book.isFavorite);
                                      ref.invalidate(allBooksProvider);
                                    },
                                    onDelete: () => _deleteBook(book),
                                  );
                                },
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                                itemCount: visibleBooks.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final book = visibleBooks[index];
                                  final prog = progressMap[book.id];
                                  return _BookTile(
                                    book: book,
                                    lastPage: prog?.currentPage,
                                    onOpen: () => context.push('/reader/${book.id}'),
                                    onResume: prog != null && (prog.currentPage) > 1
                                        ? () => context.push('/reader/${book.id}?page=${prog.currentPage}')
                                        : null,
                                    onFavorite: () async {
                                      await ref.read(bookRepositoryProvider).setFavorite(book.id, !book.isFavorite);
                                      ref.invalidate(allBooksProvider);
                                    },
                                    onDelete: () => _deleteBook(book),
                                  );
                                },
                              ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isImporting ? null : _importPdf,
        icon: _isImporting
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add_rounded),
        label: Text(_isImporting ? 'Importing…' : 'Import PDF'),
      ),
    );
  }
}

// ─── Quick Action Chip ───
class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      avatar: Icon(icon, size: 16, color: cs.primary),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

// ─── Drawer Item ───
class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      selected: selected,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    );
  }
}

// ─── Book List Tile ───
class _BookTile extends StatelessWidget {
  final Book book;
  final int? lastPage;
  final VoidCallback onOpen;
  final VoidCallback? onResume;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  const _BookTile({
    required this.book,
    this.lastPage,
    required this.onOpen,
    this.onResume,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Book icon
              Container(
                width: 48,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [cs.primaryContainer, cs.tertiaryContainer],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.picture_as_pdf_rounded, color: cs.primary),
              ),
              const SizedBox(width: 14),
              // Title & info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          book.totalPages > 0 ? '${book.totalPages} pages' : 'PDF document',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                        ),
                        if (lastPage != null && lastPage! > 0) ...[  
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: cs.primaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'p.$lastPage',
                              style: TextStyle(fontSize: 10, color: cs.primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (onResume != null)
                      GestureDetector(
                        onTap: onResume,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow_rounded, size: 13, color: cs.primary),
                              const SizedBox(width: 2),
                              Text(
                                'Resume from page $lastPage',
                                style: TextStyle(fontSize: 11, color: cs.primary, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Favorite icon
              IconButton(
                icon: Icon(
                  book.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: book.isFavorite ? Colors.redAccent : cs.onSurfaceVariant,
                  size: 20,
                ),
                tooltip: book.isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: onFavorite,
                visualDensity: VisualDensity.compact,
              ),
              // Delete icon
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: cs.onSurfaceVariant, size: 20),
                tooltip: 'Delete',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Book Grid Card ───
class _BookGridCard extends StatelessWidget {
  final Book book;
  final int? lastPage;
  final VoidCallback onOpen;
  final VoidCallback? onResume;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  const _BookGridCard({
    required this.book,
    this.lastPage,
    required this.onOpen,
    this.onResume,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [cs.primaryContainer, cs.tertiaryContainer],
                      ),
                    ),
                    child: Center(
                      child: Icon(Icons.picture_as_pdf_rounded, size: 48, color: cs.primary),
                    ),
                  ),
                  if (onResume != null)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: GestureDetector(
                        onTap: onResume,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.play_arrow_rounded, size: 12, color: cs.onPrimary),
                              const SizedBox(width: 2),
                              Text('p.$lastPage', style: TextStyle(fontSize: 10, color: cs.onPrimary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          book.totalPages > 0 ? '${book.totalPages} pg' : 'PDF',
                          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onFavorite,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            book.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: book.isFavorite ? Colors.redAccent : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onDelete,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(Icons.delete_outline_rounded, size: 16, color: cs.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  final bool hasBooks;

  const _EmptyLibrary({required this.hasBooks});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasBooks ? Icons.search_off_rounded : Icons.menu_book_outlined,
                size: 56,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              hasBooks ? 'No matching books' : 'Your library is empty',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              hasBooks
                  ? 'Try another search or filter.'
                  : 'Tap "Import PDF" to add your first book.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(message),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
