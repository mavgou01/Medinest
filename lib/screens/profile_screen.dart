import 'package:flutter/material.dart';

import '../app.dart';
import '../data/database_helper.dart';
import '../data/profile_repository.dart';
import '../data/settings_repository.dart';
import '../services/reminder_scheduler.dart';
import '../models/user_profile.dart';
import '../utils/date_format.dart';
import '../utils/profile_validator.dart';
import '../widgets/reminder_switch.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.repository,
    this.deleteAllData,
    this.settings,
  });

  final ProfileRepository? repository;
  final SettingsRepository? settings;
  final Future<void> Function()? deleteAllData;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _allergies = TextEditingController();
  final _conditions = TextEditingController();
  final _emergencyContact = TextEditingController();
  DateTime? _dateOfBirth;
  String? _sex;
  String? _bloodType;
  bool _loading = true;
  bool _saving = false;

  late final ProfileRepository _repository =
      widget.repository ?? ProfileRepository();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _height.dispose();
    _weight.dispose();
    _allergies.dispose();
    _conditions.dispose();
    _emergencyContact.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    UserProfile? profile;
    try {
      profile = await _repository.get();
    } catch (_) {
      profile = null;
    }
    if (!mounted) return;
    if (profile != null) {
      _firstName.text = profile.firstName;
      _lastName.text = profile.lastName;
      _height.text = _numberText(profile.heightCm);
      _weight.text = _numberText(profile.weightKg);
      _allergies.text = profile.allergies ?? '';
      _conditions.text = profile.conditions ?? '';
      _emergencyContact.text = profile.emergencyContact ?? '';
      _dateOfBirth = profile.dateOfBirth;
      _sex = profile.sex;
      _bloodType = profile.bloodType;
    }
    setState(() => _loading = false);
  }

  String _numberText(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _pickDateOfBirth() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(today.year - 30),
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked == null) return;
    setState(() => _dateOfBirth = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final profile = UserProfile(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      dateOfBirth: _dateOfBirth,
      sex: _sex,
      bloodType: _bloodType,
      heightCm: ProfileValidator.parseNumber(_height.text),
      weightKg: ProfileValidator.parseNumber(_weight.text),
      allergies: _optional(_allergies),
      conditions: _optional(_conditions),
      emergencyContact: _optional(_emergencyContact),
    );

    try {
      await _repository.save(profile);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your profile. Please try again.')),
      );
    }
  }

  Future<void> _deleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
          'This deletes your profile, medications, dose history, appointments '
          'and measurements from this phone. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await (widget.deleteAllData ?? DatabaseHelper.instance.deleteAllData)();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete your data. Please try again.')),
      );
      return;
    }
    await ReminderScheduler.refresh();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const StartScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateOfBirth = _dateOfBirth;
    return Scaffold(
      appBar: AppBar(title: const Text('My Health Profile')),
      body: _loading
          ? const SizedBox.shrink()
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Personal details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _firstName,
                    decoration: const InputDecoration(labelText: 'First name'),
                    textCapitalization: TextCapitalization.words,
                    validator: ProfileValidator.firstName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _lastName,
                    decoration: const InputDecoration(labelText: 'Last name'),
                    textCapitalization: TextCapitalization.words,
                    validator: ProfileValidator.lastName,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickDateOfBirth,
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(
                      dateOfBirth == null
                          ? 'Date of birth (optional)'
                          : 'Born ${formatDate(dateOfBirth)}',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _sex,
                    decoration: const InputDecoration(labelText: 'Sex (optional)'),
                    items: [
                      for (final option in sexOptions)
                        DropdownMenuItem(value: option, child: Text(option)),
                    ],
                    onChanged: (value) => setState(() => _sex = value),
                  ),
                  const SizedBox(height: 24),
                  Text('Medical details', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _bloodType,
                    decoration: const InputDecoration(labelText: 'Blood type (optional)'),
                    items: [
                      for (final type in bloodTypes)
                        DropdownMenuItem(value: type, child: Text(type)),
                    ],
                    onChanged: (value) => setState(() => _bloodType = value),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _height,
                          decoration: const InputDecoration(
                            labelText: 'Height',
                            suffixText: 'cm',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: ProfileValidator.height,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _weight,
                          decoration: const InputDecoration(
                            labelText: 'Weight',
                            suffixText: 'kg',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: ProfileValidator.weight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _allergies,
                    decoration: const InputDecoration(
                      labelText: 'Allergies (optional)',
                      hintText: 'e.g. Penicillin',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _conditions,
                    decoration: const InputDecoration(
                      labelText: 'Chronic conditions (optional)',
                      hintText: 'e.g. Hypertension',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emergencyContact,
                    decoration: const InputDecoration(
                      labelText: 'Emergency contact (optional)',
                      hintText: 'Name and phone number',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text('Your profile is stored only on this device.'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Saving...' : 'Save Profile'),
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Reminders', style: theme.textTheme.titleMedium),
                  ReminderSwitch(
                    settingKey: SettingsRepository.doseReminders,
                    title: 'Medication reminders',
                    subtitle: 'A notification when each dose is due, and when pills run low.',
                    settings: widget.settings,
                  ),
                  ReminderSwitch(
                    settingKey: SettingsRepository.appointmentReminders,
                    title: 'Appointment reminders',
                    subtitle: '24 hours before each appointment.',
                    settings: widget.settings,
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Privacy', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'You can remove everything MediNest has stored on this phone.',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _deleteAll,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('Delete all my data'),
                  ),
                ],
              ),
            ),
    );
  }
}
