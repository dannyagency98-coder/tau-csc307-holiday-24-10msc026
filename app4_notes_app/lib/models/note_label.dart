import 'package:material_ui/material_ui.dart';

enum NoteLabel {
  school('School', Icons.school_rounded),
  personal('Personal', Icons.person_rounded),
  work('Work', Icons.work_rounded),
  shopping('Shopping', Icons.shopping_basket_rounded),
  ideas('Ideas', Icons.lightbulb_rounded);

  const NoteLabel(this.title, this.icon);

  final String title;
  final IconData icon;

  static NoteLabel? fromName(String? name) => values.asNameMap()[name];
}
