import 'package:material_ui/material_ui.dart';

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
  temperature('Temperature', Icons.thermostat_rounded, -273.15, [
    MeasurementUnit('Celsius', '°C'),
    MeasurementUnit('Fahrenheit', '°F', factor: 5 / 9, offset: -32),
    MeasurementUnit('Kelvin', 'K', offset: -273.15),
  ]),
  length('Length', Icons.straighten_rounded, 0, [
    MeasurementUnit('Metre', 'm'),
    MeasurementUnit('Foot', 'ft', factor: 0.3048),
    MeasurementUnit('Centimetre', 'cm', factor: 0.01),
    MeasurementUnit('Kilometre', 'km', factor: 1000),
    MeasurementUnit('Inch', 'in', factor: 0.0254),
  ]),
  weight('Weight', Icons.scale_rounded, 0, [
    MeasurementUnit('Kilogram', 'kg'),
    MeasurementUnit('Pound', 'lb', factor: 0.45359237),
    MeasurementUnit('Gram', 'g', factor: 0.001),
    MeasurementUnit('Ounce', 'oz', factor: 0.028349523125),
  ]),
  area('Area', Icons.crop_square_rounded, 0, [
    MeasurementUnit('Square metre', 'm²'),
    MeasurementUnit('Square foot', 'ft²', factor: 0.09290304),
    MeasurementUnit('Hectare', 'ha', factor: 10000),
    MeasurementUnit('Acre', 'ac', factor: 4046.8564224),
    MeasurementUnit('Square kilometre', 'km²', factor: 1000000),
  ]),
  volume('Volume', Icons.water_drop_rounded, 0, [
    MeasurementUnit('Litre', 'L'),
    MeasurementUnit('US gallon', 'gal', factor: 3.785411784),
    MeasurementUnit('Millilitre', 'mL', factor: 0.001),
    MeasurementUnit('Cubic metre', 'm³', factor: 1000),
  ]),
  speed('Speed', Icons.speed_rounded, 0, [
    MeasurementUnit('Kilometre per hour', 'km/h', factor: 1 / 3.6),
    MeasurementUnit('Mile per hour', 'mph', factor: 0.44704),
    MeasurementUnit('Metre per second', 'm/s'),
    MeasurementUnit('Knot', 'kn', factor: 1852 / 3600),
  ]),
  time('Time', Icons.schedule_rounded, 0, [
    MeasurementUnit('Hour', 'h', factor: 3600),
    MeasurementUnit('Minute', 'min', factor: 60),
    MeasurementUnit('Second', 's'),
    MeasurementUnit('Day', 'd', factor: 86400),
    MeasurementUnit('Week', 'wk', factor: 604800),
  ]),
  data('Data', Icons.sd_storage_rounded, 0, [
    MeasurementUnit('Gigabyte', 'GB', factor: 1000),
    MeasurementUnit('Megabyte', 'MB'),
    MeasurementUnit('Kilobyte', 'kB', factor: 0.001),
    MeasurementUnit('Terabyte', 'TB', factor: 1000000),
  ]);

  const UnitCategory(this.label, this.icon, this.minimumBase, this.units);

  final String label;
  final IconData icon;
  final double minimumBase;
  final List<MeasurementUnit> units;
}
