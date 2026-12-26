enum NoteLayout {
  boxes,
  list;

  factory NoteLayout.fromName(String? name) {
    return values.asNameMap()[name] ?? NoteLayout.boxes;
  }
}
