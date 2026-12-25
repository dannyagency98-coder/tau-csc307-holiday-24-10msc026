import 'package:material_ui/material_ui.dart';

import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'animated_number.dart';
import 'week_chart.dart';

class BalanceHeader extends StatelessWidget {
  const BalanceHeader({
    super.key,
    required this.store,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onEditBudget,
  });

  final BudgetStore store;
  final DateTime? selectedDay;
  final ValueChanged<DateTime?> onDaySelected;
  final VoidCallback onEditBudget;

  @override
  Widget build(BuildContext context) {
    final balance = store.balance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Remaining balance',
            style: TextStyle(color: AppColors.rose, fontSize: 16),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedNumber(
              value: balance,
              builder: (context, value) => Text(
                Formatters.money(
                  value == balance ? value : value.roundToDouble(),
                ),
                key: const Key('balance'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Flow(
                icon: Icons.south_west_rounded,
                label: 'Income',
                amount: store.totalIncome,
              ),
              _Flow(
                icon: Icons.north_east_rounded,
                label: 'Expenses',
                amount: store.totalExpenses,
              ),
            ],
          ),
          const SizedBox(height: 24),
          WeekChart(
            store: store,
            selectedDay: selectedDay,
            onSelected: onDaySelected,
          ),
          const SizedBox(height: 16),
          _BudgetMeter(
            budget: store.budget,
            spent: store.totalExpenses,
            onEdit: onEditBudget,
          ),
        ],
      ),
    );
  }
}

class _Flow extends StatelessWidget {
  const _Flow({required this.icon, required this.label, required this.amount});

  final IconData icon;
  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.peach, size: 20, semanticLabel: label),
        const SizedBox(width: 6),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: Formatters.money(amount),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              children: [
                TextSpan(
                  text: '  $label',
                  style: const TextStyle(
                    color: AppColors.rose,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetMeter extends StatelessWidget {
  const _BudgetMeter({
    required this.budget,
    required this.spent,
    required this.onEdit,
  });

  final double? budget;
  final double spent;
  final VoidCallback onEdit;

  String _status(double limit) {
    final left = limit - spent;
    return left >= 0
        ? '${Formatters.money(left)} left of ${Formatters.money(limit)} budget'
        : '${Formatters.money(-left)} over your ${Formatters.money(limit)} budget';
  }

  @override
  Widget build(BuildContext context) {
    final limit = budget;
    return Material(
      color: AppColors.plumDeep,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      limit == null ? 'Set a spending budget' : _status(limit),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    limit == null ? Icons.add_rounded : Icons.edit_rounded,
                    color: AppColors.peach,
                    size: 20,
                  ),
                ],
              ),
              if (limit != null) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AnimatedNumber(
                    value: (spent / limit).clamp(0, 1).toDouble(),
                    builder: (context, value) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: AppColors.peach,
                      backgroundColor: AppColors.plum,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
