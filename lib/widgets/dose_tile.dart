import 'package:flutter/material.dart';

import '../models/dose_log.dart';
import '../utils/date_format.dart';
import '../utils/dose_schedule.dart';

class DoseTile extends StatelessWidget {
  const DoseTile({
    super.key,
    required this.dose,
    required this.onTaken,
    required this.onSkipped,
    this.overdue = false,
  });

  static const overdueColor = Color(0xFFB45309);

  final ScheduledDose dose;
  final bool overdue;
  final VoidCallback onTaken;
  final VoidCallback onSkipped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = dose.status;
    final name = dose.medication.name;
    final time = formatTime(dose.time);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              time,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                Text(dose.medication.dosage),
                if (overdue && status == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule, size: 16, color: overdueColor),
                        const SizedBox(width: 4),
                        Text(
                          'Overdue',
                          style: theme.textTheme.labelLarge?.copyWith(color: overdueColor),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                if (status == null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Semantics(
                        button: true,
                        label: 'Mark $name at $time as taken',
                        excludeSemantics: true,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
                          onPressed: onTaken,
                          icon: const Icon(Icons.check),
                          label: const Text('Taken'),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'Mark $name at $time as skipped',
                        excludeSemantics: true,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(120, 48)),
                          onPressed: onSkipped,
                          child: const Text('Skipped'),
                        ),
                      ),
                    ],
                  )
                else
                  Chip(
                    avatar: Icon(
                      status == DoseStatus.taken ? Icons.check_circle : Icons.remove_circle_outline,
                      size: 18,
                    ),
                    label: Text(status == DoseStatus.taken ? 'Taken' : 'Skipped'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
