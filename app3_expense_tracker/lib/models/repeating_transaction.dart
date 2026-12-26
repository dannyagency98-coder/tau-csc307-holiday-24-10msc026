import 'account.dart';
import 'transaction.dart';

enum RepeatInterval {
  weekly('Weekly', 'Every week'),
  monthly('Monthly', 'Every month');

  const RepeatInterval(this.label, this.description);

  final String label;
  final String description;
}

class RepeatingTransaction {
  const RepeatingTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.interval,
    required this.start,
    required this.timesAdded,
    this.account = Account.bank,
  });

  factory RepeatingTransaction.startingWith(
    Transaction first,
    RepeatInterval interval,
  ) {
    return RepeatingTransaction(
      id: first.id,
      title: first.title,
      amount: first.amount,
      category: first.category,
      interval: interval,
      start: first.date,
      timesAdded: 1,
      account: first.account,
    );
  }

  factory RepeatingTransaction.fromJson(Map<String, dynamic> json) {
    return RepeatingTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: TransactionCategory.values.byName(json['category'] as String),
      interval: RepeatInterval.values.byName(json['interval'] as String),
      start: DateTime.parse(json['start'] as String),
      timesAdded: json['timesAdded'] as int,
      account: Account.fromName(json['account'] as String?),
    );
  }

  final String id;
  final String title;
  final double amount;
  final TransactionCategory category;
  final RepeatInterval interval;
  final DateTime start;
  final int timesAdded;
  final Account account;

  DateTime get nextDate {
    if (interval == RepeatInterval.weekly) {
      return DateTime(start.year, start.month, start.day + 7 * timesAdded);
    }
    final lastDay = DateTime(start.year, start.month + timesAdded + 1, 0).day;
    return DateTime(
      start.year,
      start.month + timesAdded,
      start.day > lastDay ? lastDay : start.day,
    );
  }

  Transaction get nextTransaction => Transaction(
    id: '$id-$timesAdded',
    title: title,
    amount: amount,
    category: category,
    date: nextDate,
    account: account,
  );

  RepeatingTransaction advanced() {
    return RepeatingTransaction(
      id: id,
      title: title,
      amount: amount,
      category: category,
      interval: interval,
      start: start,
      timesAdded: timesAdded + 1,
      account: account,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'interval': interval.name,
      'start': start.toIso8601String(),
      'timesAdded': timesAdded,
      'account': account.name,
    };
  }
}
