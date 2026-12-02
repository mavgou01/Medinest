import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/models/appointment.dart';
import 'package:medinest/models/dose_log.dart';
import 'package:medinest/models/medication.dart';
import 'package:medinest/utils/dose_schedule.dart';

Medication _medication({
  int id = 1,
  String name = 'Metformin',
  List<String> times = const ['20:00', '08:00'],
  DateTime? start,
  DateTime? end,
  bool isActive = true,
  MedicationFrequency frequency = MedicationFrequency.daily,
}) {
  return Medication(
    id: id,
    name: name,
    dosage: '500 mg',
    frequency: frequency,
    times: times,
    startDate: start ?? DateTime(2026, 12, 1),
    endDate: end,
    isActive: isActive,
  );
}

void main() {
  final today = DateTime(2026, 12, 3, 10, 0);

  test('a daily medication gives one dose per time, sorted by time', () {
    final doses = dosesForDay([_medication()], [], today);

    expect(doses.map((d) => d.time), [
      DateTime(2026, 12, 3, 8, 0),
      DateTime(2026, 12, 3, 20, 0),
    ]);
    expect(doses.every((d) => d.status == null), isTrue);
  });

  test('medications not taken today are left out', () {
    final doses = dosesForDay([
      _medication(id: 1, start: DateTime(2026, 12, 4)),
      _medication(id: 2, end: DateTime(2026, 12, 2)),
      _medication(id: 3, isActive: false),
      _medication(id: 4, frequency: MedicationFrequency.asNeeded),
    ], [], today);

    expect(doses, isEmpty);
  });

  test('a weekly medication is taken on the weekday it started', () {
    final weekly = _medication(frequency: MedicationFrequency.weekly, start: DateTime(2026, 11, 26));

    expect(dosesForDay([weekly], [], DateTime(2026, 12, 3)), hasLength(2));
    expect(dosesForDay([weekly], [], DateTime(2026, 12, 4)), isEmpty);
  });

  test('a logged dose shows its status', () {
    final logs = [
      DoseLog(
        medicationId: 1,
        scheduledAt: DateTime(2026, 12, 3, 8, 0),
        status: DoseStatus.taken,
        loggedAt: DateTime(2026, 12, 3, 8, 5),
      ),
    ];

    final doses = dosesForDay([_medication()], logs, today);

    expect(doses.first.status, DoseStatus.taken);
    expect(doses.last.status, isNull);
  });

  test('next appointment is the soonest one after now', () {
    final appointments = [
      Appointment(doctorName: 'Past', dateTime: DateTime(2026, 12, 1, 9, 0)),
      Appointment(doctorName: 'Later', dateTime: DateTime(2026, 12, 20, 9, 0)),
      Appointment(doctorName: 'Sooner', dateTime: DateTime(2026, 12, 5, 9, 0)),
    ];

    expect(nextAppointment(appointments, today)!.doctorName, 'Sooner');
    expect(nextAppointment([], today), isNull);
  });

  test('greeting depends on the time of day', () {
    expect(greetingFor(DateTime(2026, 12, 3, 9)), 'Good morning');
    expect(greetingFor(DateTime(2026, 12, 3, 15)), 'Good afternoon');
    expect(greetingFor(DateTime(2026, 12, 3, 21)), 'Good evening');
  });
}
