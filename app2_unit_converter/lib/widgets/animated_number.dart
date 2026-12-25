import 'package:material_ui/material_ui.dart';

class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({super.key, required this.value, required this.builder});

  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: Duration(milliseconds: reduceMotion ? 0 : 600),
      curve: Curves.easeOutCubic,
      builder: (context, current, _) => builder(context, current),
    );
  }
}
