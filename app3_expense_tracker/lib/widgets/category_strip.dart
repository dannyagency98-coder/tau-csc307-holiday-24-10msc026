import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/month_report.dart';
import '../utils/category_colors.dart';

class CategoryStrip extends StatelessWidget {
  const CategoryStrip({super.key, required this.report});

  final MonthReport report;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final (:category, :total) in report.categories)
                Expanded(
                  flex: math.max(1, (total / report.spent * 1000).round()),
                  child: ColoredBox(color: category.colorIn(scheme)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
