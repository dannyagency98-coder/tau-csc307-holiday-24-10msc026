import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/month_report.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class MonthTrend extends StatelessWidget {
  const MonthTrend({
    super.key,
    required this.reports,
    required this.selected,
    required this.onSelected,
  });

  final List<MonthReport> reports;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final highest = reports.fold<double>(
      1,
      (highest, report) =>
          math.max(highest, math.max(report.earned, report.spent)),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 10),
        child: Column(
          children: [
            Wrap(
              spacing: 20,
              runSpacing: 6,
              children: [
                _Legend(color: scheme.income, label: 'Income'),
                _Legend(color: scheme.primary, label: 'Expenses'),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final report in reports)
                  Expanded(
                    child: _MonthBars(
                      report: report,
                      highest: highest,
                      isSelected: report.month == selected,
                      onTap: () => onSelected(report.month),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthBars extends StatelessWidget {
  const _MonthBars({
    required this.report,
    required this.highest,
    required this.isSelected,
    required this.onTap,
  });

  static const _height = 110.0;

  final MonthReport report;
  final double highest;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${Formatters.month(report.month)}, '
          'income ${Formatters.money(report.earned)}, '
          'expenses ${Formatters.money(report.spent)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              SizedBox(
                height: _height,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
                  children: [
                    _buildBar(report.earned, scheme.income),
                    _buildBar(report.spent, scheme.primary),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Formatters.shortMonth(report.month),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                    color: isSelected
                        ? scheme.onSurface
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBar(double amount, Color color) {
    return Container(
      width: 12,
      height: amount == 0 ? 0 : math.max(3, amount / highest * _height),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
