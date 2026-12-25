import 'transaction.dart';

sealed class LedgerEntry {
  const LedgerEntry();

  static List<LedgerEntry> fromTransactions(List<Transaction> transactions) {
    final entries = <LedgerEntry>[];
    DateTime? currentDay;
    for (final transaction in transactions) {
      if (transaction.date != currentDay) {
        currentDay = transaction.date;
        final total = transactions
            .where((item) => item.date == currentDay)
            .fold<double>(0, (sum, item) => sum + item.signedAmount);
        entries.add(DayEntry(transaction.date, total));
      }
      entries.add(TransactionEntry(transaction));
    }
    return entries;
  }
}

class DayEntry extends LedgerEntry {
  const DayEntry(this.day, this.total);

  final DateTime day;
  final double total;
}

class TransactionEntry extends LedgerEntry {
  const TransactionEntry(this.transaction);

  final Transaction transaction;
}
