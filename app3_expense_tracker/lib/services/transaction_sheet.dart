import '../models/transaction.dart';

abstract final class TransactionSheet {
  static String build(List<Transaction> transactions) {
    return [
      'Date,Title,Type,Category,Account,Amount',
      for (final item in transactions)
        [
          item.date.toIso8601String().split('T').first,
          _quote(item.title),
          item.type.label,
          item.category.label,
          item.account.label,
          item.amount.toStringAsFixed(2),
        ].join(','),
    ].join('\r\n');
  }

  static String _quote(String text) => '"${text.replaceAll('"', '""')}"';
}
