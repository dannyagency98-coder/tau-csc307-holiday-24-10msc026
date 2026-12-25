import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/unit_converter.dart';
import '../theme/app_theme.dart';

class ValueRuler extends StatefulWidget {
  const ValueRuler({
    super.key,
    required this.value,
    required this.minimum,
    required this.onChanged,
  });

  final double value;
  final double minimum;
  final ValueChanged<double> onChanged;

  @override
  State<ValueRuler> createState() => _ValueRulerState();
}

class _ValueRulerState extends State<ValueRuler> {
  static const _tickSpacing = 11.0;

  double? _dragValue;
  double _dragStep = 1;

  double _stepFor(double value) {
    final magnitude = value.abs();
    if (magnitude < 20) return 0.1;
    final digits = (math.log(magnitude) / math.ln10).floor();
    return math.pow(10, digits - 1).toDouble();
  }

  void _startDrag(DragStartDetails details) {
    _dragValue = widget.value;
    _dragStep = _stepFor(widget.value);
  }

  void _updateDrag(DragUpdateDetails details) {
    final moved = details.primaryDelta! / _tickSpacing * _dragStep;
    final next = math.max(widget.minimum, _dragValue! - moved);
    final snapped = math.max(
      widget.minimum,
      double.parse(((next / _dragStep).round() * _dragStep).toStringAsFixed(4)),
    );
    setState(() => _dragValue = next);
    if (snapped != widget.value) {
      HapticFeedback.selectionClick();
      widget.onChanged(snapped);
    }
  }

  void _endDrag() => setState(() => _dragValue = null);

  @override
  Widget build(BuildContext context) {
    final isDragging = _dragValue != null;
    final step = isDragging ? _dragStep : _stepFor(widget.value);
    final value = _dragValue ?? widget.value;

    return Semantics(
      slider: true,
      label: 'Drag to change the value',
      value: UnitConverter.format(widget.value),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: _startDrag,
        onHorizontalDragUpdate: _updateDrag,
        onHorizontalDragEnd: (_) => _endDrag(),
        onHorizontalDragCancel: _endDrag,
        child: ClipRect(
          child: SizedBox(
            height: 88,
            width: double.infinity,
            child: CustomPaint(
              painter: _RulerPainter(
                value: value,
                step: step,
                minimum: widget.minimum,
                spacing: _tickSpacing,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.value,
    required this.step,
    required this.minimum,
    required this.spacing,
  });

  final double value;
  final double step;
  final double minimum;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final reach = (center / spacing).ceil() + 5;
    final current = value / step;
    final tick = Paint()..strokeCap = StrokeCap.round;

    for (var i = current.floor() - reach; i <= current.ceil() + reach; i++) {
      if (i * step < minimum - step / 2) continue;
      final x = center + (i - current) * spacing;
      final isMajor = i % 10 == 0;
      final isMedium = i % 5 == 0;
      final distance = ((x - center).abs() / center).clamp(0.0, 1.0);
      final opacity = 1 - distance * 0.75;

      tick
        ..color = Colors.white.withValues(alpha: opacity * (isMajor ? 1 : 0.55))
        ..strokeWidth = isMajor ? 2.5 : 1.5;
      final length = isMajor ? 34.0 : (isMedium ? 24.0 : 16.0);
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x, size.height - length),
        tick,
      );
      if (isMajor) _paintLabel(canvas, i * step, x, size.height, opacity);
    }

    canvas.drawLine(
      Offset(center, size.height),
      Offset(center, size.height - 52),
      Paint()
        ..color = AppColors.amber
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintLabel(
    Canvas canvas,
    double number,
    double x,
    double bottom,
    double opacity,
  ) {
    final label = TextPainter(
      text: TextSpan(
        text: UnitConverter.format(number),
        style: TextStyle(
          fontFamily: 'Bricolage Grotesque',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(x - label.width / 2, bottom - 76));
    label.dispose();
  }

  @override
  bool shouldRepaint(_RulerPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.step != step ||
        oldDelegate.minimum != minimum;
  }
}
