import 'package:material_ui/material_ui.dart';

import '../models/unit_category.dart';
import '../theme/app_theme.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final UnitCategory selected;
  final ValueChanged<UnitCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<UnitCategory>(
        showSelectedIcon: false,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8),
          ),
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? Colors.white
                : AppColors.cobaltDeep,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? AppColors.cobalt
                : AppColors.sky,
          ),
        ),
        segments: [
          for (final category in UnitCategory.values)
            ButtonSegment(
              value: category,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(category.label, maxLines: 1),
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onSelected(selection.first),
      ),
    );
  }
}
