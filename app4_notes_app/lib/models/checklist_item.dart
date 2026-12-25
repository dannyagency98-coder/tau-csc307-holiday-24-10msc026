class ChecklistItem {
  const ChecklistItem({required this.text, this.isDone = false});

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      text: json['text'] as String,
      isDone: json['isDone'] as bool? ?? false,
    );
  }

  final String text;
  final bool isDone;

  ChecklistItem copyWith({String? text, bool? isDone}) {
    return ChecklistItem(
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'isDone': isDone};
}
