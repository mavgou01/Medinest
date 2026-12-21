import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/measurement_repository.dart';
import 'package:medinest/models/measurement.dart';
import 'package:medinest/screens/add_measurement_screen.dart';
import 'package:medinest/screens/health_screen.dart';

class FakeMeasurementRepository extends MeasurementRepository {
  FakeMeasurementRepository(this.items);

  final List<Measurement> items;

  @override
  Future<List<Measurement>> getAll() async => List.of(items);

  @override
  Future<int> insert(Measurement measurement) async {
    items.insert(0, measurement);
    return items.length;
  }

  @override
  Future<int> delete(int id) async {
    items.removeWhere((m) => m.id == id);
    return 1;
  }
}

void main() {
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows an empty state when there are no measurements', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HealthScreen(repository: FakeMeasurementRepository([]))),
    );
    await tester.pumpAndSettle();

    expect(find.text('No measurements yet'), findsOneWidget);
  });

  testWidgets('shows the latest value and the history of a type', (tester) async {
    useTallPhone(tester);
    final repository = FakeMeasurementRepository([
      Measurement(
        id: 2,
        type: MeasurementType.bloodPressure,
        value: 128,
        secondaryValue: 82,
        measuredAt: DateTime(2026, 12, 4, 8),
      ),
      Measurement(
        id: 1,
        type: MeasurementType.bloodPressure,
        value: 135,
        secondaryValue: 88,
        measuredAt: DateTime(2026, 12, 3, 8),
      ),
      Measurement(id: 3, type: MeasurementType.weight, value: 80, measuredAt: DateTime(2026, 12, 3, 9)),
    ]);

    await tester.pumpWidget(MaterialApp(home: HealthScreen(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.text('128/82 mmHg'), findsNWidgets(2));
    expect(find.text('135/88 mmHg'), findsOneWidget);
    expect(find.text('80 kg'), findsNothing);

    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();

    expect(find.text('80 kg'), findsNWidgets(2));
  });

  testWidgets('delete asks for confirmation', (tester) async {
    useTallPhone(tester);
    final repository = FakeMeasurementRepository([
      Measurement(id: 1, type: MeasurementType.bloodPressure, value: 120, secondaryValue: 80, measuredAt: DateTime(2026, 12, 4, 8)),
    ]);

    await tester.pumpWidget(MaterialApp(home: HealthScreen(repository: repository)));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.items, isEmpty);
    expect(find.text('No measurements yet'), findsOneWidget);
  });

  testWidgets('empty blood pressure form shows errors', (tester) async {
    useTallPhone(tester);
    await tester.pumpWidget(
      MaterialApp(home: AddMeasurementScreen(repository: FakeMeasurementRepository([]))),
    );

    await tester.tap(find.text('Save measurement'));
    await tester.pump();

    expect(find.text('Please enter a value'), findsOneWidget);
    expect(find.text('Please enter the lower value'), findsOneWidget);
  });

  testWidgets('a high blood pressure is highlighted', (tester) async {
    useTallPhone(tester);
    final repository = FakeMeasurementRepository([
      Measurement(id: 1, type: MeasurementType.bloodPressure, value: 160, secondaryValue: 100, measuredAt: DateTime(2026, 12, 4, 8)),
    ]);

    await tester.pumpWidget(MaterialApp(home: HealthScreen(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.text('Outside the usual range. Talk to your doctor if this repeats.'), findsOneWidget);
    expect(find.byTooltip('Out of range'), findsOneWidget);
  });
}
