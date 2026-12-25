import 'package:material_ui/material_ui.dart';

import '../theme/card_colors.dart';

enum CardDesign {
  forest(
    'Forest',
    CardColors(
      base: Color(0xFF14532D),
      deep: Color(0xFF0D3B20),
      accent: Color(0xFFE0A63A),
      soft: Color(0xFFB9D3C2),
    ),
  ),
  midnight(
    'Midnight',
    CardColors(
      base: Color(0xFF1F3A78),
      deep: Color(0xFF122450),
      accent: Color(0xFFFF9466),
      soft: Color(0xFFBCCAE8),
    ),
  ),
  burgundy(
    'Burgundy',
    CardColors(
      base: Color(0xFF7D1D36),
      deep: Color(0xFF561023),
      accent: Color(0xFFF2B8A2),
      soft: Color(0xFFE9C3CC),
    ),
  ),
  graphite(
    'Graphite',
    CardColors(
      base: Color(0xFF383B40),
      deep: Color(0xFF222428),
      accent: Color(0xFFC6EC6A),
      soft: Color(0xFFC8CBD0),
    ),
  );

  const CardDesign(this.label, this.colors);

  factory CardDesign.fromName(String? name) {
    return CardDesign.values.asNameMap()[name] ?? CardDesign.forest;
  }

  final String label;
  final CardColors colors;
}
