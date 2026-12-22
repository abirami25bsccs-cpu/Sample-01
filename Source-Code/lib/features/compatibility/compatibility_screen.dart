import 'package:flutter/material.dart';

import '../../core/constants/species_catalog.dart';
import '../../core/theme/app_theme.dart';
import '../../models/fish_species.dart';
import '../../models/tank.dart';
import '../../services/compatibility_checker.dart';

class CompatibilityScreen extends StatefulWidget {
  const CompatibilityScreen({super.key, required this.tank, required this.checker});

  final Tank tank;
  final CompatibilityChecker checker;

  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> {
  final Set<String> _selected = {'neon_tetra', 'corydoras'};
  late double _tankLiters;

  @override
  void initState() {
    super.initState();
    _tankLiters = widget.tank.volumeLiters;
  }

  @override
  void didUpdateWidget(covariant CompatibilityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tank.id != widget.tank.id) {
      _tankLiters = widget.tank.volumeLiters;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedSpecies = kSpeciesCatalog.where((s) => _selected.contains(s.id)).toList();
    final report = widget.checker.evaluate(selectedSpecies, _tankLiters);

    final verdictColor = switch (report.verdict) {
      CompatibilityVerdict.safe => AppTheme.safe,
      CompatibilityVerdict.caution => AppTheme.caution,
      CompatibilityVerdict.incompatible => AppTheme.danger,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text('Fish compatibility', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Pick species to see if they can safely share a tank.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: verdictColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: verdictColor.withValues(alpha: 0.3)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(
                report.verdict == CompatibilityVerdict.safe
                    ? Icons.verified_rounded
                    : report.verdict == CompatibilityVerdict.caution
                        ? Icons.warning_amber_rounded
                        : Icons.dangerous_rounded,
                color: verdictColor,
              ),
              const SizedBox(width: 8),
              Text(
                CompatibilityChecker.verdictLabel(report.verdict),
                style: TextStyle(color: verdictColor, fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ]),
            const SizedBox(height: 10),
            ...report.issues.map((issue) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Icon(Icons.circle, size: 8, color: verdictColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(issue.message)),
                  ]),
                )),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _InfoChip(label: 'Min tank', value: '${report.minTankLiters.toStringAsFixed(0)} L'),
              _InfoChip(label: 'Your tank', value: '${_tankLiters.toStringAsFixed(0)} L'),
              _InfoChip(
                label: 'pH overlap',
                value: report.phOverlap == null
                    ? 'None'
                    : '${report.phOverlap!.min.toStringAsFixed(1)}-${report.phOverlap!.max.toStringAsFixed(1)}',
              ),
              _InfoChip(
                label: 'Temp overlap',
                value: report.tempOverlapC == null
                    ? 'None'
                    : '${report.tempOverlapC!.min.toStringAsFixed(0)}-${report.tempOverlapC!.max.toStringAsFixed(0)}°C',
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.straighten),
                const SizedBox(width: 8),
                Text('Tank size for check: ${_tankLiters.toStringAsFixed(0)} L', style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              Slider(
                value: _tankLiters.clamp(20, 400),
                min: 20,
                max: 400,
                divisions: 38,
                label: '${_tankLiters.toStringAsFixed(0)} L',
                onChanged: (v) => setState(() => _tankLiters = v),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Text('Select species', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...kSpeciesCatalog.map((species) {
          final selected = _selected.contains(species.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: CheckboxListTile(
              value: selected,
              onChanged: (v) {
                setState(() {
                  if (v == true) {
                    _selected.add(species.id);
                  } else {
                    _selected.remove(species.id);
                  }
                });
              },
              secondary: CircleAvatar(child: Text(species.commonName.characters.first)),
              title: Text(species.commonName, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                '${species.temperament.label} | pH ${species.minPh}-${species.maxPh} | ${species.minTempC.toStringAsFixed(0)}-${species.maxTempC.toStringAsFixed(0)}C | min ${species.minTankLiters.toStringAsFixed(0)} L',
              ),
              controlAffinity: ListTileControlAffinity.trailing,
            ),
          );
        }),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text('$label: $value', style: Theme.of(context).textTheme.labelMedium),
    );
  }
}
