import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../utils/date_format.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({super.key, required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final when = appointment.dateTime;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(
            Icons.event,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(appointment.doctorName),
        subtitle: Text('${formatDate(when)} at ${formatTime(when)}'),
      ),
    );
  }
}
