import 'package:material_ui/material_ui.dart';

import '../models/attendance.dart';

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({
    super.key,
    required this.course,
    required this.attendance,
    required this.onRecorded,
    required this.onCleared,
  });

  final String course;
  final Attendance attendance;
  final ValueChanged<bool> onRecorded;
  final VoidCallback onCleared;

  String get _advice {
    if (attendance.total == 0) return 'No classes recorded yet';
    if (!attendance.isEnough) {
      final count = attendance.classesToRecover;
      return 'Attend the next ${count == 1 ? 'class' : '$count classes'} '
          'to reach 75%';
    }
    return switch (attendance.classesToSpare) {
      0 => 'Do not miss the next class',
      1 => 'You can miss 1 class and keep 75%',
      final count => 'You can miss $count classes and keep 75%',
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasRecords = attendance.total > 0;
    final color = hasRecords && !attendance.isEnough
        ? scheme.error
        : scheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      course,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (hasRecords)
                    IconButton(
                      tooltip: 'Clear $course',
                      color: scheme.onSurfaceVariant,
                      onPressed: onCleared,
                      icon: const Icon(Icons.restart_alt_rounded),
                    ),
                  Text(
                    hasRecords ? '${(attendance.rate * 100).round()}%' : '–',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _AttendanceBar(rate: attendance.rate, color: color),
              const SizedBox(height: 10),
              Text(_advice, style: const TextStyle(fontSize: 16)),
              if (hasRecords)
                Text(
                  '${attendance.present} present, ${attendance.missed} missed',
                  style: TextStyle(
                    fontSize: 15,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => onRecorded(true),
                      child: const Text('Present'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onRecorded(false),
                      child: const Text('Missed'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttendanceBar extends StatelessWidget {
  const _AttendanceBar({required this.rate, required this.color});

  final double rate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: rate),
            duration: Duration(milliseconds: reduceMotion ? 0 : 400),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 10,
              color: color,
              backgroundColor: color.withValues(alpha: 0.12),
            ),
          ),
        ),
        Align(
          alignment: const Alignment(Attendance.requiredRate * 2 - 1, 0),
          child: Container(
            width: 3,
            height: 18,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
