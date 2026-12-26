import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/debt.dart';
import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/debt_card.dart';
import '../widgets/debt_sheet.dart';
import '../widgets/form_sheet.dart';
import '../widgets/plum_app_bar.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key, required this.store});

  final BudgetStore store;

  Future<void> _edit(BuildContext context, [Debt? debt]) async {
    final result = await showFormSheet<Debt>(context, DebtSheet(debt: debt));
    if (result != null) await store.saveDebt(result);
  }

  void _toggle(Debt debt) {
    HapticFeedback.selectionClick();
    store.saveDebt(debt.withSettled(!debt.isSettled));
  }

  void _remove(BuildContext context, Debt debt) {
    store.removeDebt(debt);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text('${debt.person} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.saveDebt(debt),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PlumAppBar(title: 'Money owed'),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add money owed'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            ColoredBox(
              color: AppColors.plum,
              child: _DebtTotals(
                owedToMe: store.totalOwed(toMe: true),
                iOwe: store.totalOwed(toMe: false),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _buildList(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final open = store.openDebts;
    final settled = store.settledDebts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (open.isEmpty) const _NothingOwed(),
        for (final debt in open) _buildCard(context, debt),
        if (settled.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              'Settled',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          for (final debt in settled) _buildCard(context, debt),
        ],
      ],
    );
  }

  Widget _buildCard(BuildContext context, Debt debt) {
    return DebtCard(
      key: ValueKey(debt.id),
      debt: debt,
      onTap: () => _edit(context, debt),
      onToggled: () => _toggle(debt),
      onRemove: () => _remove(context, debt),
    );
  }
}

class _DebtTotals extends StatelessWidget {
  const _DebtTotals({required this.owedToMe, required this.iOwe});

  final double owedToMe;
  final double iOwe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Row(
        children: [
          Expanded(child: _Total('Owed to you', owedToMe)),
          const SizedBox(width: 20),
          Expanded(child: _Total('You owe', iOwe)),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.label, this.amount);

  final String label;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.rose, fontSize: 16),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            Formatters.money(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _NothingOwed extends StatelessWidget {
  const _NothingOwed();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nothing owed',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Keep track of money you lend or borrow. It does not change your '
          'balance.',
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
