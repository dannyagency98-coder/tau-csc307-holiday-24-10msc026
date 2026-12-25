import 'package:material_ui/material_ui.dart';

import '../models/unit_category.dart';

class UnitButton extends StatelessWidget {
  const UnitButton({
    super.key,
    required this.units,
    required this.selected,
    required this.foreground,
    required this.background,
    required this.onSelected,
  });

  final List<MeasurementUnit> units;
  final MeasurementUnit selected;
  final Color foreground;
  final Color background;
  final ValueChanged<MeasurementUnit> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MeasurementUnit>(
      tooltip: 'Change ${selected.name}',
      initialValue: selected,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (context) => [
        for (final unit in units)
          PopupMenuItem(
            value: unit,
            child: Text('${unit.name} (${unit.symbol})'),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.fromLTRB(16, 8, 10, 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                selected.name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.expand_more_rounded, color: foreground, size: 20),
          ],
        ),
      ),
    );
  }
}
