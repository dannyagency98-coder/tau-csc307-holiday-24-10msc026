import 'note.dart';

enum NoteFilter {
  all('All'),
  open('To do'),
  due('Due'),
  done('Done'),
  pinned('Pinned');

  const NoteFilter(this.label);

  final String label;

  bool matches(Note note) => switch (this) {
    NoteFilter.all => true,
    NoteFilter.open => !note.isDone,
    NoteFilter.due => note.dueDate != null && !note.isDone,
    NoteFilter.done => note.isDone,
    NoteFilter.pinned => note.isPinned,
  };
}
