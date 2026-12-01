import 'package:flutter/material.dart';

class AppointmentValidator {
  AppointmentValidator._();

  static String? doctor(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter the doctor's name";
    }
    return null;
  }

  static String? schedule(DateTime? date, TimeOfDay? time, {DateTime? now}) {
    if (date == null || time == null) {
      return 'Please choose a date and time';
    }
    final when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (when.isBefore(now ?? DateTime.now())) {
      return 'The appointment cannot be in the past';
    }
    return null;
  }
}
