class MeasurementUnit {
  const MeasurementUnit(
    this.name,
    this.symbol, {
    this.factor = 1,
    this.offset = 0,
  });

  final String name;
  final String symbol;
  final double factor;
  final double offset;

  double toBase(double value) => (value + offset) * factor;

  double fromBase(double base) => base / factor - offset;
}

enum UnitCategory {
  temperature('Temperature', -273.15, [
    MeasurementUnit('Celsius', '°C'),
    MeasurementUnit('Fahrenheit', '°F', factor: 5 / 9, offset: -32),
    MeasurementUnit('Kelvin', 'K', offset: -273.15),
  ]),
  length('Length', 0, [
    MeasurementUnit('Metre', 'm'),
    MeasurementUnit('Foot', 'ft', factor: 0.3048),
    MeasurementUnit('Centimetre', 'cm', factor: 0.01),
    MeasurementUnit('Kilometre', 'km', factor: 1000),
    MeasurementUnit('Inch', 'in', factor: 0.0254),
  ]),
  weight('Weight', 0, [
    MeasurementUnit('Kilogram', 'kg'),
    MeasurementUnit('Pound', 'lb', factor: 0.45359237),
    MeasurementUnit('Gram', 'g', factor: 0.001),
    MeasurementUnit('Ounce', 'oz', factor: 0.028349523125),
  ]);

  const UnitCategory(this.label, this.minimumBase, this.units);

  final String label;
  final double minimumBase;
  final List<MeasurementUnit> units;
}
