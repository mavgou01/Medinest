import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/database_helper.dart';
import 'package:medinest/data/medication_repository.dart';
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

  test('insert stores a medication and returns its id', () async {
    final repository = MedicationRepository();

    final id = await repository.insert(
      Medication(
        name: 'Metformin',
        dosage: '500 mg',
        frequency: MedicationFrequency.daily,
        times: ['08:00', '20:00'],
        startDate: DateTime(2026, 12, 1),
      ),
    );

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('medications');

    expect(rows, hasLength(1));
    expect(rows.single['id'], id);
    expect(rows.single['name'], 'Metformin');
    expect(rows.single['times'], '08:00,20:00');
  });
}
