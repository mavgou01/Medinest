import 'package:flutter/material.dart';

import '../models/medication.dart';
import '../utils/date_format.dart';
import '../utils/dose_schedule.dart';

class MedicationCard extends StatelessWidget {
  const MedicationCard({
    super.key,
    required this.medication,
    required this.now,
    required this.onEdit,
    required this.onDelete,
  });

  final Medication medication;
  final DateTime now;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  Widget _row(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = nextDoseFor(medication, now);
    final notes = medication.notes;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    Icons.medication,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medication.name, style: theme.textTheme.titleMedium),
                      Text(medication.dosage, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Chip(
                  label: Text(medication.isActive ? 'Active' : 'Paused'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row(context, 'Schedule', scheduleLabel(medication)),
            _row(context, 'Time', medication.times.join(', ')),
            if (medication.endDate != null)
              _row(context, 'Until', formatLongDate(medication.endDate!)),
            if (medication.pillsLeft != null)
              _row(context, 'Pills left', '${medication.pillsLeft}'),
            if (needsRefill(medication))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: theme.colorScheme.error, size: 18, semanticLabel: 'Warning'),
                    const SizedBox(width: 6),
                    Text(
                      'Refill soon',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                ),
              ),
            if (next != null)
              _row(
                context,
                'Next dose',
                '${formatLongDate(next)}, ${formatTime(next)}',
              ),
            if (notes != null && notes.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(notes, style: theme.textTheme.bodySmall),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
