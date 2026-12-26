import 'package:material_ui/material_ui.dart';

import '../models/note_filter.dart';
import '../models/note_label.dart';
import '../state/note_store.dart';

class NoteFilterBar extends StatelessWidget {
  const NoteFilterBar({
    super.key,
    required this.store,
    required this.filter,
    required this.label,
    required this.onFilterChanged,
    required this.onLabelChanged,
  });

  final NoteStore store;
  final NoteFilter filter;
  final NoteLabel? label;
  final ValueChanged<NoteFilter> onFilterChanged;
  final ValueChanged<NoteLabel?> onLabelChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labels = store.labels;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [
          for (final option in NoteFilter.values)
            ChoiceChip(
              showCheckmark: false,
              label: Text('${option.label} ${store.count(option)}'),
              selected: filter == option,
              onSelected: (_) => onFilterChanged(option),
            ),
          if (labels.isNotEmpty)
            Container(width: 1, height: 24, color: scheme.outlineVariant),
          for (final option in labels)
            ChoiceChip(
              showCheckmark: false,
              avatar: Icon(
                option.icon,
                size: 18,
                color: label == option
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
              label: Text('${option.title} ${store.countLabel(option)}'),
              selected: label == option,
              onSelected: (isSelected) {
                onLabelChanged(isSelected ? option : null);
              },
            ),
        ],
      ),
    );
  }
}
