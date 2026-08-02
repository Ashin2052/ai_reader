import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../models/note.dart';
import '../../../../providers/note_provider.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref, [
    Note? note,
  ]) async {
    final controller = TextEditingController(text: note?.content ?? '');
    final content = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note == null ? 'New note' : 'Edit note'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 4,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Write a markdown note…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || content.trim().isEmpty) return;

    final saved = note ?? Note();
    saved.content = content.trim();
    saved.updatedAt = DateTime.now();
    await ref.read(noteRepositoryProvider).save(saved);
    ref.invalidate(allNotesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(allNotesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: notes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: OutlinedButton(
            onPressed: () => ref.invalidate(allNotesProvider),
            child: const Text('Retry loading notes'),
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No notes yet'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final note = items[index];
                  return Card(
                    child: ListTile(
                      title: Text(
                        note.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(_formatDate(note.updatedAt)),
                      onTap: () => _editNote(context, ref, note),
                      trailing: IconButton(
                        tooltip: 'Delete note',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await ref
                              .read(noteRepositoryProvider)
                              .delete(note.id);
                          ref.invalidate(allNotesProvider);
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editNote(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
