import 'package:isar_community/isar.dart';

import '../models/note.dart';

class NoteRepository {
  final Isar _isar;

  NoteRepository(this._isar);

  Future<List<Note>> getAll() async {
    final notes = await _isar.notes.where().sortByUpdatedAtDesc().findAll();
    for (final note in notes) {
      await note.book.load();
    }
    return notes;
  }

  Future<void> save(Note note) async {
    await _isar.writeTxn(() => _isar.notes.put(note));
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.notes.delete(id));
  }
}
