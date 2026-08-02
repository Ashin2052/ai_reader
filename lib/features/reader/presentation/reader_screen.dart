import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../models/book.dart';
import '../../../../providers/book_provider.dart';
import '../../../../providers/reading_progress_provider.dart';
import '../../../../providers/reading_statistic_provider.dart';
import '../../chat/presentation/ai_chat_bottom_sheet.dart';
import 'read_mode.dart';

/// A PDF reader backed by the local file path stored for each imported book.
class ReaderScreen extends ConsumerStatefulWidget {
  final int bookId;
  final int resumePage;
  final double resumeScrollPosition;

  const ReaderScreen({
    super.key,
    this.bookId = 0,
    this.resumePage = 0,
    this.resumeScrollPosition = 0.0,
  });

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  Timer? _saveTimer;
  late final ValueNotifier<int> _currentPageNotifier;
  int _pageCount = 0;
  bool _loadFailed = false;
  PdfDocument? _document;
  final PdfViewerController _pdfController = PdfViewerController();

  final Stopwatch _sessionStopwatch = Stopwatch();
  int _lastSavedSeconds = 0;
  int _pagesReadInSession = 0;
  bool _bookmarkSaved = false;

  @override
  void initState() {
    super.initState();
    _sessionStopwatch.start();
    _currentPageNotifier = ValueNotifier<int>(widget.resumePage > 0 ? widget.resumePage : 1);
    _saveTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _saveProgress(),
    );
    unawaited(_updateLastRead());
  }

  @override
  void dispose() {
    _sessionStopwatch.stop();
    _saveTimer?.cancel();
    if (mounted) _saveProgress();
    _currentPageNotifier.dispose();
    super.dispose();
  }

  void _saveProgress() {
    if (widget.bookId == 0 || !mounted) return;
    ref
        .read(readingProgressServiceProvider)
        .saveReadingProgress(
          bookId: widget.bookId,
          currentPage: _currentPageNotifier.value,
          scrollPosition: 0,
        )
        .catchError((_) {});

    final currentSeconds = _sessionStopwatch.elapsed.inSeconds;
    final deltaSeconds = currentSeconds - _lastSavedSeconds;
    if (deltaSeconds > 0 || _pagesReadInSession > 0) {
      ref
          .read(readingStatisticRepositoryProvider)
          .recordReadingSession(deltaSeconds, _pagesReadInSession)
          .catchError((_) {});
      _lastSavedSeconds = currentSeconds;
      _pagesReadInSession = 0;
    }
  }

  void _bookmarkPage() {
    _saveProgress();
    if (!mounted) return;
    setState(() => _bookmarkSaved = true);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('Bookmarked page ${_currentPageNotifier.value}'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _bookmarkSaved = false);
    });
  }

  Future<void> _updateLastRead() async {
    if (widget.bookId == 0) return;
    if (!mounted) return;
    await ref.read(bookRepositoryProvider).markAsRead(widget.bookId);
  }

  void _onDocumentChanged(PdfDocument? document) {
    if (document == null || !mounted) return;
    setState(() {
      _document = document;
      _pageCount = document.pages.length;
    });
    unawaited(_updatePageCount(document.pages.length));
  }

  Future<void> _updatePageCount(int pageCount) async {
    if (!mounted) return;
    final book = await ref.read(bookRepositoryProvider).getBook(widget.bookId);
    if (book == null || book.totalPages == pageCount || !mounted) return;
    book.totalPages = pageCount;
    await ref.read(bookRepositoryProvider).saveBook(book);
  }

  void _onPageChanged(int? page) {
    if (page == null) return;
    if (!mounted || page < 1) return;
    if (page != _currentPageNotifier.value) {
      _pagesReadInSession++;
    }
    _currentPageNotifier.value = page;
  }

  void _jumpToPage(int page) {
    if (page < 1 || page > _pageCount) return;
    _pdfController.goToPage(pageNumber: page);
  }

  Future<void> _openAiChat() async {
    final currentPage = _currentPageNotifier.value;
    if (_document == null || currentPage < 1 || currentPage > _pageCount) return;
    
    // Show a quick loading indicator if text extraction takes time
    showDialog(
      context: context, 
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    if (!mounted) return;
    Navigator.pop(context); // hide loading dialog

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.92,
        child: AiChatBottomSheet(
          document: _document,
          pageNumber: _currentPageNotifier.value,
          bookId: widget.bookId,
          onPageChangeRequest: _jumpToPage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bookId == 0) {
      return const Scaffold(
        body: Center(child: Text('Select a document to start reading.')),
      );
    }

    final book = ref.watch(bookProvider(widget.bookId));
    return book.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => Scaffold(
        body: _ReaderError(
          onRetry: () => ref.invalidate(bookProvider(widget.bookId)),
        ),
      ),
      data: (value) {
        if (value == null) {
          return const Scaffold(
            body: Center(
              child: Text('This document is no longer in your library.'),
            ),
          );
        }
        return _buildReader(context, value);
      },
    );
  }

  Widget _buildReader(BuildContext context, Book book) {
    final readMode = ref.watch(readModeProvider);

    Widget pdfViewer = PdfViewer.file(
      book.filePath,
      controller: _pdfController,
      initialPageNumber: _currentPageNotifier.value,
      params: PdfViewerParams(
        backgroundColor: Colors.white,
        onDocumentChanged: _onDocumentChanged,
        onPageChanged: _onPageChanged,
        onDocumentLoadFinished: (_, succeeded) {
          if (mounted) setState(() => _loadFailed = !succeeded);
        },
      ),
    );

    if (readMode == ReadMode.dark) {
      pdfViewer = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -1, 0, 0, 0, 255, //
          0, -1, 0, 0, 255, //
          0, 0, -1, 0, 255, //
          0, 0, 0, 1, 0,
        ]),
        child: pdfViewer,
      );
    } else if (readMode == ReadMode.sepia) {
      pdfViewer = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.393, 0.769, 0.189, 0, 0, //
          0.349, 0.686, 0.168, 0, 0, //
          0.272, 0.534, 0.131, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: pdfViewer,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_pageCount > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ValueListenableBuilder<int>(
                  valueListenable: _currentPageNotifier,
                  builder: (context, currentPage, _) {
                    return Text('$currentPage / $_pageCount', style: const TextStyle(fontWeight: FontWeight.bold));
                  },
                ),
              ),
            ),
          PopupMenuButton<ReadMode>(
            icon: const Icon(Icons.display_settings),
            tooltip: 'Read Mode',
            onSelected: (mode) => ref.read(readModeProvider.notifier).setMode(mode),
            itemBuilder: (context) => const [
              PopupMenuItem(value: ReadMode.light, child: Text('Light Mode')),
              PopupMenuItem(value: ReadMode.dark, child: Text('Dark Mode')),
              PopupMenuItem(value: ReadMode.sepia, child: Text('Sepia Mode')),
            ],
          ),
          IconButton(
            tooltip: 'AI Assistant',
            icon: const Icon(Icons.auto_awesome),
            onPressed: _openAiChat,
          ),
          IconButton(
            tooltip: 'Bookmark this page',
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                _bookmarkSaved ? Icons.bookmark : Icons.bookmark_border,
                key: ValueKey(_bookmarkSaved),
                color: _bookmarkSaved ? Colors.amber : null,
              ),
            ),
            onPressed: _bookmarkPage,
          ),
        ],
      ),
      body: _loadFailed
          ? _ReaderError(onRetry: () => setState(() => _loadFailed = false))
          : pdfViewer,
    );
  }
}

class _ReaderError extends StatelessWidget {
  final VoidCallback onRetry;

  const _ReaderError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Unable to open this PDF.'),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
