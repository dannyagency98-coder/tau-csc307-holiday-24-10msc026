import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

class QrCodeView extends StatelessWidget {
  const QrCodeView({super.key, required this.data, required this.color});

  final String data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final code = QrCode(payload: QrPayload.fromString(data));
    return Semantics(
      image: true,
      label: 'QR code with contact details',
      child: AspectRatio(
        aspectRatio: 1,
        child: RepaintBoundary(
          child: CustomPaint(painter: _QrPainter(QrImage(code), color)),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter(this.image, this.color);

  final QrImage image;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final module = size.width / image.moduleCount;
    final path = Path();
    for (var row = 0; row < image.moduleCount; row++) {
      for (var column = 0; column < image.moduleCount; column++) {
        if (!image.isDark(row, column)) continue;
        path.addRect(
          Rect.fromLTWH(column * module, row * module, module, module),
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) {
    return oldDelegate.image != image || oldDelegate.color != color;
  }
}
