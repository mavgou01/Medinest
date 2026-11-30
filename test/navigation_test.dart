import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/app.dart';

void main() {
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(NavigationDestination, label));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the Home tab', (tester) async {
    await tester.pumpWidget(const MediNestApp());

    expect(find.text('Welcome to MediNest'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets('each tab opens its screen', (tester) async {
    await tester.pumpWidget(const MediNestApp());

    await tapTab(tester, 'Medications');
    expect(find.text('No medications yet'), findsOneWidget);

    await tapTab(tester, 'Appointments');
    expect(find.text('No appointments yet'), findsOneWidget);

    await tapTab(tester, 'Health');
    expect(find.text('No measurements yet'), findsOneWidget);

    await tapTab(tester, 'Home');
    expect(find.text('Welcome to MediNest'), findsOneWidget);
  });

  testWidgets('highlights the selected tab', (tester) async {
    await tester.pumpWidget(const MediNestApp());

    await tapTab(tester, 'Appointments');

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 2);
  });
}
