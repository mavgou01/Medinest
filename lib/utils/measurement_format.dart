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
