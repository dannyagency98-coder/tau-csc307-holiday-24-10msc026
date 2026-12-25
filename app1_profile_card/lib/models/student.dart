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
    this.photoAsset,
  });

  final String fullName;
  final String matricNumber;
  final String department;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String github;
  final String? photoAsset;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }
}
