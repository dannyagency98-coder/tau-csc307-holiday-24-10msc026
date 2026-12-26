import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';

class DoneCheckbox extends StatelessWidget {
  const DoneCheckbox({super.key, required this.note, required this.onToggled});

  final Note note;
  final VoidCallback onToggled;

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      value: note.isDone,
      onChanged: (_) {
        HapticFeedback.selectionClick();
        onToggled();
      },
      shape: const CircleBorder(),
      side: const BorderSide(color: AppColors.ink, width: 2),
      activeColor: AppColors.ink,
      checkColor: note.color.paper,
      semanticLabel: 'Mark ${note.title} as done',
    );
  }
}
