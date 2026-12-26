import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../models/debt.dart';
import '../models/month_report.dart';
import '../models/repeating_transaction.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';
import '../models/transaction_filter.dart';
import '../models/transfer.dart';
import '../services/budget_storage.dart';

class BudgetStore extends ChangeNotifier {
  BudgetStore(this._storage);

  final BudgetStorage _storage;
  final List<Transaction> _transactions = [];
  final List<RepeatingTransaction> _repeating = [];
  final List<Debt> _debts = [];
  final List<Transfer> _transfers = [];
  final Map<TransactionCategory, double> _limits = {};
  double? _budget;
  SavingsGoal? _goal;
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  double? get budget => _budget;

  SavingsGoal? get goal => _goal;

  bool get isEmpty => _transactions.isEmpty;

  List<RepeatingTransaction> get repeating => List.unmodifiable(_repeating);

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  List<Debt> get openDebts => _debts.where((debt) => !debt.isSettled).toList();

  List<Debt> get settledDebts {
    return _debts.where((debt) => debt.isSettled).toList();
  }

  double totalOwed({required bool toMe}) {
    return openDebts
        .where((debt) => debt.isOwedToMe == toMe)
        .fold(0, (total, debt) => total + debt.amount);
  }

  List<Transfer> get transfers => List.unmodifiable(_transfers);

  double balanceOf(Account account) {
    final earned = _transactions
        .where((item) => item.account == account)
        .fold<double>(0, (total, item) => total + item.signedAmount);
    return _transfers.fold(
      earned,
      (total, item) => total + item.changeTo(account),
    );
  }

  double? limitFor(TransactionCategory category) => _limits[category];

  double spentThisMonthOn(TransactionCategory category) {
    final now = DateTime.now();
    return reportFor(now, now: now).spentOn(category);
  }

  double amountOverLimit(TransactionCategory category) {
    final limit = _limits[category];
    if (limit == null) return 0;
    final over = spentThisMonthOn(category) - limit;
    return over > 0 ? over : 0;
  }

  double get totalIncome => _total(TransactionType.income);

  double get totalExpenses => _total(TransactionType.expense);

  double get balance => totalIncome - totalExpenses;

  double get spentThisMonth {
    final now = DateTime.now();
    return reportFor(now, now: now).spent;
  }

  double? dailyAllowance({required DateTime now}) {
    final limit = _budget;
    if (limit == null) return null;
    final left = limit - reportFor(now, now: now).spent;
    return left <= 0 ? 0 : left / daysLeftInMonth(now);
  }

  static int daysLeftInMonth(DateTime now) {
    return DateTime(now.year, now.month + 1, 0).day - now.day + 1;
  }

