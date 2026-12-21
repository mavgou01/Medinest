import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/data/profile_repository.dart';
import 'package:medinest/models/user_profile.dart';
import 'package:medinest/screens/home_screen.dart';
import 'package:medinest/screens/profile_screen.dart';

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository(this.profile);

  UserProfile? profile;
  int saves = 0;

  @override
  Future<UserProfile?> get() async => profile;

  @override
  Future<void> save(UserProfile profile) async {
    this.profile = profile;
    saves++;
  }
}

void main() {
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('profile button on Home opens the profile form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    await tester.tap(find.byTooltip('My health profile'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('missing name shows errors and nothing is saved', (tester) async {
    useTallPhone(tester);
    final repository = FakeProfileRepository(null);
    await tester.pumpWidget(MaterialApp(home: ProfileScreen(repository: repository)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Profile'));
    await tester.pump();

    expect(find.text('Please enter your first name'), findsOneWidget);
    expect(find.text('Please enter your last name'), findsOneWidget);
    expect(repository.saves, 0);
  });

  testWidgets('an existing profile is shown in the form', (tester) async {
    useTallPhone(tester);
    final repository = FakeProfileRepository(
      const UserProfile(firstName: 'Maria', lastName: 'Georgiou', bloodType: 'A+', heightCm: 170, weightKg: 65),
    );
    await tester.pumpWidget(MaterialApp(home: ProfileScreen(repository: repository)));
    await tester.pumpAndSettle();

    expect(find.text('Maria'), findsOneWidget);
    expect(find.text('Georgiou'), findsOneWidget);
    expect(find.text('170'), findsOneWidget);
  });

  testWidgets('delete all data asks for confirmation first', (tester) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    var deleted = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          repository: FakeProfileRepository(null),
          deleteAllData: () async => deleted++,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete all my data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(deleted, 0);

    await tester.tap(find.text('Delete all my data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
    expect(deleted, 1);
  });
}
