import 'package:flutter/material.dart';

import '../data/medication_repository.dart';
import '../data/settings_repository.dart';
import '../models/medication.dart';
import '../services/reminder_scheduler.dart';
import '../utils/date_format.dart';
import '../utils/dose_schedule.dart';
import '../utils/medication_validator.dart';
import '../widgets/reminder_switch.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({
    super.key,
    this.repository,
    this.medication,
    this.settings,
  });

  final MedicationRepository? repository;
  final SettingsRepository? settings;
  final Medication? medication;

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController =
      TextEditingController(text: widget.medication?.name);
  late final _dosageController =
      TextEditingController(text: widget.medication?.dosage);
  late final _notesController =
      TextEditingController(text: widget.medication?.notes);
  late final _pillsController =
      TextEditingController(text: widget.medication?.pillsLeft?.toString());
  late final Set<int> _days = {...?widget.medication?.days};
  late bool _selectedDays = _days.isNotEmpty;
  late DateTime? _endDate = widget.medication?.endDate;
  String? _daysError;
  late final List<String> _times = List.of(widget.medication?.times ?? []);
  String? _timesError;
  bool _saving = false;

  late final MedicationRepository _repository =
      widget.repository ?? MedicationRepository();

  bool get _isEditing => widget.medication != null;

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    _pillsController.dispose();
    super.dispose();
  }

  Future<String?> _pickTime(String? current) async {
    var initial = const TimeOfDay(hour: 8, minute: 0);
    if (current != null) {
      final parts = current.split(':');
      initial = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    }
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return null;
    final hour = picked.hour.toString().padLeft(2, '0');
    final minute = picked.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> _addTime() async {
    final value = await _pickTime(null);
    if (value == null || _times.contains(value)) return;
    setState(() {
      _times.add(value);
      _times.sort();
      _timesError = null;
    });
  }

  Future<void> _changeTime(int index) async {
    final value = await _pickTime(_times[index]);
    if (value == null || _times.contains(value)) return;
    setState(() {
      _times[index] = value;
      _times.sort();
    });
  }

  void _removeTime(String value) {
    setState(() => _times.remove(value));
  }

  Future<void> _pickEndDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? today.add(const Duration(days: 7)),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 5),
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    final timesError = MedicationValidator.times(_times);
    final daysError = _selectedDays ? MedicationValidator.days(_days) : null;
    setState(() {
      _timesError = timesError;
      _daysError = daysError;
    });
    if (!formIsValid || timesError != null || daysError != null) return;

    setState(() => _saving = true);
    final now = DateTime.now();
    final old = widget.medication;
    final notes = _notesController.text.trim();
    final medication = Medication(
      id: old?.id,
      name: _nameController.text.trim(),
      dosage: _dosageController.text.trim(),
      frequency: old?.frequency ?? MedicationFrequency.daily,
      times: List.of(_times),
      startDate: old?.startDate ?? DateTime(now.year, now.month, now.day),
      endDate: _endDate,
      notes: notes.isEmpty ? null : notes,
      isActive: old?.isActive ?? true,
      days: _selectedDays ? (_days.toList()..sort()) : const [],
      pillsLeft: int.tryParse(_pillsController.text.trim()),
    );

    try {
      if (_isEditing) {
        await _repository.update(medication);
      } else {
        await _repository.insert(medication);
      }
      ReminderScheduler.refresh();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the medication. Please try again.'),
        ),
      );
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Medication' : 'Add Medication'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _section('Medication details', [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Medication name *',
                  hintText: 'e.g. Metformin',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: MedicationValidator.name,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(
                  labelText: 'Dosage *',
                  hintText: 'e.g. 500 mg',
                ),
                validator: MedicationValidator.dosage,
              ),
            ]),
            _section('Schedule', [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Every day')),
                  ButtonSegment(value: true, label: Text('Selected weekdays')),
                ],
                selected: {_selectedDays},
                onSelectionChanged: (value) => setState(() {
                  _selectedDays = value.first;
                  _daysError = null;
                }),
              ),
              if (_selectedDays) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var day = 1; day <= 7; day++)
                      FilterChip(
                        label: Text(weekdayNames[day - 1]),
                        selected: _days.contains(day),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _days.add(day);
                          } else {
                            _days.remove(day);
                          }
                          _daysError = null;
                        }),
                      ),
                  ],
                ),
                if (_daysError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _daysError!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              Text('Duration', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickEndDate,
                      icon: const Icon(Icons.event_available),
                      label: Text(
                        _endDate == null
                            ? 'Ongoing (no end date)'
                            : 'Until ${formatLongDate(_endDate!)}',
                      ),
                    ),
                  ),
                  if (_endDate != null)
                    IconButton(
                      tooltip: 'Remove end date',
                      onPressed: () => setState(() => _endDate = null),
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Intake times *', style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              for (var i = 0; i < _times.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _changeTime(i),
                          icon: const Icon(Icons.schedule),
                          label: Text(_times[i]),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove time',
                        onPressed: () => _removeTime(_times[i]),
                        icon: Icon(
                          Icons.delete_outline,
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addTime,
                  icon: const Icon(Icons.add),
                  label: Text(_times.isEmpty ? 'Add time' : 'Add another time'),
                ),
              ),
              if (_timesError != null)
                Text(
                  _timesError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              const Divider(height: 24),
              ReminderSwitch(
                settingKey: SettingsRepository.doseReminders,
                title: 'Medication reminders',
                subtitle: 'Get a reminder when a dose is due. Applies to all medications.',
                settings: widget.settings,
              ),
            ]),
            _section('Refill reminder (optional)', [
              TextFormField(
                controller: _pillsController,
                decoration: const InputDecoration(
                  labelText: 'Pills left',
                  hintText: 'e.g. 30',
                  helperText: 'MediNest shows a "Refill soon" warning when $refillThreshold or fewer are left.',
                ),
                keyboardType: TextInputType.number,
                validator: MedicationValidator.pillsLeft,
              ),
            ]),
            _section('Notes or instructions (optional)', [
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Take with food',
                ),
                maxLines: 3,
              ),
            ]),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving
                          ? 'Saving...'
                          : (_isEditing ? 'Save changes' : 'Save medication'),
                    ),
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
