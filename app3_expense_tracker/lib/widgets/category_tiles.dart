import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../state/budget_store.dart';
import '../utils/category_icons.dart';
import '../utils/formatters.dart';
import 'animated_number.dart';

class CategoryTiles extends StatelessWidget {
  const CategoryTiles({
    super.key,
    required this.store,
    required this.type,
    required this.selected,
    required this.onSelected,
  });

  final BudgetStore store;
  final TransactionType type;
  final TransactionCategory? selected;
  final ValueChanged<TransactionCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final typeTotal = type == TransactionType.income
        ? store.totalIncome
        : store.totalExpenses;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final category in TransactionCategory.forType(type))
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _CategoryTile(
                category: category,
                total: store.totalFor(category),
                share: typeTotal == 0
                    ? 0
                    : store.totalFor(category) / typeTotal,
                isSelected: category == selected,
                onTap: () => onSelected(category == selected ? null : category),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.total,
    required this.share,
    required this.isSelected,
    required this.onTap,
  });

  static const _size = Size(116, 136);

  final TransactionCategory category;
  final double total;
  final double share;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${category.label}, ${Formatters.money(total)}, '
          '${(share * 100).round()} percent',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.fromSize(
            size: _size,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(category.icon, color: scheme.primary),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      category.label,
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Formatters.money(total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ShareBar(share: share),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: AnimatedNumber(
        value: share,
        builder: (context, value) => LinearProgressIndicator(
          value: value,
          minHeight: 6,
          color: scheme.primary,
          backgroundColor: scheme.primary.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}
