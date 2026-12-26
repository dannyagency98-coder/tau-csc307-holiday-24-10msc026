import 'package:material_ui/material_ui.dart';

import '../models/note_template.dart';
import '../theme/app_theme.dart';
import 'paper_button.dart';

class TemplatePicker extends StatelessWidget {
  const TemplatePicker({super.key, required this.onSelected});

  final ValueChanged<NoteTemplate> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Start from a template',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final template in NoteTemplate.values)
              PaperButton(
                icon: template.icon,
                label: template.name,
                onPressed: () => onSelected(template),
              ),
          ],
        ),
      ],
    );
  }
}
