import 'package:app3_expense_tracker/models/account.dart';
import 'package:app3_expense_tracker/models/ledger_entry.dart';
import 'package:app3_expense_tracker/models/savings_goal.dart';
import 'package:app3_expense_tracker/models/repeating_transaction.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/models/transaction_filter.dart';
import 'package:app3_expense_tracker/models/transfer.dart';
import 'package:app3_expense_tracker/services/budget_storage.dart';
import 'package:app3_expense_tracker/state/budget_store.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';
import 'package:app3_expense_tracker/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:shared_preferences/shared_preferences.dart';

Transaction transaction(
  String id,
  double amount,
  TransactionCategory category,
  int day,
) {
  return Transaction(
    id: id,
    title: id,
    amount: amount,
    category: category,
    date: DateTime(2026, 12, day),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final gift = transaction('gift', 50000, TransactionCategory.gift, 20);
  final food = transaction('food', 3500, TransactionCategory.food, 22);
  final ride = transaction('ride', 1200.5, TransactionCategory.transport, 21);

  late BudgetStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = BudgetStore(BudgetStorage());
    await store.load();
    await store.save(gift);
    await store.save(food);
    await store.save(ride);
  });

  test('totals income, expenses and balance', () {
    expect(store.totalIncome, 50000);
    expect(store.totalExpenses, 4700.5);
    expect(store.balance, 45299.5);
  });

  test('sorts newest first and filters by type and category', () {
    expect(store.filtered(const TransactionFilter()), [food, ride, gift]);
    expect(
      store.filtered(const TransactionFilter(type: TransactionType.expense)),
      [food, ride],
    );
    expect(
      store.filtered(
        const TransactionFilter(category: TransactionCategory.transport),
      ),
      [ride],
    );
  });

  test('sums spending by day and category', () {
    expect(store.spentOn(food.date), 3500);
    expect(store.spentOn(gift.date), 0);
    expect(store.totalFor(TransactionCategory.transport), 1200.5);
  });

  test('replaces an edited transaction', () async {
    await store.save(transaction('food', 5000, TransactionCategory.food, 22));
    expect(store.totalExpenses, 6200.5);
    expect(store.filtered(const TransactionFilter()), hasLength(3));
  });

  test('groups the ledger by day with a total', () {
    final entries = LedgerEntry.fromTransactions([food, gift]);
    expect(entries, hasLength(4));
    expect((entries.first as DayEntry).total, -3500);
    expect((entries[2] as DayEntry).total, 50000);
  });

  test('reports one month at a time', () {
    final report = store.reportFor(
      DateTime(2026, 12),
      now: DateTime(2026, 12, 25),
    );
    expect(report.spent, 4700.5);
    expect(report.earned, 50000);
    expect(report.dailyAverage, closeTo(188.02, 0.001));
    expect(report.largestExpense?.id, 'food');
    expect(report.categories.first.category, TransactionCategory.food);

    final november = store.reportFor(
      DateTime(2026, 11),
      now: DateTime(2026, 12, 25),
    );
    expect(november.isEmpty, isTrue);
    expect(november.largestExpense, isNull);
  });

  test('keeps the savings goal after a restart', () async {
    await store.setGoal(
      const SavingsGoal(name: 'Laptop', target: 50000, saved: 12500),
    );
    final reopened = BudgetStore(BudgetStorage());
    await reopened.load();
    expect(reopened.goal?.progress, 0.25);
    expect(reopened.goal?.remaining, 37500);
  });

  test('keeps data after a restart', () async {
    await store.remove(food);
    await store.setBudget(20000);

    final restarted = BudgetStore(BudgetStorage());
    await restarted.load();
    expect(
      restarted.filtered(const TransactionFilter()).map((item) => item.id),
      ['ride', 'gift'],
    );
    expect(restarted.budget, 20000);
  });

  test('adds repeating transactions once when they are due', () async {
    final fresh = BudgetStore(BudgetStorage());
    final today = DateUtils.dateOnly(DateTime.now());
    final first = Transaction(
      id: 'plan',
      title: 'Data plan',
      amount: 5000,
      category: TransactionCategory.data,
      date: today,
    );
    await fresh.save(first);
    await fresh.repeat(first, RepeatInterval.weekly);
    int count() => fresh
        .filtered(const TransactionFilter(category: TransactionCategory.data))
        .length;
    expect(count(), 1);

    final later = DateTime(today.year, today.month, today.day + 15);
    await fresh.addDueTransactions(later);
    await fresh.addDueTransactions(later);
    expect(count(), 3);
    expect(
      fresh.repeating.single.nextDate,
      DateTime(today.year, today.month, today.day + 21),
    );
  });

  test('monthly repeats stay inside short months', () {
    RepeatingTransaction repeating(int timesAdded) => RepeatingTransaction(
      id: '1',
      title: 'Rent',
      amount: 1,
      category: TransactionCategory.otherExpense,
      interval: RepeatInterval.monthly,
      start: DateTime(2027, 1, 31),
      timesAdded: timesAdded,
    );
    expect(repeating(1).nextDate, DateTime(2027, 2, 28));
    expect(repeating(2).nextDate, DateTime(2027, 3, 31));
    expect(repeating(12).nextDate, DateTime(2028, 1, 31));
  });

  test('keeps limits and repeats after a restart', () async {
    await store.setLimit(TransactionCategory.food, 8000);
    await store.repeat(
      Transaction(
        id: 'later',
        title: 'Allowance',
        amount: 100,
        category: TransactionCategory.allowance,
        date: DateUtils.dateOnly(DateTime.now()),
      ),
      RepeatInterval.monthly,
    );
    final reopened = BudgetStore(BudgetStorage());
    await reopened.load();
    expect(reopened.limitFor(TransactionCategory.food), 8000);
    expect(reopened.repeating.single.title, 'Allowance');
  });

  test('keeps account balances after a restart', () async {
    await store.saveTransfer(
      Transfer(
        id: '1',
        from: Account.bank,
        to: Account.mobile,
        amount: 5000,
        date: DateTime(2026, 12, 24),
      ),
    );
    final restarted = BudgetStore(BudgetStorage());
    await restarted.load();
    expect(restarted.balanceOf(Account.bank), 40299.5);
    expect(restarted.balanceOf(Account.mobile), 5000);
    expect(restarted.balanceOf(Account.cash), 0);
    expect(restarted.balance, 45299.5);
  });

  test('puts older transactions without an account in the bank', () {
    final json = food.toJson()..remove('account');
    expect(Transaction.fromJson(json).account, Account.bank);
  });

  test('keeps the account when a transaction repeats', () {
    final cash = Transaction(
      id: 'fare',
      title: 'Fare',
      amount: 500,
      category: TransactionCategory.transport,
      date: DateTime(2026, 12, 20),
      account: Account.cash,
    );
    final repeating = RepeatingTransaction.fromJson(
      RepeatingTransaction.startingWith(cash, RepeatInterval.weekly).toJson(),
    );
    expect(repeating.advanced().nextTransaction.account, Account.cash);
  });

  test('works out how much can be spent each day', () async {
    final now = DateTime(2026, 12, 27);
    expect(store.dailyAllowance(now: now), isNull);
    await store.setBudget(9700.5);
    expect(store.dailyAllowance(now: now), 1000);
    expect(store.dailyAllowance(now: DateTime(2026, 12, 31)), 5000);
    await store.setBudget(100);
    expect(store.dailyAllowance(now: now), 0);
  });

  test('suggests the most used transactions first', () async {
    await store.save(
      Transaction(
        id: 'again',
        title: 'RIDE',
        amount: 900,
        category: TransactionCategory.transport,
        date: DateTime(2026, 12, 23),
      ),
    );
    final titles = store.suggestions().map((item) => item.title);
    expect(titles, ['RIDE', 'food', 'gift']);
    expect(store.suggestions(limit: 1).single.amount, 900);
  });

  test('reports the last six months in order', () {
    final months = store
        .recentReports(now: DateTime(2027, 2, 10))
        .map((report) => report.month);
    expect(months.first, DateTime(2026, 9));
    expect(months.last, DateTime(2027, 2));
    expect(months, hasLength(6));
  });

  test('formats money', () {
    expect(Formatters.money(1500), '₦1,500');
    expect(Formatters.money(1200.5), '₦1,200.50');
    expect(Formatters.money(-300), '−₦300');
  });

  test('validates amounts', () {
    for (final input in ['', 'abc', '-5', '0', 'NaN', '9999999999']) {
      expect(Validators.amount(input), isNotNull, reason: input);
    }
    expect(Validators.amount('1,500.50'), isNull);
  });
}
