class Debt {
  const Debt({
    required this.id,
    required this.person,
    required this.amount,
    required this.isOwedToMe,
    this.isSettled = false,
  });

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'] as String,
      person: json['person'] as String,
      amount: (json['amount'] as num).toDouble(),
      isOwedToMe: json['isOwedToMe'] as bool,
      isSettled: json['isSettled'] as bool? ?? false,
    );
  }

  final String id;
  final String person;
  final double amount;
  final bool isOwedToMe;
  final bool isSettled;

  Debt withSettled(bool isSettled) {
    return Debt(
      id: id,
      person: person,
      amount: amount,
      isOwedToMe: isOwedToMe,
      isSettled: isSettled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'person': person,
      'amount': amount,
      'isOwedToMe': isOwedToMe,
      'isSettled': isSettled,
    };
  }
}
