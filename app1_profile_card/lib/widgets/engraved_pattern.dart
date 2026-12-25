import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class EngravedPattern extends StatelessWidget {
  const EngravedPattern({super.key, this.color = Colors.white});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _EngravedPainter(color)),
      ),
    );
  }
}

class _EngravedPainter extends CustomPainter {
  const _EngravedPainter(this.color);

  static const _lineCount = 26;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var line = 0; line < _lineCount; line++) {
      final progress = line / (_lineCount - 1);
      final amplitude = size.height * (0.1 + 0.28 * progress);
      final phase = progress * math.pi * 0.9;
      final path = Path();
      for (var x = 0.0; x <= size.width + 4; x += 4) {
        final angle = x / size.width * math.pi * 2 + phase;
        final y =
            size.height * 0.42 +
            math.sin(angle) * amplitude * math.cos(angle * 0.5);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_EngravedPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
