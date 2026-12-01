import 'package:flutter/material.dart';

import '../data/medication_repository.dart';
import '../models/medication.dart';
import '../utils/medication_validator.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key, this.repository});

  final MedicationRepository? repository;

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final List<String> _times = [];
  String? _timesError;
  bool _saving = false;

  late final MedicationRepository _repository =
      widget.repository ?? MedicationRepository();

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked == null) return;

    final hour = picked.hour.toString().padLeft(2, '0');
    final minute = picked.minute.toString().padLeft(2, '0');
    final value = '$hour:$minute';
    if (_times.contains(value)) return;

    setState(() {
      _times.add(value);
      _times.sort();
      _timesError = null;
    });
  }

  void _removeTime(String value) {
    setState(() => _times.remove(value));
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    final timesError = MedicationValidator.times(_times);
    setState(() => _timesError = timesError);
    if (!formIsValid || timesError != null) return;

    setState(() => _saving = true);
    final now = DateTime.now();
    final medication = Medication(
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      frequency: MedicationFrequency.daily,
      times: List.of(_times),
      startDate: DateTime(now.year, now.month, now.day),
    );

    try {
      await _repository.insert(medication);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the medication. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Medication')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medication name',
                hintText: 'e.g. Metformin',
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: MedicationValidator.name,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage',
                hintText: 'e.g. 500 mg',
              ),
              validator: MedicationValidator.dosage,
            ),
            const SizedBox(height: 24),
            Text('Intake times', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final time in _times)
                  InputChip(
                    label: Text(time),
                    onDeleted: () => _removeTime(time),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addTime,
              icon: const Icon(Icons.add_alarm),
              label: const Text('Add time'),
            ),
            if (_timesError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _timesError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
