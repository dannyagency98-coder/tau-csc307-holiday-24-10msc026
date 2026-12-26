import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../state/budget_store.dart';
import '../utils/formatters.dart';
import '../widgets/allowance_card.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/limit_card.dart';
import '../widgets/plum_app_bar.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, required this.store});

  final BudgetStore store;

  Future<void> _edit(
    BuildContext context, {
    required String title,
    required double? current,
    required ValueChanged<double?> onSaved,
  }) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => BudgetDialog(title: title, current: current),
    );
    if (amount == null) return;
    onSaved(amount == BudgetDialog.cleared ? null : amount);
  }

  List<Widget> _buildAllowance(DateTime now) {
    final allowance = store.dailyAllowance(now: now);
    if (allowance == null) return const [];
    return [
      AllowanceCard(
        allowance: allowance,
        daysLeft: BudgetStore.daysLeftInMonth(now),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PlumAppBar(title: 'Budgets'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                ..._buildAllowance(DateTime.now()),
                _Heading(Formatters.month(DateTime.now())),
                LimitCard(
                  icon: Icons.speed_rounded,
                  title: 'Everything',
                  spent: store.spentThisMonth,
                  limit: store.budget,
                  onTap: () => _edit(
                    context,
                    title: 'Monthly budget',
                    current: store.budget,
                    onSaved: store.setBudget,
                  ),
                ),
                const SizedBox(height: 16),
                const _Heading('By category'),
                for (final category in TransactionCategory.forType(
                  TransactionType.expense,
                ))
                  LimitCard.category(
                    category: category,
                    spent: store.spentThisMonthOn(category),
                    limit: store.limitFor(category),
                    onTap: () => _edit(
                      context,
                      title: '${category.label} limit',
                      current: store.limitFor(category),
                      onSaved: (limit) => store.setLimit(category, limit),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      ),
    );
  }
}
