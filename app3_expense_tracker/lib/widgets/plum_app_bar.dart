import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PlumAppBar extends AppBar {
  PlumAppBar({super.key, required String title, super.actions})
    : super(
        backgroundColor: AppColors.plum,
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
