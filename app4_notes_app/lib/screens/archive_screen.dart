import 'package:material_ui/material_ui.dart';

import '../state/note_store.dart';
import '../utils/timestamp.dart';
import '../widgets/stored_note_row.dart';
import 'note_actions.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key, required this.store});

  final NoteStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Archive')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final notes = store.archived;
          return Align(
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      notes.isEmpty
                          ? 'Archive a note to keep it without seeing it on '
                                'your wall.'
                          : 'These stay here until you move them back.',
                      style: TextStyle(
                        fontSize: 17,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final note in notes)
                    StoredNoteRow(
                      key: ValueKey(note.id),
                      note: note,
                      detail: 'Edited ${formatShortTimestamp(note.updatedAt)}',
                      onTap: () => openNote(context, store, note: note),
                      actions: [
                        IconButton(
                          tooltip: 'Move ${note.title} back',
                          color: scheme.primary,
                          onPressed: () => setArchived(context, store, [
                            note,
                          ], isArchived: false),
                          icon: const Icon(Icons.unarchive_outlined),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
