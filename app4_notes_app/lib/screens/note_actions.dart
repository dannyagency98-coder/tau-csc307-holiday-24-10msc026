import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../state/note_store.dart';
import '../utils/due_date.dart';
import 'note_editor_screen.dart';

Future<Note?> openNote(
  BuildContext context,
  NoteStore store, {
  Note? note,
  DateTime? dueDate,
}) async {
  final result = await Navigator.push<NoteEditorResult>(
    context,
    MaterialPageRoute(
      builder: (_) => NoteEditorScreen(note: note, dueDate: dueDate),
    ),
  );
  if (result == null || !context.mounted) return null;
  final NoteEditorResult(note: saved, :isDeleted) = result;
  if (isDeleted) {
    await deleteNotes(context, store, [saved]);
    return null;
  }
  if (note != null && saved.isArchived != note.isArchived) {
    await setArchived(context, store, [saved], isArchived: saved.isArchived);
    return null;
  }
  await store.save(saved);
  return saved;
}

Future<void> deleteNotes(
  BuildContext context,
  NoteStore store,
  List<Note> notes,
) {
  _showUndo(
    context,
    '${_describe(notes)} deleted',
    onUndo: () => store.restoreAll(notes),
  );
  return store.deleteAll(notes);
}

Future<void> setArchived(
  BuildContext context,
  NoteStore store,
  List<Note> notes, {
  required bool isArchived,
}) {
  List<Note> marked(bool value) {
    return [for (final note in notes) note.copyWith(isArchived: value)];
  }

  _showUndo(
    context,
    isArchived
        ? '${_describe(notes)} archived'
        : '${_describe(notes)} moved back',
    onUndo: () => store.saveAll(marked(!isArchived)),
  );
  return store.saveAll(marked(isArchived));
}

Future<void> toggleDone(
  BuildContext context,
  NoteStore store,
  Note note,
) async {
  final next = note.nextRepeat(today: dateOnly(DateTime.now()));
  if (next == null) return store.toggleDone(note);
  _showUndo(
    context,
    'Done. ${formatDueDate(next.dueDate!)}',
    onUndo: () => store.save(note),
  );
  await store.save(next);
}

String _describe(List<Note> notes) {
  return notes.length == 1 ? notes.single.title : '${notes.length} notes';
}

void _showUndo(
  BuildContext context,
  String message, {
  required VoidCallback onUndo,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 5),
        content: Text(message),
        action: SnackBarAction(label: 'Undo', onPressed: onUndo),
      ),
    );
}
