import 'package:isar_community/isar.dart';
import 'book.dart';

part 'conversation.g.dart';

/// Represents a persistent AI conversation tied to a specific book.
///
/// Conversations store the dialogue history between the user and an AI
/// provider, enabling contextual AI interactions about the document.
@collection
class Conversation {
  Id id = Isar.autoIncrement;

  /// The book this conversation is associated with.
  final book = IsarLink<Book>();

  /// The title of the conversation.
  late String title;

  /// A JSON-encoded list of messages in the conversation.
  late List<String> messagesJson;

  /// The date and time when this conversation was created.
  DateTime createdAt = DateTime.now();

  /// The date and time when this conversation was last updated.
  DateTime updatedAt = DateTime.now();
}
