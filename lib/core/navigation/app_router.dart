import 'package:go_router/go_router.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/bookmarks/presentation/bookmarks_screen.dart';
import '../../features/highlights/presentation/highlights_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/chat/presentation/ai_chat_screen.dart';
import '../../features/analytics/presentation/analytics_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';

/// The application router configuration using GoRouter.
///
/// Defines all named routes for the AI PDF Reader application
/// including library, reader, bookmarks, highlights, notes,
/// AI chat, analytics, and settings screens.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'library',
      builder: (context, state) => const LibraryScreen(),
    ),
    GoRoute(path: '/reader', name: 'reader', redirect: (context, state) => '/'),
    GoRoute(
      path: '/reader/:bookId',
      name: 'reader_resume',
      builder: (context, state) {
        final bookId = int.tryParse(state.pathParameters['bookId'] ?? '') ?? 0;
        final page = int.tryParse(state.uri.queryParameters['page'] ?? '') ?? 0;
        final scroll =
            double.tryParse(state.uri.queryParameters['scroll'] ?? '') ?? 0.0;
        return ReaderScreen(
          bookId: bookId,
          resumePage: page,
          resumeScrollPosition: scroll,
        );
      },
    ),
    GoRoute(
      path: '/bookmarks',
      name: 'bookmarks',
      builder: (context, state) => const BookmarksScreen(),
    ),
    GoRoute(
      path: '/highlights',
      name: 'highlights',
      builder: (context, state) => const HighlightsScreen(),
    ),
    GoRoute(
      path: '/notes',
      name: 'notes',
      builder: (context, state) => const NotesScreen(),
    ),
    GoRoute(
      path: '/ai_chat',
      name: 'ai_chat',
      builder: (context, state) => const AiChatScreen(),
    ),
    GoRoute(
      path: '/analytics',
      name: 'analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);
