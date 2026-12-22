import '../models/appointment.dart';
import '../models/medication.dart';
import 'date_format.dart';
import 'dose_schedule.dart';

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
  });

  final int id;
  final String title;
  final String body;
  final DateTime when;
}

const maxReminders = 400;

List<PlannedReminder> planReminders({
  required List<Medication> medications,
  required List<Appointment> appointments,
  required DateTime now,
  bool doseReminders = true,
  bool appointmentReminders = true,
  int days = 7,
}) {
  final planned = <({String title, String body, DateTime when})>[];

  if (doseReminders) {
    for (var offset = 0; offset < days; offset++) {
      final day = DateTime(now.year, now.month, now.day + offset);
      for (final dose in dosesForDay(medications, const [], day)) {
        if (!dose.time.isAfter(now)) continue;
        planned.add((
          title: 'Time for ${dose.medication.name}',
          body: '${dose.medication.dosage} at ${formatTime(dose.time)}',
          when: dose.time,
        ));
      }
    }
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 10);
    for (final medication in medications.where(needsRefill)) {
      planned.add((
        title: 'Refill soon: ${medication.name}',
        body: 'Only ${medication.pillsLeft} left. Remember to get a new box.',
        when: tomorrow,
      ));
    }
  }

  if (appointmentReminders) {
    for (final appointment in appointments) {
      final when = appointment.dateTime.subtract(const Duration(hours: 24));
      if (!when.isAfter(now)) continue;
      planned.add((
        title: 'Appointment tomorrow',
        body: '${appointment.doctorName} at ${formatTime(appointment.dateTime)}',
        when: when,
      ));
    }
  }

  planned.sort((a, b) => a.when.compareTo(b.when));
  return [
    for (var i = 0; i < planned.length && i < maxReminders; i++)
      PlannedReminder(
        id: i + 1,
        title: planned[i].title,
        body: planned[i].body,
        when: planned[i].when,
      ),
  ];
}
