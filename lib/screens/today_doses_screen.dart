import 'package:flutter/material.dart';

import '../models/dose_log.dart';
import '../utils/dose_schedule.dart';
import '../widgets/dose_tile.dart';

class TodayDosesScreen extends StatefulWidget {
  const TodayDosesScreen({
    super.key,
    required this.load,
    required this.mark,
    required this.now,
  });

  final Future<List<ScheduledDose>> Function() load;
  final Future<void> Function(ScheduledDose dose, DoseStatus status) mark;
  final DateTime Function() now;

  @override
  State<TodayDosesScreen> createState() => _TodayDosesScreenState();
}

class _TodayDosesScreenState extends State<TodayDosesScreen> {
  List<ScheduledDose>? _doses;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final doses = await widget.load();
    if (!mounted) return;
    setState(() => _doses = doses);
  }

  Future<void> _mark(ScheduledDose dose, DoseStatus status) async {
    await widget.mark(dose, status);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final doses = _doses;
    final theme = Theme.of(context);
    final now = widget.now();
    final groups = <String, List<ScheduledDose>>{
      'Morning': [],
      'Afternoon': [],
      'Evening': [],
    };
    for (final dose in doses ?? const <ScheduledDose>[]) {
      final hour = dose.time.hour;
      final group = hour < 12 ? 'Morning' : (hour < 18 ? 'Afternoon' : 'Evening');
      groups[group]!.add(dose);
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Today's doses")),
      body: doses == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final entry in groups.entries)
                  if (entry.value.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 4),
                      child: Text(entry.key, style: theme.textTheme.titleMedium),
                    ),
                    for (final dose in entry.value)
                      DoseTile(
                        dose: dose,
                        overdue: dose.status == null && dose.time.isBefore(now),
                        onTaken: () => _mark(dose, DoseStatus.taken),
                        onSkipped: () => _mark(dose, DoseStatus.skipped),
                      ),
                  ],
              ],
            ),
    );
  }
}
