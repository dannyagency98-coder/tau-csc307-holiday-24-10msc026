import 'package:material_ui/material_ui.dart';

import '../models/deleted_note.dart';
import '../state/note_store.dart';
import '../widgets/stored_note_row.dart';

class DeletedNotesScreen extends StatelessWidget {
  const DeletedNotesScreen({super.key, required this.store});

  final NoteStore store;

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required VoidCallback onConfirmed,
  }) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (isConfirmed == true) onConfirmed();
  }

  void _restore(BuildContext context, DeletedNote item) {
    store.restore(item.note);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${item.note.title} restored')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final deleted = store.deleted;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recently deleted'),
            actions: [
              if (deleted.isNotEmpty)
                IconButton(
                  tooltip: 'Delete all for good',
                  onPressed: () => _confirm(
                    context,
                    title: 'Delete all for good?',
                    onConfirmed: store.emptyDeleted,
                  ),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              const SizedBox(width: 12),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  20 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  _Explanation(isEmpty: deleted.isEmpty),
                  for (final item in deleted) _buildRow(context, item),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(BuildContext context, DeletedNote item) {
    final scheme = Theme.of(context).colorScheme;
    final daysLeft = item.daysLeft(DateTime.now());
    return StoredNoteRow(
      note: item.note,
      detail: daysLeft == 1 ? '1 day left' : '$daysLeft days left',
      actions: [
        IconButton(
          tooltip: 'Restore ${item.note.title}',
          color: scheme.primary,
          onPressed: () => _restore(context, item),
          icon: const Icon(Icons.restore_rounded),
        ),
        IconButton(
          tooltip: 'Delete ${item.note.title} for good',
          color: scheme.onSurfaceVariant,
          onPressed: () => _confirm(
            context,
            title: 'Delete for good?',
            onConfirmed: () => store.deleteForever(item.note),
          ),
          icon: const Icon(Icons.delete_forever_outlined),
        ),
      ],
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.isEmpty});

  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        isEmpty
            ? 'Notes you delete stay here for ${DeletedNote.keptDays} days.'
            : 'These are removed for good after ${DeletedNote.keptDays} days.',
        style: TextStyle(fontSize: 17, color: scheme.onSurfaceVariant),
      ),
    );
  }
}
