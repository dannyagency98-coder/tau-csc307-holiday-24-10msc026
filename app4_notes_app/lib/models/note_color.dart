import 'package:material_ui/material_ui.dart';

enum NoteColor {
  butter('Butter', Color(0xFFFFE08A)),
  coral('Coral', Color(0xFFFFBFA8)),
  mint('Mint', Color(0xFFBCE3C5)),
  sky('Sky', Color(0xFFBBD9F7)),
  lilac('Lilac', Color(0xFFDACBF5)),
  cream('Cream', Color(0xFFF1E6D0));

  const NoteColor(this.label, this.paper);

  factory NoteColor.fromName(String? name) {
    return NoteColor.values.asNameMap()[name] ?? NoteColor.butter;
  }

  final String label;
  final Color paper;
}
