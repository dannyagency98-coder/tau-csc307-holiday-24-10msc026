import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';
import '../utils/note_format.dart';
import '../utils/timestamp.dart';
import 'checklist_preview.dart';
import 'done_checkbox.dart';
import 'note_badges.dart';
import 'pin_button.dart';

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
                PinButton(isPinned: note.isPinned, onPressed: onTogglePinned),
              ],
            ),
            if (note.body.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text.rich(
                  NoteFormat.build(
                    note.body,
                    showMarks: false,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  maxLines: note.isDone ? 2 : 8,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (note.checklist.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ChecklistPreview(note: note, onToggle: onToggleItem),
              ),
            if (note.dueDate != null || note.label != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: NoteBadges(note: note),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              child: Row(
                children: [
                  DoneCheckbox(note: note, onToggled: onToggleDone),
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
