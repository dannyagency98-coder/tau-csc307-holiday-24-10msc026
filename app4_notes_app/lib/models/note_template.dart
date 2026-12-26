import 'package:material_ui/material_ui.dart';

import 'note_color.dart';
import 'note_label.dart';

enum NoteTemplate {
  lecture(
    name: 'Lecture notes',
    icon: Icons.co_present_rounded,
    title: 'Lecture: ',
    body: '# Topic\n\n# Key points\n• \n\n# Questions to ask\n• ',
    color: NoteColor.sky,
    label: NoteLabel.school,
  ),
  assignment(
    name: 'Assignment',
    icon: Icons.assignment_rounded,
    title: 'Assignment: ',
    items: ['Read the question', 'Do the research', 'Write it', 'Submit it'],
    color: NoteColor.coral,
    label: NoteLabel.school,
  ),
  exam(
    name: 'Exam plan',
    icon: Icons.school_rounded,
    title: 'Exam: ',
    body: '# Topics to revise\n• \n\n# Past questions\n• ',
    color: NoteColor.butter,
    label: NoteLabel.school,
  ),
  shopping(
    name: 'Shopping list',
    icon: Icons.shopping_basket_rounded,
    title: 'Shopping',
    items: [''],
    color: NoteColor.mint,
    label: NoteLabel.shopping,
  ),
  packing(
    name: 'Packing list',
    icon: Icons.luggage_rounded,
    title: 'Packing',
    items: ['Clothes', 'Toiletries', 'Charger', 'School ID card'],
    color: NoteColor.lilac,
    label: NoteLabel.personal,
  ),
  meeting(
    name: 'Group meeting',
    icon: Icons.groups_rounded,
    title: 'Meeting: ',
    body: '# Who came\n• \n\n# What we agreed\n• \n\n# Who does what\n• ',
    color: NoteColor.cream,
    label: NoteLabel.work,
  );

  const NoteTemplate({
    required this.name,
    required this.icon,
    required this.title,
    required this.color,
    required this.label,
    this.body = '',
    this.items = const [],
  });

  final String name;
  final IconData icon;
  final String title;
  final String body;
  final List<String> items;
  final NoteColor color;
  final NoteLabel label;
}
