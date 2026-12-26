import 'package:material_ui/material_ui.dart';

import '../models/repeating_transaction.dart';
import '../state/budget_store.dart';
import '../utils/formatters.dart';
import '../widgets/category_badge.dart';
import '../widgets/plum_app_bar.dart';

class RepeatingScreen extends StatelessWidget {
  const RepeatingScreen({super.key, required this.store});

  final BudgetStore store;

  void _stop(BuildContext context, RepeatingTransaction item) {
    store.stopRepeating(item);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 5),
          content: Text('${item.title} will no longer repeat'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.resumeRepeating(item),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PlumAppBar(title: 'Repeating'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = [...store.repeating]
            ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
          return Align(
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
                  if (items.isEmpty) const _NothingRepeats(),
                  for (final item in items)
                    _RepeatingCard(
                      item: item,
                      onStop: () => _stop(context, item),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RepeatingCard extends StatelessWidget {
  const _RepeatingCard({required this.item, required this.onStop});

  final RepeatingTransaction item;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            children: [
              CategoryBadge(category: item.category),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${Formatters.money(item.amount)} '
                      '${item.interval.description.toLowerCase()}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    Text(
                      'Next on ${Formatters.date(item.nextDate)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Stop repeating ${item.title}',
                color: scheme.onSurfaceVariant,
                onPressed: onStop,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NothingRepeats extends StatelessWidget {
  const _NothingRepeats();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Nothing repeats yet',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'When you add a transaction, set it to repeat weekly or monthly. '
          'Good for allowance, data plans and transport.',
          style: TextStyle(
            fontSize: 16,
            height: 1.4,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
