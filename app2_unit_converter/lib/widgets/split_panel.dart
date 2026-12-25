import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SplitPanel extends StatelessWidget {
  const SplitPanel({super.key, required this.hero, required this.content});

  static const _wideBreakpoint = 760.0;
  static const _maxContentWidth = 520.0;

  final Widget hero;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final heroPanel = ColoredBox(
      color: AppColors.cobalt,
      child: _centered(hero),
    );
    final contentPanel = Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 32 + bottomInset),
      child: _centered(content),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _wideBreakpoint) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [heroPanel, contentPanel],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: AppColors.cobalt,
                child: Center(child: SingleChildScrollView(child: heroPanel)),
              ),
            ),
            Expanded(child: SingleChildScrollView(child: contentPanel)),
          ],
        );
      },
    );
  }

  Widget _centered(Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: child,
      ),
    );
  }
}
