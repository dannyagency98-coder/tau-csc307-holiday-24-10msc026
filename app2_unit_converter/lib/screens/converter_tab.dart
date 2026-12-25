import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/unit_category.dart';
import '../services/unit_converter.dart';
import '../services/validators.dart';
import '../widgets/adaptive_tab_layout.dart';
import '../widgets/unit_dropdown.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  final _inputController = TextEditingController(text: '1');
  var _category = UnitCategory.temperature;
  late var _from = _category.units[0];
  late var _to = _category.units[1];

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _selectCategory(UnitCategory category) {
    setState(() {
      _category = category;
      _from = category.units[0];
      _to = category.units[1];
    });
  }

  void _selectFrom(MeasurementUnit unit) {
    setState(() {
      if (unit == _to) _to = _from;
      _from = unit;
    });
  }

  void _selectTo(MeasurementUnit unit) {
    setState(() {
      if (unit == _from) _from = _to;
      _to = unit;
    });
  }

  void _swapUnits() {
    setState(() {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final input = _inputController.text;
    final error = Validators.measurement(input, _category, _from);
    final value = error == null ? Validators.parseNumber(input) : null;

    return AdaptiveTabLayout(
      primary: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<UnitCategory>(
            showSelectedIcon: false,
            segments: [
              for (final category in UnitCategory.values)
                ButtonSegment(
                  value: category,
                  label: Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selected: {_category},
            onSelectionChanged: (selection) => _selectCategory(selection.first),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InputPanel(
                  controller: _inputController,
                  error: error,
                  units: _category.units,
                  unit: _from,
                  onChanged: () => setState(() {}),
                  onUnitChanged: _selectFrom,
                ),
                _SwapDivider(onPressed: _swapUnits),
                _ResultPanel(
                  result: value == null
                      ? null
                      : UnitConverter.convert(value, _from, _to),
                  units: _category.units,
                  unit: _to,
                  onUnitChanged: _selectTo,
                ),
              ],
            ),
          ),
        ],
      ),
      secondary: _AllUnitsList(category: _category, from: _from, value: value),
    );
  }
}

class _InputPanel extends StatelessWidget {
  const _InputPanel({
    required this.controller,
    required this.error,
    required this.units,
    required this.unit,
    required this.onChanged,
    required this.onUnitChanged,
  });

  final TextEditingController controller;
  final String? error;
  final List<MeasurementUnit> units;
  final MeasurementUnit unit;
  final VoidCallback onChanged;
  final ValueChanged<MeasurementUnit> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'From ${unit.name}',
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('converter-input'),
                  controller: controller,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  inputFormatters: [LengthLimitingTextInputFormatter(15)],
                  cursorHeight: 36,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    filled: false,
                    hintText: '0',
                    errorText: error,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              UnitDropdown(units: units, value: unit, onChanged: onUnitChanged),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwapDivider extends StatelessWidget {
  const _SwapDivider({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(height: 1)),
        IconButton.filled(
          tooltip: 'Swap units',
          onPressed: onPressed,
          icon: const Icon(Icons.swap_vert_rounded),
        ),
        const SizedBox(width: 20, child: Divider(height: 1)),
      ],
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.result,
    required this.units,
    required this.unit,
    required this.onUnitChanged,
  });

  final double? result;
  final List<MeasurementUnit> units;
  final MeasurementUnit unit;
  final ValueChanged<MeasurementUnit> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = result;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'To ${unit.name}',
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value == null ? '–' : UnitConverter.format(value),
                    key: const Key('converter-result'),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              UnitDropdown(units: units, value: unit, onChanged: onUnitChanged),
            ],
          ),
        ],
      ),
    );
  }
}

class _AllUnitsList extends StatelessWidget {
  const _AllUnitsList({
    required this.category,
    required this.from,
    required this.value,
  });

  final UnitCategory category;
  final MeasurementUnit from;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final input = value;
    final units = category.units.where((unit) => unit != from).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          input == null
              ? 'In every unit'
              : '${UnitConverter.format(input)} ${from.symbol} in every unit',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        for (final unit in units) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    unit.name,
                    style: TextStyle(
                      fontSize: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    input == null
                        ? '–'
                        : '${UnitConverter.format(UnitConverter.convert(input, from, unit))} ${unit.symbol}',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (unit != units.last) const Divider(height: 1),
        ],
      ],
    );
  }
}
