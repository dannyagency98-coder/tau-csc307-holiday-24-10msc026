import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/card_design.dart';
import '../theme/app_theme.dart';

class DesignPicker extends StatelessWidget {
  const DesignPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CardDesign selected;
  final ValueChanged<CardDesign> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final design in CardDesign.values)
          Expanded(
            child: _DesignOption(
              design: design,
              isSelected: design == selected,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(design);
              },
            ),
          ),
      ],
    );
  }
}

class _DesignOption extends StatelessWidget {
  const _DesignOption({
    required this.design,
    required this.isSelected,
    required this.onTap,
  });

  final CardDesign design;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? scheme.primary : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: _MiniCard(design: design),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                design.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.design});

  final CardDesign design;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 66,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 14, color: design.colors.base),
          Expanded(
            child: Center(
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: design.colors.deep,
                  shape: BoxShape.circle,
                  border: Border.all(color: design.colors.accent, width: 2.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
