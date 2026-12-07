import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/database_helper.dart';
import 'package:medinest/data/measurement_repository.dart';
import 'package:medinest/models/measurement.dart';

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

  test('getAll returns the newest measurement first', () async {
    final repository = MeasurementRepository();
    await repository.insert(
      Measurement(type: MeasurementType.weight, value: 80, measuredAt: DateTime(2026, 12, 1, 8)),
    );
    await repository.insert(
      Measurement(type: MeasurementType.weight, value: 79.5, measuredAt: DateTime(2026, 12, 3, 8)),
    );

    final measurements = await repository.getAll();

    expect(measurements.map((m) => m.value), [79.5, 80]);
  });

  test('delete removes a measurement', () async {
    final repository = MeasurementRepository();
    final id = await repository.insert(
      Measurement(type: MeasurementType.heartRate, value: 72, measuredAt: DateTime(2026, 12, 1, 8)),
    );

    await repository.delete(id);

    expect(await repository.getAll(), isEmpty);
  });
}
