import 'package:material_ui/material_ui.dart';

import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import 'account_strip.dart';
import 'amount_privacy.dart';
import 'animated_number.dart';
import 'header_tile.dart';
import 'week_chart.dart';

class BalanceHeader extends StatelessWidget {
  const BalanceHeader({
    super.key,
    required this.store,
    required this.selectedDay,
    required this.isHidden,
    required this.onDaySelected,
    required this.onToggleHidden,
    required this.onOpenAccounts,
    required this.onOpenBudget,
    required this.onOpenSavings,
  });

  final BudgetStore store;
  final DateTime? selectedDay;
  final bool isHidden;
  final ValueChanged<DateTime?> onDaySelected;
  final VoidCallback onToggleHidden;
  final VoidCallback onOpenAccounts;
  final VoidCallback onOpenBudget;
  final VoidCallback onOpenSavings;

  @override
  Widget build(BuildContext context) {
    final balance = store.balance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Flexible(
                child: Text(
                  'Remaining balance',
                  style: TextStyle(color: AppColors.rose, fontSize: 16),
                ),
              ),
              IconButton(
                tooltip: isHidden ? 'Show amounts' : 'Hide amounts',
                color: AppColors.rose,
                onPressed: onToggleHidden,
                icon: Icon(
                  isHidden
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 20,
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AnimatedNumber(
              value: balance,
              builder: (context, value) => Text(
                AmountPrivacy.money(
                  context,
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
          const SizedBox(height: 20),
          AccountStrip(store: store, onTap: onOpenAccounts),
          WeekChart(
            store: store,
            selectedDay: selectedDay,
            onSelected: onDaySelected,
          ),
          const SizedBox(height: 20),
          _buildTiles(context),
        ],
      ),
    );
  }

  Widget _buildTiles(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildBudgetTile(context)),
          const SizedBox(width: 12),
          Expanded(child: _buildGoalTile(context)),
        ],
      ),
    );
  }

  Widget _buildBudgetTile(BuildContext context) {
    final limit = store.budget;
    if (limit == null) {
      return HeaderTile(
        icon: Icons.speed_rounded,
        title: 'Set a budget',
        detail: 'For every month',
        progress: null,
        onTap: onOpenBudget,
      );
    }
    final spent = store.spentThisMonth;
    final allowance = store.dailyAllowance(now: DateTime.now()) ?? 0;
    final left = limit - spent;
    return HeaderTile(
      icon: left >= 0 ? Icons.speed_rounded : Icons.warning_amber_rounded,
      title: left >= 0
          ? '${AmountPrivacy.money(context, left)} left'
          : '${AmountPrivacy.money(context, -left)} over',
      detail: allowance > 0
          ? '${AmountPrivacy.money(context, allowance.floorToDouble())} a day'
          : 'For this month',
      progress: spent / limit,
      onTap: onOpenBudget,
    );
  }

  Widget _buildGoalTile(BuildContext context) {
    final goal = store.goal;
    if (goal == null) {
      return HeaderTile(
        icon: Icons.savings_rounded,
        title: 'Set a goal',
        detail: 'Start saving',
        progress: null,
        onTap: onOpenSavings,
      );
    }
    return HeaderTile(
      icon: Icons.savings_rounded,
      title: '${AmountPrivacy.money(context, goal.saved)} saved',
      detail: goal.name,
      progress: goal.progress,
      onTap: onOpenSavings,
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
              text: AmountPrivacy.money(context, amount),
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
