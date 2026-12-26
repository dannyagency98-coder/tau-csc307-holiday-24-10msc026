import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/student.dart';
import '../state/profile_store.dart';
import '../state/school_store.dart';
import '../theme/card_colors.dart';
import '../widgets/engraved_pattern.dart';
import '../widgets/hanging_id_card.dart';
import '../widgets/profile_details.dart';
import '../widgets/status_bar_cover.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'share_card_screen.dart';
import 'share_contact_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.school,
    required this.onOpenTimetable,
    required this.onOpenDeadlines,
  });

  static const _wideBreakpoint = 680.0;

  final ProfileStore store;
  final SchoolStore school;
  final VoidCallback onOpenTimetable;
  final VoidCallback onOpenDeadlines;

  Future<void> _openEditor(BuildContext context) async {
    final student = await Navigator.push<Student>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(student: store.student),
      ),
    );
    if (student != null) await store.updateStudent(student);
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push<void>(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final stage = _CardStage(
      student: store.student,
      onEdit: () => _openEditor(context),
      isDarkMode: store.isDarkMode,
      onThemeChanged: store.setDarkMode,
      onOpenSettings: () =>
          _open(context, SettingsScreen(store: store, school: school)),
    );
    final details = ProfileDetails(
      student: store.student,
      school: school,
      onEdit: () => _openEditor(context),
      onOpenTimetable: onOpenTimetable,
      onOpenDeadlines: onOpenDeadlines,
      onShareCard: () =>
          _open(context, ShareCardScreen(student: store.student)),
      onShareContact: () =>
          _open(context, ShareContactScreen(student: store.student)),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            return constraints.maxWidth >= _wideBreakpoint
                ? _buildWide(context, stage, details)
                : _buildNarrow(context, stage, details);
          },
        ),
      ),
    );
  }

  Widget _buildNarrow(BuildContext context, Widget stage, Widget details) {
    final deep = CardColors.of(context).deep;
    return ColoredBox(
      color: deep,
      child: StatusBarCover(
        color: deep,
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

  Widget _buildWide(BuildContext context, Widget stage, Widget details) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ColoredBox(
            color: CardColors.of(context).deep,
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
  const _CardStage({
    required this.student,
    required this.isDarkMode,
    required this.onThemeChanged,
    required this.onEdit,
    required this.onOpenSettings,
  });

  final Student student;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onEdit;
  final VoidCallback onOpenSettings;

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
              Text(
                'Tap or drag the card to turn it over',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CardColors.of(context).soft,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: topInset + 8,
          left: 12,
          child: IconButton(
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            color: Colors.white,
            icon: const Icon(Icons.settings_rounded),
          ),
        ),
        Positioned(
          top: topInset + 8,
          right: 12,
          child: Row(
            children: [
              IconButton(
                tooltip: isDarkMode ? 'Use light mode' : 'Use dark mode',
                onPressed: () => onThemeChanged(!isDarkMode),
                color: Colors.white,
                icon: Icon(
                  isDarkMode
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Edit profile',
                onPressed: onEdit,
                color: Colors.white,
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
