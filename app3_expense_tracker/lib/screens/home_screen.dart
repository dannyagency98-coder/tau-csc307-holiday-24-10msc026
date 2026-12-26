import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../models/ledger_entry.dart';
import '../models/transaction.dart';
import '../models/transaction_filter.dart';
import '../state/budget_store.dart';
import '../state/settings_store.dart';
import '../theme/app_theme.dart';
import '../utils/account_icons.dart';
import '../utils/formatters.dart';
import '../widgets/add_button.dart';
import '../widgets/balance_header.dart';
import '../widgets/category_tiles.dart';
import '../widgets/ledger_rows.dart';
import '../widgets/plum_app_bar.dart';
import '../widgets/transaction_search_field.dart';
import '../widgets/type_selector.dart';
import 'accounts_screen.dart';
import 'repeating_screen.dart';
import 'savings_screen.dart';
import 'settings_screen.dart';
import 'transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.settings,
    required this.onOpenBudgets,
  });

  final BudgetStore store;
  final SettingsStore settings;
  final VoidCallback onOpenBudgets;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _wideBreakpoint = 680.0;

  final _search = TextEditingController();
  var _filter = const TransactionFilter();
  var _isScrolled = false;

  late final AppLifecycleListener _lifecycle;

  BudgetStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _store.addDueTransactions(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _setFilter(TransactionFilter filter) => setState(() => _filter = filter);

  Future<void> _openTransaction([Transaction? transaction]) async {
    final result = await Navigator.push<TransactionDraft>(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionScreen(
          transaction: transaction,
          suggestions: transaction == null ? _store.suggestions() : const [],
        ),
      ),
    );
    if (result == null || !mounted) return;
    final (transaction: saved, :repeat) = result;
    if (!_filter.matches(saved)) {
      _search.clear();
      _setFilter(const TransactionFilter());
    }
    await _store.save(saved);
    if (repeat != null) await _store.repeat(saved, repeat);
    if (mounted) _warnIfOverLimit(saved.category);
  }

  Future<void> _openAccounts() async {
    final account = await Navigator.push<Account>(
      context,
      MaterialPageRoute(builder: (_) => AccountsScreen(store: _store)),
    );
    if (account != null && mounted) {
      _search.clear();
      _setFilter(TransactionFilter(account: account));
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical) {
      final isScrolled = notification.metrics.pixels > 40;
      if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    }
    return false;
  }

  void _open(Widget screen) {
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _warnIfOverLimit(TransactionCategory category) {
    final over = _store.amountOverLimit(category);
    if (over == 0) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text(
            '${category.label} is ${Formatters.money(over)} over its limit',
          ),
          action: SnackBarAction(
            label: 'See budgets',
            onPressed: widget.onOpenBudgets,
          ),
        ),
      );
  }

  void _delete(Transaction transaction) {
    FocusScope.of(context).unfocus();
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
      appBar: PlumAppBar(
        title: 'Holiday budget',
        actions: [
          IconButton(
            tooltip: 'Repeating transactions',
            onPressed: () => _open(RepeatingScreen(store: _store)),
            icon: const Icon(Icons.event_repeat_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () =>
                _open(SettingsScreen(store: _store, settings: widget.settings)),
            icon: const Icon(Icons.settings_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: AddButton(
        icon: Icons.add_rounded,
        label: 'Add transaction',
        isExtended: !_isScrolled,
        onPressed: _openTransaction,
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_store.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: LayoutBuilder(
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
            ),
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
        isHidden: widget.settings.hidesAmounts,
        onToggleHidden: widget.settings.toggleHidesAmounts,
        onOpenAccounts: _openAccounts,
        onDaySelected: (day) => _setFilter(_filter.withDay(day)),
        onOpenBudget: widget.onOpenBudgets,
        onOpenSavings: () => _open(SavingsScreen(store: _store)),
      ),
    );
  }

  Widget _buildFilters() {
    final account = _filter.account;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: TransactionSearchField(
            controller: _search,
            onChanged: (query) => _setFilter(_filter.withQuery(query)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: TypeSelector(
            selected: _filter.type,
            onSelected: (type) => _setFilter(_filter.withType(type)),
          ),
        ),
        CategoryTiles(
          store: _store,
          type: _filter.type ?? TransactionType.expense,
          selected: _filter.category,
          onSelected: (category) => _setFilter(_filter.withCategory(category)),
        ),
        if (account != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: InputChip(
                avatar: Icon(account.icon, size: 18),
                label: Text('${account.label} only'),
                deleteButtonTooltipMessage: 'Show every account',
                onDeleted: () => _setFilter(_filter.withAccount(null)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLedger({required List<Widget> leading}) {
    final entries = LedgerEntry.fromTransactions(_store.filtered(_filter));

    return ListView.builder(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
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
                ? 'Try another search, day, type or category.'
                : 'Add your first income or expense to see your balance.',
            style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
