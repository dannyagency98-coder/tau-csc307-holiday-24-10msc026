import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../utils/timestamp.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: note.isDone,
                onChanged: (_) => onToggleDone(),
                shape: const CircleBorder(),
                semanticLabel: 'Mark ${note.title} as done',
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: note.isDone
                              ? scheme.onSurfaceVariant
                              : scheme.onSurface,
                          decoration: note.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (note.body.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          note.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        formatTimestamp(note.updatedAt),
                        style: TextStyle(fontSize: 13, color: scheme.primary),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: note.isPinned ? 'Unpin' : 'Pin',
                onPressed: onTogglePinned,
                icon: Icon(
                  note.isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  size: 20,
                  color: note.isPinned
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
