import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../utils/date_format.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onEdit,
    this.onDelete,
  });

  final Appointment appointment;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final when = appointment.dateTime;
    final specialty = appointment.specialty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    monthShort(when).toUpperCase(),
                    style: theme.textTheme.labelSmall,
                  ),
                  Text('${when.day}', style: theme.textTheme.titleLarge),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(appointment.doctorName, style: theme.textTheme.titleMedium),
                  if (specialty != null && specialty.isNotEmpty)
                    Text(specialty, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text('${formatDate(when)} at ${formatTime(when)}'),
                ],
              ),
            ),
            if (onEdit != null)
              IconButton(
                tooltip: 'Edit',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            if (onDelete != null)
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
      ),
    );
  }
}
