import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepository(isar),
);

final allNotesProvider = FutureProvider.autoDispose<List<Note>>((ref) {
  return ref.watch(noteRepositoryProvider).getAll();
});
