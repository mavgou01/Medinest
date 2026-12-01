import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/appointment_repository.dart';
import 'package:medinest/models/appointment.dart';
import 'package:medinest/screens/add_appointment_screen.dart';
import 'package:medinest/screens/appointments_screen.dart';

class FakeAppointmentRepository extends AppointmentRepository {
  FakeAppointmentRepository(this.items);

  final List<Appointment> items;

  @override
  Future<List<Appointment>> getAll() async => items;
}

void main() {
  testWidgets('shows saved appointments with date and time', (tester) async {
    final repository = FakeAppointmentRepository([
      Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: AppointmentsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Georgiou'), findsOneWidget);
    expect(find.text('10/12/2026 at 09:30'), findsOneWidget);
  });

  testWidgets('Add appointment button opens the form', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppointmentsScreen(repository: FakeAppointmentRepository([])),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add appointment'));
    await tester.pumpAndSettle();

    expect(find.byType(AddAppointmentScreen), findsOneWidget);
  });

  testWidgets('missing doctor, date or time shows errors and is not saved', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AddAppointmentScreen(repository: FakeAppointmentRepository([])),
      ),
    );

    await tester.tap(find.text('Save Appointment'));
    await tester.pump();

    expect(find.text("Please enter the doctor's name"), findsOneWidget);
    expect(find.text('Please choose a date and time'), findsOneWidget);
    expect(find.byType(AddAppointmentScreen), findsOneWidget);
  });
}
