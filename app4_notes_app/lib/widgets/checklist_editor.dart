import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';
import '../theme/app_theme.dart';
import 'paper_button.dart';

class ChecklistDraft {
  ChecklistDraft({ChecklistItem item = const ChecklistItem(text: '')})
    : controller = TextEditingController(text: item.text),
      isDone = item.isDone;

  final TextEditingController controller;
  final FocusNode focusNode = FocusNode();
  bool isDone;

  ChecklistItem toItem() {
    return ChecklistItem(text: controller.text.trim(), isDone: isDone);
  }

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}

class ChecklistEditor extends StatelessWidget {
  const ChecklistEditor({
    super.key,
    required this.drafts,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
  });

  final List<ChecklistDraft> drafts;
  final VoidCallback onChanged;
  final VoidCallback onAdd;
  final ValueChanged<ChecklistDraft> onRemove;

  @override
  Widget build(BuildContext context) {
    if (drafts.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: PaperButton(
          icon: Icons.checklist_rounded,
          label: 'Add a checklist',
          onPressed: onAdd,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final draft in drafts)
          _ChecklistRow(
            key: ObjectKey(draft),
            draft: draft,
            onChanged: onChanged,
            onSubmitted: onAdd,
            onRemove: () => onRemove(draft),
          ),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.ink,
            textStyle: const TextStyle(
              fontFamily: 'Bricolage Grotesque',
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add item'),
        ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onSubmitted,
    required this.onRemove,
  });

  final ChecklistDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: draft.isDone,
          onChanged: (value) {
            HapticFeedback.selectionClick();
            draft.isDone = value ?? false;
            onChanged();
          },
          side: const BorderSide(color: AppColors.ink, width: 2),
          activeColor: AppColors.ink,
          checkColor: Colors.white,
        ),
        Expanded(
          child: TextField(
            controller: draft.controller,
            focusNode: draft.focusNode,
            onChanged: (_) => onChanged(),
            onSubmitted: (_) => onSubmitted(),
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(80)],
            cursorColor: AppColors.ink,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              decoration: draft.isDone ? TextDecoration.lineThrough : null,
            ),
            decoration: const InputDecoration(
              filled: false,
              isDense: true,
              hintText: 'List item',
              hintStyle: TextStyle(color: AppColors.inkSoft),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Remove item',
          color: AppColors.inkSoft,
          onPressed: onRemove,
          icon: const Icon(Icons.close_rounded, size: 20),
        ),
      ],
    );
  }
}
