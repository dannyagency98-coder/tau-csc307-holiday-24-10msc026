abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?[\d\s-]{7,20}$');
  static final _matric = RegExp(r'^[A-Za-z0-9/-]+$');

  static String? required(String? input) {
    return input == null || input.trim().isEmpty ? 'This is required' : null;
  }

  static String? matricNumber(String? input) {
    return required(input) ??
        (_matric.hasMatch(input!.trim())
            ? null
            : 'Use letters, numbers, / or - only');
  }

  static String? email(String? input) {
    return required(input) ??
        (_email.hasMatch(input!.trim()) ? null : 'Enter a valid email');
  }

  static String? phone(String? input) {
    return required(input) ??
        (_phone.hasMatch(input!.trim()) ? null : 'Enter a valid phone number');
  }
}
