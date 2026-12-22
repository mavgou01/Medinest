import 'package:flutter/material.dart';

import '../data/appointment_repository.dart';
import '../data/settings_repository.dart';
import '../models/appointment.dart';
import '../services/reminder_scheduler.dart';
import '../utils/appointment_validator.dart';
import '../utils/date_format.dart';
import '../widgets/reminder_switch.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({
    super.key,
    this.repository,
    this.appointment,
    this.settings,
  });

  final AppointmentRepository? repository;
  final SettingsRepository? settings;
  final Appointment? appointment;

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _doctorController =
      TextEditingController(text: widget.appointment?.doctorName);
  late final _specialtyController =
      TextEditingController(text: widget.appointment?.specialty);
  late final _notesController =
      TextEditingController(text: widget.appointment?.notes);
  late DateTime? _date = widget.appointment?.dateTime;
  late TimeOfDay? _time = widget.appointment == null
      ? null
      : TimeOfDay.fromDateTime(widget.appointment!.dateTime);
  String? _scheduleError;
  bool _saving = false;

  late final AppointmentRepository _repository =
      widget.repository ?? AppointmentRepository();

  bool get _isEditing => widget.appointment != null;

  @override
  void dispose() {
    _doctorController.dispose();
    _specialtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day);
    var initial = _date ?? today;
    if (initial.isBefore(firstDate)) initial = firstDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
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

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    final scheduleError = AppointmentValidator.schedule(_date, _time);
    setState(() => _scheduleError = scheduleError);
    if (!formIsValid || scheduleError != null) return;

    setState(() => _saving = true);
    final appointment = Appointment(
      id: widget.appointment?.id,
      doctorName: _doctorController.text.trim(),
      specialty: _optional(_specialtyController),
      location: widget.appointment?.location,
      dateTime: DateTime(
        _date!.year,
        _date!.month,
        _date!.day,
        _time!.hour,
        _time!.minute,
      ),
      notes: _optional(_notesController),
    );

    try {
      if (_isEditing) {
        await _repository.update(appointment);
      } else {
        await _repository.insert(appointment);
      }
      ReminderScheduler.refresh();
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
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Appointment' : 'Add Appointment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _doctorController,
              decoration: const InputDecoration(
                labelText: "Doctor's name *",
                hintText: 'e.g. Dr. Georgiou',
              ),
              textCapitalization: TextCapitalization.words,
              validator: AppointmentValidator.doctor,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _specialtyController,
              decoration: const InputDecoration(
                labelText: 'Specialty (optional)',
                hintText: 'e.g. General Practice',
              ),
              textCapitalization: TextCapitalization.sentences,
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
            const SizedBox(height: 8),
            ReminderSwitch(
              settingKey: SettingsRepository.appointmentReminders,
              title: 'Appointment reminders',
              subtitle: 'Remind me 24 hours before. Applies to all appointments.',
              settings: widget.settings,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Anything you want to remember for this visit',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                _saving
                    ? 'Saving...'
                    : (_isEditing ? 'Save changes' : 'Save Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
