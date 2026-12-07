enum MedicationFrequency { daily, weekly, asNeeded }

class Medication {
  const Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
    required this.startDate,
    this.endDate,
    this.notes,
    this.isActive = true,
    this.days = const [],
    this.pillsLeft,
  });

  final int? id;
  final String name;
  final String dosage;
  final MedicationFrequency frequency;
  final List<String> times;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;
  final bool isActive;
  final List<int> days;
  final int? pillsLeft;

  bool get everyDay => days.isEmpty;

  Medication withPillsLeft(int? value) {
    return Medication(
      id: id,
      name: name,
      dosage: dosage,
      frequency: frequency,
      times: times,
      startDate: startDate,
      endDate: endDate,
      notes: notes,
      isActive: isActive,
      days: days,
      pillsLeft: value,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'frequency': frequency.name,
      'times': times.join(','),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'notes': notes,
      'is_active': isActive ? 1 : 0,
      'days': days.isEmpty ? null : days.join(','),
      'pills_left': pillsLeft,
    };
  }

  factory Medication.fromMap(Map<String, Object?> map) {
    final times = map['times'] as String;
    final endDate = map['end_date'] as String?;
    final days = map['days'] as String?;
    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      frequency: MedicationFrequency.values.byName(map['frequency'] as String),
      times: times.isEmpty ? [] : times.split(','),
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: endDate == null ? null : DateTime.parse(endDate),
      notes: map['notes'] as String?,
      isActive: (map['is_active'] as int) == 1,
      days: days == null || days.isEmpty
          ? const []
          : days.split(',').map(int.parse).toList(),
      pillsLeft: map['pills_left'] as int?,
    );
  }
}
