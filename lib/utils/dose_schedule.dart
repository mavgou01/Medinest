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
      return medication.everyDay || medication.days.contains(date.weekday);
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

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String scheduleLabel(Medication medication) {
  switch (medication.frequency) {
    case MedicationFrequency.weekly:
      return 'Weekly';
    case MedicationFrequency.asNeeded:
      return 'As needed';
    case MedicationFrequency.daily:
      break;
  }
  if (medication.everyDay) return 'Every day';
  final days = List.of(medication.days)..sort();
  return days.map((d) => weekdayNames[d - 1]).join(', ');
}

const refillThreshold = 5;

bool needsRefill(Medication medication) {
  final pills = medication.pillsLeft;
  return medication.isActive && pills != null && pills <= refillThreshold;
}

class Adherence {
  const Adherence({required this.taken, required this.total});

  final int taken;
  final int total;

  int get percent => total == 0 ? 0 : (taken * 100 / total).round();
}

// History rules:
// - Taken and skipped doses come from the saved logs, so editing a
//   medication's days or times never changes them.
// - Missed doses are estimated from the current schedule: a scheduled time
//   in the past with no log.
// - Deleting a medication deletes its logs too (the user asked to remove it).
List<ScheduledDose> pastDoses(
  List<Medication> medications,
  List<DoseLog> logs,
  DateTime now, {
  int days = 7,
}) {
  final byId = {for (final m in medications) m.id: m};
  final start = DateTime(now.year, now.month, now.day - (days - 1));
  final result = <ScheduledDose>[
    for (final log in logs)
      if (byId[log.medicationId] != null &&
          !log.scheduledAt.isBefore(start) &&
          !log.scheduledAt.isAfter(now))
        ScheduledDose(
          medication: byId[log.medicationId]!,
          time: log.scheduledAt,
          status: log.status,
        ),
  ];
  for (var offset = 0; offset < days; offset++) {
    final day = DateTime(now.year, now.month, now.day - offset);
    for (final dose in dosesForDay(medications, logs, day)) {
      if (dose.status == null && !dose.time.isAfter(now)) result.add(dose);
    }
  }
  result.sort((a, b) => b.time.compareTo(a.time));
  return result;
}

Adherence adherenceFor(
  List<Medication> medications,
  List<DoseLog> logs,
  DateTime now, {
  int days = 7,
}) {
  final doses = pastDoses(medications, logs, now, days: days);
  return Adherence(
    taken: doses.where((d) => d.status == DoseStatus.taken).length,
    total: doses.length,
  );
}
