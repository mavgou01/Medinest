import 'package:flutter/material.dart';

class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, required this.onAccepted});

  final VoidCallback onAccepted;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(Icons.lock_outline, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Welcome to MediNest',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Before you start, here is how we handle your health data.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            const _Point(
              icon: Icons.phone_android,
              title: 'Stored only on this phone',
              text: 'Your medications, appointments, measurements and profile '
                  'are saved on this device. Nothing is sent to a server.',
            ),
            const _Point(
              icon: Icons.person_off_outlined,
              title: 'No account',
              text: 'You do not need to sign up or give an email address.',
            ),
            const _Point(
              icon: Icons.delete_outline,
              title: 'You stay in control',
              text: 'You can delete all your data at any time from your profile.',
            ),
            const _Point(
              icon: Icons.info_outline,
              title: 'Not medical advice',
              text: 'MediNest helps you keep track of your health. '
                  'It does not diagnose or replace your doctor.',
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _agreed,
              onChanged: (value) => setState(() => _agreed = value ?? false),
              title: const Text(
                'I understand and agree that MediNest stores my health data on this device.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _agreed ? widget.onAccepted : null,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.title, required this.text});

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(text),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
