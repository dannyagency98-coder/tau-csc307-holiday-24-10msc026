import 'checklist_item.dart';
import 'note_color.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.color = NoteColor.butter,
    this.checklist = const [],
    this.dueDate,
    this.isPinned = false,
    this.isDone = false,
  });

  factory Note.create({
    required String title,
    required String body,
    NoteColor color = NoteColor.butter,
    List<ChecklistItem> checklist = const [],
    DateTime? dueDate,
    bool isPinned = false,
  }) {
    final now = DateTime.now();
    return Note(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
      color: color,
      checklist: checklist,
      dueDate: dueDate,
      isPinned: isPinned,
    );
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      color: NoteColor.fromName(json['color'] as String?),
      checklist: (json['checklist'] as List<dynamic>? ?? [])
          .map((item) => ChecklistItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
      isPinned: json['isPinned'] as bool? ?? false,
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final NoteColor color;
  final List<ChecklistItem> checklist;
  final DateTime? dueDate;
  final bool isPinned;
  final bool isDone;

  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    NoteColor? color,
    List<ChecklistItem>? checklist,
    DateTime? Function()? dueDate,
    bool? isPinned,
    bool? isDone,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      color: color ?? this.color,
      checklist: checklist ?? this.checklist,
      dueDate: dueDate == null ? this.dueDate : dueDate(),
      isPinned: isPinned ?? this.isPinned,
      isDone: isDone ?? this.isDone,
    );
  }

  bool contains(String query) {
    final term = query.trim().toLowerCase();
    return title.toLowerCase().contains(term) ||
        body.toLowerCase().contains(term) ||
        checklist.any((item) => item.text.toLowerCase().contains(term));
  }

  Note withItemToggled(int index) {
    return copyWith(
      checklist: [
        for (final (position, item) in checklist.indexed)
          position == index ? item.copyWith(isDone: !item.isDone) : item,
      ],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'color': color.name,
      'checklist': checklist.map((item) => item.toJson()).toList(),
      'dueDate': dueDate?.toIso8601String(),
      'isPinned': isPinned,
      'isDone': isDone,
    };
  }
}
