import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/category_colors.dart';
import '../utils/category_icons.dart';

class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.type,
    required this.selected,
    required this.onSelected,
  });

  final TransactionType type;
  final TransactionCategory selected;
  final ValueChanged<TransactionCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final category in TransactionCategory.forType(type))
          Expanded(
            child: _CategoryOption(
              category: category,
              isSelected: category == selected,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(category);
              },
            ),
          ),
      ],
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final TransactionCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = category.colorIn(scheme);
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isSelected ? color : scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected ? color : scheme.outlineVariant,
                ),
              ),
              child: Icon(
                category.icon,
                color: isSelected ? scheme.surfaceContainer : color,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  category.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
