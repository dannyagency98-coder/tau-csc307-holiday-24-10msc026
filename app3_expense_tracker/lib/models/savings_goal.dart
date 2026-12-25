class SavingsGoal {
  const SavingsGoal({required this.name, required this.target, this.saved = 0});

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      name: json['name'] as String,
      target: (json['target'] as num).toDouble(),
      saved: (json['saved'] as num).toDouble(),
    );
  }

  final String name;
  final double target;
  final double saved;

  double get progress => (saved / target).clamp(0, 1).toDouble();

  double get remaining => saved >= target ? 0 : target - saved;

  bool get isReached => saved >= target;

  SavingsGoal copyWith({String? name, double? target, double? saved}) {
    return SavingsGoal(
      name: name ?? this.name,
      target: target ?? this.target,
      saved: saved ?? this.saved,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'target': target, 'saved': saved};
  }
}
