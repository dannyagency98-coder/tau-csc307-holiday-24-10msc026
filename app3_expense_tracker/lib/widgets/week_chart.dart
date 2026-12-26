import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/budget_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'amount_privacy.dart';

class WeekChart extends StatelessWidget {
  const WeekChart({
    super.key,
    required this.store,
    required this.selectedDay,
    required this.onSelected,
  });

  static const _dayCount = 7;

  final BudgetStore store;
  final DateTime? selectedDay;
  final ValueChanged<DateTime?> onSelected;

  List<DateTime> get _days {
    final now = DateTime.now();
    return [
      for (var offset = _dayCount - 1; offset >= 0; offset--)
        DateTime(now.year, now.month, now.day - offset),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    final totals = days.map(store.spentOn).toList();
    final highest = totals.reduce(math.max);
    final weekTotal = totals.fold<double>(0, (sum, total) => sum + total);
    final day = selectedDay;
    if (day == null && weekTotal == 0) return const SizedBox.shrink();

    final summary = day == null
        ? '${AmountPrivacy.money(context, weekTotal)} spent in the last 7 days'
        : '${AmountPrivacy.money(context, store.spentOn(day))} spent, '
              '${Formatters.day(day)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Text(
          summary,
          key: const Key('chart-summary'),
          style: const TextStyle(color: AppColors.rose, fontSize: 15),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < days.length; i++)
              Expanded(
                child: _DayBar(
                  day: days[i],
                  total: totals[i],
                  fraction: highest == 0 ? 0 : totals[i] / highest,
                  isSelected: days[i] == day,
                  isDimmed: day != null && days[i] != day,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(days[i] == day ? null : days[i]);
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.total,
    required this.fraction,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  static const _maxHeight = 84.0;

  final DateTime day;
  final double total;
  final double fraction;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${Formatters.day(day)}, ${AmountPrivacy.money(context, total)} spent',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              height: _maxHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: reduceMotion ? 0 : 450),
                  curve: Curves.easeOutCubic,
                  width: 24,
                  height: math.max(3, fraction * _maxHeight),
                  decoration: BoxDecoration(
                    color: isDimmed ? AppColors.mauve : AppColors.peach,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Formatters.weekday(day),
              maxLines: 1,
              overflow: TextOverflow.clip,
              softWrap: false,
              style: TextStyle(
                color: isSelected ? Colors.white : AppColors.rose,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
