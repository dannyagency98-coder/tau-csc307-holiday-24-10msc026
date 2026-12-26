import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

class AmountPrivacy extends InheritedWidget {
  const AmountPrivacy({
    super.key,
    required this.isHidden,
    required super.child,
  });

  static const _hidden = '₦••••';

  final bool isHidden;

  static bool _isHidden(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AmountPrivacy>()
            ?.isHidden ??
        false;
  }

  static String money(BuildContext context, double amount) {
    return _isHidden(context) ? _hidden : Formatters.money(amount);
  }

  static String signedMoney(BuildContext context, double amount) {
    return _isHidden(context) ? _hidden : Formatters.signedMoney(amount);
  }

  @override
  bool updateShouldNotify(AmountPrivacy oldWidget) {
    return isHidden != oldWidget.isHidden;
  }
}
