class AcademicRecord {
  const AcademicRecord({required this.cgpa, required this.units});

  factory AcademicRecord.fromJson(Map<String, dynamic> json) {
    return AcademicRecord(
      cgpa: (json['cgpa'] as num).toDouble(),
      units: json['units'] as int,
    );
  }

  final double cgpa;
  final int units;

  bool matches(AcademicRecord? other) {
    return cgpa == other?.cgpa && units == other?.units;
  }

  Map<String, dynamic> toJson() => {'cgpa': cgpa, 'units': units};
}
