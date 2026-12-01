import 'package:flutter/material.dart';

import '../data/appointment_repository.dart';
import '../models/appointment.dart';
import '../widgets/appointment_card.dart';
import '../widgets/empty_state.dart';
import 'add_appointment_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key, this.repository});

  final AppointmentRepository? repository;

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late final AppointmentRepository _repository =
      widget.repository ?? AppointmentRepository();

  List<Appointment> _appointments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final appointments = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _appointments = appointments;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _openAddAppointment() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddAppointmentScreen(repository: _repository),
      ),
    );
    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment saved')),
    );
    await _load();
  }

  Widget _buildBody() {
    if (_loading) {
      return const SizedBox.shrink();
    }
    if (_appointments.isEmpty) {
      return const EmptyState(
        icon: Icons.event_outlined,
        title: 'No appointments yet',
        message: 'Tap "Add appointment" to schedule your next doctor visit.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: _appointments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return AppointmentCard(appointment: _appointments[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddAppointment,
        icon: const Icon(Icons.add),
        label: const Text('Add appointment'),
      ),
    );
  }
}
