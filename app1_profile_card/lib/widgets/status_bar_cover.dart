import 'package:material_ui/material_ui.dart';

class StatusBarCover extends StatefulWidget {
  const StatusBarCover({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<StatusBarCover> createState() => _StatusBarCoverState();
}

class _StatusBarCoverState extends State<StatusBarCover> {
  static const _fadeDistance = 48.0;

  final _controller = ScrollController();

  double get _opacity {
    if (!_controller.hasClients) return 0;
    return (_controller.offset / _fadeDistance).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          controller: _controller,
          physics: const ClampingScrollPhysics(),
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top,
          child: IgnorePointer(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) =>
                  ColoredBox(color: widget.color.withValues(alpha: _opacity)),
            ),
          ),
        ),
      ],
    );
  }
}
