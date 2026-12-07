import 'package:flutter/material.dart';

import '../data/dose_log_repository.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import '../utils/date_format.dart';
import '../utils/dose_schedule.dart';

class DoseHistory extends StatefulWidget {
  const DoseHistory({
    super.key,
    required this.medications,
    required this.repository,
    required this.now,
  });

  final List<Medication> medications;
  final DoseLogRepository repository;
  final DateTime now;

  @override
  State<DoseHistory> createState() => _DoseHistoryState();
}

class _DoseHistoryState extends State<DoseHistory> {
  static const _days = 7;
  List<DoseLog>? _logs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final now = widget.now;
    final start = DateTime(now.year, now.month, now.day - (_days - 1));
    final end = DateTime(now.year, now.month, now.day + 1);
    var logs = <DoseLog>[];
    try {
      logs = await widget.repository.getBetween(start, end);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _logs = logs);
  }

  @override
  Widget build(BuildContext context) {
    final logs = _logs;
    if (logs == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final now = widget.now;
    final adherence = adherenceFor(widget.medications, logs, now, days: _days);
    final past = <ScheduledDose>[];
    for (var offset = 0; offset < _days; offset++) {
      final day = DateTime(now.year, now.month, now.day - offset);
      final doses = dosesForDay(widget.medications, logs, day)
          .where((d) => !d.time.isAfter(now))
          .toList()
          .reversed;
      past.addAll(doses);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Last 7 days', style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  adherence.total == 0 ? '–' : '${adherence.percent}% taken',
                  style: theme.textTheme.headlineMedium,
                ),
                Text('${adherence.taken} of ${adherence.total} doses taken'),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: adherence.total == 0 ? 0 : adherence.taken / adherence.total,
                    minHeight: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (past.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No doses in the last 7 days.', textAlign: TextAlign.center),
          ),
        for (final dose in past)
          Card(
            child: ListTile(
              leading: _StatusIcon(status: dose.status),
              title: Text(dose.medication.name),
              subtitle: Text('${formatLongDate(dose.time)}, ${formatTime(dose.time)}'),
              trailing: Text(_statusLabel(dose.status)),
            ),
          ),
      ],
    );
  }

  String _statusLabel(DoseStatus? status) {
    switch (status) {
      case DoseStatus.taken:
        return 'Taken';
      case DoseStatus.skipped:
        return 'Skipped';
      case null:
        return 'Missed';
    }
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});

  final DoseStatus? status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    switch (status) {
      case DoseStatus.taken:
        return Icon(Icons.check_circle, color: colors.primary);
      case DoseStatus.skipped:
        return Icon(Icons.remove_circle_outline, color: colors.outline);
      case null:
        return Icon(Icons.error_outline, color: colors.error);
    }
  }
}
