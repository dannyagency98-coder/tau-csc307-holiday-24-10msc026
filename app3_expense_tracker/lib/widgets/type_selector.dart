import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';

class TypeSelector extends StatelessWidget {
  const TypeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final TransactionType? selected;
  final ValueChanged<TransactionType?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<TransactionType?>(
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
        selected: {selected},
        onSelectionChanged: (selection) => onSelected(selection.first),
      ),
    );
  }
}
