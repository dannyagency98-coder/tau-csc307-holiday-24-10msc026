import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/account_icons.dart';
import 'amount_privacy.dart';

class AccountStrip extends StatelessWidget {
  const AccountStrip({super.key, required this.store, required this.onTap});

  final BudgetStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.plumDeep,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: IntrinsicHeight(
            child: Row(
              children: [
                for (final account in Account.values) ...[
                  if (account != Account.values.first)
                    const VerticalDivider(width: 1, color: AppColors.plum),
                  Expanded(child: _buildAccount(context, account)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccount(BuildContext context, Account account) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(account.icon, size: 16, color: AppColors.peach),
                const SizedBox(width: 6),
                Text(
                  account.label,
                  style: const TextStyle(color: AppColors.rose, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AmountPrivacy.money(context, store.balanceOf(account)),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
