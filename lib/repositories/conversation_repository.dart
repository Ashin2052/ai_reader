import 'package:isar_community/isar.dart';
import '../models/conversation.dart';

class ConversationRepository {
  final Isar _isar;

  ConversationRepository(this._isar);

  Future<List<Conversation>> getConversationsForBook(int bookId) async {
    final all = await _isar.conversations.where().findAll();
    final result = <Conversation>[];
    for (final c in all) {
      await c.book.load();
      if (c.book.value?.id == bookId) result.add(c);
    }
    // Most recent first
    result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return result;
  }

  Future<void> saveConversation(Conversation conversation) async {
    await _isar.writeTxn(() async {
      await _isar.conversations.put(conversation);
      await conversation.book.save();
    });
  }

  /// Prune conversations for a book, keeping only the most recent [keep].
  Future<void> pruneOldConversations(int bookId, {int keep = 5}) async {
    final all = await getConversationsForBook(bookId);
    if (all.length <= keep) return;
    final toDelete = all.sublist(keep).map((c) => c.id).toList();
    await _isar.writeTxn(() async {
      await _isar.conversations.deleteAll(toDelete);
    });
  }

  Future<List<Conversation>> getRecentConversations({int limit = 5}) async {
    final all = await _isar.conversations.where().findAll();
    for (final c in all) {
      await c.book.load();
    }
    all.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return all.take(limit).toList();
  }
}
