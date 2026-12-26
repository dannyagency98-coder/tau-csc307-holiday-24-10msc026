import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';
import '../utils/validators.dart';

class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key, required this.title, required this.current});

  static const cleared = 0.0;

  final String title;
  final double? current;

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: switch (widget.current) {
      final budget? => Formatters.input(budget),
      null => '',
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, Validators.parseAmount(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Expanded(child: Text(widget.title)),
          if (widget.current != null)
            IconButton(
              tooltip: 'Remove amount',
              onPressed: () => Navigator.pop(context, BudgetDialog.cleared),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('budget-input'),
          controller: _controller,
          autofocus: true,
          validator: Validators.amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onFieldSubmitted: (_) => _save(),
          inputFormatters: [LengthLimitingTextInputFormatter(12)],
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '₦ ',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
