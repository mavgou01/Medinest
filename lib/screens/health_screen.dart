import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class HealthScreen extends StatelessWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Health')),
      body: const EmptyState(
        icon: Icons.monitor_heart_outlined,
        title: 'No measurements yet',
        message: 'Your blood pressure, glucose, weight and heart rate will appear here.',
      ),
    );
  }
}
