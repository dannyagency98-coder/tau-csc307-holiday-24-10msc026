import 'account.dart';

class Transfer {
  const Transfer({
    required this.id,
    required this.from,
    required this.to,
    required this.amount,
    required this.date,
  });

  factory Transfer.fromJson(Map<String, dynamic> json) {
    return Transfer(
      id: json['id'] as String,
      from: Account.fromName(json['from'] as String?),
      to: Account.fromName(json['to'] as String?),
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
    );
  }

  final String id;
  final Account from;
  final Account to;
  final double amount;
  final DateTime date;

  double changeTo(Account account) {
    return (account == to ? amount : 0) - (account == from ? amount : 0);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'from': from.name,
      'to': to.name,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }
}
