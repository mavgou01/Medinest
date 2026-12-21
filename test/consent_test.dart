import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medinest/app.dart';
import 'package:medinest/data/database_helper.dart';
import 'package:medinest/data/settings_repository.dart';

class FakeSettingsRepository extends SettingsRepository {
  FakeSettingsRepository({this.consented = false});

  bool consented;

  @override
  Future<bool> hasConsent() async => consented;

  @override
  Future<void> giveConsent(DateTime when) async => consented = true;
}

void main() {
  group('consent screen', () {
    testWidgets('is shown on first launch and needs the checkbox', (tester) async {
      tester.view.physicalSize = const Size(1080, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final settings = FakeSettingsRepository();

      await tester.pumpWidget(MediNestApp(settings: settings));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to MediNest'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to MediNest'), findsOneWidget);

      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(settings.consented, isTrue);
      expect(find.text('Doses today'), findsOneWidget);
    });

    testWidgets('is skipped when consent was already given', (tester) async {
      await tester.pumpWidget(
        MediNestApp(settings: FakeSettingsRepository(consented: true)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to MediNest'), findsNothing);
      expect(find.text('Doses today'), findsOneWidget);
    });
  });

  group('settings and delete all data', () {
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

    test('consent is saved', () async {
      final settings = SettingsRepository();

      expect(await settings.hasConsent(), isFalse);
      await settings.giveConsent(DateTime(2026, 12, 5));
      expect(await settings.hasConsent(), isTrue);
    });

    test('reminder settings are on by default and can be switched off', () async {
      final settings = SettingsRepository();

      expect(await settings.getBool(SettingsRepository.doseReminders), isTrue);
      await settings.setBool(SettingsRepository.doseReminders, false);
      expect(await settings.getBool(SettingsRepository.doseReminders), isFalse);
    });

    test('deleteAllData empties every table', () async {
      final db = await DatabaseHelper.instance.database;
      await db.insert('appointments', {
        'doctor_name': 'Dr. Georgiou',
        'date_time': DateTime(2026, 12, 10).toIso8601String(),
      });
      await SettingsRepository().giveConsent(DateTime(2026, 12, 5));

      await DatabaseHelper.instance.deleteAllData();

      expect(await db.query('appointments'), isEmpty);
      expect(await SettingsRepository().hasConsent(), isFalse);
    });
  });
}
