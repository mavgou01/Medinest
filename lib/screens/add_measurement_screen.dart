import 'package:flutter/material.dart';

import '../data/measurement_repository.dart';
import '../models/measurement.dart';
import '../utils/date_format.dart';
import '../utils/measurement_validator.dart';

class AddMeasurementScreen extends StatefulWidget {
  const AddMeasurementScreen({
    super.key,
    this.repository,
    this.initialType = MeasurementType.bloodPressure,
  });

  final MeasurementRepository? repository;
  final MeasurementType initialType;

  @override
  State<AddMeasurementScreen> createState() => _AddMeasurementScreenState();
}

class _AddMeasurementScreenState extends State<AddMeasurementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _value = TextEditingController();
  final _diastolic = TextEditingController();
  final _notes = TextEditingController();
  late MeasurementType _type = widget.initialType;
  DateTime _measuredAt = DateTime.now();
  String? _timeError;
  bool _saving = false;

  late final MeasurementRepository _repository =
      widget.repository ?? MeasurementRepository();

  bool get _isBloodPressure => _type == MeasurementType.bloodPressure;

  @override
  void dispose() {
    _value.dispose();
    _diastolic.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _measuredAt,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_measuredAt),
    );
    if (time == null) return;
    setState(() {
      _measuredAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _timeError = null;
    });
  }

  Future<void> _save() async {
    final formIsValid = _formKey.currentState!.validate();
    final timeError = MeasurementValidator.measuredAt(_measuredAt, DateTime.now());
    setState(() => _timeError = timeError);
    if (!formIsValid || timeError != null) return;

    setState(() => _saving = true);
    final notes = _notes.text.trim();
    final measurement = Measurement(
      type: _type,
      value: MeasurementValidator.parse(_value.text)!,
      secondaryValue: _isBloodPressure ? MeasurementValidator.parse(_diastolic.text) : null,
      measuredAt: _measuredAt,
      notes: notes.isEmpty ? null : notes,
    );

    try {
      await _repository.insert(measurement);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the measurement. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const number = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(title: const Text('Add Measurement')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Type', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in MeasurementType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (_isBloodPressure)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _value,
                      decoration: const InputDecoration(
                        labelText: 'Systolic *',
                        hintText: 'e.g. 120',
                      ),
                      keyboardType: number,
                      validator: (v) => MeasurementValidator.value(_type, v),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _diastolic,
                      decoration: const InputDecoration(
                        labelText: 'Diastolic *',
                        hintText: 'e.g. 80',
                        suffixText: 'mmHg',
                      ),
                      keyboardType: number,
                      validator: MeasurementValidator.diastolic,
                    ),
                  ),
                ],
              )
            else
              TextFormField(
                controller: _value,
                decoration: InputDecoration(
                  labelText: '${_type.label} *',
                  suffixText: _type.unit,
                ),
                keyboardType: number,
                validator: (v) => MeasurementValidator.value(_type, v),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDateTime,
              icon: const Icon(Icons.schedule),
              label: Text('${formatDate(_measuredAt)} at ${formatTime(_measuredAt)}'),
            ),
            if (_timeError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_timeError!, style: TextStyle(color: theme.colorScheme.error)),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'e.g. After breakfast',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save measurement'),
            ),
          ],
        ),
      ),
    );
  }
}
