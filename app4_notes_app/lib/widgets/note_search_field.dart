import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class NoteSearchField extends StatelessWidget {
  const NoteSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  void _clear() {
    controller.clear();
    onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    return TextField(
      key: const Key('search-input'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      cursorColor: AppColors.ink,
      style: const TextStyle(color: AppColors.ink, fontSize: 17),
      decoration: InputDecoration(
        fillColor: Colors.white,
        hintText: 'Search your notes',
        hintStyle: const TextStyle(color: AppColors.inkSoft),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.ink),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.ink, width: 2),
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: _clear,
                icon: const Icon(Icons.close_rounded, color: AppColors.ink),
              ),
      ),
    );
  }
}
