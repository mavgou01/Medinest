class Appointment {
  const Appointment({
    this.id,
    required this.doctorName,
    this.specialty,
    this.location,
    required this.dateTime,
    this.notes,
  });

  final int? id;
  final String doctorName;
  final String? specialty;
  final String? location;
  final DateTime dateTime;
  final String? notes;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'doctor_name': doctorName,
      'specialty': specialty,
      'location': location,
      'date_time': dateTime.toIso8601String(),
      'notes': notes,
    };
  }

  factory Appointment.fromMap(Map<String, Object?> map) {
    return Appointment(
      id: map['id'] as int?,
      doctorName: map['doctor_name'] as String,
      specialty: map['specialty'] as String?,
      location: map['location'] as String?,
      dateTime: DateTime.parse(map['date_time'] as String),
      notes: map['notes'] as String?,
    );
  }
}
