import 'package:flutter/material.dart';

import 'data/settings_repository.dart';
import 'screens/consent_screen.dart';
import 'services/notification_service.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

class MediNestApp extends StatelessWidget {
  const MediNestApp({super.key, this.settings});

  final SettingsRepository? settings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediNest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.6,
        child: child!,
      ),
      home: StartScreen(settings: settings),
    );
  }
}

class StartScreen extends StatefulWidget {
  const StartScreen({super.key, this.settings});

  final SettingsRepository? settings;

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late final SettingsRepository _settings =
      widget.settings ?? SettingsRepository();
  bool? _consented;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var consented = false;
    try {
      consented = await _settings.hasConsent();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _consented = consented);
  }

  Future<void> _accept() async {
    try {
      await _settings.giveConsent(DateTime.now());
    } catch (_) {}
    try {
      await NotificationService.instance.requestPermission();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _consented = true);
  }

  @override
  Widget build(BuildContext context) {
    final consented = _consented;
    if (consented == null) return const Scaffold();
    if (!consented) return ConsentScreen(onAccepted: _accept);
    return const MainShell();
  }
}
