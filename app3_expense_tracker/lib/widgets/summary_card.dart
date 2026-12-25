import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';
import 'animated_number.dart';
import 'engraved_pattern.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.income,
    required this.expenses,
    required this.balance,
    required this.budget,
    required this.onEditBudget,
  });

  static const _background = Color(0xFF7A1F4B);
  static const _track = Color(0xFF581234);
  static const _muted = Color(0xFFF0C9DA);
  static const _accent = Color(0xFFFFB88A);

  final double income;
  final double expenses;
  final double balance;
  final double? budget;
  final VoidCallback onEditBudget;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x597A1F4B),
            blurRadius: 32,
            spreadRadius: -8,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EngravedPattern()),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Remaining balance',
                  style: TextStyle(color: _muted, fontSize: 15),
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
                        fontSize: 48,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _Amount(label: 'Income', amount: income),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _Amount(label: 'Expenses', amount: expenses),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFF9C4A71)),
                const SizedBox(height: 8),
                _BudgetSection(
                  budget: budget,
                  expenses: expenses,
                  onEdit: onEditBudget,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.amount});

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: SummaryCard._muted, fontSize: 14),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            Formatters.money(amount),
            key: Key('total-${label.toLowerCase()}'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetSection extends StatelessWidget {
  const _BudgetSection({
    required this.budget,
    required this.expenses,
    required this.onEdit,
  });

  final double? budget;
  final double expenses;
  final VoidCallback onEdit;

  String _status(double limit) {
    final left = limit - expenses;
    return left >= 0
        ? '${Formatters.money(left)} left of ${Formatters.money(limit)} budget'
        : '${Formatters.money(-left)} over your ${Formatters.money(limit)} budget';
  }

  @override
  Widget build(BuildContext context) {
    final limit = budget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              limit == null ? 'No spending budget yet' : _status(limit),
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                foregroundColor: SummaryCard._accent,
                textStyle: const TextStyle(
                  fontFamily: 'Bricolage Grotesque',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(limit == null ? 'Set budget' : 'Edit'),
            ),
          ],
        ),
        if (limit != null) ...[
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: AnimatedNumber(
              value: (expenses / limit).clamp(0, 1).toDouble(),
              builder: (context, value) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: SummaryCard._accent,
                backgroundColor: SummaryCard._track,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
