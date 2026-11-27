enum MeasurementType {
  bloodPressure('Blood pressure', 'mmHg'),
  glucose('Glucose', 'mg/dL'),
  weight('Weight', 'kg'),
  heartRate('Heart rate', 'bpm');

  const MeasurementType(this.label, this.unit);

  final String label;
  final String unit;
}

class Measurement {
  const Measurement({
    this.id,
    required this.type,
    required this.value,
    this.secondaryValue,
    required this.measuredAt,
    this.notes,
  });

  final int? id;
  final MeasurementType type;
  final double value;
  final double? secondaryValue;
  final DateTime measuredAt;
  final String? notes;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type.name,
      'value': value,
      'secondary_value': secondaryValue,
      'measured_at': measuredAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory Measurement.fromMap(Map<String, Object?> map) {
    return Measurement(
      id: map['id'] as int?,
      type: MeasurementType.values.byName(map['type'] as String),
      value: (map['value'] as num).toDouble(),
      secondaryValue: (map['secondary_value'] as num?)?.toDouble(),
      measuredAt: DateTime.parse(map['measured_at'] as String),
      notes: map['notes'] as String?,
    );
  }
}
