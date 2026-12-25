import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../models/transaction_filter.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.filter, required this.onChanged});

  final TransactionFilter filter;
  final ValueChanged<TransactionFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final type = filter.type;
    final categories = type == null
        ? TransactionCategory.values
        : TransactionCategory.forType(type);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<TransactionType?>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: null, label: Text('All')),
            ButtonSegment(
              value: TransactionType.expense,
              label: Text('Expense', maxLines: 1),
            ),
            ButtonSegment(
              value: TransactionType.income,
              label: Text('Income', maxLines: 1),
            ),
          ],
          selected: {type},
          onSelectionChanged: (selection) {
            onChanged(TransactionFilter(type: selection.first));
          },
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final category in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category.label),
                    selected: filter.category == category,
                    onSelected: (selected) => onChanged(
                      TransactionFilter(
                        type: type,
                        category: selected ? category : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
