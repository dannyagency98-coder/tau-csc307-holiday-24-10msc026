import 'package:material_ui/material_ui.dart';

import '../models/account.dart';

extension AccountIcon on Account {
  IconData get icon => switch (this) {
    Account.bank => Icons.account_balance_rounded,
    Account.cash => Icons.payments_rounded,
    Account.mobile => Icons.phone_iphone_rounded,
  };
}
