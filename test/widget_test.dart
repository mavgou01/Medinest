import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/app.dart';

void main() {
  testWidgets('MediNest launches and shows the home dashboard', (tester) async {
    await tester.pumpWidget(const MediNestApp());
    await tester.pumpAndSettle();

    expect(find.text('MediNest'), findsOneWidget);
    expect(find.text('Doses today'), findsOneWidget);
  });
}
