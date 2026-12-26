import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../models/transfer.dart';
import '../state/budget_store.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import 'account_picker.dart';
import 'form_sheet.dart';

class TransferSheet extends StatefulWidget {
  const TransferSheet({super.key, required this.store});

  final BudgetStore store;

  @override
  State<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<TransferSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  var _from = Account.bank;
  var _to = Account.cash;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _setFrom(Account account) {
    setState(() {
      if (account == _to) _to = _from;
      _from = account;
    });
  }

  void _setTo(Account account) {
    setState(() {
      if (account == _from) _from = _to;
      _to = account;
    });
  }

  String? _validate(String? text) {
    final problem = Validators.amount(text);
    if (problem != null) return problem;
    final available = widget.store.balanceOf(_from);
    if (Validators.parseAmount(text!)! <= available + 0.001) return null;
    return available > 0
        ? '${_from.label} has ${Formatters.money(available)}'
        : '${_from.label} has no money to move';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.pop(
      context,
      Transfer(
        id: now.microsecondsSinceEpoch.toString(),
        from: _from,
        to: _to,
        amount: Validators.parseAmount(_amount.text)!,
        date: DateUtils.dateOnly(now),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormSheet(
      formKey: _formKey,
      title: 'Move money',
      children: [
        AccountPicker(title: 'From', selected: _from, onSelected: _setFrom),
        const SizedBox(height: 16),
        AccountPicker(title: 'To', selected: _to, onSelected: _setTo),
        const SizedBox(height: 20),
        TextFormField(
          key: const Key('transfer-amount'),
          controller: _amount,
          autofocus: true,
          validator: _validate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [LengthLimitingTextInputFormatter(12)],
          decoration: const InputDecoration(labelText: 'Amount in naira'),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Move')),
      ],
    );
  }
}
