class MedicationValidator {
  MedicationValidator._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the medication name';
    }
    return null;
  }

  static String? dosage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the dosage (e.g. 500 mg)';
    }
    return null;
  }

  static String? times(List<String> times) {
    if (times.isEmpty) {
      return 'Add at least one intake time';
    }
    return null;
  }
}
