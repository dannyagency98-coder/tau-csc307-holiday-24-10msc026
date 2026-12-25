import 'package:flutter/foundation.dart';

import '../models/month_report.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';
import '../models/transaction_filter.dart';
import '../services/budget_storage.dart';

class BudgetStore extends ChangeNotifier {
  BudgetStore(this._storage);

  final BudgetStorage _storage;
  final List<Transaction> _transactions = [];
  double? _budget;
  SavingsGoal? _goal;
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  double? get budget => _budget;

  SavingsGoal? get goal => _goal;

  bool get isEmpty => _transactions.isEmpty;

  double get totalIncome => _total(TransactionType.income);

  double get totalExpenses => _total(TransactionType.expense);

  double get balance => totalIncome - totalExpenses;

  double get spentThisMonth {
    final now = DateTime.now();
    return reportFor(now, now: now).spent;
  }

  double _total(TransactionType type) {
    return _transactions
        .where((transaction) => transaction.type == type)
        .fold(0, (total, transaction) => total + transaction.amount);
  }

  List<Transaction> filtered(TransactionFilter filter) {
    return _transactions.where(filter.matches).toList();
  }

  Future<void> load() async {
    _transactions.addAll(await _storage.loadTransactions());
    _budget = await _storage.loadBudget();
    _goal = await _storage.loadGoal();
    _sort();
    _isLoading = false;
    notifyListeners();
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

  Future<void> save(Transaction transaction) async {
    _transactions
      ..removeWhere((item) => item.id == transaction.id)
      ..add(transaction);
    _sort();
    notifyListeners();
    await _storage.saveTransactions(_transactions);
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
