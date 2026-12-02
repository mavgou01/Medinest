import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/appointment_repository.dart';
import 'package:medinest/data/database_helper.dart';
import 'package:medinest/models/appointment.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.instance.openAt(inMemoryDatabasePath);
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
  });

  test('insert stores an appointment', () async {
    final repository = AppointmentRepository();

    final id = await repository.insert(
      Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    );
    final appointments = await repository.getAll();

    expect(appointments, hasLength(1));
    expect(appointments.single.id, id);
    expect(appointments.single.doctorName, 'Dr. Georgiou');
  });

  test('getAll returns appointments with the soonest first', () async {
    final repository = AppointmentRepository();
    await repository.insert(
      Appointment(doctorName: 'Dr. Later', dateTime: DateTime(2026, 12, 20, 10, 0)),
    );
    await repository.insert(
      Appointment(doctorName: 'Dr. Sooner', dateTime: DateTime(2026, 12, 5, 16, 0)),
    );

    final appointments = await repository.getAll();

    expect(appointments.map((a) => a.doctorName), ['Dr. Sooner', 'Dr. Later']);
  });

  test('update changes a saved appointment', () async {
    final repository = AppointmentRepository();
    final id = await repository.insert(
      Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    );

    await repository.update(
      Appointment(
        id: id,
        doctorName: 'Dr. Georgiou',
        specialty: 'Cardiology',
        dateTime: DateTime(2026, 12, 11, 10, 0),
      ),
    );

    final appointment = (await repository.getAll()).single;
    expect(appointment.specialty, 'Cardiology');
    expect(appointment.dateTime, DateTime(2026, 12, 11, 10, 0));
  });

  test('delete removes an appointment', () async {
    final repository = AppointmentRepository();
    final id = await repository.insert(
      Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    );

    await repository.delete(id);

    expect(await repository.getAll(), isEmpty);
  });
}
