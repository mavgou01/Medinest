import '../models/appointment.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';

class ScheduledDose {
  const ScheduledDose({
    required this.medication,
    required this.time,
    this.status,
  });

  final Medication medication;
  final DateTime time;
  final DoseStatus? status;
}

DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

bool takesOn(Medication medication, DateTime day) {
  final date = _dateOnly(day);
  final start = _dateOnly(medication.startDate);
  final end = medication.endDate;
  if (!medication.isActive) return false;
  if (date.isBefore(start)) return false;
  if (end != null && date.isAfter(_dateOnly(end))) return false;
  switch (medication.frequency) {
    case MedicationFrequency.daily:
      return true;
    case MedicationFrequency.weekly:
      return date.weekday == start.weekday;
    case MedicationFrequency.asNeeded:
      return false;
  }
}

List<ScheduledDose> dosesForDay(
  List<Medication> medications,
  List<DoseLog> logs,
  DateTime day,
) {
  final date = _dateOnly(day);
  final doses = <ScheduledDose>[];
  for (final medication in medications) {
    if (medication.id == null || !takesOn(medication, date)) continue;
    for (final time in medication.times) {
      final parts = time.split(':');
      if (parts.length != 2) continue;
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) continue;
      final scheduledAt = DateTime(date.year, date.month, date.day, hour, minute);
      DoseStatus? status;
      for (final log in logs) {
        if (log.medicationId == medication.id && log.scheduledAt == scheduledAt) {
          status = log.status;
        }
      }
      doses.add(ScheduledDose(medication: medication, time: scheduledAt, status: status));
    }
  }
  doses.sort((a, b) => a.time.compareTo(b.time));
  return doses;
}

Appointment? nextAppointment(List<Appointment> appointments, DateTime now) {
  Appointment? next;
  for (final appointment in appointments) {
    if (!appointment.dateTime.isAfter(now)) continue;
    if (next == null || appointment.dateTime.isBefore(next.dateTime)) {
      next = appointment;
    }
  }
  return next;
}

String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 18) return 'Good afternoon';
  return 'Good evening';
}

DateTime? nextDoseFor(Medication medication, DateTime now) {
  for (var offset = 0; offset < 8; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    for (final dose in dosesForDay([medication], const [], day)) {
      if (dose.time.isAfter(now)) return dose.time;
    }
  }
  return null;
}
