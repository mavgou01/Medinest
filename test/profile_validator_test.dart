import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/models/user_profile.dart';
import 'package:medinest/utils/profile_validator.dart';

void main() {
  test('first and last name are required', () {
    expect(ProfileValidator.firstName(''), isNotNull);
    expect(ProfileValidator.lastName('  '), isNotNull);
    expect(ProfileValidator.firstName('Maria'), isNull);
    expect(ProfileValidator.lastName('Georgiou'), isNull);
  });

  test('height is optional but must be realistic', () {
    expect(ProfileValidator.height(''), isNull);
    expect(ProfileValidator.height('175'), isNull);
    expect(ProfileValidator.height('abc'), isNotNull);
    expect(ProfileValidator.height('20'), isNotNull);
    expect(ProfileValidator.height('300'), isNotNull);
  });

  test('weight is optional, accepts a decimal comma and must be realistic', () {
    expect(ProfileValidator.weight(''), isNull);
    expect(ProfileValidator.weight('72,5'), isNull);
    expect(ProfileValidator.parseNumber('72,5'), 72.5);
    expect(ProfileValidator.weight('0'), isNotNull);
    expect(ProfileValidator.weight('500'), isNotNull);
  });

  test('BMI and age are calculated from the profile', () {
    final profile = UserProfile(
      firstName: 'Maria',
      lastName: 'Georgiou',
      dateOfBirth: DateTime(2000, 6, 15),
      heightCm: 170,
      weightKg: 65,
    );

    expect(profile.bmi, closeTo(22.5, 0.1));
    expect(profile.ageOn(DateTime(2026, 6, 14)), 25);
    expect(profile.ageOn(DateTime(2026, 6, 15)), 26);
  });

  test('BMI is empty when height or weight is missing', () {
    const profile = UserProfile(firstName: 'Maria', lastName: 'Georgiou', heightCm: 170);

    expect(profile.bmi, isNull);
  });
}
