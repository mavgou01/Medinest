import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/screens/add_medication_screen.dart';
import 'package:medinest/screens/medications_screen.dart';

void main() {
  testWidgets('Add medication button opens the form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MedicationsScreen()));

    await tester.tap(find.text('Add medication'));
    await tester.pumpAndSettle();

    expect(find.byType(AddMedicationScreen), findsOneWidget);
  });

  testWidgets('empty form shows errors and is not saved', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddMedicationScreen()));

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Please enter the medication name'), findsOneWidget);
    expect(find.text('Please enter the dosage (e.g. 500 mg)'), findsOneWidget);
    expect(find.text('Add at least one intake time'), findsOneWidget);
    expect(find.byType(AddMedicationScreen), findsOneWidget);
  });
}
