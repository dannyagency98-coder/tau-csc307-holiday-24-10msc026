import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PlannerHeader extends StatelessWidget {
  const PlannerHeader({
    super.key,
    required this.done,
    required this.total,
    required this.dueCount,
    required this.searchField,
    required this.onOpenSettings,
  });

  final int done;
  final int total;
  final int dueCount;
  final Widget searchField;
  final VoidCallback onOpenSettings;

  String get _status {
    if (total == 0) return 'A clear page for today';
    final remaining = total - done;
    if (remaining == 0) return 'All done';
    final summary = '$remaining of $total left to do';
    return dueCount == 0 ? summary : '$summary, $dueCount due now';
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      color: AppColors.marigold,
      padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      Text(
                        '${today.day}',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 112,
                          height: 0.95,
                          letterSpacing: -4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '${DateFormat('EEEE').format(today)}\n'
                        '${DateFormat('MMMM').format(today)}',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 28,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Settings',
                color: AppColors.ink,
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _status,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          _ProgressBar(value: total == 0 ? 0 : done / total),
          const SizedBox(height: 20),
          searchField,
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: Duration(milliseconds: reduceMotion ? 0 : 600),
        curve: Curves.easeOutCubic,
        builder: (context, current, _) => LinearProgressIndicator(
          value: current,
          minHeight: 10,
          color: AppColors.ink,
          backgroundColor: AppColors.marigoldDeep,
        ),
      ),
    );
  }
}
