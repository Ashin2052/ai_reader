import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database.dart';
import '../models/conversation.dart';
import '../repositories/conversation_repository.dart';

final conversationRepositoryProvider = Provider<ConversationRepository>(
  (ref) => ConversationRepository(isar),
);

/// Last 5 conversations for a specific book.
final bookConversationsProvider =
    FutureProvider.autoDispose.family<List<Conversation>, int>(
      (ref, bookId) async {
        final repo = ref.watch(conversationRepositoryProvider);
        return repo.getConversationsForBook(bookId);
      },
    );

/// Last 5 conversations across all books (for global history view).
final recentConversationsProvider =
    FutureProvider.autoDispose<List<Conversation>>((ref) async {
      final repo = ref.watch(conversationRepositoryProvider);
      return repo.getRecentConversations(limit: 5);
    });
