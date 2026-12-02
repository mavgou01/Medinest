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
}
