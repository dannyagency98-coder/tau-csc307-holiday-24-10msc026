import 'package:material_ui/material_ui.dart';

import '../models/unit_category.dart';

class UnitDropdown extends StatelessWidget {
  const UnitDropdown({
    super.key,
    required this.units,
    required this.value,
    required this.onChanged,
  });

  final List<MeasurementUnit> units;
  final MeasurementUnit value;
  final ValueChanged<MeasurementUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DropdownButtonHideUnderline(
      child: DropdownButton<MeasurementUnit>(
        value: value,
        borderRadius: BorderRadius.circular(12),
        menuWidth: 200,
        selectedItemBuilder: (context) => [
          for (final unit in units)
            Center(
              child: Text(
                unit.symbol,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
        ],
        items: [
          for (final unit in units)
            DropdownMenuItem(
              value: unit,
              child: Text(
                '${unit.name} (${unit.symbol})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (unit) {
          if (unit != null) onChanged(unit);
        },
      ),
    );
  }
}
