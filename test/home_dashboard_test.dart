import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/appointment_repository.dart';
import 'package:medinest/data/dose_log_repository.dart';
import 'package:medinest/data/medication_repository.dart';
import 'package:medinest/data/profile_repository.dart';
import 'package:medinest/models/appointment.dart';
import 'package:medinest/models/dose_log.dart';
import 'package:medinest/models/medication.dart';
import 'package:medinest/models/user_profile.dart';
import 'package:medinest/screens/home_screen.dart';
import 'package:medinest/widgets/dose_tile.dart';

class FakeMedicationRepository extends MedicationRepository {
  FakeMedicationRepository(this.items);
  final List<Medication> items;

  @override
  Future<List<Medication>> getAll() async => items;
}

class FakeAppointmentRepository extends AppointmentRepository {
  FakeAppointmentRepository(this.items);
  final List<Appointment> items;

  @override
  Future<List<Appointment>> getAll() async => items;
}

class FakeDoseLogRepository extends DoseLogRepository {
  final List<DoseLog> logs = [];
  final List<int?> pillUpdates = [];
  Completer<void>? hold;
  int calls = 0;

  @override
  Future<bool> logDose(DoseLog log, {int? pillsLeft}) async {
    calls++;
    await hold?.future;
    logs.add(log);
    pillUpdates.add(pillsLeft);
    return true;
  }

  @override
  Future<int> insert(DoseLog log) async {
    logs.add(log);
    return logs.length;
  }

  @override
  Future<List<DoseLog>> getForDay(DateTime day) async => List.of(logs);
}

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository(this.profile);
  final UserProfile? profile;

  @override
  Future<UserProfile?> get() async => profile;
}

void main() {
  DateTime clock() => DateTime(2026, 12, 3, 9, 0);

  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget dashboard({
    List<Medication> medications = const [],
    List<Appointment> appointments = const [],
    UserProfile? profile,
    FakeDoseLogRepository? logs,
  }) {
    return MaterialApp(
      home: HomeScreen(
        medicationRepository: FakeMedicationRepository(medications),
        appointmentRepository: FakeAppointmentRepository(appointments),
        doseLogRepository: logs ?? FakeDoseLogRepository(),
        profileRepository: FakeProfileRepository(profile),
        clock: clock,
      ),
    );
  }

  final metformin = Medication(
    id: 1,
    name: 'Metformin',
    dosage: '500 mg',
    frequency: MedicationFrequency.daily,
    times: ['08:00', '20:00'],
    startDate: DateTime(2026, 12, 1),
  );

  testWidgets('shows empty states when nothing is saved', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(dashboard());
    await tester.pumpAndSettle();

    expect(find.text('Good morning!'), findsOneWidget);
    expect(find.text('No doses scheduled today.'), findsOneWidget);
    expect(find.text('No upcoming appointments.'), findsOneWidget);
    expect(find.text('Complete your health profile'), findsOneWidget);
  });

  testWidgets('shows the profile, today’s doses and the next appointment', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(dashboard(
      medications: [metformin],
      appointments: [Appointment(doctorName: 'Dr. Georgiou', dateTime: DateTime(2026, 12, 10, 9, 30))],
      profile: const UserProfile(firstName: 'Maria', lastName: 'Georgiou', bloodType: 'A+', heightCm: 170, weightKg: 65),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Maria!'), findsOneWidget);
    expect(find.text('0 of 2 taken'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('Dr. Georgiou · 10/12/2026 at 09:30'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
    expect(find.text('22.5'), findsOneWidget);
  });

  testWidgets('tapping Taken logs the dose and updates the progress', (tester) async {
    useTallPhone(tester);
    final logs = FakeDoseLogRepository();
    await tester.pumpWidget(dashboard(medications: [metformin], logs: logs));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Taken').first);
    await tester.pumpAndSettle();

    expect(logs.logs, hasLength(1));
    expect(logs.logs.single.status, DoseStatus.taken);
    expect(logs.logs.single.scheduledAt, DateTime(2026, 12, 3, 8, 0));
    expect(find.text('1 of 2 taken'), findsOneWidget);
  });

  testWidgets('warns when a medication needs a refill', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(dashboard(medications: [metformin.withPillsLeft(3)]));
    await tester.pumpAndSettle();

    expect(find.text('Refill soon'), findsOneWidget);
    expect(find.text('Metformin (3 left)'), findsOneWidget);
  });

  testWidgets('two quick taps on Taken save the dose only once', (tester) async {
    useTallPhone(tester);
    final logs = FakeDoseLogRepository()..hold = Completer<void>();
    await tester.pumpWidget(dashboard(medications: [metformin.withPillsLeft(10)], logs: logs));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Taken').first);
    await tester.tap(find.text('Taken').first);
    logs.hold!.complete();
    await tester.pumpAndSettle();

    expect(logs.calls, 1);
    expect(logs.pillUpdates, [9]);
  });

  testWidgets('shows an error when the dose cannot be saved', (tester) async {
    useTallPhone(tester);
    final logs = FakeDoseLogRepository()..hold = Completer<void>();
    await tester.pumpWidget(dashboard(medications: [metformin], logs: logs));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Taken').first);
    logs.hold!.completeError(Exception('disk full'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save the dose or update the pill count. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('shows at most 3 doses and a link to all of them', (tester) async {
    useTallPhone(tester);
    final medications = [
      for (var i = 1; i <= 5; i++)
        Medication(
          id: i,
          name: 'Medicine $i',
          dosage: '10 mg',
          frequency: MedicationFrequency.daily,
          times: ['08:00', '20:00'],
          startDate: DateTime(2026, 12, 1),
        ),
    ];
    await tester.pumpWidget(dashboard(medications: medications));
    await tester.pumpAndSettle();

    expect(find.byType(DoseTile), findsNWidgets(3));
    expect(find.text('Overdue'), findsNWidgets(3));
    expect(find.text("See all today's doses (10)"), findsOneWidget);

    await tester.tap(find.text("See all today's doses (10)"));
    await tester.pumpAndSettle();

    expect(find.text("Today's doses"), findsOneWidget);
    expect(find.text('Morning'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
  });

  testWidgets('says when all doses of the day are done', (tester) async {
    useTallPhone(tester);
    final logs = FakeDoseLogRepository();
    for (final hour in [8, 20]) {
      logs.logs.add(DoseLog(
        medicationId: 1,
        scheduledAt: DateTime(2026, 12, 3, hour),
        status: DoseStatus.taken,
        loggedAt: DateTime(2026, 12, 3, 9),
      ));
    }
    await tester.pumpWidget(dashboard(medications: [metformin], logs: logs));
    await tester.pumpAndSettle();

    expect(find.text('All doses done for today'), findsOneWidget);
    expect(find.byType(DoseTile), findsNothing);
  });
}
