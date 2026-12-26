import 'account.dart';

enum TransactionType {
  expense('Expense'),
  income('Income');

  const TransactionType(this.label);

  final String label;
}

enum TransactionCategory {
  food('Food', TransactionType.expense),
  transport('Transport', TransactionType.expense),
  data('Data', TransactionType.expense),
  shopping('Shopping', TransactionType.expense),
  allowance('Allowance', TransactionType.income),
  gift('Gift', TransactionType.income),
  work('Work', TransactionType.income),
  otherExpense('Other', TransactionType.expense),
  otherIncome('Other income', TransactionType.income);

  const TransactionCategory(this.label, this.type);

  final String label;
  final TransactionType type;

  static List<TransactionCategory> forType(TransactionType type) {
    return values.where((category) => category.type == type).toList();
  }
}

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.account = Account.bank,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: TransactionCategory.values.byName(json['category'] as String),
      date: DateTime.parse(json['date'] as String),
      account: Account.fromName(json['account'] as String?),
    );
  }

  final String id;
  final String title;
  final double amount;
  final TransactionCategory category;
  final DateTime date;
  final Account account;

  TransactionType get type => category.type;

  bool get isIncome => type == TransactionType.income;

  double get signedAmount => isIncome ? amount : -amount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'account': account.name,
    };
  }
}
