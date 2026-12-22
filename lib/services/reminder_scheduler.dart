import '../data/appointment_repository.dart';
import '../data/medication_repository.dart';
import '../data/settings_repository.dart';
import '../utils/reminder_plan.dart';
import 'notification_service.dart';

class ReminderScheduler {
  ReminderScheduler._();

  static Future<void> refresh() async {
    final service = NotificationService.instance;
    if (!service.isReady) return;
    try {
      final settings = SettingsRepository();
      final reminders = planReminders(
        medications: await MedicationRepository().getAll(),
        appointments: await AppointmentRepository().getAll(),
        now: DateTime.now(),
        doseReminders: await settings.getBool(SettingsRepository.doseReminders),
        appointmentReminders:
            await settings.getBool(SettingsRepository.appointmentReminders),
      );
      await service.schedule(reminders);
    } catch (_) {}
  }

  static Future<void> toggled(bool enabled) async {
    if (enabled) {
      try {
        await NotificationService.instance.requestPermission();
      } catch (_) {}
    }
    await refresh();
  }
}
