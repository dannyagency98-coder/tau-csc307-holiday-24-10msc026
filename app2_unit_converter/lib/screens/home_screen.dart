import 'package:material_ui/material_ui.dart';

import 'cgpa_tab.dart';
import 'converter_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 20,
          title: const Text('Student tools'),
          bottom: const TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: TextStyle(
              fontFamily: 'Bricolage Grotesque',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            tabs: [
              Tab(text: 'Converter'),
              Tab(text: 'CGPA'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(children: [ConverterTab(), CgpaTab()]),
        ),
      ),
    );
  }
}
