import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/cgpa_store.dart';
import '../state/conversion_store.dart';
import '../state/settings_store.dart';
import '../theme/app_theme.dart';
import 'cgpa_tab.dart';
import 'converter_tab.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.cgpaStore,
    required this.conversionStore,
    required this.settings,
  });

  final CgpaStore cgpaStore;
  final ConversionStore conversionStore;
  final SettingsStore settings;

  void _openSettings(BuildContext context) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: settings,
          cgpaStore: cgpaStore,
          conversionStore: conversionStore,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: AppColors.cobalt,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Row(
              children: [
                const Expanded(
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    dividerColor: Colors.transparent,
                    indicatorColor: AppColors.amber,
                    indicatorWeight: 4,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.sky,
                    labelStyle: TextStyle(
                      fontFamily: 'Bricolage Grotesque',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                    tabs: [
                      Tab(text: 'Converter'),
                      Tab(text: 'CGPA'),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Settings',
                  color: Colors.white,
                  onPressed: () => _openSettings(context),
                  icon: const Icon(Icons.settings_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            ConverterTab(store: conversionStore, settings: settings),
            CgpaTab(store: cgpaStore),
          ],
        ),
      ),
    );
  }
}
