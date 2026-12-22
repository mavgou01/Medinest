import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/models/appointment.dart';
import 'package:medinest/models/medication.dart';
import 'package:medinest/utils/reminder_plan.dart';

void main() {
  final now = DateTime(2026, 12, 5, 10, 0);
  final metformin = Medication(
    id: 1,
    name: 'Metformin',
    dosage: '500 mg',
    frequency: MedicationFrequency.daily,
    times: ['08:00', '20:00'],
    startDate: DateTime(2026, 12, 1),
  );
  final appointment = Appointment(
    id: 1,
    doctorName: 'Dr. Georgiou',
    dateTime: DateTime(2026, 12, 7, 9, 30),
  );

  test('plans a reminder for every future dose in the next days', () {
    final reminders = planReminders(
      medications: [metformin],
      appointments: const [],
      now: now,
      days: 2,
    );

    expect(reminders.map((r) => r.when), [
      DateTime(2026, 12, 5, 20, 0),
      DateTime(2026, 12, 6, 8, 0),
      DateTime(2026, 12, 6, 20, 0),
    ]);
    expect(reminders.first.title, 'Time for Metformin');
    expect(reminders.first.body, '500 mg at 20:00');
  });

  test('plans an appointment reminder 24 hours before', () {
    final reminders = planReminders(
      medications: const [],
      appointments: [appointment],
      now: now,
    );

    expect(reminders.single.when, DateTime(2026, 12, 6, 9, 30));
    expect(reminders.single.body, 'Dr. Georgiou at 09:30');
  });

  test('switched off reminders are not planned', () {
    final reminders = planReminders(
      medications: [metformin],
      appointments: [appointment],
      now: now,
      doseReminders: false,
      appointmentReminders: false,
    );

    expect(reminders, isEmpty);
  });

  test('plans a refill reminder when few pills are left', () {
    final reminders = planReminders(
      medications: [metformin.withPillsLeft(2)],
      appointments: const [],
      now: now,
      days: 1,
    );

    expect(reminders.map((r) => r.title), contains('Refill soon: Metformin'));
  });

  test('every reminder gets its own id', () {
    final reminders = planReminders(
      medications: [metformin],
      appointments: [appointment],
      now: now,
    );
    final ids = reminders.map((r) => r.id).toSet();

    expect(ids.length, reminders.length);
  });
}
