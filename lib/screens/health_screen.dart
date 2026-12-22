import 'package:flutter/material.dart';

import '../data/measurement_repository.dart';
import '../models/measurement.dart';
import '../utils/date_format.dart';
import '../utils/measurement_format.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/empty_state.dart';
import '../widgets/measurement_chart.dart';
import 'add_measurement_screen.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key, this.repository});

  final MeasurementRepository? repository;

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  late final MeasurementRepository _repository =
      widget.repository ?? MeasurementRepository();

  List<Measurement> _measurements = [];
  MeasurementType _type = MeasurementType.bloodPressure;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final measurements = await _repository.getAll();
      if (!mounted) return;
      setState(() {
        _measurements = measurements;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _add() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddMeasurementScreen(repository: _repository, initialType: _type),
      ),
    );
    if (saved != true || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Measurement saved')),
    );
    await _load();
  }

  Future<void> _delete(Measurement measurement) async {
    final confirmed = await confirmDelete(
      context,
      '${measurement.type.label} ${formatMeasurement(measurement)}',
    );
    if (!confirmed || measurement.id == null) return;
    await _repository.delete(measurement.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Measurement deleted')),
    );
    await _load();
  }

  Widget _buildBody() {
    if (_loading) return const SizedBox.shrink();
    if (_measurements.isEmpty) {
      return EmptyState(
        icon: Icons.monitor_heart_outlined,
        title: 'No measurements yet',
        message: 'Your blood pressure, glucose, weight and heart rate will appear here.',
        actionLabel: 'Add your first measurement',
        onAction: _add,
      );
    }

    final theme = Theme.of(context);
    final ofType = _measurements.where((m) => m.type == _type).toList();
    final latest = ofType.isEmpty ? null : ofType.first;
    final forChart = ofType.take(10).toList().reversed.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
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
        const SizedBox(height: 16),
        if (latest == null)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'No ${_type.label.toLowerCase()} measurements yet.',
              textAlign: TextAlign.center,
            ),
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Latest', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    formatMeasurement(latest),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: isOutOfRange(latest) ? theme.colorScheme.error : null,
                    ),
                  ),
                  if (isOutOfRange(latest))
                    Text(
                      'Outside the usual range. Talk to your doctor if this repeats.',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  Text(
                    '${formatLongDate(latest.measuredAt)}, ${formatTime(latest.measuredAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Trend (last ${forChart.length})', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  MeasurementChart(measurements: forChart),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('History', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final measurement in ofType)
            Card(
              child: ListTile(
                leading: isOutOfRange(measurement)
                    ? Tooltip(
                        message: 'Out of range',
                        child: Icon(
                          Icons.warning_amber,
                          color: theme.colorScheme.error,
                          semanticLabel: 'Out of range',
                        ),
                      )
                    : const Icon(Icons.check_circle_outline, semanticLabel: 'In range'),
                title: Text(formatMeasurement(measurement)),
                subtitle: Text(
                  [
                    '${formatDate(measurement.measuredAt)} at ${formatTime(measurement.measuredAt)}',
                    if (measurement.notes != null) measurement.notes!,
                  ].join(' · '),
                ),
                trailing: IconButton(
                  tooltip: 'Delete',
                  onPressed: () => _delete(measurement),
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                ),
              ),
            ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Health')),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add measurement'),
      ),
    );
  }
}
