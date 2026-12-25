import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/savings_goal.dart';
import '../utils/formatters.dart';
import 'animated_number.dart';

class GoalRing extends StatelessWidget {
  const GoalRing({super.key, required this.goal});

  static const _size = 260.0;

  final SavingsGoal goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedNumber(
      value: goal.progress,
      builder: (context, progress) => CustomPaint(
        painter: _RingPainter(
          progress: progress,
          color: scheme.primary,
          track: scheme.primary.withValues(alpha: 0.12),
        ),
        child: SizedBox.square(
          dimension: _size,
          child: Padding(
            padding: const EdgeInsets.all(44),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    '${(progress * 100).floor()}%',
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    Formatters.money(goal.saved),
                    key: const Key('goal-saved'),
                    style: const TextStyle(
                      fontSize: 38,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'of ${Formatters.money(goal.target)}',
                    style: TextStyle(
                      fontSize: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  static const _stroke = 22.0;

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}
