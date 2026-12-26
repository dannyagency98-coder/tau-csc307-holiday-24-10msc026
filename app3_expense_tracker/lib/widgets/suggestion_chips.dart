import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/category_colors.dart';
import '../utils/category_icons.dart';
import '../utils/formatters.dart';

class SuggestionChips extends StatelessWidget {
  const SuggestionChips({
    super.key,
    required this.suggestions,
    required this.onSelected,
  });

  final List<Transaction> suggestions;
  final ValueChanged<Transaction> onSelected;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 600;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Use again',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Focus(
          canRequestFocus: false,
          descendantsAreTraversable: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: isWide ? Clip.hardEdge : Clip.none,
            child: Row(
              spacing: 8,
              children: [
                for (final item in suggestions)
                  ActionChip(
                    avatar: Icon(
                      item.category.icon,
                      size: 18,
                      color: item.category.colorIn(scheme),
                    ),
                    label: Text(
                      '${item.title}, ${Formatters.money(item.amount)}',
                    ),
                    onPressed: () => onSelected(item),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
