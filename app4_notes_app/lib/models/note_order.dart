import 'note.dart';

enum NoteOrder {
  edited('Last edited'),
  created('Newest first'),
  title('Title A to Z'),
  due('Due date');

  const NoteOrder(this.label);

  factory NoteOrder.fromName(String? name) {
    return values.asNameMap()[name] ?? NoteOrder.edited;
  }

  final String label;

  int compare(Note a, Note b) => switch (this) {
    NoteOrder.edited => b.updatedAt.compareTo(a.updatedAt),
    NoteOrder.created => b.createdAt.compareTo(a.createdAt),
    NoteOrder.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    NoteOrder.due => _compareDue(a, b),
  };

  static int _compareDue(Note a, Note b) {
    final (first, second) = (a.dueDate, b.dueDate);
    if (first == null && second == null) {
      return NoteOrder.edited.compare(a, b);
    }
    if (first == null) return 1;
    if (second == null) return -1;
    return first.compareTo(second);
  }
}
