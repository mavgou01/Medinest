import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/app.dart';

void main() {
  testWidgets('MediNest launches and shows the home screen', (tester) async {
    await tester.pumpWidget(const MediNestApp());

    expect(find.text('MediNest'), findsOneWidget);
    expect(find.text('Welcome to MediNest'), findsOneWidget);
  });
}
