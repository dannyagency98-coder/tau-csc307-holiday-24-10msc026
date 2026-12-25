import 'package:material_ui/material_ui.dart';

import '../models/target_plan.dart';
import '../services/gpa_calculator.dart';
import '../theme/app_theme.dart';

class TargetCard extends StatelessWidget {
  const TargetCard({
    super.key,
    required this.plan,
    required this.requiredGpa,
    required this.onTap,
  });

  final TargetPlan? plan;
  final double? requiredGpa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final target = plan;
    final needed = requiredGpa;
    return Material(
      color: AppColors.amber,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: target == null || needed == null
              ? const _TargetPrompt()
              : _TargetSummary(plan: target, requiredGpa: needed),
        ),
      ),
    );
  }
}

class _TargetPrompt extends StatelessWidget {
  const _TargetPrompt();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set a target CGPA',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'See the GPA you need to get there',
                style: TextStyle(color: AppColors.ink, fontSize: 15),
              ),
            ],
          ),
        ),
        SizedBox(width: 12),
        Icon(Icons.flag_rounded, color: AppColors.ink, size: 28),
      ],
    );
  }
}

class _TargetSummary extends StatelessWidget {
  const _TargetSummary({required this.plan, required this.requiredGpa});

  final TargetPlan plan;
  final double requiredGpa;

  double get _needed => GpaCalculator.roundUp(requiredGpa);

  bool get _isReachable => _needed <= GpaCalculator.maxPoint;

  String get _message {
    final target = plan.cgpa.toStringAsFixed(2);
    if (!_isReachable) {
      return 'A $target is out of reach with ${plan.unitsLeft} units left. '
          'Try a lower target or more units.';
    }
    if (_needed == 0) return 'You have already secured a $target.';
    return 'GPA needed over your next ${plan.unitsLeft} units '
        'to finish with $target';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (_isReachable && _needed > 0) ...[
          Text(
            _needed.toStringAsFixed(2),
            key: const Key('required-gpa'),
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 48,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Text(
            _message,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
