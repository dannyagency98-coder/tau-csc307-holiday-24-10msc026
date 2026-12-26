import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/debt.dart';
import '../models/repeating_transaction.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart';
import '../models/transfer.dart';

class BudgetStorage {
  static const _transactionsKey = 'transactions';
  static const _budgetKey = 'budget';
  static const _goalKey = 'savingsGoal';
  static const _repeatingKey = 'repeatingTransactions';
  static const _limitsKey = 'categoryLimits';
  static const _debtsKey = 'debts';
  static const _transfersKey = 'transfers';

  static const keys = [
    _transactionsKey,
    _budgetKey,
    _goalKey,
    _repeatingKey,
    _limitsKey,
    _debtsKey,
    _transfersKey,
  ];

  Future<List<Transaction>> loadTransactions() {
    return _loadList(_transactionsKey, Transaction.fromJson);
  }

  Future<List<Debt>> loadDebts() => _loadList(_debtsKey, Debt.fromJson);

  Future<void> saveDebts(List<Debt> debts) {
    return _saveJson(_debtsKey, debts.map((item) => item.toJson()).toList());
  }

  Future<List<Transfer>> loadTransfers() {
    return _loadList(_transfersKey, Transfer.fromJson);
  }

  Future<void> saveTransfers(List<Transfer> transfers) {
    return _saveJson(
      _transfersKey,
      transfers.map((item) => item.toJson()).toList(),
    );
  }

  Future<List<RepeatingTransaction>> loadRepeating() {
    return _loadList(_repeatingKey, RepeatingTransaction.fromJson);
  }

  Future<Map<TransactionCategory, double>> loadLimits() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_limitsKey);
    if (source == null) return {};
    try {
      final limits = jsonDecode(source) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in limits.entries)
          TransactionCategory.values.byName(key): (value as num).toDouble(),
      };
    } on Object {
      return {};
    }
  }

  Future<double?> loadBudget() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_budgetKey);
  }

  Future<SavingsGoal?> loadGoal() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_goalKey);
    if (source == null) return null;
    try {
      return SavingsGoal.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> saveGoal(SavingsGoal? goal) async {
    final preferences = await SharedPreferences.getInstance();
    if (goal == null) {
      await preferences.remove(_goalKey);
    } else {
      await preferences.setString(_goalKey, jsonEncode(goal.toJson()));
    }
  }

  Future<void> saveTransactions(List<Transaction> transactions) {
    return _saveJson(
      _transactionsKey,
      transactions.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> saveRepeating(List<RepeatingTransaction> repeating) {
    return _saveJson(
      _repeatingKey,
      repeating.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> saveLimits(Map<TransactionCategory, double> limits) {
    return _saveJson(_limitsKey, {
      for (final MapEntry(:key, :value) in limits.entries) key.name: value,
    });
  }

  Future<void> saveBudget(double? budget) async {
    final preferences = await SharedPreferences.getInstance();
    if (budget == null) {
      await preferences.remove(_budgetKey);
    } else {
      await preferences.setDouble(_budgetKey, budget);
    }
  }

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(key);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
    }
  }

  Future<void> _saveJson(String key, Object value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, jsonEncode(value));
  }
}
