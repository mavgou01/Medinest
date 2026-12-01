import 'package:flutter/material.dart';

import '../data/appointment_repository.dart';
import '../models/appointment.dart';
import '../utils/appointment_validator.dart';
import '../utils/date_format.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key, this.repository});

  final AppointmentRepository? repository;

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _doctorController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  String? _scheduleError;
  bool _saving = false;

  late final AppointmentRepository _repository =
      widget.repository ?? AppointmentRepository();

  @override
  void dispose() {
    _doctorController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 2),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _scheduleError = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    setState(() {
      _time = picked;
      _scheduleError = null;
    });
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    final scheduleError = AppointmentValidator.schedule(_date, _time);
    setState(() => _scheduleError = scheduleError);
    if (!formIsValid || scheduleError != null) return;

    setState(() => _saving = true);
    final appointment = Appointment(
      doctorName: _doctorController.text.trim(),
      dateTime: DateTime(
        _date!.year,
        _date!.month,
        _date!.day,
        _time!.hour,
        _time!.minute,
      ),
    );

    try {
      await _repository.insert(appointment);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the appointment. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = _date;
    final time = _time;
    return Scaffold(
      appBar: AppBar(title: const Text('Add Appointment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _doctorController,
              decoration: const InputDecoration(
                labelText: 'Doctor',
                hintText: 'e.g. Dr. Georgiou',
              ),
              textCapitalization: TextCapitalization.words,
              validator: AppointmentValidator.doctor,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(date == null ? 'Choose date' : formatDate(date)),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule),
              label: Text(
                time == null
                    ? 'Choose time'
                    : '${twoDigits(time.hour)}:${twoDigits(time.minute)}',
              ),
            ),
            if (_scheduleError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _scheduleError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
