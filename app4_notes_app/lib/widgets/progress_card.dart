import 'package:material_ui/material_ui.dart';

import 'engraved_pattern.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.done, required this.total});

  static const _amber = Color(0xFFF2B53A);

  final int done;
  final int total;

  String get _headline {
    final remaining = total - done;
    return remaining == 0 ? 'All done' : '$remaining left to do';
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF3A2609),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x593A2609),
            blurRadius: 32,
            spreadRadius: -8,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: EngravedPattern(color: _amber)),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _headline,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$done of $total completed',
                  style: const TextStyle(
                    color: Color(0xFFE3CFA9),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: total == 0 ? 0 : done / total),
                    duration: Duration(milliseconds: reduceMotion ? 0 : 600),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      color: _amber,
                      backgroundColor: const Color(0xFF1F1404),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
