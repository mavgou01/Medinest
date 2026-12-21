import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/database_helper.dart';
import 'package:medinest/data/dose_log_repository.dart';
import 'package:medinest/models/dose_log.dart';
import 'package:medinest/models/medication.dart';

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

  test('getForDay returns only the logs of that day', () async {
    final db = await DatabaseHelper.instance.database;
    final medicationId = await db.insert(
      'medications',
      Medication(
        name: 'Metformin',
        dosage: '500 mg',
        frequency: MedicationFrequency.daily,
        times: ['08:00'],
        startDate: DateTime(2026, 12, 1),
      ).toMap(),
    );
    final repository = DoseLogRepository();

    await repository.insert(DoseLog(
      medicationId: medicationId,
      scheduledAt: DateTime(2026, 12, 2, 8, 0),
      status: DoseStatus.taken,
      loggedAt: DateTime(2026, 12, 2, 8, 1),
    ));
    await repository.insert(DoseLog(
      medicationId: medicationId,
      scheduledAt: DateTime(2026, 12, 3, 8, 0),
      status: DoseStatus.skipped,
      loggedAt: DateTime(2026, 12, 3, 8, 30),
    ));

    final logs = await repository.getForDay(DateTime(2026, 12, 3, 15, 0));

    expect(logs, hasLength(1));
    expect(logs.single.status, DoseStatus.skipped);
    expect(logs.single.scheduledAt, DateTime(2026, 12, 3, 8, 0));
  });

  test('logDose saves a dose only once and lowers the pill count once', () async {
    final db = await DatabaseHelper.instance.database;
    final medicationId = await db.insert(
      'medications',
      Medication(
        name: 'Metformin',
        dosage: '500 mg',
        frequency: MedicationFrequency.daily,
        times: ['08:00'],
        startDate: DateTime(2026, 12, 1),
        pillsLeft: 10,
      ).toMap(),
    );
    final repository = DoseLogRepository();
    final log = DoseLog(
      medicationId: medicationId,
      scheduledAt: DateTime(2026, 12, 3, 8, 0),
      status: DoseStatus.taken,
      loggedAt: DateTime(2026, 12, 3, 8, 1),
    );

    final results = await Future.wait([
      repository.logDose(log, pillsLeft: 9),
      repository.logDose(log, pillsLeft: 9),
    ]);

    expect(results.where((saved) => saved), hasLength(1));
    expect(await db.query('dose_logs'), hasLength(1));
    final medication = await db.query('medications');
    expect(medication.single['pills_left'], 9);
  });

  test('the database refuses a second log for the same dose', () async {
    final db = await DatabaseHelper.instance.database;
    final medicationId = await db.insert('medications', {
      'name': 'Metformin',
      'dosage': '500 mg',
      'frequency': 'daily',
      'times': '08:00',
      'start_date': DateTime(2026, 12, 1).toIso8601String(),
    });
    final row = DoseLog(
      medicationId: medicationId,
      scheduledAt: DateTime(2026, 12, 3, 8, 0),
      status: DoseStatus.taken,
      loggedAt: DateTime(2026, 12, 3, 8, 1),
    ).toMap();

    await db.insert('dose_logs', row);

    await expectLater(db.insert('dose_logs', row), throwsA(isA<DatabaseException>()));
  });

  test('if the pill count cannot be updated, the dose is not saved either', () async {
    final db = await DatabaseHelper.instance.database;
    final medicationId = await db.insert('medications', {
      'name': 'Metformin',
      'dosage': '500 mg',
      'frequency': 'daily',
      'times': '08:00',
      'start_date': DateTime(2026, 12, 1).toIso8601String(),
      'pills_left': 5,
    });
    await db.execute('''
      CREATE TRIGGER block_update BEFORE UPDATE ON medications
      BEGIN SELECT RAISE(ABORT, 'update failed'); END
    ''');
    final log = DoseLog(
      medicationId: medicationId,
      scheduledAt: DateTime(2026, 12, 3, 8, 0),
      status: DoseStatus.taken,
      loggedAt: DateTime(2026, 12, 3, 8, 1),
    );

    await expectLater(DoseLogRepository().logDose(log, pillsLeft: 4), throwsA(anything));
    expect(await db.query('dose_logs'), isEmpty);
  });
}
