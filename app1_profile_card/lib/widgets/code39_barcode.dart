import 'package:material_ui/material_ui.dart';

class Code39Barcode extends StatelessWidget {
  const Code39Barcode({
    super.key,
    required this.value,
    required this.color,
    this.height = 44,
  });

  final String value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Barcode for $value',
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: _Code39Painter(value: value.toUpperCase(), color: color),
        ),
      ),
    );
  }
}

class _Code39Painter extends CustomPainter {
  const _Code39Painter({required this.value, required this.color});

  final String value;
  final Color color;

  static const _patterns = {
    '0': 'nnnwwnwnn',
    '1': 'wnnwnnnnw',
    '2': 'nnwwnnnnw',
    '3': 'wnwwnnnnn',
    '4': 'nnnwwnnnw',
    '5': 'wnnwwnnnn',
    '6': 'nnwwwnnnn',
    '7': 'nnnwnnwnw',
    '8': 'wnnwnnwnn',
    '9': 'nnwwnnwnn',
    'A': 'wnnnnwnnw',
    'B': 'nnwnnwnnw',
    'C': 'wnwnnwnnn',
    'D': 'nnnnwwnnw',
    'E': 'wnnnwwnnn',
    'F': 'nnwnwwnnn',
    'G': 'nnnnnwwnw',
    'H': 'wnnnnwwnn',
    'I': 'nnwnnwwnn',
    'J': 'nnnnwwwnn',
    'K': 'wnnnnnnww',
    'L': 'nnwnnnnww',
    'M': 'wnwnnnnwn',
    'N': 'nnnnwnnww',
    'O': 'wnnnwnnwn',
    'P': 'nnwnwnnwn',
    'Q': 'nnnnnnwww',
    'R': 'wnnnnnwwn',
    'S': 'nnwnnnwwn',
    'T': 'nnnnwnwwn',
    'U': 'wwnnnnnnw',
    'V': 'nwwnnnnnw',
    'W': 'wwwnnnnnn',
    'X': 'nwnnwnnnw',
    'Y': 'wwnnwnnnn',
    'Z': 'nwwnwnnnn',
    '-': 'nwnnnnwnw',
    '/': 'nwnwnnnwn',
    '*': 'nwnnwnwnn',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final symbols = '*$value*'
        .split('')
        .map((character) => _patterns[character])
        .nonNulls
        .toList();
    const unitsPerSymbol = 13;
    final unit = size.width / (symbols.length * unitsPerSymbol - 1);
    final paint = Paint()..color = color;

    var x = 0.0;
    for (final symbol in symbols) {
      for (var i = 0; i < symbol.length; i++) {
        final width = symbol[i] == 'w' ? unit * 2 : unit;
        if (i.isEven) {
          canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
        }
        x += width;
      }
      x += unit;
    }
  }

  @override
  bool shouldRepaint(_Code39Painter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}
