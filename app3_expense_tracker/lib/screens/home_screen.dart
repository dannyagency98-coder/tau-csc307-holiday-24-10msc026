import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../models/transaction_filter.dart';
import '../state/budget_store.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/filter_bar.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final BudgetStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 760.0;

  var _filter = const TransactionFilter();

  BudgetStore get _store => widget.store;

  Future<void> _openAddScreen() async {
    final transaction = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (transaction == null || !mounted) return;
    if (!_filter.matches(transaction)) {
      setState(() => _filter = const TransactionFilter());
    }
    await _store.add(transaction);
  }

  Future<void> _editBudget() async {
    final budget = await showDialog<double>(
      context: context,
      builder: (_) => BudgetDialog(currentBudget: _store.budget),
    );
    if (budget == null) return;
    await _store.setBudget(budget == BudgetDialog.cleared ? null : budget);
  }

  void _delete(Transaction transaction) {
    _store.remove(transaction);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text('${transaction.title} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.add(transaction),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: const Text('Holiday budget')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
        tooltip: 'Add transaction',
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            if (_store.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                return constraints.maxWidth >= _wideBreakpoint
                    ? _buildWide()
                    : _buildNarrow();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return SummaryCard(
      income: _store.totalIncome,
      expenses: _store.totalExpenses,
      balance: _store.balance,
      budget: _store.budget,
      onEditBudget: _editBudget,
    );
  }

  Widget _buildFilterBar() {
    return FilterBar(
      filter: _filter,
      onChanged: (filter) => setState(() => _filter = filter),
    );
  }

  Widget _buildNarrow() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _buildList(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSummary(),
              const SizedBox(height: 24),
              _buildFilterBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWide() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1040),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 24),
                child: _buildSummary(),
              ),
            ),
            Expanded(flex: 5, child: _buildList(header: _buildFilterBar())),
          ],
        ),
      ),
    );
  }

  Widget _buildList({required Widget header}) {
    final transactions = _store.filtered(_filter);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
      itemCount: transactions.isEmpty ? 2 : transactions.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: header,
          );
        }
        if (transactions.isEmpty) {
          return _EmptyMessage(isFiltered: !_store.isEmpty);
        }
        final transaction = transactions[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: TransactionTile(
            key: ValueKey(transaction.id),
            transaction: transaction,
            onDismissed: () => _delete(transaction),
          ),
        );
      },
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.isFiltered});

  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            isFiltered ? Icons.filter_alt_off_rounded : Icons.wallet_rounded,
            size: 40,
            color: scheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            isFiltered ? 'Nothing matches this filter' : 'No transactions yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'Choose another type or category.'
                : 'Add your first income or expense to see your balance.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
