import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/deadline.dart';
import '../state/school_store.dart';
import '../widgets/deadline_card.dart';
import '../widgets/deadline_sheet.dart';
import '../widgets/empty_message.dart';
import '../widgets/form_sheet.dart';
import '../widgets/section.dart';

class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({super.key, required this.store});

  final SchoolStore store;

  Future<void> _edit(BuildContext context, [Deadline? deadline]) async {
    final result = await showFormSheet<Deadline>(
      context,
      DeadlineSheet(deadline: deadline),
    );
    if (result != null) await store.saveDeadline(result);
  }

  void _toggle(Deadline deadline) {
    HapticFeedback.selectionClick();
    store.saveDeadline(deadline.withDone(!deadline.isDone));
  }

  void _remove(BuildContext context, Deadline deadline) {
    store.removeDeadline(deadline);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('${deadline.title} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.saveDeadline(deadline),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deadlines')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final open = store.openDeadlines;
          final finished = store.finishedDeadlines;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  if (open.isEmpty)
                    EmptyMessage(
                      title: finished.isEmpty
                          ? 'No deadlines yet'
                          : 'All caught up',
                      detail:
                          'Add assignments, tests and exams. The next one '
                          'shows on your ID page.',
                    ),
                  for (final deadline in open) _buildCard(context, deadline),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => _edit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a deadline'),
                  ),
                  if (finished.isNotEmpty)
                    Section(
                      title: 'Finished',
                      child: Column(
                        children: [
                          for (final deadline in finished)
                            _buildCard(context, deadline),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, Deadline deadline) {
    return DeadlineCard(
      key: ValueKey(deadline.id),
      deadline: deadline,
      onTap: () => _edit(context, deadline),
      onToggled: () => _toggle(deadline),
      onRemove: () => _remove(context, deadline),
    );
  }
}
