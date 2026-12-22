import 'package:flutter/material.dart';

import '../data/settings_repository.dart';
import '../services/reminder_scheduler.dart';

class ReminderSwitch extends StatefulWidget {
  const ReminderSwitch({
    super.key,
    required this.settingKey,
    required this.title,
    required this.subtitle,
    this.settings,
  });

  final String settingKey;
  final String title;
  final String subtitle;
  final SettingsRepository? settings;

  @override
  State<ReminderSwitch> createState() => _ReminderSwitchState();
}

class _ReminderSwitchState extends State<ReminderSwitch> {
  late final SettingsRepository _settings =
      widget.settings ?? SettingsRepository();
  bool _value = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await _settings.getBool(widget.settingKey);
      if (!mounted) return;
      setState(() => _value = value);
    } catch (_) {}
  }

  Future<void> _change(bool value) async {
    setState(() => _value = value);
    try {
      await _settings.setBool(widget.settingKey, value);
    } catch (_) {}
    await ReminderScheduler.toggled(value);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(widget.title),
      subtitle: Text(widget.subtitle),
      value: _value,
      onChanged: _change,
    );
  }
}
