import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/category_icons.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  var _type = TransactionType.expense;
  var _category = TransactionCategory.food;
  var _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _selectType(TransactionType type) {
    setState(() {
      _type = type;
      _category = TransactionCategory.forType(type).first;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Transaction(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        amount: Validators.parseAmount(_amountController.text)!,
        category: _category,
        date: _date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Add transaction')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<TransactionType>(
                      showSelectedIcon: false,
                      segments: [
                        for (final type in TransactionType.values)
                          ButtonSegment(value: type, label: Text(type.label)),
                      ],
                      selected: {_type},
                      onSelectionChanged: (types) => _selectType(types.first),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      key: const Key('amount-input'),
                      controller: _amountController,
                      validator: Validators.amount,
                      textInputAction: TextInputAction.next,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '₦ ',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('title-input'),
                      controller: _titleController,
                      validator: Validators.title,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(60)],
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final category in TransactionCategory.forType(
                          _type,
                        ))
                          ChoiceChip(
                            avatar: Icon(
                              category.icon,
                              size: 18,
                              color: _category == category
                                  ? scheme.onPrimary
                                  : scheme.primary,
                            ),
                            showCheckmark: false,
                            label: Text(category.label),
                            selected: _category == category,
                            onSelected: (_) {
                              setState(() => _category = category);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today_rounded),
                        title: const Text('Date'),
                        subtitle: Text(Formatters.date(_date)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: _save,
                      child: Text('Save ${_type.label.toLowerCase()}'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
