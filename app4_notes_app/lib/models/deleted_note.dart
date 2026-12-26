import 'note.dart';

class DeletedNote {
  const DeletedNote({required this.note, required this.deletedAt});

  factory DeletedNote.fromJson(Map<String, dynamic> json) {
    return DeletedNote(
      note: Note.fromJson(json['note'] as Map<String, dynamic>),
      deletedAt: DateTime.parse(json['deletedAt'] as String),
    );
  }

  static const keptDays = 30;

  final Note note;
  final DateTime deletedAt;

  int daysLeft(DateTime now) => keptDays - now.difference(deletedAt).inDays;

  Map<String, dynamic> toJson() {
    return {'note': note.toJson(), 'deletedAt': deletedAt.toIso8601String()};
  }
}
