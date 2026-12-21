import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/models/measurement.dart';
import 'package:medinest/utils/measurement_format.dart';
import 'package:medinest/utils/measurement_validator.dart';

void main() {
  test('value is required and must be a number', () {
    expect(MeasurementValidator.value(MeasurementType.glucose, ''), 'Please enter a value');
    expect(MeasurementValidator.value(MeasurementType.glucose, 'abc'), 'Enter a number');
    expect(MeasurementValidator.value(MeasurementType.glucose, '95'), isNull);
  });

  test('value must be in a realistic range for its type', () {
    expect(MeasurementValidator.value(MeasurementType.heartRate, '400'), isNotNull);
    expect(MeasurementValidator.value(MeasurementType.weight, '72,5'), isNull);
  });

  test('blood pressure needs the lower value', () {
    expect(MeasurementValidator.diastolic(''), 'Please enter the lower value');
    expect(MeasurementValidator.diastolic('80'), isNull);
  });

  test('a measurement cannot be in the future', () {
    final now = DateTime(2026, 12, 5, 10);
    expect(MeasurementValidator.measuredAt(DateTime(2026, 12, 5, 11), now), isNotNull);
    expect(MeasurementValidator.measuredAt(DateTime(2026, 12, 5, 9), now), isNull);
  });

  test('formats blood pressure as two values', () {
    final measurement = Measurement(
      type: MeasurementType.bloodPressure,
      value: 128,
      secondaryValue: 82,
      measuredAt: DateTime(2026, 12, 5),
    );
    expect(formatMeasurement(measurement), '128/82 mmHg');
  });

  test('flags values outside the usual range', () {
    Measurement m(MeasurementType type, double value, [double? lower]) =>
        Measurement(type: type, value: value, secondaryValue: lower, measuredAt: DateTime(2026, 12, 5));

    expect(isOutOfRange(m(MeasurementType.bloodPressure, 120, 80)), isFalse);
    expect(isOutOfRange(m(MeasurementType.bloodPressure, 150, 95)), isTrue);
    expect(isOutOfRange(m(MeasurementType.glucose, 60)), isTrue);
    expect(isOutOfRange(m(MeasurementType.heartRate, 72)), isFalse);
    expect(isOutOfRange(m(MeasurementType.weight, 120)), isFalse);
  });
}
