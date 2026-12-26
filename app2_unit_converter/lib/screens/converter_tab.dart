import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/saved_conversion.dart';
import '../models/unit_category.dart';
import '../services/unit_converter.dart';
import '../services/validators.dart';
import '../state/conversion_store.dart';
import '../state/settings_store.dart';
import '../theme/app_theme.dart';
import '../widgets/category_selector.dart';
import '../widgets/saved_conversions.dart';
import '../widgets/split_panel.dart';
import '../widgets/unit_button.dart';
import '../widgets/value_ruler.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key, required this.store, required this.settings});

  final ConversionStore store;
  final SettingsStore settings;

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController(text: '25');
  var _category = UnitCategory.temperature;
  late var _from = _category.units[0];
  late var _to = _category.units[1];

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectCategory(UnitCategory category) {
    FocusScope.of(context).unfocus();
    setState(() {
      _category = category;
      _from = category.units[0];
      _to = category.units[1];
    });
  }

  void _selectFrom(MeasurementUnit unit) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (unit == _to) _to = _from;
      _from = unit;
    });
  }

  void _selectTo(MeasurementUnit unit) {
    FocusScope.of(context).unfocus();
    setState(() {
      if (unit == _from) _from = _to;
      _to = unit;
    });
  }

  void _swapUnits() {
    FocusScope.of(context).unfocus();
    HapticFeedback.selectionClick();
    setState(() {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
    });
  }

  void _setValue(double value) {
    FocusScope.of(context).unfocus();
    setState(() {
      _controller.text = UnitConverter.plain(value);
    });
  }

  void _openSaved(SavedConversion conversion) {
    setState(() {
      _category = conversion.category;
      _from = conversion.from;
      _to = conversion.to;
    });
    _setValue(conversion.value);
  }

  void _removeSaved(SavedConversion conversion) {
    final index = widget.store.saved.indexOf(conversion);
    _toggleSaved(conversion);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: const Text('Conversion removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.store.restore(conversion, index),
          ),
        ),
      );
  }

  void _toggleSaved(SavedConversion conversion) {
    HapticFeedback.selectionClick();
    widget.store.toggle(conversion);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final input = _controller.text;
    final error = Validators.measurement(input, _category, _from);
    final value = error == null ? Validators.parseNumber(input) : null;

    return SplitPanel(
      hero: _buildSource(value, error),
      content: ListenableBuilder(
        listenable: Listenable.merge([widget.store, widget.settings]),
        builder: (context, _) => _buildResults(value),
      ),
    );
  }

  Widget _buildSource(double? value, String? error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        CategorySelector(selected: _category, onSelected: _selectCategory),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UnitButton(
                units: _category.units,
                selected: _from,
                foreground: Colors.white,
                background: AppColors.cobaltDeep,
                onSelected: _selectFrom,
              ),
              _ValueField(
                controller: _controller,
                symbol: _from.symbol,
                error: error,
                onChanged: () => setState(() {}),
              ),
            ],
          ),
        ),
        ValueRuler(
          value: value ?? 0,
          minimum: _from.fromBase(_category.minimumBase),
          onChanged: _setValue,
        ),
      ],
    );
  }

  Widget _buildResults(double? value) {
    final scheme = Theme.of(context).colorScheme;
    final others = _category.units.where(
      (unit) => unit != _from && unit != _to,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: UnitButton(
                  units: _category.units,
                  selected: _to,
                  foreground: scheme.primary,
                  background: scheme.primary.withValues(alpha: 0.1),
                  onSelected: _selectTo,
                ),
              ),
            ),
            _buildSaveButton(value),
            const SizedBox(width: 4),
            IconButton.filled(
              tooltip: 'Swap units',
              onPressed: _swapUnits,
              iconSize: 26,
              padding: const EdgeInsets.all(14),
              icon: const Icon(Icons.swap_vert_rounded),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _ResultValue(
          text: _convert(value, _to),
          symbol: _to.symbol,
          color: scheme.primary,
        ),
        Text(
          UnitConverter.formula(_from, _to, decimals: widget.settings.decimals),
          key: const Key('converter-formula'),
          style: TextStyle(fontSize: 16, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final (index, unit) in others.indexed) ...[
                if (index > 0) const Divider(height: 1),
                _OtherUnitRow(
                  unit: unit,
                  value: _convert(value, unit),
                  onTap: () => _selectTo(unit),
                ),
              ],
            ],
          ),
        ),
        if (widget.store.saved.isNotEmpty) ...[
          const SizedBox(height: 24),
          SavedConversions(
            conversions: widget.store.saved,
            decimals: widget.settings.decimals,
            onSelected: _openSaved,
            onRemoved: _removeSaved,
          ),
        ],
      ],
    );
  }

  Widget _buildSaveButton(double? value) {
    final conversion = value == null
        ? null
        : SavedConversion(
            category: _category,
            from: _from,
            to: _to,
            value: value,
          );
    final isSaved = conversion != null && widget.store.contains(conversion);

    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save conversion',
      onPressed: conversion == null ? null : () => _toggleSaved(conversion),
      iconSize: 28,
      color: Theme.of(context).colorScheme.primary,
      icon: Icon(isSaved ? Icons.star_rounded : Icons.star_outline_rounded),
    );
  }

  String _convert(double? value, MeasurementUnit unit) {
    return value == null
        ? '–'
        : UnitConverter.format(
            UnitConverter.convert(value, _from, unit),
            decimals: widget.settings.decimals,
          );
  }
}

class _ValueField extends StatelessWidget {
  const _ValueField({
    required this.controller,
    required this.symbol,
    required this.error,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String symbol;
  final String? error;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final message = error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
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
                inputFormatters: [LengthLimitingTextInputFormatter(12)],
                cursorColor: AppColors.amber,
                cursorHeight: 60,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
                decoration: const InputDecoration(
                  filled: false,
                  hintText: '0',
                  hintStyle: TextStyle(color: AppColors.sky),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 12),
            _Symbol(symbol, color: AppColors.sky),
          ],
        ),
        Text(
          message ?? 'Type a number or drag the ruler',
          style: TextStyle(
            color: message == null ? AppColors.sky : AppColors.amber,
            fontSize: 15,
            fontWeight: message == null ? FontWeight.w400 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ResultValue extends StatelessWidget {
  const _ResultValue({
    required this.text,
    required this.symbol,
    required this.color,
  });

  final String text;
  final String symbol;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              key: const Key('converter-result'),
              style: TextStyle(
                color: color,
                fontSize: 72,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _Symbol(symbol, color: color),
      ],
    );
  }
}

class _Symbol extends StatelessWidget {
  const _Symbol(this.symbol, {required this.color});

  final String symbol;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      symbol,
      style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.w600),
    );
  }
}

class _OtherUnitRow extends StatelessWidget {
  const _OtherUnitRow({
    required this.unit,
    required this.value,
    required this.onTap,
  });

  final MeasurementUnit unit;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                unit.name,
                style: TextStyle(fontSize: 17, color: scheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$value ${unit.symbol}',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
