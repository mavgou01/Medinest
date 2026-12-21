import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/data/database_helper.dart';
import 'package:medinest/data/profile_repository.dart';
import 'package:medinest/models/user_profile.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDown(() async {
    await DatabaseHelper.instance.close();
  });

  test('get returns null before a profile is saved', () async {
    await DatabaseHelper.instance.openAt(inMemoryDatabasePath);

    expect(await ProfileRepository().get(), isNull);
  });

  test('save stores the profile and a second save replaces it', () async {
    await DatabaseHelper.instance.openAt(inMemoryDatabasePath);
    final repository = ProfileRepository();

    await repository.save(
      UserProfile(
        firstName: 'Maria',
        lastName: 'Georgiou',
        dateOfBirth: DateTime(2000, 6, 15),
        bloodType: 'A+',
        heightCm: 170,
        weightKg: 65,
      ),
    );
    await repository.save(
      const UserProfile(firstName: 'Maria', lastName: 'Georgiou', bloodType: 'A+', heightCm: 170, weightKg: 63.5),
    );

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('profile');
    final saved = await repository.get();

    expect(rows, hasLength(1));
    expect(saved!.fullName, 'Maria Georgiou');
    expect(saved.bloodType, 'A+');
    expect(saved.weightKg, 63.5);
  });

  test('upgrading a version 1 database adds the profile table and keeps data', () async {
    final dir = Directory.systemTemp.createTempSync('medinest_test');
    final path = p.join(dir.path, 'medinest.db');

    final oldDb = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE medications (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE dose_logs (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'medication_id INTEGER NOT NULL, scheduled_at TEXT NOT NULL, '
          'status TEXT NOT NULL, logged_at TEXT NOT NULL)',
        );
        await db.insert('medications', {'name': 'Metformin'});
      },
    );
    await oldDb.close();

    final db = await DatabaseHelper.instance.openAt(path);
    final tables = await db.query(
      'sqlite_master',
      columns: ['name'],
      where: 'type = ?',
      whereArgs: ['table'],
    );
    final medications = await db.query('medications');

    expect(tables.map((t) => t['name']), contains('profile'));
    expect(medications.single['name'], 'Metformin');

    await DatabaseHelper.instance.close();
    dir.deleteSync(recursive: true);
  });

  test('upgrading a version 2 database adds the new medication columns and keeps data', () async {
    final dir = Directory.systemTemp.createTempSync('medinest_test');
    final path = p.join(dir.path, 'medinest.db');

    final oldDb = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE medications (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE dose_logs (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'medication_id INTEGER NOT NULL, scheduled_at TEXT NOT NULL, '
          'status TEXT NOT NULL, logged_at TEXT NOT NULL)',
        );
        await db.execute('CREATE TABLE profile (id INTEGER PRIMARY KEY)');
        await db.insert('medications', {'name': 'Metformin'});
      },
    );
    await oldDb.close();

    final db = await DatabaseHelper.instance.openAt(path);
    await db.update('medications', {'days': '1,3', 'pills_left': 10});
    final medications = await db.query('medications');

    expect(medications.single['name'], 'Metformin');
    expect(medications.single['days'], '1,3');
    expect(medications.single['pills_left'], 10);

    await DatabaseHelper.instance.close();
    dir.deleteSync(recursive: true);
  });
}
