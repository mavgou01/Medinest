import 'package:flutter/material.dart';

import '../data/appointment_repository.dart';
import '../models/appointment.dart';
import '../widgets/appointment_card.dart';
import '../widgets/coming_soon.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/empty_state.dart';
import 'add_appointment_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key, this.repository, this.clock});

  final AppointmentRepository? repository;
  final DateTime Function()? clock;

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

  Future<void> _openForm({Appointment? appointment}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddAppointmentScreen(
          repository: _repository,
          appointment: appointment,
        ),
      ),
    );
    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          appointment == null ? 'Appointment saved' : 'Changes saved',
        ),
      ),
    );
    await _load();
  }

  Future<void> _delete(Appointment appointment) async {
    final confirmed = await confirmDelete(context, appointment.doctorName);
    if (!confirmed || appointment.id == null) return;

    await _repository.delete(appointment.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment deleted')),
    );
    await _load();
  }

  Widget _sectionTitle(String title, String trailing) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const Spacer(),
          Text(trailing, style: theme.textTheme.bodySmall),
        ],
      ),
    );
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

    final now = (widget.clock ?? DateTime.now)();
    final upcoming =
        _appointments.where((a) => a.dateTime.isAfter(now)).toList();
    final past = _appointments
        .where((a) => !a.dateTime.isAfter(now))
        .toList()
        .reversed
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              icon: Icon(Icons.list),
              label: Text('List view'),
            ),
            ButtonSegment(
              value: 1,
              icon: Icon(Icons.calendar_month),
              label: Text('Calendar'),
            ),
          ],
          selected: const {0},
          onSelectionChanged: (_) => showComingSoon(context, 'Calendar view'),
        ),
        _sectionTitle('Upcoming appointments', '${upcoming.length} scheduled'),
        if (upcoming.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('No upcoming appointments.'),
          ),
        for (final appointment in upcoming)
          AppointmentCard(
            appointment: appointment,
            onEdit: () => _openForm(appointment: appointment),
            onDelete: () => _delete(appointment),
          ),
        if (past.isNotEmpty) ...[
          _sectionTitle('Past appointments', '${past.length}'),
          for (final appointment in past)
            AppointmentCard(
              appointment: appointment,
              onDelete: () => _delete(appointment),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Appointments')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add appointment'),
      ),
    );
  }
}
