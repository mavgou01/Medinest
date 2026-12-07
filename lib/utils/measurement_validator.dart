import '../models/measurement.dart';
import 'profile_validator.dart';

class MeasurementValidator {
  MeasurementValidator._();

  static const Map<MeasurementType, (double, double)> ranges = {
    MeasurementType.bloodPressure: (50.0, 260.0),
    MeasurementType.glucose: (20.0, 600.0),
    MeasurementType.weight: (2.0, 400.0),
    MeasurementType.heartRate: (20.0, 250.0),
  };

  static double? parse(String? value) => ProfileValidator.parseNumber(value);

  static String? value(MeasurementType type, String? input) {
    if (input == null || input.trim().isEmpty) return 'Please enter a value';
    final value = parse(input);
    if (value == null) return 'Enter a number';
    final (min, max) = ranges[type]!;
    if (value < min || value > max) {
      return 'Value must be between ${min.toStringAsFixed(0)} and ${max.toStringAsFixed(0)}';
    }
    return null;
  }

  static String? diastolic(String? input) {
    if (input == null || input.trim().isEmpty) return 'Please enter the lower value';
    final value = parse(input);
    if (value == null) return 'Enter a number';
    if (value < 30 || value > 200) return 'Value must be between 30 and 200';
    return null;
  }

  static String? measuredAt(DateTime value, DateTime now) {
    if (value.isAfter(now)) return 'The time cannot be in the future';
    return null;
  }
}
