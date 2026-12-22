import 'package:flutter/material.dart';

import '../data/appointment_repository.dart';
import '../data/dose_log_repository.dart';
import '../data/medication_repository.dart';
import '../data/profile_repository.dart';
import '../models/appointment.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import '../models/user_profile.dart';
import '../services/reminder_scheduler.dart';
import '../utils/date_format.dart';
import '../utils/dose_schedule.dart';
import '../widgets/dose_tile.dart';
import 'add_appointment_screen.dart';
import 'add_medication_screen.dart';
import 'profile_screen.dart';
import 'today_doses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.medicationRepository,
    this.appointmentRepository,
    this.doseLogRepository,
    this.profileRepository,
    this.clock,
  });

  final MedicationRepository? medicationRepository;
  final AppointmentRepository? appointmentRepository;
  final DoseLogRepository? doseLogRepository;
  final ProfileRepository? profileRepository;
  final DateTime Function()? clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MedicationRepository _medications =
      widget.medicationRepository ?? MedicationRepository();
  late final AppointmentRepository _appointments =
      widget.appointmentRepository ?? AppointmentRepository();
  late final DoseLogRepository _doseLogs =
      widget.doseLogRepository ?? DoseLogRepository();
  late final ProfileRepository _profiles =
      widget.profileRepository ?? ProfileRepository();

  List<ScheduledDose> _doses = [];
  List<Medication> _refills = [];
  Appointment? _nextAppointment;
  UserProfile? _profile;
  bool _loading = true;

  DateTime _now() => widget.clock?.call() ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = _now();
    var medications = <Medication>[];
    var logs = <DoseLog>[];
    var appointments = <Appointment>[];
    UserProfile? profile;
    try {
      medications = await _medications.getAll();
    } catch (_) {}
    try {
      logs = await _doseLogs.getForDay(now);
    } catch (_) {}
    try {
      appointments = await _appointments.getAll();
    } catch (_) {}
    try {
      profile = await _profiles.get();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _doses = dosesForDay(medications, logs, now);
      _refills = medications.where(needsRefill).toList();
      _nextAppointment = nextAppointment(appointments, now);
      _profile = profile;
      _loading = false;
    });
  }

  final Set<String> _saving = {};

  Future<void> _markDose(ScheduledDose dose, DoseStatus status) async {
    final key = '${dose.medication.id}-${dose.time.toIso8601String()}';
    if (dose.status != null || !_saving.add(key)) return;

    final pills = dose.medication.pillsLeft;
    final newPills = status == DoseStatus.taken && pills != null && pills > 0
        ? pills - 1
        : null;
    try {
      await _doseLogs.logDose(
        DoseLog(
          medicationId: dose.medication.id!,
          scheduledAt: dose.time,
          status: status,
          loggedAt: _now(),
        ),
        pillsLeft: newPills,
      );
      ReminderScheduler.refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the dose or update the pill count. Please try again.'),
          ),
        );
      }
    } finally {
      _saving.remove(key);
    }
    await _load();
  }

  Future<void> _openTodayDoses() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TodayDosesScreen(
          load: () async {
            await _load();
            return _doses;
          },
          mark: _markDose,
          now: _now,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _open(Widget screen, String message) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (saved != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    await _load();
  }

  String _longDate(DateTime date) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return '${days[date.weekday - 1]} ${formatDate(date)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = _now();
    final profile = _profile;
    final greeting = profile == null
        ? '${greetingFor(now)}!'
        : '${greetingFor(now)}, ${profile.firstName}!';
    return Scaffold(
      appBar: AppBar(
        title: const Text('MediNest'),
        actions: [
          IconButton(
            tooltip: 'My health profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => _open(const ProfileScreen(), 'Profile saved'),
          ),
        ],
      ),
      body: _loading
          ? const SizedBox.shrink()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(_longDate(now), style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(greeting, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.medication_outlined,
                          label: 'Add medication',
                          onTap: () => _open(const AddMedicationScreen(), 'Medication saved'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.event_outlined,
                          label: 'Add appointment',
                          onTap: () => _open(const AddAppointmentScreen(), 'Appointment saved'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_refills.isNotEmpty) ...[
                    _RefillCard(medications: _refills),
                    const SizedBox(height: 16),
                  ],
                  _DosesCard(
                    doses: _doses,
                    now: now,
                    onMark: _markDose,
                    onSeeAll: _openTodayDoses,
                  ),
                  const SizedBox(height: 16),
                  _NextAppointmentCard(appointment: _nextAppointment),
                  const SizedBox(height: 16),
                  _ProfileCard(
                    profile: profile,
                    today: now,
                    onEdit: () => _open(const ProfileScreen(), 'Profile saved'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 32),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _DosesCard extends StatelessWidget {
  const _DosesCard({
    required this.doses,
    required this.now,
    required this.onMark,
    required this.onSeeAll,
  });

  static const maxShown = 3;

  final List<ScheduledDose> doses;
  final DateTime now;
  final void Function(ScheduledDose dose, DoseStatus status) onMark;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taken = doses.where((d) => d.status == DoseStatus.taken).length;
    final pending = doses.where((d) => d.status == null).toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    final shown = pending.take(maxShown).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Doses today', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            if (doses.isEmpty)
              const Text('No doses scheduled today.')
            else ...[
              Text('$taken of ${doses.length} taken'),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: taken / doses.length,
                  minHeight: 10,
                  semanticsLabel: 'Doses taken today: $taken of ${doses.length}',
                ),
              ),
              const SizedBox(height: 8),
              if (pending.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('All doses done for today')),
                    ],
                  ),
                ),
              for (final dose in shown)
                DoseTile(
                  dose: dose,
                  overdue: dose.time.isBefore(now),
                  onTaken: () => onMark(dose, DoseStatus.taken),
                  onSkipped: () => onMark(dose, DoseStatus.skipped),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onSeeAll,
                  icon: const Icon(Icons.list_alt),
                  label: Text("See all today's doses (${doses.length})"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NextAppointmentCard extends StatelessWidget {
  const _NextAppointmentCard({required this.appointment});

  final Appointment? appointment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = appointment;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(Icons.event, color: theme.colorScheme.onSecondaryContainer),
        ),
        title: const Text('Next appointment'),
        subtitle: Text(
          next == null
              ? 'No upcoming appointments.'
              : '${next.doctorName} · ${formatDate(next.dateTime)} at ${formatTime(next.dateTime)}',
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.today, required this.onEdit});

  final UserProfile? profile;
  final DateTime today;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = profile;
    if (current == null) {
      return Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: const Icon(Icons.person_outline),
          title: const Text('Complete your health profile'),
          subtitle: const Text('Add your blood type, height and weight.'),
          trailing: TextButton(onPressed: onEdit, child: const Text('Add')),
        ),
      );
    }
    final bmi = current.bmi;
    final age = current.ageOn(today);
    String number(double? value, String unit) =>
        value == null ? '–' : '${value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1)} $unit';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(current.fullName, style: theme.textTheme.titleLarge),
                ),
                TextButton(onPressed: onEdit, child: const Text('Edit')),
              ],
            ),
            if (age != null) Text('$age years old'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InfoTile(label: 'Blood type', value: current.bloodType ?? '–'),
                _InfoTile(label: 'Height', value: number(current.heightCm, 'cm')),
                _InfoTile(label: 'Weight', value: number(current.weightKg, 'kg')),
                _InfoTile(label: 'BMI', value: bmi == null ? '–' : bmi.toStringAsFixed(1)),
              ],
            ),
            if (current.allergies != null) ...[
              const SizedBox(height: 12),
              Text('Allergies: ${current.allergies}'),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _RefillCard extends StatelessWidget {
  const _RefillCard({required this.medications});

  final List<Medication> medications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(Icons.warning_amber, color: theme.colorScheme.onErrorContainer),
        title: const Text('Refill soon'),
        subtitle: Text(
          medications.map((m) => '${m.name} (${m.pillsLeft} left)').join(', '),
        ),
      ),
    );
  }
}
