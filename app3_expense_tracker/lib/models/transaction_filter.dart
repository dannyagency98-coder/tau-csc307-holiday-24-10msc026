import 'account.dart';
import 'transaction.dart';

class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.category,
    this.account,
    this.day,
    this.query = '',
  });

  final TransactionType? type;
  final TransactionCategory? category;
  final Account? account;
  final DateTime? day;
  final String query;

  TransactionFilter withQuery(String query) {
    return TransactionFilter(
      type: type,
      category: category,
      account: account,
      day: day,
      query: query,
    );
  }

  TransactionFilter withType(TransactionType? type) {
    return TransactionFilter(type: type, account: account, query: query);
  }

  TransactionFilter withCategory(TransactionCategory? category) {
    return TransactionFilter(
      type: type,
      category: category,
      account: account,
      query: query,
    );
  }

  TransactionFilter withAccount(Account? account) {
    return TransactionFilter(
      type: type,
      category: category,
      account: account,
      day: day,
      query: query,
    );
  }

  TransactionFilter withDay(DateTime? day) {
    return TransactionFilter(account: account, day: day, query: query);
  }

  bool matches(Transaction transaction) {
    if (type != null && transaction.type != type) return false;
    if (category != null && transaction.category != category) return false;
    if (account != null && transaction.account != account) return false;
    if (day != null && transaction.date != day) return false;
    final words = query.trim().toLowerCase();
    return transaction.title.toLowerCase().contains(words) ||
        transaction.category.label.toLowerCase().contains(words);
  }
}
