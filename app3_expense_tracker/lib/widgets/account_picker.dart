import 'package:material_ui/material_ui.dart';

import '../models/account.dart';

class AccountPicker extends StatelessWidget {
  const AccountPicker({
    super.key,
    required this.title,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final Account selected;
  final ValueChanged<Account> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        SegmentedButton<Account>(
          showSelectedIcon: false,
          segments: [
            for (final account in Account.values)
              ButtonSegment(
                value: account,
                label: Text(account.label, maxLines: 1),
              ),
          ],
          selected: {selected},
          onSelectionChanged: (selection) => onSelected(selection.first),
        ),
      ],
    );
  }
}
