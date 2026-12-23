import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/alert_item.dart';
import '../../models/maintenance_schedule.dart';
import '../../models/tank.dart';
import '../../models/water_reading.dart';
import '../../services/parameter_evaluator.dart';
import '../../widgets/alert_banner.dart';
import '../../widgets/reading_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.tank,
    required this.readings,
    required this.schedules,
    required this.alerts,
    required this.evaluator,
    required this.onOpenParameters,
    required this.onOpenSchedules,
  });

  final Tank tank;
  final List<WaterReading> readings;
  final List<MaintenanceSchedule> schedules;
  final List<AlertItem> alerts;
  final ParameterEvaluator evaluator;
  final VoidCallback onOpenParameters;
  final VoidCallback onOpenSchedules;

  @override
  Widget build(BuildContext context) {
    final latest = readings.isEmpty ? null : readings.first;
    final status = latest == null
        ? AlertSeverity.safe
        : evaluator.evaluate(latest, tank).status;
    final nextTasks = schedules.where((s) => s.isEnabled).toList()
      ..sort((a, b) => a.nextDueAt.compareTo(b.nextDueAt));
    final dueSoon = nextTasks.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        _HeroCard(tank: tank, status: status, latest: latest),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _StatPill(
                label: 'Tank volume',
                value: '${tank.volumeLiters.toStringAsFixed(0)} L',
                icon: Icons.water,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatPill(
                label: 'Schedules',
                value: '${schedules.length} active',
                icon: Icons.event_available,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Active alerts',
          subtitle: alerts.isEmpty
              ? 'Everything looks stable right now.'
              : 'Readings that need your attention.',
          action: TextButton(onPressed: onOpenParameters, child: const Text('See readings')),
        ),
        const SizedBox(height: 8),
        if (alerts.isEmpty)
          _EmptyCard(
            icon: Icons.verified_rounded,
            color: AppTheme.safe,
            title: 'No dangerous readings',
            message: 'Your latest water check is within the safe range for ${tank.name}.',
          )
        else
          ...alerts.map((a) => AlertBanner(alert: a)),
        const SizedBox(height: 18),
        _SectionHeader(
          title: 'Latest water quality',
          subtitle: latest == null
              ? 'No readings logged yet.'
              : 'Last logged ${_formatAgo(latest.timestamp)}.',
          action: TextButton(onPressed: onOpenParameters, child: const Text('Log reading')),
        ),
        const SizedBox(height: 10),
        if (latest == null)
          _EmptyCard(
            icon: Icons.science_outlined,
            color: Theme.of(context).colorScheme.primary,
            title: 'No readings yet',
            message: 'Log pH, ammonia, nitrite, nitrate, and temperature to get health alerts.',
          )
        else
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.25,
            children: [
              ReadingCard(
                label: 'pH',
                value: latest.ph.toStringAsFixed(1),
                unit: '',
                status: _statusFor('pH', alerts),
                icon: Icons.water_drop_outlined,
              ),
              ReadingCard(
                label: 'Ammonia',
                value: latest.ammoniaPpm.toStringAsFixed(2),
                unit: 'ppm',
                status: _statusFor('Ammonia', alerts),
                icon: Icons.bubble_chart_outlined,
              ),
              ReadingCard(
                label: 'Temperature',
                value: latest.temperatureC.toStringAsFixed(1),
                unit: '°C',
                status: _statusFor('Temperature', alerts),
                icon: Icons.thermostat_outlined,
              ),
              ReadingCard(
                label: 'Nitrate',
                value: latest.nitratePpm.toStringAsFixed(0),
                unit: 'ppm',
                status: _statusFor('Nitrate', alerts),
                icon: Icons.show_chart_rounded,
              ),
            ],
          ),
        const SizedBox(height: 22),
        _SectionHeader(
          title: 'Next care tasks',
          subtitle: 'Stay ahead of water changes and feeding.',
          action: TextButton(onPressed: onOpenSchedules, child: const Text('View all')),
        ),
        const SizedBox(height: 8),
        if (dueSoon.isEmpty)
          _EmptyCard(
            icon: Icons.schedule_outlined,
            color: Theme.of(context).colorScheme.primary,
            title: 'No schedules yet',
            message: 'Add a water-change or feeding schedule to see what is due next.',
          )
        else
          ...dueSoon.map((s) => _TaskTile(schedule: s)),
      ],
    );
  }

  AlertSeverity _statusFor(String parameter, List<AlertItem> alerts) {
    for (final a in alerts) {
      if (a.parameter == parameter) return a.severity;
    }
    return AlertSeverity.safe;
  }

  static String _formatAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.tank, required this.status, required this.latest});
  final Tank tank;
  final AlertSeverity status;
  final WaterReading? latest;

  @override
  Widget build(BuildContext context) {
    final (color, label, icon, message) = switch (status) {
      AlertSeverity.safe => (AppTheme.safe, 'Tank is healthy', Icons.check_circle_rounded, 'Water readings are within your target range.'),
      AlertSeverity.warning => (AppTheme.caution, 'Needs attention', Icons.warning_amber_rounded, 'Some readings are drifting. Check the details below.'),
      AlertSeverity.danger => (AppTheme.danger, 'Action needed', Icons.error_rounded, 'Dangerous readings detected. Take action to protect your fish.'),
    };
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const Spacer(),
              Icon(Icons.set_meal_rounded, color: scheme.primary, size: 28),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            tank.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 14),
          Text(
            latest == null ? 'No readings logged yet' : 'Latest reading: ${_fmtDate(latest!.timestamp)}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  static String _fmtDate(DateTime t) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour >= 12 ? 'PM' : 'AM';
    final min = t.minute.toString().padLeft(2, '0');
    return '${months[t.month - 1]} ${t.day}, $hour:$min $ampm';
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle, this.action});
  final String title;
  final String subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.color, required this.title, required this.message});
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(message),
            ]),
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.schedule});
  final MaintenanceSchedule schedule;
  @override
  Widget build(BuildContext context) {
    final overdue = schedule.isOverdue;
    final due = schedule.isDue;
    final color = overdue ? AppTheme.danger : due ? AppTheme.caution : AppTheme.safe;
    final label = overdue ? 'Overdue' : due ? 'Due now' : 'Upcoming';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(
            schedule.type == ScheduleType.waterChange ? Icons.water_drop : Icons.restaurant,
            color: color,
          ),
        ),
        title: Text(schedule.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('Every ${_interval(schedule.intervalHours)} • ${_dueText(schedule.nextDueAt)}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
          child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ),
      ),
    );
  }

  static String _interval(int hours) {
    if (hours % 24 == 0) {
      final days = hours ~/ 24;
      return days == 1 ? '1 day' : '$days days';
    }
    return '$hours hours';
  }

  static String _dueText(DateTime due) {
    final diff = due.difference(DateTime.now());
    if (diff.isNegative) {
      final late = DateTime.now().difference(due);
      if (late.inHours < 1) return 'overdue by ${late.inMinutes} min';
      if (late.inDays < 1) return 'overdue by ${late.inHours} h';
      return 'overdue by ${late.inDays} d';
    }
    if (diff.inHours < 1) return 'due in ${diff.inMinutes} min';
    if (diff.inDays < 1) return 'due in ${diff.inHours} h';
    return 'due in ${diff.inDays} d';
  }
}
