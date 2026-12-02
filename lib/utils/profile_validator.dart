class ProfileValidator {
  ProfileValidator._();

  static double? parseNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  static String? firstName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your first name';
    }
    return null;
  }

  static String? lastName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your last name';
    }
    return null;
  }

  static String? height(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final height = parseNumber(value);
    if (height == null) return 'Enter your height in cm';
    if (height < 50 || height > 250) return 'Height must be between 50 and 250 cm';
    return null;
  }

  static String? weight(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final weight = parseNumber(value);
    if (weight == null) return 'Enter your weight in kg';
    if (weight < 2 || weight > 400) return 'Weight must be between 2 and 400 kg';
    return null;
  }
}
