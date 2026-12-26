import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AllowanceCard extends StatelessWidget {
  const AllowanceCard({
    super.key,
    required this.allowance,
    required this.daysLeft,
  });

  final double allowance;
  final int daysLeft;

  String get _detail {
    if (allowance <= 0) return 'This month\'s budget is finished';
    return daysLeft == 1
        ? 'On the last day of the month'
        : 'For the next $daysLeft days, to stay in your budget';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        color: AppColors.plum,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'You can spend',
                style: TextStyle(color: AppColors.rose, fontSize: 16),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${Formatters.money(allowance.floorToDouble())} a day',
                  key: const Key('daily-allowance'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                _detail,
                style: const TextStyle(color: AppColors.peach, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
