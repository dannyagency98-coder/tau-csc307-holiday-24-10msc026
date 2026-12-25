import 'unit_category.dart';

class SavedConversion {
  const SavedConversion({
    required this.category,
    required this.from,
    required this.to,
    required this.value,
  });

  factory SavedConversion.fromJson(Map<String, dynamic> json) {
    final category = UnitCategory.values.byName(json['category'] as String);
    MeasurementUnit unitNamed(Object? name) {
      return category.units.firstWhere((unit) => unit.name == name);
    }

    return SavedConversion(
      category: category,
      from: unitNamed(json['from']),
      to: unitNamed(json['to']),
      value: (json['value'] as num).toDouble(),
    );
  }

  final UnitCategory category;
  final MeasurementUnit from;
  final MeasurementUnit to;
  final double value;

  bool matches(SavedConversion other) {
    return category == other.category &&
        from == other.from &&
        to == other.to &&
        value == other.value;
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category.name,
      'from': from.name,
      'to': to.name,
      'value': value,
    };
  }
}
