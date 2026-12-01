import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/utils/appointment_validator.dart';

void main() {
  final now = DateTime(2026, 12, 1, 12, 0);

  group('doctor', () {
    test('empty doctor name is rejected', () {
      expect(AppointmentValidator.doctor(''), isNotNull);
      expect(AppointmentValidator.doctor('   '), isNotNull);
    });

    test('valid doctor name is accepted', () {
      expect(AppointmentValidator.doctor('Dr. Georgiou'), isNull);
    });
  });

  group('schedule', () {
    test('missing date is rejected', () {
      expect(
        AppointmentValidator.schedule(null, const TimeOfDay(hour: 9, minute: 0), now: now),
        isNotNull,
      );
    });

    test('missing time is rejected', () {
      expect(
        AppointmentValidator.schedule(DateTime(2026, 12, 10), null, now: now),
        isNotNull,
      );
    });

    test('date and time in the past is rejected', () {
      expect(
        AppointmentValidator.schedule(
          DateTime(2026, 12, 1),
          const TimeOfDay(hour: 9, minute: 0),
          now: now,
        ),
        'The appointment cannot be in the past',
      );
    });

    test('future date and time is accepted', () {
      expect(
        AppointmentValidator.schedule(
          DateTime(2026, 12, 10),
          const TimeOfDay(hour: 9, minute: 30),
          now: now,
        ),
        isNull,
      );
    });
  });
}
