import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../state/profile_store.dart';
import '../theme/app_theme.dart';
import '../widgets/engraved_pattern.dart';
import '../widgets/hanging_id_card.dart';
import '../widgets/profile_details.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  static const _wideBreakpoint = 760.0;

  final ProfileStore store;

  Future<void> _openEditor(BuildContext context) async {
    final student = await Navigator.push<Student>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(student: store.student),
      ),
    );
    if (student != null) await store.updateStudent(student);
  }

  @override
  Widget build(BuildContext context) {
    final stage = _CardStage(
      student: store.student,
      onEdit: () => _openEditor(context),
    );
    final details = ProfileDetails(
      student: store.student,
      isDarkMode: store.isDarkMode,
      onThemeChanged: store.setDarkMode,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            return constraints.maxWidth >= _wideBreakpoint
                ? _buildWide(stage, details)
                : _buildNarrow(context, stage, details);
          },
        ),
      ),
    );
  }

  Widget _buildNarrow(BuildContext context, Widget stage, Widget details) {
    return ColoredBox(
      color: AppColors.forestDeep,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            stage,
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                28,
                20,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: details,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWide(Widget stage, Widget details) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ColoredBox(
            color: AppColors.forestDeep,
            child: SingleChildScrollView(child: stage),
          ),
        ),
        Expanded(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: details,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CardStage extends StatelessWidget {
  const _CardStage({required this.student, required this.onEdit});

  final Student student;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        const Positioned.fill(child: EngravedPattern()),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(20, topInset, 20, 28),
          child: Column(
            children: [
              HangingIdCard(student: student),
              const SizedBox(height: 20),
              const Text(
                'Tap or drag the card to turn it over',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFB4CFBD), fontSize: 14),
              ),
            ],
          ),
        ),
        Positioned(
          top: topInset + 8,
          right: 12,
          child: IconButton(
            tooltip: 'Edit profile',
            onPressed: onEdit,
            color: Colors.white,
            icon: const Icon(Icons.edit_rounded),
          ),
        ),
      ],
    );
  }
}