  double _total(TransactionType type) {
    return _transactions
        .where((transaction) => transaction.type == type)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  List<Transaction> suggestions({int limit = 8}) {
    final latest = <String, Transaction>{};
    final uses = <String, int>{};
    for (final item in _transactions) {
      final title = '${item.type.name} ${item.title.toLowerCase()}';
      latest.putIfAbsent(title, () => item);
      uses.update(title, (count) => count + 1, ifAbsent: () => 1);
    }
    final titles = latest.keys.indexed.toList()
      ..sort((a, b) {
        final byUse = uses[b.$2]!.compareTo(uses[a.$2]!);
        return byUse != 0 ? byUse : a.$1.compareTo(b.$1);
      });
    return [for (final (_, title) in titles.take(limit)) latest[title]!];
  }

  List<Transaction> filtered(TransactionFilter filter) {
    return _transactions.where(filter.matches).toList();
  }

  Future<void> load() async {
    final transactions = await _storage.loadTransactions();
    final repeating = await _storage.loadRepeating();
    final limits = await _storage.loadLimits();
    final debts = await _storage.loadDebts();
    final transfers = await _storage.loadTransfers();
    _budget = await _storage.loadBudget();
    _goal = await _storage.loadGoal();
    _transactions
      ..clear()
      ..addAll(transactions);
    _repeating
      ..clear()
      ..addAll(repeating);
    _limits
      ..clear()
      ..addAll(limits);
    _debts
      ..clear()
      ..addAll(debts);
    _transfers
      ..clear()
      ..addAll(transfers);
    _sort();
    _isLoading = false;
    notifyListeners();
    await addDueTransactions(DateTime.now());
  }

  double spentOn(DateTime day) {
    return _transactions
        .where((item) => !item.isIncome && item.date == day)
        .fold(0, (total, item) => total + item.amount);
  }

  double totalFor(TransactionCategory category) {
    return _transactions
        .where((item) => item.category == category)
        .fold(0, (total, item) => total + item.amount);
  }

  MonthReport reportFor(DateTime month, {required DateTime now}) {
    return MonthReport(month: month, transactions: _transactions, now: now);
  }

  List<MonthReport> recentReports({required DateTime now, int count = 6}) {
    return [
      for (var offset = count - 1; offset >= 0; offset--)
        reportFor(DateTime(now.year, now.month - offset), now: now),
    ];
  }

  Future<void> save(Transaction transaction) async {
    _transactions
      ..removeWhere((item) => item.id == transaction.id)
      ..add(transaction);
    _sort();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> repeat(Transaction first, RepeatInterval interval) async {
    _repeating.add(RepeatingTransaction.startingWith(first, interval));
    notifyListeners();
    await _storage.saveRepeating(_repeating);
    await addDueTransactions(DateTime.now());
  }

  Future<void> stopRepeating(RepeatingTransaction repeating) async {
    _repeating.removeWhere((item) => item.id == repeating.id);
    notifyListeners();
    await _storage.saveRepeating(_repeating);
  }

  Future<void> resumeRepeating(RepeatingTransaction repeating) async {
    _repeating.add(repeating);
    notifyListeners();
    await _storage.saveRepeating(_repeating);
  }

  Future<void> addDueTransactions(DateTime now) async {
    var hasAdded = false;
    for (var i = 0; i < _repeating.length; i++) {
      while (!_repeating[i].nextDate.isAfter(now)) {
        _transactions.add(_repeating[i].nextTransaction);
        _repeating[i] = _repeating[i].advanced();
        hasAdded = true;
      }
    }
    if (!hasAdded) return;
    _sort();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
    await _storage.saveRepeating(_repeating);
  }

  Future<void> setLimit(TransactionCategory category, double? limit) async {
    if (limit == null) {
      _limits.remove(category);
    } else {
      _limits[category] = limit;
    }
    notifyListeners();
    await _storage.saveLimits(_limits);
  }

  Future<void> saveDebt(Debt debt) async {
    final index = _debts.indexWhere((item) => item.id == debt.id);
    if (index == -1) {
      _debts.insert(0, debt);
    } else {
      _debts[index] = debt;
    }
    notifyListeners();
    await _storage.saveDebts(_debts);
  }

  Future<void> removeDebt(Debt debt) async {
    _debts.removeWhere((item) => item.id == debt.id);
    notifyListeners();
    await _storage.saveDebts(_debts);
  }

  Future<void> saveTransfer(Transfer transfer) async {
    _transfers
      ..add(transfer)
      ..sort((a, b) => b.id.compareTo(a.id));
    notifyListeners();
    await _storage.saveTransfers(_transfers);
  }

  Future<void> removeTransfer(Transfer transfer) async {
    _transfers.removeWhere((item) => item.id == transfer.id);
    notifyListeners();
    await _storage.saveTransfers(_transfers);
  }

  Future<void> remove(Transaction transaction) async {
    _transactions.removeWhere((item) => item.id == transaction.id);
    notifyListeners();
    await _storage.saveTransactions(_transactions);
  }

  Future<void> setBudget(double? budget) async {
    _budget = budget;
    notifyListeners();
    await _storage.saveBudget(budget);
  }

  Future<void> setGoal(SavingsGoal? goal) async {
    _goal = goal;
    notifyListeners();
    await _storage.saveGoal(goal);
  }

  void _sort() {
    _transactions.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }
}
