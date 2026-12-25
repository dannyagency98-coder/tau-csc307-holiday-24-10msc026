import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';

class ChecklistPreview extends StatelessWidget {
  const ChecklistPreview({
    super.key,
    required this.note,
    required this.onToggle,
  });

  static const maxItems = 4;

  final Note note;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final hiddenCount = note.checklist.length - maxItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in note.checklist.take(maxItems).indexed)
          Semantics(
            checked: item.isDone,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onToggle(index);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),
                child: Row(
                  children: [
                    Icon(
                      item.isDone
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 20,
                      color: AppColors.ink,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: item.isDone
                              ? AppColors.inkSoft
                              : AppColors.ink,
                          fontSize: 15,
                          decoration: item.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (hiddenCount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              '$hiddenCount more',
              style: const TextStyle(color: AppColors.inkSoft, fontSize: 14),
            ),
          ),
      ],
    );
  }
}
