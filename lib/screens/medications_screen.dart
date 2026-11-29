import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Medications')),
      body: const EmptyState(
        icon: Icons.medication_outlined,
        title: 'No medications yet',
        message: 'Your medications and dose times will appear here.',
      ),
    );
  }
}
