import 'package:isar_community/isar.dart';

import '../models/note.dart';

class NoteRepository {
  final Isar _isar;

  NoteRepository(this._isar);

  Future<List<Note>> getAll() =>
      _isar.notes.where().sortByUpdatedAtDesc().findAll();

  Future<void> save(Note note) async {
    await _isar.writeTxn(() => _isar.notes.put(note));
  }

  Future<void> delete(int id) async {
    await _isar.writeTxn(() => _isar.notes.delete(id));
  }
}
