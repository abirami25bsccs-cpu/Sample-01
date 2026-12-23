import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/alert_item.dart';
import '../../models/tank.dart';
import '../../models/water_reading.dart';
import '../../services/aquapet_repository.dart';
import '../../services/parameter_evaluator.dart';
import '../../widgets/alert_banner.dart';

class ParametersScreen extends StatefulWidget {
  const ParametersScreen({
    super.key,
    required this.tank,
    required this.readings,
    required this.evaluator,
    required this.onAddReading,
  });

  final Tank tank;
  final List<WaterReading> readings;
  final ParameterEvaluator evaluator;
  final Future<void> Function(WaterReading reading) onAddReading;

  @override
  State<ParametersScreen> createState() => _ParametersScreenState();
}

class _ParametersScreenState extends State<ParametersScreen> {
  Future<void> _openLogSheet() async {
    final reading = await showModalBottomSheet<WaterReading>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _LogReadingSheet(tank: widget.tank),
    );
    if (reading == null) return;
    await widget.onAddReading(reading);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Water reading saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latest = widget.readings.isEmpty ? null : widget.readings.first;
    final evaluation =
        latest == null ? null : widget.evaluator.evaluate(latest, widget.tank);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Water parameters', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Log readings and spot dangerous trends early.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
            FilledButton.icon(onPressed: _openLogSheet, icon: const Icon(Icons.add), label: const Text('Log reading')),
          ],
        ),
        const SizedBox(height: 16),
        if (evaluation != null && evaluation.alerts.isNotEmpty) ...[
          Text('Current alerts', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...evaluation.alerts.map((a) => AlertBanner(alert: a)),
          const SizedBox(height: 8),
        ] else
          _StatusCard(tank: widget.tank, hasReading: latest != null),
        const SizedBox(height: 14),
        Text('Reading history', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (widget.readings.isEmpty)
          const _EmptyHistory()
        else
          ...widget.readings.map((r) => _ReadingHistoryTile(
                reading: r,
                status: widget.evaluator.evaluate(r, widget.tank).status,
              )),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.tank, required this.hasReading});
  final Tank tank;
  final bool hasReading;
  @override
  Widget build(BuildContext context) {
    final color = hasReading ? AppTheme.safe : Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Icon(hasReading ? Icons.verified_rounded : Icons.info_outline, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            hasReading
                ? 'Latest reading is within the safe targets for ${tank.name}.'
                : 'No readings yet. Log your first reading to see safety alerts.',
          ),
        ),
      ]),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Icon(Icons.science_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 10),
          const Text('No readings logged', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Track pH, ammonia, nitrite, nitrate and temperature here.', textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _ReadingHistoryTile extends StatelessWidget {
  const _ReadingHistoryTile({required this.reading, required this.status});
  final WaterReading reading;
  final AlertSeverity status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      AlertSeverity.safe => AppTheme.safe,
      AlertSeverity.warning => AppTheme.caution,
      AlertSeverity.danger => AppTheme.danger,
    };
    final label = switch (status) {
      AlertSeverity.safe => 'Safe',
      AlertSeverity.warning => 'Caution',
      AlertSeverity.danger => 'Danger',
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(_fmt(reading.timestamp), style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _MetricChip(label: 'pH', value: reading.ph.toStringAsFixed(1)),
            _MetricChip(label: 'Temp', value: '${reading.temperatureC.toStringAsFixed(1)}°C'),
            _MetricChip(label: 'Ammonia', value: '${reading.ammoniaPpm.toStringAsFixed(2)} ppm'),
            _MetricChip(label: 'Nitrite', value: '${reading.nitritePpm.toStringAsFixed(2)} ppm'),
            _MetricChip(label: 'Nitrate', value: '${reading.nitratePpm.toStringAsFixed(0)} ppm'),
          ]),
          if (reading.notes != null && reading.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(reading.notes!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ]),
      ),
    );
  }

  static String _fmt(DateTime t) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour >= 12 ? 'PM' : 'AM';
    final min = t.minute.toString().padLeft(2, '0');
    return '${months[t.month - 1]} ${t.day}, ${t.year} • $hour:$min $ampm';
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$label: $value', style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _LogReadingSheet extends StatefulWidget {
  const _LogReadingSheet({required this.tank});
  final Tank tank;
  @override
  State<_LogReadingSheet> createState() => _LogReadingSheetState();
}

class _LogReadingSheetState extends State<_LogReadingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _ph = TextEditingController(text: '7.0');
  final _temp = TextEditingController(text: '25.5');
  final _ammonia = TextEditingController(text: '0.00');
  final _nitrite = TextEditingController(text: '0.00');
  final _nitrate = TextEditingController(text: '10');
  final _notes = TextEditingController();

  @override
  void dispose() {
    _ph.dispose(); _temp.dispose(); _ammonia.dispose(); _nitrite.dispose(); _nitrate.dispose(); _notes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final reading = WaterReading(
      id: AquapetRepository.newId(),
      tankId: widget.tank.id,
      timestamp: DateTime.now(),
      ph: double.parse(_ph.text),
      ammoniaPpm: double.parse(_ammonia.text),
      nitritePpm: double.parse(_nitrite.text),
      nitratePpm: double.parse(_nitrate.text),
      temperatureC: double.parse(_temp.text),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    Navigator.of(context).pop(reading);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Log water reading', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('For ${widget.tank.name}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: TextFormField(controller: _ph, decoration: const InputDecoration(labelText: 'pH'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _num)),
              const SizedBox(width: 10),
              Expanded(child: TextFormField(controller: _temp, decoration: const InputDecoration(labelText: 'Temp (°C)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _num)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextFormField(controller: _ammonia, decoration: const InputDecoration(labelText: 'Ammonia (ppm)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _num)),
              const SizedBox(width: 10),
              Expanded(child: TextFormField(controller: _nitrite, decoration: const InputDecoration(labelText: 'Nitrite (ppm)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _num)),
            ]),
            const SizedBox(height: 10),
            TextFormField(controller: _nitrate, decoration: const InputDecoration(labelText: 'Nitrate (ppm)'), keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: _num),
            const SizedBox(height: 10),
            TextFormField(controller: _notes, decoration: const InputDecoration(labelText: 'Notes (optional)'), maxLines: 2),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.save_outlined), label: const Text('Save reading'))),
          ]),
        ),
      ),
    );
  }

  String? _num(String? v) => double.tryParse(v ?? '') == null ? 'Enter a number' : null;
}
