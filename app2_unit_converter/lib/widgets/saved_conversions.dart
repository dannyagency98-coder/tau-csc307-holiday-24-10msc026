import 'package:material_ui/material_ui.dart';

import '../models/saved_conversion.dart';
import '../services/unit_converter.dart';

class SavedConversions extends StatelessWidget {
  const SavedConversions({
    super.key,
    required this.conversions,
    required this.decimals,
    required this.onSelected,
    required this.onRemoved,
  });

  final List<SavedConversion> conversions;
  final int decimals;
  final ValueChanged<SavedConversion> onSelected;
  final ValueChanged<SavedConversion> onRemoved;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Saved',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final conversion in conversions)
          _SavedRow(
            conversion: conversion,
            decimals: decimals,
            onTap: () => onSelected(conversion),
            onRemove: () => onRemoved(conversion),
          ),
      ],
    );
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow({
    required this.conversion,
    required this.decimals,
    required this.onTap,
    required this.onRemove,
  });

  final SavedConversion conversion;
  final int decimals;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final SavedConversion(:value, :from, :to) = conversion;
    final result = UnitConverter.format(
      UnitConverter.convert(value, from, to),
      decimals: decimals,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text:
                          '${UnitConverter.format(value, decimals: decimals)} ${from.symbol}  =  ',
                      children: [
                        TextSpan(
                          text: '$result ${to.symbol}',
                          style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove saved conversion',
                  color: scheme.onSurfaceVariant,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
