import 'package:material_ui/material_ui.dart';

import '../models/semester.dart';
import '../services/gpa_calculator.dart';
import '../theme/app_theme.dart';

class CgpaTrend extends StatelessWidget {
  const CgpaTrend({super.key, required this.semesters});

  static const _slotWidth = 76.0;

  final List<Semester> semesters;

  @override
  Widget build(BuildContext context) {
    final values = semesters.map((semester) => semester.result.cgpa).toList();
    return Semantics(
      image: true,
      label:
          'CGPA by semester: '
          '${values.map((value) => value.toStringAsFixed(2)).join(', ')}',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final needed = semesters.length * _slotWidth;
          final width = needed > constraints.maxWidth
              ? needed
              : constraints.maxWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: CustomPaint(
              size: Size(width, 190),
              painter: _TrendPainter(
                values: values,
                names: semesters.map((semester) => semester.name).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({required this.values, required this.names});

  static const _top = 34.0;
  static const _bottom = 34.0;

  final List<double> values;
  final List<String> names;

  double get _lowest {
    final lowest = values.reduce((a, b) => a < b ? a : b);
    return (lowest - 0.5).clamp(0, GpaCalculator.maxPoint).floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / values.length;
    final floor = size.height - _bottom;
    final scale = (floor - _top) / (GpaCalculator.maxPoint - _lowest);
    final points = [
      for (final (index, value) in values.indexed)
        Offset(slot * (index + 0.5), floor - (value - _lowest) * scale),
    ];

    canvas.drawLine(
      Offset(0, floor),
      Offset(size.width, floor),
      Paint()
        ..color = AppColors.sky.withValues(alpha: 0.35)
        ..strokeWidth = 1,
    );
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = AppColors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    for (final (index, point) in points.indexed) {
      canvas
        ..drawCircle(point, 9, Paint()..color = AppColors.cobalt)
        ..drawCircle(point, 6, Paint()..color = AppColors.amber);
      _paintText(
        canvas,
        values[index].toStringAsFixed(2),
        Offset(point.dx, point.dy - 24),
        slot - 8,
        const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      );
      _paintText(
        canvas,
        names[index],
        Offset(point.dx, floor + 18),
        slot - 8,
        const TextStyle(color: AppColors.sky, fontSize: 12),
      );
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset center,
    double maxWidth,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontFamily: 'Bricolage Grotesque'),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.names != names;
  }
}
