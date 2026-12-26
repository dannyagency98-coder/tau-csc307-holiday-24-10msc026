import 'package:material_ui/material_ui.dart';

typedef ShellPage = ({
  IconData icon,
  IconData selectedIcon,
  String label,
  Widget Function(ValueChanged<int> openPage) build,
});

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.pages});

  final List<ShellPage> pages;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _wideBreakpoint = 760.0;

  final _stackKey = GlobalKey();
  late final AppLifecycleListener _lifecycle;
  var _selected = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _open(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;
    final stack = IndexedStack(
      key: _stackKey,
      index: _selected,
      children: [
        for (final page in widget.pages)
          ScaffoldMessenger(child: page.build(_open)),
      ],
    );

    return PopScope(
      canPop: _selected == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        body: isWide
            ? Row(
                children: [
                  _buildRail(),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft: true,
                      child: stack,
                    ),
                  ),
                ],
              )
            : stack,
        bottomNavigationBar: isWide ? null : _buildBar(),
      ),
    );
  }

  Widget _buildRail() {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: NavigationRail(
        scrollable: true,
        labelType: NavigationRailLabelType.all,
        selectedIndex: _selected,
        onDestinationSelected: _open,
        destinations: [
          for (final page in widget.pages)
            NavigationRailDestination(
              padding: const EdgeInsets.symmetric(vertical: 4),
              icon: Icon(page.icon),
              selectedIcon: Icon(page.selectedIcon),
              label: Text(page.label),
            ),
        ],
      ),
    );
  }

  Widget _buildBar() {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      position: DecorationPosition.foreground,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: NavigationBar(
          selectedIndex: _selected,
          onDestinationSelected: _open,
          destinations: [
            for (final page in widget.pages)
              NavigationDestination(
                icon: Icon(page.icon),
                selectedIcon: Icon(page.selectedIcon),
                label: page.label,
              ),
          ],
        ),
      ),
    );
  }
}
