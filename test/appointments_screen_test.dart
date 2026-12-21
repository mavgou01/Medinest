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
  Future<List<Appointment>> getAll() async => List.of(items);

  @override
  Future<int> delete(int id) async {
    items.removeWhere((a) => a.id == id);
    return 1;
  }
}

void main() {
  DateTime clock() => DateTime(2026, 12, 3, 9, 0);

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows saved appointments with date and time', (tester) async {
    final repository = FakeAppointmentRepository([
      Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: AppointmentsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Georgiou'), findsOneWidget);
    expect(find.text('10/12/2026 at 09:30'), findsOneWidget);
  });

  testWidgets('splits appointments into upcoming and past', (tester) async {
    useTallPhone(tester);
    final repository = FakeAppointmentRepository([
      Appointment(id: 1, doctorName: 'Dr. Past', dateTime: DateTime(2026, 11, 20, 10, 0)),
      Appointment(id: 2, doctorName: 'Dr. Future', dateTime: DateTime(2026, 12, 10, 9, 30)),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: AppointmentsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Upcoming appointments'), findsOneWidget);
    expect(find.text('1 scheduled'), findsOneWidget);
    expect(find.text('Past appointments'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation and removes the appointment', (tester) async {
    useTallPhone(tester);
    final repository = FakeAppointmentRepository([
      Appointment(id: 1, doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: AppointmentsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(find.text('No appointments yet'), findsOneWidget);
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
    useTallPhone(tester);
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

  testWidgets('edit mode fills the form with the appointment', (tester) async {
    useTallPhone(tester);
    final appointment = Appointment(
      id: 3,
      doctorName: 'Dr. Georgiou',
      specialty: 'Cardiology',
      dateTime: DateTime(2027, 1, 10, 9, 30),
      notes: 'Bring blood tests',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AddAppointmentScreen(
          repository: FakeAppointmentRepository([]),
          appointment: appointment,
        ),
      ),
    );

    expect(find.text('Edit Appointment'), findsOneWidget);
    expect(find.text('Cardiology'), findsOneWidget);
    expect(find.text('Bring blood tests'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);
  });

  testWidgets('calendar view shows the appointments of the chosen day', (tester) async {
    useTallPhone(tester);
    final repository = FakeAppointmentRepository([
      Appointment(id: 1, doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30)),
    ]);

    await tester.pumpWidget(
      MaterialApp(home: AppointmentsScreen(repository: repository, clock: clock)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('No appointments on this day.'), findsOneWidget);

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Georgiou'), findsOneWidget);
  });
}
