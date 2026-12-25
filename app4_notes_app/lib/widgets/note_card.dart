import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';
import '../utils/timestamp.dart';
import 'checklist_preview.dart';
import 'due_badge.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onToggleDone,
    required this.onTogglePinned,
    required this.onToggleItem,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onToggleDone;
  final VoidCallback onTogglePinned;
  final ValueChanged<int> onToggleItem;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: note.color.paper,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 14),
                    child: Text(
                      note.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        decoration: note.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: note.isPinned ? 'Unpin' : 'Pin',
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onTogglePinned();
                  },
                  icon: Icon(
                    note.isPinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                    size: 20,
                    color: note.isPinned ? AppColors.ink : AppColors.inkSoft,
                  ),
                ),
              ],
            ),
            if (note.body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text(
                  note.body,
                  maxLines: note.isDone ? 2 : 8,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ),
            if (note.checklist.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ChecklistPreview(note: note, onToggle: onToggleItem),
              ),
            if (note.dueDate case final dueDate?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DueBadge(dueDate: dueDate, isDone: note.isDone),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              child: Row(
                children: [
                  Checkbox(
                    value: note.isDone,
                    onChanged: (_) {
                      HapticFeedback.selectionClick();
                      onToggleDone();
                    },
                    shape: const CircleBorder(),
                    side: const BorderSide(color: AppColors.ink, width: 2),
                    activeColor: AppColors.ink,
                    checkColor: note.color.paper,
                    semanticLabel: 'Mark ${note.title} as done',
                  ),
                  Expanded(
                    child: Text(
                      formatShortTimestamp(note.updatedAt),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
