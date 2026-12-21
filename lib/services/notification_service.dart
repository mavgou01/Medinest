import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../utils/reminder_plan.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  FlutterLocalNotificationsPlugin? _plugin;

  bool get isReady => _plugin != null;

  Future<void> init() async {
    if (!Platform.isAndroid) return;
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _plugin = plugin;
  }

  Future<void> requestPermission() async {
    final android = _plugin?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  Future<void> schedule(List<PlannedReminder> reminders) async {
    final plugin = _plugin;
    if (plugin == null) return;
    await plugin.cancelAll();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medinest_reminders',
        'Reminders',
        channelDescription: 'Medication, refill and appointment reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    for (final reminder in reminders) {
      await plugin.zonedSchedule(
        reminder.id,
        reminder.title,
        reminder.body,
        tz.TZDateTime.from(reminder.when, tz.UTC),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
