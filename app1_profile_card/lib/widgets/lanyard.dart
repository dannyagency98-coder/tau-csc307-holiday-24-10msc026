import 'package:material_ui/material_ui.dart';

import '../theme/card_colors.dart';

class Lanyard extends StatelessWidget {
  const Lanyard({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(48, height),
        painter: _LanyardPainter(CardColors.of(context).accent),
      ),
    );
  }
}

class _LanyardPainter extends CustomPainter {
  const _LanyardPainter(this.color);

  static const _strapReach = 400.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final buckleTop = size.height - 46;
    final strap = Paint()..color = color;
    final stitch = Paint()
      ..color = Color.lerp(color, Colors.black, 0.25)!
      ..strokeWidth = 1.5;
    final metal = Paint()
      ..color = const Color(0xFFCBD3CD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawRect(
      Rect.fromLTRB(center - 15, -_strapReach, center + 15, buckleTop),
      strap,
    );
    for (final offset in const [-11.0, 11.0]) {
      canvas.drawLine(
        Offset(center + offset, -_strapReach),
        Offset(center + offset, buckleTop),
        stitch,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center, buckleTop + 5),
          width: 40,
          height: 14,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE3E9E4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(center - 9, buckleTop + 12, center + 9, size.height),
        const Radius.circular(9),
      ),
      metal,
    );
  }

  @override
  bool shouldRepaint(_LanyardPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
