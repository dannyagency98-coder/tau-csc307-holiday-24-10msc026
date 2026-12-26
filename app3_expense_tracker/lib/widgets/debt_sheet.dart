import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/debt.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import 'form_sheet.dart';

class DebtSheet extends StatefulWidget {
  const DebtSheet({super.key, this.debt});

  final Debt? debt;

  @override
  State<DebtSheet> createState() => _DebtSheetState();
}

class _DebtSheetState extends State<DebtSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _person = TextEditingController(text: widget.debt?.person);
  late final _amount = TextEditingController(
    text: switch (widget.debt?.amount) {
      final amount? => Formatters.input(amount),
      null => '',
    },
  );
  late final String _id =
      widget.debt?.id ?? DateTime.now().microsecondsSinceEpoch.toString();
  late var _isOwedToMe = widget.debt?.isOwedToMe ?? true;

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Debt(
        id: _id,
        person: _person.text.trim(),
        amount: Validators.parseAmount(_amount.text)!,
        isOwedToMe: _isOwedToMe,
        isSettled: widget.debt?.isSettled ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.debt == null;
    return FormSheet(
      formKey: _formKey,
      title: isNew ? 'Add money owed' : 'Edit money owed',
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: true, label: Text('They owe me', maxLines: 1)),
            ButtonSegment(value: false, label: Text('I owe them', maxLines: 1)),
          ],
          selected: {_isOwedToMe},
          onSelectionChanged: (selection) {
            setState(() => _isOwedToMe = selection.first);
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('debt-person'),
          controller: _person,
          autofocus: isNew,
          validator: Validators.person,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          inputFormatters: [LengthLimitingTextInputFormatter(40)],
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('debt-amount'),
          controller: _amount,
          validator: Validators.amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(12)],
          decoration: const InputDecoration(labelText: 'Amount in naira'),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _save,
          child: Text(isNew ? 'Add' : 'Save changes'),
        ),
      ],
    );
  }
}
