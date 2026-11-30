import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';
import 'add_medication_screen.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  Future<void> _openAddMedication(BuildContext context) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medication saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Medications')),
      body: const EmptyState(
        icon: Icons.medication_outlined,
        title: 'No medications yet',
        message: 'Tap "Add medication" to add your first one.',
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddMedication(context),
        icon: const Icon(Icons.add),
        label: const Text('Add medication'),
      ),
    );
  }
}
