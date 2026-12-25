import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/savings_goal.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

class GoalForm extends StatefulWidget {
  const GoalForm({super.key, required this.goal, required this.onSaved});

  final SavingsGoal? goal;
  final ValueChanged<SavingsGoal> onSaved;

  @override
  State<GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<GoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.goal?.name);
  late final _target = TextEditingController(
    text: switch (widget.goal) {
      final goal? => Formatters.input(goal.target),
      null => '',
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSaved(
      SavingsGoal(
        name: _name.text.trim(),
        target: Validators.parseAmount(_target.text)!,
        saved: widget.goal?.saved ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.goal == null ? 'What are you saving for?' : 'Edit your goal',
            style: const TextStyle(
              fontSize: 34,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            key: const Key('goal-name'),
            controller: _name,
            validator: Validators.title,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            decoration: const InputDecoration(labelText: 'Goal'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('goal-target'),
            controller: _target,
            validator: Validators.amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onFieldSubmitted: (_) => _save(),
            inputFormatters: [LengthLimitingTextInputFormatter(12)],
            decoration: const InputDecoration(
              labelText: 'Target amount',
              prefixText: '₦ ',
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save goal')),
        ],
      ),
    );
  }
}
