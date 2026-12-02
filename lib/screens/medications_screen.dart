import 'package:flutter/material.dart';

import '../data/medication_repository.dart';
import '../models/medication.dart';
import '../widgets/coming_soon.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/medication_card.dart';
import 'add_medication_screen.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key, this.repository, this.clock});

  final MedicationRepository? repository;
  final DateTime Function()? clock;

  @override
  State<MedicationsScreen> createState() =>
      _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  late final MedicationRepository _repository =
      widget.repository ?? MedicationRepository();

  late Future<List<Medication>> _medicationsFuture;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  void _loadMedications() {
    _medicationsFuture = _repository.getAll();
  }

  Future<void> _openForm({Medication? medication}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddMedicationScreen(
          repository: _repository,
          medication: medication,
        ),
      ),
    );

    if (!mounted) return;

    if (saved == true) {
      setState(() {
        _loadMedications();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medication == null
                ? 'Medication saved successfully'
                : 'Changes saved',
          ),
        ),
      );
    }
  }

  Future<void> _delete(Medication medication) async {
    final confirmed = await confirmDelete(context, medication.name);
    if (!confirmed || medication.id == null) return;

    await _repository.delete(medication.id!);
    if (!mounted) return;
    setState(() {
      _loadMedications();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medication deleted')),
    );
  }

  Widget _buildList(List<Medication> medications) {
    final now = (widget.clock ?? DateTime.now)();
    final query = _search.trim().toLowerCase();
    final shown = medications
        .where((m) => m.name.toLowerCase().contains(query))
        .toList();
    final active = medications.where((m) => m.isActive).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Medication list')),
            ButtonSegment(value: 1, label: Text('Dose history')),
          ],
          selected: const {0},
          onSelectionChanged: (_) => showComingSoon(context, 'Dose history'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search medications',
                ),
                onChanged: (value) => setState(() => _search = value),
              ),
            ),
            const SizedBox(width: 12),
            Text('$active active'),
          ],
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No medications match your search.',
              textAlign: TextAlign.center,
            ),
          ),
        for (final medication in shown)
          MedicationCard(
            medication: medication,
            now: now,
            onEdit: () => _openForm(medication: medication),
            onDelete: () => _delete(medication),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Medications'),
      ),
      body: FutureBuilder<List<Medication>>(
        future: _medicationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load medications.'),
            );
          }

          final medications = snapshot.data ?? [];

          if (medications.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_outlined, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'No medications yet',
                    style: TextStyle(fontSize: 20),
                  ),
                  SizedBox(height: 8),
                  Text('Tap Add medication to add your first one.'),
                ],
              ),
            );
          }

          return _buildList(medications);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add medication'),
      ),
    );
  }
}
