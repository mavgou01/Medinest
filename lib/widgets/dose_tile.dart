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
  });

  final ScheduledDose dose;
  final VoidCallback onTaken;
  final VoidCallback onSkipped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = dose.status;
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
              formatTime(dose.time),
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
                Text(dose.medication.name, style: theme.textTheme.titleMedium),
                Text(dose.medication.dosage),
                const SizedBox(height: 8),
                if (status == null)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: onTaken,
                          child: const Text('Taken'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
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
