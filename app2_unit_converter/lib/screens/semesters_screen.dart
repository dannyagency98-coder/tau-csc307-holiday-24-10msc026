import 'package:material_ui/material_ui.dart';

import '../state/cgpa_store.dart';
import '../theme/app_theme.dart';
import '../widgets/cgpa_trend.dart';
import '../widgets/cobalt_app_bar.dart';
import '../widgets/semester_card.dart';
import '../widgets/split_panel.dart';

class SemestersScreen extends StatelessWidget {
  const SemestersScreen({super.key, required this.store});

  final CgpaStore store;

  void _reopen(BuildContext context) {
    store.reopenLastSemester();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CobaltAppBar(title: 'Semesters'),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final semesters = store.semesters;
          if (semesters.isEmpty) return const SizedBox.shrink();
          return SplitPanel(
            hero: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'CGPA after each semester',
                    style: TextStyle(color: AppColors.sky, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  CgpaTrend(semesters: semesters),
                ],
              ),
            ),
            content: Column(
              children: [
                for (final semester in semesters.reversed)
                  SemesterCard(
                    key: ObjectKey(semester),
                    semester: semester,
                    onReopen:
                        semester == semesters.last && store.canReopenSemester
                        ? () => _reopen(context)
                        : null,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
