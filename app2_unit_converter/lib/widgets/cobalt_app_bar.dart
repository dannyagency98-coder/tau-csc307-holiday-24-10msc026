import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class CobaltAppBar extends AppBar {
  CobaltAppBar({super.key, required String title})
    : super(
        backgroundColor: AppColors.cobalt,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Bricolage Grotesque',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
}
