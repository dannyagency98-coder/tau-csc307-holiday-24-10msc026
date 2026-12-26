import 'package:material_ui/material_ui.dart';

import '../models/debt.dart';
import '../utils/formatters.dart';

class DebtCard extends StatelessWidget {
  const DebtCard({
    super.key,
    required this.debt,
    required this.onTap,
    required this.onToggled,
    required this.onRemove,
  });

  final Debt debt;
  final VoidCallback onTap;
  final VoidCallback onToggled;
  final VoidCallback onRemove;

  String get _status {
    if (debt.isSettled) return debt.isOwedToMe ? 'Paid you back' : 'You paid';
    return debt.isOwedToMe ? 'Owes you' : 'You owe';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 4, 10),
            child: Row(
              children: [
                Checkbox(
                  semanticLabel: '${debt.person} settled',
                  value: debt.isSettled,
                  onChanged: (_) => onToggled(),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        debt.person,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _status,
                        style: TextStyle(
                          fontSize: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Formatters.money(debt.amount),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: debt.isSettled ? scheme.onSurfaceVariant : null,
                        decoration: debt.isSettled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${debt.person}',
                  color: scheme.onSurfaceVariant,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
