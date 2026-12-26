class Attendance {
  const Attendance({this.present = 0, this.missed = 0});

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      present: json['present'] as int,
      missed: json['missed'] as int,
    );
  }

  static const requiredRate = 0.75;

  final int present;
  final int missed;

  int get total => present + missed;

  double get rate => total == 0 ? 0 : present / total;

  bool get isEnough => rate >= requiredRate;

  int get classesToRecover => isEnough ? 0 : 3 * missed - present;

  int get classesToSpare => isEnough ? (present - 3 * missed) ~/ 3 : 0;

  Attendance record({required bool isPresent}) {
    return Attendance(
      present: isPresent ? present + 1 : present,
      missed: isPresent ? missed : missed + 1,
    );
  }

  Map<String, dynamic> toJson() => {'present': present, 'missed': missed};
}
