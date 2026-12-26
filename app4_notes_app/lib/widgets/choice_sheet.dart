import 'package:material_ui/material_ui.dart';

typedef Choice<T> = ({T value, IconData icon, String label});

Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  T? selected,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _ChoiceSheet(title: title, choices: choices, selected: selected),
  );
}

class _ChoiceSheet<T> extends StatelessWidget {
  const _ChoiceSheet({
    required this.title,
    required this.choices,
    required this.selected,
  });

  final String title;
  final List<Choice<T>> choices;
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final (:value, :icon, :label) in choices)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Navigator.pop(context, value),
                leading: Icon(icon, color: scheme.primary),
                title: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: value == selected
                    ? Icon(Icons.check_rounded, color: scheme.primary)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
