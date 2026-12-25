class TargetPlan {
  const TargetPlan({required this.cgpa, required this.unitsLeft});

  factory TargetPlan.fromJson(Map<String, dynamic> json) {
    return TargetPlan(
      cgpa: (json['cgpa'] as num).toDouble(),
      unitsLeft: json['unitsLeft'] as int,
    );
  }

  final double cgpa;
  final int unitsLeft;

  Map<String, dynamic> toJson() => {'cgpa': cgpa, 'unitsLeft': unitsLeft};
}
