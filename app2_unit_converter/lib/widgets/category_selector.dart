import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/unit_category.dart';
import '../theme/app_theme.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final UnitCategory selected;
  final ValueChanged<UnitCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [
          for (final category in UnitCategory.values)
            _CategoryOption(
              category: category,
              isSelected: category == selected,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(category);
              },
            ),
        ],
      ),
    );
  }
}

class _CategoryOption extends StatefulWidget {
  const _CategoryOption({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final UnitCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_CategoryOption> createState() => _CategoryOptionState();
}

class _CategoryOptionState extends State<_CategoryOption> {
  @override
  void didUpdateWidget(_CategoryOption oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bringIntoView());
    }
  }

  void _bringIntoView() {
    if (!mounted) return;
    Scrollable.of(context).position.ensureVisible(
      context.findRenderObject()!,
      alignment: 0.5,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final foreground = widget.isSelected ? AppColors.cobalt : AppColors.sky;
    return Semantics(
      button: true,
      selected: widget.isSelected,
      child: Material(
        color: widget.isSelected ? Colors.white : AppColors.cobaltDeep,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            child: Row(
              children: [
                Icon(widget.category.icon, size: 20, color: foreground),
                const SizedBox(width: 8),
                Text(
                  widget.category.label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
