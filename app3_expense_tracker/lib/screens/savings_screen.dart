import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/savings_goal.dart';
import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/goal_form.dart';
import '../widgets/goal_ring.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key, required this.store});

  final BudgetStore store;

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  var _isEditing = false;

  BudgetStore get _store => widget.store;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _saveGoal(SavingsGoal goal) async {
    setState(() => _isEditing = false);
    await _store.setGoal(goal);
  }

  Future<void> _move(SavingsGoal goal, {required bool isDeposit}) async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Validators.parseAmount(_amount.text)!;
    if (!isDeposit && amount > Validators.toKobo(goal.saved)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('You have ${Formatters.money(goal.saved)} saved'),
          ),
        );
      return;
    }
    HapticFeedback.lightImpact();
    FocusScope.of(context).unfocus();
    _amount.clear();
    final change = isDeposit ? amount : -amount;
    await _store.setGoal(
      goal.copyWith(saved: Validators.toKobo(goal.saved + change)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final goal = _store.goal;
        final showsForm = goal == null || _isEditing;
        return PopScope(
          canPop: !_isEditing,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _isEditing = false);
          },
          child: Scaffold(
            appBar: _buildAppBar(goal),
            body: SafeArea(
              top: false,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      child: showsForm
                          ? GoalForm(goal: goal, onSaved: _saveGoal)
                          : _buildProgress(goal),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(SavingsGoal? goal) {
    return AppBar(
      backgroundColor: AppColors.plum,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      title: const Text(
        'Savings goal',
        style: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      actions: [
        if (goal != null && !_isEditing) ...[
          IconButton(
            tooltip: 'Edit goal',
            onPressed: () => setState(() => _isEditing = true),
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            tooltip: 'Delete goal',
            onPressed: () => _delete(goal),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }

  void _delete(SavingsGoal goal) {
    _store.setGoal(null);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text('${goal.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.setGoal(goal),
          ),
        ),
      );
  }

  Widget _buildProgress(SavingsGoal goal) {
    final scheme = Theme.of(context).colorScheme;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            goal.name,
            style: const TextStyle(
              fontSize: 34,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            goal.isReached
                ? 'Goal reached'
                : '${Formatters.money(goal.remaining)} to go',
            style: TextStyle(fontSize: 18, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 28),
          Center(child: GoalRing(goal: goal)),
          const SizedBox(height: 32),
          TextFormField(
            key: const Key('goal-amount'),
            controller: _amount,
            validator: Validators.amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [LengthLimitingTextInputFormatter(12)],
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₦ ',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _move(goal, isDeposit: true),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add money'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: goal.saved == 0
                ? null
                : () => _move(goal, isDeposit: false),
            child: const Text('Take money out'),
          ),
        ],
      ),
    );
  }
}
