import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../utils/due_date.dart';
import '../utils/note_format.dart';
import '../utils/timestamp.dart';
import 'done_checkbox.dart';
import 'pin_button.dart';

class NoteRow extends StatelessWidget {
  const NoteRow({
    super.key,
    required this.note,
    required this.onTap,
    required this.onToggleDone,
    required this.onTogglePinned,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;
  final VoidCallback onTogglePinned;

  String get _summary {
    if (note.checklist.isEmpty) {
      return NoteFormat.plain(note.body).replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    final ticked = note.checklist.where((item) => item.isDone).length;
    return '$ticked of ${note.checklist.length} ticked';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: note.color.paper,
                child: DoneCheckbox(note: note, onToggled: onToggleDone),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          decoration: note.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (_summary.isNotEmpty)
                        Text(
                          _summary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 6),
                      _NoteFacts(note: note),
                    ],
                  ),
                ),
              ),
              Center(
                child: PinButton(
                  isPinned: note.isPinned,
                  onPressed: onTogglePinned,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteFacts extends StatelessWidget {
  const _NoteFacts({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Note(:dueDate, :label, :isDone) = note;
    final isUrgent =
        dueDate != null && !isDone && dueStatus(dueDate) != DueStatus.upcoming;

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        if (dueDate != null)
          _Fact(
            icon: note.repeat == null
                ? Icons.event_rounded
                : Icons.repeat_rounded,
            text: formatDueBadge(dueDate, isDone: isDone),
            color: isUrgent ? scheme.error : scheme.onSurfaceVariant,
          ),
        if (label != null)
          _Fact(
            icon: label.icon,
            text: label.title,
            color: scheme.onSurfaceVariant,
          ),
        if (dueDate == null)
          _Fact(
            icon: Icons.schedule_rounded,
            text: formatShortTimestamp(note.updatedAt),
            color: scheme.onSurfaceVariant,
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
