import 'package:material_ui/material_ui.dart';

import '../models/repeating_transaction.dart';

class RepeatPicker extends StatelessWidget {
  const RepeatPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final RepeatInterval? selected;
  final ValueChanged<RepeatInterval?> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Repeat',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        SegmentedButton<RepeatInterval?>(
          showSelectedIcon: false,
          segments: [
            const ButtonSegment(value: null, label: Text('Never')),
            for (final interval in RepeatInterval.values)
              ButtonSegment(
                value: interval,
                label: Text(interval.label, maxLines: 1),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (selection) => onSelected(selection.first),
        ),
        if (selected != null) ...[
          const SizedBox(height: 8),
          Text(
            'It will be added for you when it is due.',
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
