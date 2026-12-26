import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../models/transfer.dart';
import '../state/budget_store.dart';
import '../utils/account_icons.dart';
import '../utils/formatters.dart';
import '../widgets/amount_privacy.dart';
import '../widgets/form_sheet.dart';
import '../widgets/icon_badge.dart';
import '../widgets/plum_app_bar.dart';
import '../widgets/transfer_sheet.dart';

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key, required this.store});

  final BudgetStore store;

  Future<void> _move(BuildContext context) async {
    final transfer = await showFormSheet<Transfer>(
      context,
      TransferSheet(store: store),
    );
    if (transfer != null) await store.saveTransfer(transfer);
  }

  void _remove(BuildContext context, Transfer transfer) {
    store.removeTransfer(transfer);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text('${Formatters.money(transfer.amount)} moved back'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.saveTransfer(transfer),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PlumAppBar(title: 'Accounts'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                for (final account in Account.values)
                  _AccountCard(
                    account: account,
                    balance: store.balanceOf(account),
                    onTap: () => Navigator.pop(context, account),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _move(context),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: const Text('Move money'),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Money moved',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (store.transfers.isEmpty) const _NothingMoved(),
                for (final transfer in store.transfers)
                  _TransferCard(
                    key: ValueKey(transfer.id),
                    transfer: transfer,
                    onRemove: () => _remove(context, transfer),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.balance,
    required this.onTap,
  });

  final Account account;
  final double balance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                IconBadge(icon: account.icon, color: scheme.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              account.label,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                AmountPrivacy.money(context, balance),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        account.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({
    super.key,
    required this.transfer,
    required this.onRemove,
  });

  final Transfer transfer;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${transfer.from.label} to '
                      '${transfer.to.label.toLowerCase()}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      Formatters.day(transfer.date),
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AmountPrivacy.money(context, transfer.amount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove this move',
                color: scheme.onSurfaceVariant,
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NothingMoved extends StatelessWidget {
  const _NothingMoved();

  @override
  Widget build(BuildContext context) {
    return Text(
      'When you withdraw cash or fund a wallet, move the money here. Your '
      'total balance stays the same.',
      style: TextStyle(
        fontSize: 16,
        height: 1.4,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
