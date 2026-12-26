import 'package:material_ui/material_ui.dart';

class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isExtended,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isExtended;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return FloatingActionButton.extended(
      heroTag: null,
      tooltip: isExtended ? null : label,
      extendedPadding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: onPressed,
      label: AnimatedSize(
        duration: Duration(milliseconds: reduceMotion ? 0 : 200),
        curve: Curves.easeOutCubic,
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            if (isExtended) ...[const SizedBox(width: 8), Text(label)],
          ],
        ),
      ),
    );
  }
}
