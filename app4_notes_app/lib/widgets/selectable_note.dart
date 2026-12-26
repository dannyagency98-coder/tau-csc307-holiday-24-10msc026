import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class SelectableNote extends StatelessWidget {
  const SelectableNote({
    super.key,
    required this.title,
    required this.isSelecting,
    required this.isSelected,
    required this.onSelected,
    required this.child,
  });

  final String title;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onSelected;
  final Widget child;

  void _select() {
    HapticFeedback.selectionClick();
    onSelected();
  }

  @override
  Widget build(BuildContext context) {
    if (!isSelecting) {
      return GestureDetector(onLongPress: _select, child: child);
    }
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ExcludeSemantics(child: IgnorePointer(child: child)),
        Positioned.fill(
          child: Semantics(
            button: true,
            selected: isSelected,
            label: title,
            child: Material(
              color: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: isSelected
                    ? BorderSide(color: scheme.primary, width: 3)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _select,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _SelectionMark(isSelected: isSelected),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: isSelected ? scheme.primary : scheme.surface,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: isSelected
          ? Icon(Icons.check_rounded, size: 18, color: scheme.onPrimary)
          : null,
    );
  }
}
