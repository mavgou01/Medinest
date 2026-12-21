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

  static String? days(Set<int> days) {
    if (days.isEmpty) {
      return 'Choose at least one day';
    }
    return null;
  }

  static String? pillsLeft(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final pills = int.tryParse(value.trim());
    if (pills == null || pills < 0) {
      return 'Enter a whole number';
    }
    return null;
  }
}
