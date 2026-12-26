import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../utils/category_colors.dart';
import '../utils/category_icons.dart';
import 'icon_badge.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({super.key, required this.category, this.size = 44});

  final TransactionCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconBadge(
      icon: category.icon,
      color: category.colorIn(Theme.of(context).colorScheme),
      size: size,
    );
  }
}
