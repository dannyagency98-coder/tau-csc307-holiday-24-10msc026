import 'package:material_ui/material_ui.dart';

import 'animated_number.dart';

class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.share,
    required this.height,
    this.color,
    this.track,
  });

  final double share;
  final double height;
  final Color? color;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? Theme.of(context).colorScheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: AnimatedNumber(
        value: share.clamp(0, 1).toDouble(),
        builder: (context, value) => LinearProgressIndicator(
          value: value,
          minHeight: height,
          color: fill,
          backgroundColor: track ?? fill.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}
