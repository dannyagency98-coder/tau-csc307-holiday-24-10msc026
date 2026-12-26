import 'transaction.dart';

class MonthReport {
  MonthReport({
    required this.month,
    required List<Transaction> transactions,
    required this._now,
  }) : _transactions = transactions
           .where((item) => _isSameMonth(item.date, month))
           .toList();

  final DateTime month;
  final List<Transaction> _transactions;
  final DateTime _now;

  static bool _isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }

  Iterable<Transaction> get _expenses {
    return _transactions.where((item) => !item.isIncome);
  }

  bool get isEmpty => _transactions.isEmpty;

  double get spent => _expenses.fold(0, (sum, item) => sum + item.amount);

  double spentOn(TransactionCategory category) {
    return _expenses
        .where((item) => item.category == category)
        .fold(0, (sum, item) => sum + item.amount);
  }

  double get earned {
    return _transactions
        .where((item) => item.isIncome)
        .fold(0, (sum, item) => sum + item.amount);
  }

  int get _daysElapsed {
    return _isSameMonth(month, _now)
        ? _now.day
        : DateTime(month.year, month.month + 1, 0).day;
  }

  double get dailyAverage => spent / _daysElapsed;

  Transaction? get largestExpense {
    if (_expenses.isEmpty) return null;
    return _expenses.reduce((a, b) => b.amount > a.amount ? b : a);
  }

  List<({TransactionCategory category, double total})> get categories {
    final totals = <TransactionCategory, double>{};
    for (final item in _expenses) {
      totals.update(
        item.category,
        (total) => total + item.amount,
        ifAbsent: () => item.amount,
      );
    }
    return [
      for (final MapEntry(:key, :value) in totals.entries)
        (category: key, total: value),
    ]..sort((a, b) => b.total.compareTo(a.total));
  }
}
