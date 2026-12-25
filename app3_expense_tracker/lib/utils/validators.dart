abstract final class Validators {
  static const maxAmount = 999999999.0;

  static double? parseAmount(String? input) {
    final value = double.tryParse((input ?? '').trim().replaceAll(',', ''));
    return value != null && value.isFinite ? value : null;
  }

  static String? title(String? input) {
    return input == null || input.trim().isEmpty ? 'Enter a title' : null;
  }

  static String? amount(String? input) {
    if (input == null || input.trim().isEmpty) return 'Enter an amount';
    final value = parseAmount(input);
    if (value == null) return 'Enter a valid number';
    if (value < 0.01) return 'Amount must be more than zero';
    if (value > maxAmount) return 'Amount is too large';
    return null;
  }
}
