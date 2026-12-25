import 'package:material_ui/material_ui.dart';

import '../theme/card_colors.dart';

class IdCardSurface extends StatelessWidget {
  const IdCardSurface({super.key, required this.color, required this.child});

  static const size = Size(286, 424);

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 40,
            offset: Offset(0, 22),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          child,
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 58,
              height: 13,
              margin: const EdgeInsets.only(top: 15),
              decoration: BoxDecoration(
                color: CardColors.of(context).deep,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
