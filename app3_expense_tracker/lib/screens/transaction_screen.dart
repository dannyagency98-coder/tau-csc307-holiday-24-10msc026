import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/account.dart';
import '../models/repeating_transaction.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/account_picker.dart';
import '../widgets/amount_field.dart';
import '../widgets/category_picker.dart';
import '../widgets/plum_app_bar.dart';
import '../widgets/repeat_picker.dart';
import '../widgets/suggestion_chips.dart';

typedef TransactionDraft = ({Transaction transaction, RepeatInterval? repeat});

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({
    super.key,
    this.transaction,
    this.suggestions = const [],
  });

  final Transaction? transaction;
  final List<Transaction> suggestions;

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.transaction?.title);
  late final _amount = TextEditingController(
    text: switch (widget.transaction) {
      final transaction? => Formatters.input(transaction.amount),
      null => '',
    },
  );
  late var _category = widget.transaction?.category ?? TransactionCategory.food;
  late var _date =
      widget.transaction?.date ?? DateUtils.dateOnly(DateTime.now());
  late var _account = widget.transaction?.account ?? Account.bank;
  RepeatInterval? _repeat;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _selectType(TransactionType type) {
    if (type == _category.type) return;
    setState(() => _category = TransactionCategory.forType(type).first);
  }

  void _useAgain(Transaction transaction) {
    FocusScope.of(context).unfocus();
    setState(() {
      _title.text = transaction.title;
      _amount.text = Formatters.input(transaction.amount);
      _category = transaction.category;
      _account = transaction.account;
    });
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final earliest = DateTime(now.year - 5);
    final picked = await showDatePicker(
      context: context,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child!,
      ),
      initialDate: _date,
      firstDate: _date.isBefore(earliest) ? _date : earliest,
      lastDate: _date.isAfter(now) ? _date : now,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final transaction = Transaction(
      id:
          widget.transaction?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      amount: Validators.parseAmount(_amount.text)!,
      category: _category,
      date: _date,
      account: _account,
    );
    Navigator.pop<TransactionDraft>(context, (
      transaction: transaction,
      repeat: _repeat,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.transaction == null;
    return Scaffold(
      appBar: PlumAppBar(title: isNew ? 'New transaction' : 'Edit transaction'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: AppColors.plum,
                child: AmountField(
                  controller: _amount,
                  type: _category.type,
                  autofocus: isNew,
                  onTypeChanged: _selectType,
                ),
              ),
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _buildDetails(isNew),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(bool isNew) {
    final suggestions = widget.suggestions
        .where((item) => item.type == _category.type)
        .toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (suggestions.isNotEmpty) ...[
            SuggestionChips(suggestions: suggestions, onSelected: _useAgain),
            const SizedBox(height: 20),
          ],
          TextFormField(
            key: const Key('title-input'),
            controller: _title,
            validator: Validators.title,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(60)],
            decoration: const InputDecoration(labelText: 'What was it for?'),
          ),
          const SizedBox(height: 20),
          CategoryPicker(
            type: _category.type,
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              onTap: _pickDate,
              leading: Icon(
                Icons.calendar_today_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                Formatters.date(_date),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 20),
          AccountPicker(
            title: _category.type == TransactionType.income
                ? 'Paid into'
                : 'Paid from',
            selected: _account,
            onSelected: (account) => setState(() => _account = account),
          ),
          if (isNew) ...[
            const SizedBox(height: 20),
            RepeatPicker(
              selected: _repeat,
              onSelected: (interval) => setState(() => _repeat = interval),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            child: Text(
              isNew
                  ? 'Save ${_category.type.label.toLowerCase()}'
                  : 'Save changes',
            ),
          ),
        ],
      ),
    );
  }
}
