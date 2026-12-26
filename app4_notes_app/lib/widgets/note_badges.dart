import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../utils/due_date.dart';
import 'paper_badge.dart';

class NoteBadges extends StatelessWidget {
  const NoteBadges({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final Note(:dueDate, :label, :isDone) = note;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (dueDate != null)
          PaperBadge(
            icon: note.repeat == null
                ? Icons.event_rounded
                : Icons.repeat_rounded,
            label: formatDueBadge(dueDate, isDone: isDone),
            isStrong: !isDone && dueStatus(dueDate) != DueStatus.upcoming,
          ),
        if (label != null) PaperBadge(icon: label.icon, label: label.title),
      ],
    );
  }
}
