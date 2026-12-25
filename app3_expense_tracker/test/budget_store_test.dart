import 'package:app3_expense_tracker/models/ledger_entry.dart';
import 'package:app3_expense_tracker/models/savings_goal.dart';
import 'package:app3_expense_tracker/models/transaction.dart';
import 'package:app3_expense_tracker/models/transaction_filter.dart';
import 'package:app3_expense_tracker/services/budget_storage.dart';
import 'package:app3_expense_tracker/state/budget_store.dart';
import 'package:app3_expense_tracker/utils/formatters.dart';
import 'package:app3_expense_tracker/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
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
