import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/cgpa_store.dart';
import '../state/conversion_store.dart';
import '../theme/app_theme.dart';
import 'cgpa_tab.dart';
import 'converter_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.cgpaStore,
    required this.conversionStore,
  });

  final CgpaStore cgpaStore;
  final ConversionStore conversionStore;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor: AppColors.cobalt,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(58),
            child: Align(
              alignment: Alignment.topLeft,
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
          ),
        ),
        body: TabBarView(
          children: [
            ConverterTab(store: conversionStore),
            CgpaTab(store: cgpaStore),
          ],
        ),
      ),
    );
  }
}
