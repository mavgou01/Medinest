enum DoseStatus { taken, skipped }

class DoseLog {
  const DoseLog({
    this.id,
    required this.medicationId,
    required this.scheduledAt,
    required this.status,
    required this.loggedAt,
  });

  final int? id;
  final int medicationId;
  final DateTime scheduledAt;
  final DoseStatus status;
  final DateTime loggedAt;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'scheduled_at': scheduledAt.toIso8601String(),
      'status': status.name,
      'logged_at': loggedAt.toIso8601String(),
    };
  }

  factory DoseLog.fromMap(Map<String, Object?> map) {
    return DoseLog(
      id: map['id'] as int?,
      medicationId: map['medication_id'] as int,
      scheduledAt: DateTime.parse(map['scheduled_at'] as String),
      status: DoseStatus.values.byName(map['status'] as String),
      loggedAt: DateTime.parse(map['logged_at'] as String),
    );
  }
}
