import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/category_colors.dart';
import '../utils/category_icons.dart';
import '../utils/formatters.dart';
import 'icon_badge.dart';
import 'share_bar.dart';

class LimitCard extends StatelessWidget {
  const LimitCard({
    super.key,
    required this._icon,
    required this.title,
    required this.spent,
    required this.limit,
    required this.onTap,
  }) : _category = null;

  LimitCard.category({
    super.key,
    required TransactionCategory category,
    required this.spent,
    required this.limit,
    required this.onTap,
  }) : _icon = category.icon,
       _category = category,
       title = category.label;

  final IconData _icon;
  final TransactionCategory? _category;
  final String title;
  final double spent;
  final double? limit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maximum = limit;
    final isOver = maximum != null && spent > maximum;
    final color = isOver
        ? scheme.error
        : _category?.colorIn(scheme) ?? scheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconBadge(icon: _icon, color: color, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _summary,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isOver ? color : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (maximum != null) ...[
                  const SizedBox(height: 12),
                  ShareBar(share: spent / maximum, height: 8, color: color),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${Formatters.money(spent)} of '
                      '${Formatters.money(maximum)} spent',
                      style: TextStyle(
                        fontSize: 15,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _summary {
    final maximum = limit;
    if (maximum == null) return 'Set a limit';
    final left = maximum - spent;
    return left >= 0
        ? '${Formatters.money(left)} left'
        : '${Formatters.money(-left)} over';
  }
}
