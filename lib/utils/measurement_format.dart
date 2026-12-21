import '../models/measurement.dart';

String formatNumber(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

String formatMeasurement(Measurement measurement) {
  final secondary = measurement.secondaryValue;
  final value = secondary == null
      ? formatNumber(measurement.value)
      : '${formatNumber(measurement.value)}/${formatNumber(secondary)}';
  return '$value ${measurement.type.unit}';
}

bool isOutOfRange(Measurement measurement) {
  final value = measurement.value;
  switch (measurement.type) {
    case MeasurementType.bloodPressure:
      final lower = measurement.secondaryValue;
      return value >= 140 ||
          value < 90 ||
          (lower != null && (lower >= 90 || lower < 60));
    case MeasurementType.glucose:
      return value < 70 || value > 180;
    case MeasurementType.heartRate:
      return value < 50 || value > 100;
    case MeasurementType.weight:
      return false;
  }
}
