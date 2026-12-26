import 'package:material_ui/material_ui.dart';

import '../models/student.dart';

class BloodGroupPicker extends StatelessWidget {
  const BloodGroupPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Blood group',
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final group in Student.bloodGroups)
              ChoiceChip(
                showCheckmark: false,
                label: Text(group),
                selected: group == selected,
                onSelected: (isSelected) => onSelected(isSelected ? group : ''),
              ),
          ],
        ),
      ],
    );
  }
}
