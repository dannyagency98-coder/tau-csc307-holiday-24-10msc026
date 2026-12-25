import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';

extension CategoryIcon on TransactionCategory {
  IconData get icon => switch (this) {
    TransactionCategory.food => Icons.restaurant_rounded,
    TransactionCategory.transport => Icons.directions_bus_rounded,
    TransactionCategory.data => Icons.wifi_rounded,
    TransactionCategory.shopping => Icons.shopping_bag_rounded,
    TransactionCategory.allowance => Icons.account_balance_wallet_rounded,
    TransactionCategory.gift => Icons.card_giftcard_rounded,
    TransactionCategory.work => Icons.work_rounded,
    TransactionCategory.otherExpense => Icons.receipt_long_rounded,
    TransactionCategory.otherIncome => Icons.savings_rounded,
  };
}
