import 'package:flutter_test/flutter_test.dart';

import 'package:medinest/utils/medication_validator.dart';

void main() {
  group('name', () {
    test('empty name is rejected', () {
      expect(MedicationValidator.name(''), isNotNull);
      expect(MedicationValidator.name('   '), isNotNull);
      expect(MedicationValidator.name(null), isNotNull);
    });

    test('valid name is accepted', () {
      expect(MedicationValidator.name('Metformin'), isNull);
    });
  });

  group('dosage', () {
    test('empty dosage is rejected', () {
      expect(MedicationValidator.dosage(''), isNotNull);
    });

    test('valid dosage is accepted', () {
      expect(MedicationValidator.dosage('500 mg'), isNull);
    });
  });

  group('times', () {
    test('no intake time is rejected', () {
      expect(MedicationValidator.times([]), isNotNull);
    });

    test('at least one intake time is accepted', () {
      expect(MedicationValidator.times(['08:00']), isNull);
    });
  });
}
