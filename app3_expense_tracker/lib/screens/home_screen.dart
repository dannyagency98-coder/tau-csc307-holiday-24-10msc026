import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/ledger_entry.dart';
import '../models/transaction.dart';
import '../models/transaction_filter.dart';
import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../widgets/balance_header.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/category_tiles.dart';
import '../widgets/ledger_rows.dart';
import '../widgets/type_selector.dart';
import 'report_screen.dart';
import 'savings_screen.dart';
import 'transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final BudgetStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 760.0;

  var _filter = const TransactionFilter();

  late final AppLifecycleListener _lifecycle;

  BudgetStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _setFilter(TransactionFilter filter) => setState(() => _filter = filter);

  Future<void> _openTransaction([Transaction? transaction]) async {
    final result = await Navigator.push<Transaction>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionScreen(transaction: transaction),
      ),
    );
    if (result == null || !mounted) return;
    if (!_filter.matches(result)) _setFilter(const TransactionFilter());
    await _store.save(result);
  }

  void _openReport() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => ReportScreen(store: _store)),
    );
  }

  void _openSavings() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => SavingsScreen(store: _store)),
    );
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
            onPressed: () => _store.save(transaction),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        actions: [
          IconButton(
            tooltip: 'Monthly report',
            onPressed: _openReport,
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          const SizedBox(width: 8),
        ],
        backgroundColor: AppColors.plum,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const Text(
          'Holiday budget',
          style: TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      bottomNavigationBar: _AddBar(onPressed: _openTransaction),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_store.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              return constraints.maxWidth >= _wideBreakpoint
                  ? _buildWide()
                  : _buildLedger(
                      leading: [
                        _buildHeader(),
                        if (!_store.isEmpty) _buildFilters(),
                      ],
                    );
            },
          );
        },
      ),
    );
  }

  Widget _buildWide() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: ColoredBox(
            color: AppColors.plum,
            child: SingleChildScrollView(child: _buildHeader()),
          ),
        ),
        Expanded(
          flex: 5,
          child: _buildLedger(leading: [if (!_store.isEmpty) _buildFilters()]),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return ColoredBox(
      color: AppColors.plum,
      child: BalanceHeader(
        store: _store,
        selectedDay: _filter.day,
        onDaySelected: (day) => _setFilter(TransactionFilter(day: day)),
        onEditBudget: _editBudget,
        onOpenSavings: _openSavings,
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: TypeSelector(
            selected: _filter.type,
            onSelected: (type) => _setFilter(TransactionFilter(type: type)),
          ),
        ),
        CategoryTiles(
          store: _store,
          type: _filter.type ?? TransactionType.expense,
          selected: _filter.category,
          onSelected: (category) => _setFilter(
            TransactionFilter(type: _filter.type, category: category),
          ),
        ),
      ],
    );
  }

  Widget _buildLedger({required List<Widget> leading}) {
    final entries = LedgerEntry.fromTransactions(_store.filtered(_filter));

    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: leading.length + (entries.isEmpty ? 1 : entries.length),
      itemBuilder: (context, index) {
        if (index < leading.length) return leading[index];
        if (entries.isEmpty) return _EmptyMessage(isFiltered: !_store.isEmpty);
        return switch (entries[index - leading.length]) {
          final DayEntry entry => DayRow(entry: entry),
          TransactionEntry(:final transaction) => TransactionRow(
            key: ValueKey(transaction.id),
            transaction: transaction,
            onTap: () => _openTransaction(transaction),
            onDismissed: () => _delete(transaction),
          ),
        };
      },
    );
  }
}

class _AddBar extends StatelessWidget {
  const _AddBar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onPressed,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add transaction'),
                ),
              ),
            ),
          ),
        ),
      ),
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
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFiltered ? 'Nothing here yet' : 'No transactions yet',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            isFiltered
                ? 'Choose another day, type or category.'
                : 'Add your first income or expense to see your balance.',
            style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
