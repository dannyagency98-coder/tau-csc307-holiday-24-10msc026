import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.type,
    required this.autofocus,
    required this.onTypeChanged,
  });

  final TextEditingController controller;
  final TransactionType type;
  final bool autofocus;
  final ValueChanged<TransactionType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        children: [
          SegmentedButton<TransactionType>(
            showSelectedIcon: false,
            style: ButtonStyle(
              side: const WidgetStatePropertyAll(BorderSide.none),
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.peach
                    : AppColors.plumDeep,
              ),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? AppColors.plumDeep
                    : AppColors.rose,
              ),
            ),
            segments: [
              for (final option in TransactionType.values)
                ButtonSegment(
                  value: option,
                  label: Text(option.label, maxLines: 1),
                ),
            ],
            selected: {type},
            onSelectionChanged: (types) => onTypeChanged(types.first),
          ),
          const SizedBox(height: 20),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => _buildInput(controller.text),
          ),
        ],
      ),
    );
  }

  Widget _buildInput(String text) {
    final amount = Validators.parseAmount(text) ?? 0;
    final amountStyle = TextStyle(
      color: Colors.white,
      fontSize: switch (text.length) {
        > 10 => 40,
        > 7 => 52,
        _ => 64,
      },
      height: 1.2,
      fontWeight: FontWeight.w800,
    );

    return TextFormField(
      key: const Key('amount-input'),
      controller: controller,
      autofocus: autofocus,
      validator: Validators.amount,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.next,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [LengthLimitingTextInputFormatter(12)],
      showCursor: text.isNotEmpty,
      cursorColor: AppColors.peach,
      style: amountStyle,
      strutStyle: const StrutStyle(fontSize: 64, height: 1.2),
      decoration: InputDecoration(
        filled: false,
        hintText: '₦0',
        hintStyle: amountStyle.copyWith(color: AppColors.mauve),
        helper: Center(
          child: Text(
            amount > 0 ? Formatters.money(amount) : 'Amount in naira',
            style: const TextStyle(color: AppColors.rose, fontSize: 15),
          ),
        ),
        errorStyle: const TextStyle(
          color: AppColors.peach,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
