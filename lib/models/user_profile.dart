const List<String> bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

const List<String> sexOptions = ['Female', 'Male', 'Other', 'Prefer not to say'];

class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    this.dateOfBirth,
    this.sex,
    this.bloodType,
    this.heightCm,
    this.weightKg,
    this.allergies,
    this.conditions,
    this.emergencyContact,
  });

  final String firstName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String? sex;
  final String? bloodType;
  final double? heightCm;
  final double? weightKg;
  final String? allergies;
  final String? conditions;
  final String? emergencyContact;

  String get fullName => '$firstName $lastName';

  double? get bmi {
    final height = heightCm;
    final weight = weightKg;
    if (height == null || weight == null || height <= 0) return null;
    final meters = height / 100;
    return weight / (meters * meters);
  }

  int? ageOn(DateTime today) {
    final birth = dateOfBirth;
    if (birth == null) return null;
    var age = today.year - birth.year;
    final hadBirthday = today.month > birth.month ||
        (today.month == birth.month && today.day >= birth.day);
    if (!hadBirthday) age--;
    return age;
  }

  Map<String, Object?> toMap() {
    return {
      'id': 1,
      'first_name': firstName,
      'last_name': lastName,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'sex': sex,
      'blood_type': bloodType,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'allergies': allergies,
      'conditions': conditions,
      'emergency_contact': emergencyContact,
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    final dateOfBirth = map['date_of_birth'] as String?;
    return UserProfile(
      firstName: map['first_name'] as String,
      lastName: map['last_name'] as String,
      dateOfBirth: dateOfBirth == null ? null : DateTime.parse(dateOfBirth),
      sex: map['sex'] as String?,
      bloodType: map['blood_type'] as String?,
      heightCm: (map['height_cm'] as num?)?.toDouble(),
      weightKg: (map['weight_kg'] as num?)?.toDouble(),
      allergies: map['allergies'] as String?,
      conditions: map['conditions'] as String?,
      emergencyContact: map['emergency_contact'] as String?,
    );
  }
}
