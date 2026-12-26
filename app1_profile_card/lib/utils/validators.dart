abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?(?:[\s-]*\d){7,15}$');
  static final _github = RegExp(r'^[A-Za-z0-9-]+$');
  static final _githubPrefix = RegExp(
    r'^(?:https?://)?(?:www\.)?github\.com/|^@',
    caseSensitive: false,
  );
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

  static String githubName(String input) {
    return input
        .trim()
        .replaceFirst(_githubPrefix, '')
        .replaceFirst(RegExp(r'/$'), '');
  }

  static String? github(String? input) {
    return required(input) ??
        (_github.hasMatch(githubName(input!))
            ? null
            : 'Enter a GitHub username');
  }

  static String? email(String? input) {
    return required(input) ??
        (_email.hasMatch(input!.trim()) ? null : 'Enter a valid email');
  }

  static String? optional(String? input) => null;

  static String? optionalPhone(String? input) {
    return input == null || input.trim().isEmpty ? null : phone(input);
  }

  static String? phone(String? input) {
    return required(input) ??
        (_phone.hasMatch(input!.trim()) ? null : 'Enter a valid phone number');
  }
}
