import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/dose_log_repository.dart';
import 'package:medinest/data/medication_repository.dart';
import 'package:medinest/models/dose_log.dart';
import 'package:medinest/models/medication.dart';
import 'package:medinest/screens/medications_screen.dart';

class FakeMedicationRepository extends MedicationRepository {
  FakeMedicationRepository(this.items);

  final List<Medication> items;

  @override
  Future<List<Medication>> getAll() async => List.of(items);

  @override
  Future<int> delete(int id) async {
    items.removeWhere((m) => m.id == id);
    return 1;
  }
}

class FakeDoseLogRepository extends DoseLogRepository {
  FakeDoseLogRepository(this.logs);

  final List<DoseLog> logs;

  @override
  Future<List<DoseLog>> getBetween(DateTime start, DateTime end) async => logs;
}

Medication _medication(int id, String name) {
  return Medication(
    id: id,
    name: name,
    dosage: '500 mg',
    frequency: MedicationFrequency.daily,
    times: ['08:00', '20:00'],
    startDate: DateTime(2026, 12, 1),
  );
}

void main() {
  DateTime clock() => DateTime(2026, 12, 3, 9, 0);

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows each medication with its times and next dose', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository([_medication(1, 'Metformin')]);

    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Metformin'), findsOneWidget);
    expect(find.text('08:00, 20:00'), findsOneWidget);
    expect(find.text('3 Dec 2026, 20:00'), findsOneWidget);
    expect(find.text('1 active'), findsOneWidget);
  });

  testWidgets('search filters the list by name', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository([
      _medication(1, 'Metformin'),
      _medication(2, 'Aspirin'),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'asp');
    await tester.pump();

    expect(find.text('Aspirin'), findsOneWidget);
    expect(find.text('Metformin'), findsNothing);
  });

  testWidgets('delete warns that the dose history is deleted too', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository([_medication(1, 'Metformin')]);

    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Its dose history will also be deleted.'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation and removes the medication', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository([_medication(1, 'Metformin')]);

    await tester.pumpWidget(
      MaterialApp(home: MedicationsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(find.text('No medications yet'), findsOneWidget);
  });

  testWidgets('dose history shows how many doses were taken', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository([_medication(1, 'Metformin')]);
    final logs = FakeDoseLogRepository([
      DoseLog(
        medicationId: 1,
        scheduledAt: DateTime(2026, 12, 3, 8),
        status: DoseStatus.taken,
        loggedAt: DateTime(2026, 12, 3, 8, 5),
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MedicationsScreen(
          repository: repository,
          doseLogRepository: logs,
          clock: clock,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dose history'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 doses taken'), findsOneWidget);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('Missed'), findsNWidgets(4));
  });

  testWidgets('the empty state button opens the form', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: MedicationsScreen(repository: FakeMedicationRepository([]), clock: clock),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add your first medication'));
    await tester.pumpAndSettle();

    expect(find.text('Add Medication'), findsOneWidget);
  });
}
