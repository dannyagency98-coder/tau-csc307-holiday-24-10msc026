import 'package:material_ui/material_ui.dart';

import '../models/note_repeat.dart';
import 'choice_sheet.dart';
import 'paper_button.dart';

class RepeatButton extends StatelessWidget {
  const RepeatButton({
    super.key,
    required this.repeat,
    required this.onChanged,
  });

  final NoteRepeat? repeat;
  final ValueChanged<NoteRepeat?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showChoiceSheet(
      context,
      title: 'How often?',
      selected: repeat,
      choices: [
        for (final option in NoteRepeat.values)
          (value: option, icon: Icons.repeat_rounded, label: option.label),
      ],
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return PaperButton(
      icon: Icons.repeat_rounded,
      label: repeat?.label ?? 'Repeat',
      onPressed: () => _pick(context),
      removeTooltip: 'Stop repeating',
      onRemove: repeat == null ? null : () => onChanged(null),
    );
  }
}
