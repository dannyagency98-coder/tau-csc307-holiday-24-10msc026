import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';

extension CategoryColor on TransactionCategory {
  Color colorIn(ColorScheme scheme) {
    final isLight = scheme.brightness == Brightness.light;
    return switch (this) {
      TransactionCategory.food => Color(isLight ? 0xFFC2571A : 0xFFDB6A28),
      TransactionCategory.transport => Color(isLight ? 0xFF2A6FD0 : 0xFF4A8AE6),
      TransactionCategory.data => Color(isLight ? 0xFF8A7400 : 0xFF9A8A1E),
      TransactionCategory.shopping => Color(isLight ? 0xFFB0308A : 0xFFD052A0),
      TransactionCategory.otherExpense => Color(
        isLight ? 0xFF7A6A60 : 0xFFB3A39A,
      ),
      _ => scheme.income,
    };
  }
}
