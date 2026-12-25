import 'transaction.dart';

class TransactionFilter {
  const TransactionFilter({this.type, this.category});

  final TransactionType? type;
  final TransactionCategory? category;

  bool get isActive => type != null || category != null;

  bool matches(Transaction transaction) {
    if (type != null && transaction.type != type) return false;
    if (category != null && transaction.category != category) return false;
    return true;
  }
}
