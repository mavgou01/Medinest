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
  testWidgets('MediNest launches and shows the home dashboard', (tester) async {
    await tester.pumpWidget(MediNestApp(settings: FakeSettingsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('MediNest'), findsOneWidget);
    expect(find.text('Doses today'), findsOneWidget);
  });
}
