import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../state/budget_store.dart';
import '../utils/category_colors.dart';
import 'amount_privacy.dart';
import 'category_badge.dart';
import 'share_bar.dart';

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

  static const _width = 116.0;
  static const _baseHeight = 104.0;
  static const _textHeight = 44.0;

  final TransactionCategory category;
  final double total;
  final double share;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = category.colorIn(scheme);
    final textScaler = MediaQuery.textScalerOf(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${category.label}, ${AmountPrivacy.money(context, total)}, '
          '${(share * 100).round()} percent',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: isSelected ? color : scheme.outlineVariant,
            width: isSelected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: _width,
            height: _baseHeight + textScaler.scale(_textHeight),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryBadge(category: category, size: 36),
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
                      AmountPrivacy.money(context, total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ShareBar(share: share, height: 6, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
