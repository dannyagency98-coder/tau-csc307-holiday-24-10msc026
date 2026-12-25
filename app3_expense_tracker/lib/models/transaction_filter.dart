import 'transaction.dart';

class TransactionFilter {
  const TransactionFilter({this.type, this.category, this.day});

  final TransactionType? type;
  final TransactionCategory? category;
  final DateTime? day;

  bool matches(Transaction transaction) {
    if (type != null && transaction.type != type) return false;
    if (category != null && transaction.category != category) return false;
    if (day != null && transaction.date != day) return false;
    return true;
  }
}
