import 'package:flutter/material.dart';

import '../services/reminder_scheduler.dart';
import 'appointments_screen.dart';
import 'health_screen.dart';
import 'home_screen.dart';
import 'medications_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final List<int> _versions = [0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    ReminderScheduler.refresh();
  }

  void _select(int index) {
    ReminderScheduler.refresh();
    setState(() {
      _currentIndex = index;
      _versions[index]++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(key: ValueKey('home-${_versions[0]}')),
      MedicationsScreen(key: ValueKey('medications-${_versions[1]}')),
      AppointmentsScreen(key: ValueKey('appointments-${_versions[2]}')),
      HealthScreen(key: ValueKey('health-${_versions[3]}')),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: 'Medications',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart),
            label: 'Health',
          ),
        ],
      ),
    );
  }
}
