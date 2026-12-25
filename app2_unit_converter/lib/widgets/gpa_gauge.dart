import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/gpa_calculator.dart';
import '../theme/app_theme.dart';
import 'animated_number.dart';

class GpaGauge extends StatelessWidget {
  const GpaGauge({
    super.key,
    required this.value,
    required this.target,
    required this.title,
    required this.caption,
  });

  final double value;
  final double? target;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return AnimatedNumber(
      value: value,
      builder: (context, current) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: AspectRatio(
          aspectRatio: 1.42,
          child: CustomPaint(
            painter: _GaugePainter(
              progress: current / GpaCalculator.maxPoint,
              target: target,
            ),
            child: FractionallySizedBox(
              widthFactor: 0.62,
              heightFactor: 0.72,
              alignment: const Alignment(0, 1),
              child: FittedBox(
                child: Column(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.sky,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      current.toStringAsFixed(2),
                      key: const Key('gpa-value'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 80,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      caption,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({required this.progress, required this.target});

  static const _start = math.pi * 0.92;
  static const _sweep = math.pi * 1.16;
  static const _stroke = 16.0;

  final double progress;
  final double? target;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2 - 30;
    final center = Offset(size.width / 2, radius + 30);
    final arc = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      arc,
      _start,
      _sweep,
      false,
      paint..color = AppColors.cobaltDeep,
    );
    if (progress > 0) {
      canvas.drawArc(
        arc,
        _start,
        _sweep * progress.clamp(0, 1),
        false,
        paint..color = AppColors.amber,
      );
    }
    for (final boundary in GpaCalculator.classBoundaries) {
      _paintBoundary(canvas, center, radius, boundary);
    }
    final goal = target;
    if (goal != null) _paintTarget(canvas, center, radius, goal);
  }

  Offset _directionOf(double point) {
    final angle = _start + _sweep * point / GpaCalculator.maxPoint;
    return Offset(math.cos(angle), math.sin(angle));
  }

  void _paintTarget(Canvas canvas, Offset center, double radius, double goal) {
    final position = center + _directionOf(goal) * radius;
    canvas
      ..drawCircle(position, 13, Paint()..color = AppColors.cobalt)
      ..drawCircle(position, 10, Paint()..color = Colors.white)
      ..drawCircle(position, 4, Paint()..color = AppColors.cobalt);
  }

  void _paintBoundary(
    Canvas canvas,
    Offset center,
    double radius,
    double boundary,
  ) {
    final direction = _directionOf(boundary);
    canvas.drawLine(
      center + direction * (radius - _stroke / 2),
      center + direction * (radius + _stroke / 2),
      Paint()
        ..color = AppColors.cobalt
        ..strokeWidth = 3,
    );
    final label = TextPainter(
      text: TextSpan(
        text: boundary.toStringAsFixed(1),
        style: const TextStyle(
          fontFamily: 'Bricolage Grotesque',
          color: AppColors.sky,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final position = center + direction * (radius + 22);
    label
      ..paint(canvas, position - Offset(label.width / 2, label.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.target != target;
  }
}
