import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: const EmptyState(
        icon: Icons.event_outlined,
        title: 'No appointments yet',
        message: 'Your upcoming doctor visits will appear here.',
      ),
    );
  }
}
