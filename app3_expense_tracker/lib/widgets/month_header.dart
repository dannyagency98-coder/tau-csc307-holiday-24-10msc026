import 'package:material_ui/material_ui.dart';

import '../models/month_report.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class MonthHeader extends StatelessWidget {
  const MonthHeader({
    super.key,
    required this.report,
    required this.previousReport,
    required this.onPrevious,
    required this.onNext,
  });

  final MonthReport report;
  final MonthReport previousReport;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  String? get _comparison {
    if (previousReport.isEmpty || report.isEmpty) return null;
    final month = Formatters.monthName(previousReport.month);
    final change = report.spent - previousReport.spent;
    if (change == 0) return 'Same as $month';
    final amount = Formatters.money(change.abs());
    return change > 0 ? '$amount more than $month' : '$amount less than $month';
  }

  @override
  Widget build(BuildContext context) {
    final comparison = _comparison;
    return Container(
      color: AppColors.plum,
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      Formatters.month(report.month),
                      style: const TextStyle(
                        color: AppColors.peach,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: onPrevious,
                    color: Colors.white,
                    icon: const Icon(Icons.chevron_left_rounded, size: 30),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: onNext,
                    color: Colors.white,
                    disabledColor: AppColors.mauve,
                    icon: const Icon(Icons.chevron_right_rounded, size: 30),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Formatters.money(report.spent),
                  key: const Key('month-spent'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 64,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                comparison == null ? 'spent' : 'spent, $comparison',
                style: const TextStyle(color: AppColors.rose, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
