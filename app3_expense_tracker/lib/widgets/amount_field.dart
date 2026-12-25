import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../theme/app_theme.dart';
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
    const amountStyle = TextStyle(
      color: Colors.white,
      fontSize: 64,
      height: 1.2,
      fontWeight: FontWeight.w800,
    );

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
          TextFormField(
            key: const Key('amount-input'),
            controller: controller,
            autofocus: autofocus,
            validator: Validators.amount,
            textAlign: TextAlign.center,
            textInputAction: TextInputAction.next,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [LengthLimitingTextInputFormatter(12)],
            cursorColor: AppColors.peach,
            cursorHeight: 56,
            style: amountStyle,
            decoration: InputDecoration(
              filled: false,
              hintText: '₦0',
              hintStyle: amountStyle.copyWith(color: AppColors.mauve),
              helper: const Center(
                child: Text(
                  'Amount in naira',
                  style: TextStyle(color: AppColors.rose, fontSize: 15),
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
          ),
        ],
      ),
    );
  }
}
