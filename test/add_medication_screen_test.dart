import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/medication_repository.dart';
import 'package:medinest/models/medication.dart';
import 'package:medinest/screens/add_medication_screen.dart';
import 'package:medinest/screens/medications_screen.dart';

class FakeMedicationRepository extends MedicationRepository {
  Medication? updated;

  @override
  Future<int> update(Medication medication) async {
    updated = medication;
    return 1;
  }
}

void main() {
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('Add medication button opens the form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MedicationsScreen()));

    await tester.tap(find.text('Add medication'));
    await tester.pumpAndSettle();

    expect(find.byType(AddMedicationScreen), findsOneWidget);
  });

  testWidgets('empty form shows errors and is not saved', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: AddMedicationScreen()));

    await tester.tap(find.text('Save medication'));
    await tester.pump();

    expect(find.text('Please enter the medication name'), findsOneWidget);
    expect(find.text('Please enter the dosage (e.g. 500 mg)'), findsOneWidget);
    expect(find.text('Add at least one intake time'), findsOneWidget);
    expect(find.byType(AddMedicationScreen), findsOneWidget);
  });

  testWidgets('edit mode fills the form and updates the medication', (tester) async {
    useTallPhone(tester);
    final repository = FakeMedicationRepository();
    final medication = Medication(
      id: 7,
      name: 'Metformin',
      dosage: '500 mg',
      frequency: MedicationFrequency.daily,
      times: ['08:00', '20:00'],
      startDate: DateTime(2026, 12, 1),
      notes: 'With food',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(
                builder: (_) => AddMedicationScreen(
                  repository: repository,
                  medication: medication,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Medication'), findsOneWidget);
    expect(find.text('Metformin'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove time').last);
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.updated?.id, 7);
    expect(repository.updated?.times, ['08:00']);
    expect(repository.updated?.notes, 'With food');
  });

  testWidgets('selected weekdays needs at least one day', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(const MaterialApp(home: AddMedicationScreen()));

    await tester.tap(find.text('Selected weekdays'));
    await tester.pumpAndSettle();
    expect(find.text('Mon'), findsOneWidget);

    await tester.tap(find.text('Save medication'));
    await tester.pump();

    expect(find.text('Choose at least one day'), findsOneWidget);
  });
}
