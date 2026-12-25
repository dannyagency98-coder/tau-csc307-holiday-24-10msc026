import 'package:material_ui/material_ui.dart';

class AdaptiveTabLayout extends StatelessWidget {
  const AdaptiveTabLayout({
    super.key,
    required this.primary,
    required this.secondary,
  });

  static const _wideBreakpoint = 760.0;

  final Widget primary;
  final Widget secondary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;
        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWide ? 960 : 520),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: primary),
                        const SizedBox(width: 32),
                        Expanded(child: secondary),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        primary,
                        const SizedBox(height: 28),
                        secondary,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
