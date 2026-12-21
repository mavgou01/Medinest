import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/database_helper.dart';
import 'package:medinest/models/appointment.dart';
import 'package:medinest/models/dose_log.dart';
import 'package:medinest/models/measurement.dart';
import 'package:medinest/models/medication.dart';

void main() {
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await DatabaseHelper.instance.openAt(inMemoryDatabasePath);
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
  });

  test('creates all tables', () async {
    final rows = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ?',
      whereArgs: ['table'],
    );
    final tables = rows.map((r) => r['name']).toSet();

    expect(
      tables,
      containsAll(['medications', 'dose_logs', 'appointments', 'measurements']),
    );
  });

  test('saves and reads back a medication', () async {
    final medication = Medication(
      name: 'Metformin',
      dosage: '500 mg',
      frequency: MedicationFrequency.daily,
      times: ['08:00', '20:00'],
      startDate: DateTime(2026, 12, 1),
    );

    final id = await db.insert('medications', medication.toMap());
    final rows = await db.query('medications', where: 'id = ?', whereArgs: [id]);
    final saved = Medication.fromMap(rows.single);

    expect(saved.id, id);
    expect(saved.name, 'Metformin');
    expect(saved.times, ['08:00', '20:00']);
    expect(saved.frequency, MedicationFrequency.daily);
    expect(saved.endDate, isNull);
    expect(saved.isActive, isTrue);
  });

  test('saves and reads back an appointment', () async {
    final appointment = Appointment(
      doctorName: 'Dr. Georgiou',
      specialty: 'Cardiologist',
      dateTime: DateTime(2026, 12, 10, 9, 30),
    );

    final id = await db.insert('appointments', appointment.toMap());
    final rows = await db.query('appointments', where: 'id = ?', whereArgs: [id]);
    final saved = Appointment.fromMap(rows.single);

    expect(saved.doctorName, 'Dr. Georgiou');
    expect(saved.dateTime, DateTime(2026, 12, 10, 9, 30));
    expect(saved.location, isNull);
  });

  test('saves and reads back a blood pressure measurement', () async {
    final measurement = Measurement(
      type: MeasurementType.bloodPressure,
      value: 128,
      secondaryValue: 82,
      measuredAt: DateTime(2026, 12, 2, 8, 15),
    );

    final id = await db.insert('measurements', measurement.toMap());
    final rows = await db.query('measurements', where: 'id = ?', whereArgs: [id]);
    final saved = Measurement.fromMap(rows.single);

    expect(saved.type, MeasurementType.bloodPressure);
    expect(saved.value, 128);
    expect(saved.secondaryValue, 82);
    expect(saved.type.unit, 'mmHg');
  });

  test('deleting a medication also deletes its dose logs', () async {
    final medicationId = await db.insert(
      'medications',
      Medication(
        name: 'Aspirin',
        dosage: '100 mg',
        frequency: MedicationFrequency.daily,
        times: ['09:00'],
        startDate: DateTime(2026, 12, 1),
      ).toMap(),
    );
    await db.insert(
      'dose_logs',
      DoseLog(
        medicationId: medicationId,
        scheduledAt: DateTime(2026, 12, 1, 9),
        status: DoseStatus.taken,
        loggedAt: DateTime(2026, 12, 1, 9, 5),
      ).toMap(),
    );

    await db.delete('medications', where: 'id = ?', whereArgs: [medicationId]);
    final logs = await db.query('dose_logs');

    expect(logs, isEmpty);
  });

  test('saves weekdays and pills left of a medication', () async {
    final id = await db.insert(
      'medications',
      Medication(
        name: 'Vitamin D',
        dosage: '1000 IU',
        frequency: MedicationFrequency.daily,
        times: ['09:00'],
        startDate: DateTime(2026, 12, 1),
        days: [1, 3, 5],
        pillsLeft: 12,
      ).toMap(),
    );
    final rows = await db.query('medications', where: 'id = ?', whereArgs: [id]);
    final saved = Medication.fromMap(rows.single);

    expect(saved.days, [1, 3, 5]);
    expect(saved.pillsLeft, 12);
  });
}
