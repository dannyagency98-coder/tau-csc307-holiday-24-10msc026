import 'package:material_ui/material_ui.dart';

typedef Shortcut = ({IconData icon, String label, VoidCallback onTap});

class ShortcutRow extends StatelessWidget {
  const ShortcutRow({super.key, required this.shortcuts});

  final List<Shortcut> shortcuts;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: 10,
      children: [
        for (final shortcut in shortcuts)
          Expanded(
            child: Card(
              child: InkWell(
                onTap: shortcut.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      Icon(shortcut.icon, color: scheme.primary, size: 26),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          shortcut.label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
