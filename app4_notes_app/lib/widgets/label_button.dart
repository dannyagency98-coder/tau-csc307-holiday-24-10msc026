import 'package:material_ui/material_ui.dart';

import '../models/note_label.dart';
import 'choice_sheet.dart';
import 'paper_button.dart';

Future<NoteLabel?> pickLabel(BuildContext context, {NoteLabel? selected}) {
  return showChoiceSheet(
    context,
    title: 'Choose a label',
    selected: selected,
    choices: [
      for (final label in NoteLabel.values)
        (value: label, icon: label.icon, label: label.title),
    ],
  );
}

class LabelButton extends StatelessWidget {
  const LabelButton({super.key, required this.label, required this.onChanged});

  final NoteLabel? label;
  final ValueChanged<NoteLabel?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await pickLabel(context, selected: label);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = label;
    return PaperButton(
      icon: current?.icon ?? Icons.label_rounded,
      label: current?.title ?? 'Add label',
      onPressed: () => _pick(context),
      removeTooltip: 'Remove label',
      onRemove: current == null ? null : () => onChanged(null),
    );
  }
}
