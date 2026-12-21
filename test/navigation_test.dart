import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/app.dart';
import 'package:medinest/data/settings_repository.dart';

class FakeSettingsRepository extends SettingsRepository {
  FakeSettingsRepository({this.consented = true});

  bool consented;

  @override
  Future<bool> hasConsent() async => consented;

  @override
  Future<void> giveConsent(DateTime when) async => consented = true;
}

void main() {
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(NavigationDestination, label));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the Home tab', (tester) async {
    await tester.pumpWidget(MediNestApp(settings: FakeSettingsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Doses today'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('each tab opens its screen', (tester) async {
    await tester.pumpWidget(MediNestApp(settings: FakeSettingsRepository()));
    await tester.pumpAndSettle();

    await tapTab(tester, 'Medications');
    expect(find.text('My Medications'), findsOneWidget);

    await tapTab(tester, 'Appointments');
    expect(find.text('No appointments yet'), findsOneWidget);

    await tapTab(tester, 'Health');
    expect(find.text('No measurements yet'), findsOneWidget);

    await tapTab(tester, 'Home');
    expect(find.text('Doses today'), findsOneWidget);
  });

  testWidgets('highlights the selected tab', (tester) async {
    await tester.pumpWidget(MediNestApp(settings: FakeSettingsRepository()));
    await tester.pumpAndSettle();

    await tapTab(tester, 'Appointments');

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });
}
