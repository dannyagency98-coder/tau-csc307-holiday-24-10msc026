import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/savings_goal.dart';
import '../models/transaction.dart';

class BudgetStorage {
  static const _transactionsKey = 'transactions';
  static const _budgetKey = 'budget';
  static const _goalKey = 'savingsGoal';

  Future<List<Transaction>> loadTransactions() async {
    final preferences = await SharedPreferences.getInstance();
    final source = preferences.getString(_transactionsKey);
    if (source == null) return [];
    try {
      final items = jsonDecode(source) as List<dynamic>;
      return items
          .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
          .toList();
    } on Object {
      return [];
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

  Future<void> saveTransactions(List<Transaction> transactions) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _transactionsKey,
      jsonEncode(transactions.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> saveBudget(double? budget) async {
    final preferences = await SharedPreferences.getInstance();
    if (budget == null) {
      await preferences.remove(_budgetKey);
    } else {
      await preferences.setDouble(_budgetKey, budget);
    }
  }
}
