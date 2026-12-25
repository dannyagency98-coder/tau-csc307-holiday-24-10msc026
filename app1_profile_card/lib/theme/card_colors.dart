import 'package:material_ui/material_ui.dart';

class CardColors extends ThemeExtension<CardColors> {
  const CardColors({
    required this.base,
    required this.deep,
    required this.accent,
    required this.soft,
  });

  final Color base;
  final Color deep;
  final Color accent;
  final Color soft;

  static CardColors of(BuildContext context) {
    return Theme.of(context).extension<CardColors>()!;
  }

  @override
  CardColors copyWith({Color? base, Color? deep, Color? accent, Color? soft}) {
    return CardColors(
      base: base ?? this.base,
      deep: deep ?? this.deep,
      accent: accent ?? this.accent,
      soft: soft ?? this.soft,
    );
  }

  @override
  CardColors lerp(CardColors? other, double t) {
    if (other == null) return this;
    return CardColors(
      base: Color.lerp(base, other.base, t)!,
      deep: Color.lerp(deep, other.deep, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
    );
  }
}
