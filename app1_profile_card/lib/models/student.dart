import 'dart:convert';
import 'dart:typed_data';

class Student {
  const Student({
    required this.fullName,
    required this.matricNumber,
    required this.department,
    required this.level,
    required this.bio,
    required this.email,
    required this.phone,
    required this.github,
    this.photo,
    this.emergencyName = '',
    this.emergencyPhone = '',
    this.bloodGroup = '',
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      fullName: json['fullName'] as String,
      matricNumber: json['matricNumber'] as String,
      department: json['department'] as String,
      level: json['level'] as String,
      bio: json['bio'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      github: json['github'] as String,
      photo: switch (json['photo']) {
        final String source => base64Decode(source),
        _ => null,
      },
      emergencyName: json['emergencyName'] as String? ?? '',
      emergencyPhone: json['emergencyPhone'] as String? ?? '',
      bloodGroup: json['bloodGroup'] as String? ?? '',
    );
  }

  final String fullName;
  final String matricNumber;
  final String department;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String github;
  final Uint8List? photo;
  final String emergencyName;
  final String emergencyPhone;
  final String bloodGroup;

  static const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  bool get hasEmergencyDetails {
    return emergencyPhone.isNotEmpty || bloodGroup.isNotEmpty;
  }

  String get initials {
    return fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => String.fromCharCode(part.runes.first).toUpperCase())
        .join();
  }

  Map<String, dynamic> toJson() {
    final image = photo;
    return {
      'fullName': fullName,
      'matricNumber': matricNumber,
      'department': department,
      'level': level,
      'bio': bio,
      'email': email,
      'phone': phone,
      'github': github,
      'photo': image == null ? null : base64Encode(image),
      'emergencyName': emergencyName,
      'emergencyPhone': emergencyPhone,
      'bloodGroup': bloodGroup,
    };
  }
}
