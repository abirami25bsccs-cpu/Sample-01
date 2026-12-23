import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/maintenance_schedule.dart';
import '../../models/tank.dart';
import '../../services/aquapet_repository.dart';

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({
    super.key,
    required this.tank,
    required this.schedules,
    required this.onAdd,
    required this.onComplete,
    required this.onDelete,
  });

  final Tank tank;
  final List<MaintenanceSchedule> schedules;
  final Future<void> Function(MaintenanceSchedule schedule) onAdd;
  final Future<void> Function(String id) onComplete;
  final Future<void> Function(String id) onDelete;

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  Future<void> _openAdd() async {
    final schedule = await showModalBottomSheet<MaintenanceSchedule>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _AddScheduleSheet(tank: widget.tank),
    );
    if (schedule == null) return;
    await widget.onAdd(schedule);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${schedule.title} scheduled.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overdue = widget.schedules.where((s) => s.isOverdue).toList();
    final upcoming = widget.schedules.where((s) => !s.isOverdue).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Care schedules', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Plan water changes and feeding so nothing is missed.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
            FilledButton.icon(onPressed: _openAdd, icon: const Icon(Icons.add), label: const Text('Add task')),
          ],
        ),
        const SizedBox(height: 16),
        if (overdue.isNotEmpty) ...[
          _GroupTitle(title: 'Overdue', count: overdue.length, color: AppTheme.danger),
          const SizedBox(height: 8),
          ...overdue.map((s) => _ScheduleCard(
                schedule: s,
                onComplete: () => widget.onComplete(s.id),
                onDelete: () => widget.onDelete(s.id),
              )),
          const SizedBox(height: 14),
        ],
        _GroupTitle(
          title: 'Upcoming',
          count: upcoming.length,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        if (widget.schedules.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Icon(Icons.schedule_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 10),
                const Text('No schedules yet', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Add a partial water change or feeding reminder.', textAlign: TextAlign.center),
              ]),
            ),
          )
        else
          ...upcoming.map((s) => _ScheduleCard(
                schedule: s,
                onComplete: () => widget.onComplete(s.id),
                onDelete: () => widget.onDelete(s.id),
              )),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title, required this.count, required this.color});
  final String title;
  final int count;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
        child: Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
      ),
    ]);
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({required this.schedule, required this.onComplete, required this.onDelete});
  final MaintenanceSchedule schedule;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final overdue = schedule.isOverdue;
    final due = schedule.isDue;
    final color = overdue ? AppTheme.danger : due ? AppTheme.caution : AppTheme.safe;
    final status = overdue ? 'Overdue' : due ? 'Due now' : 'Upcoming';
    final icon = schedule.type == ScheduleType.waterChange ? Icons.water_drop : Icons.restaurant;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: color.withValues(alpha: 0.14), child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(schedule.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${schedule.type.label} • every ${_interval(schedule.intervalHours)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
              child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.access_time, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(child: Text(_dueText(schedule.nextDueAt), style: Theme.of(context).textTheme.bodySmall)),
            TextButton.icon(onPressed: onComplete, icon: const Icon(Icons.check_circle_outline, size: 18), label: const Text('Mark done')),
            IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline), tooltip: 'Delete'),
          ]),
        ]),
      ),
    );
  }

  static String _interval(int hours) {
    if (hours % 24 == 0) {
      final d = hours ~/ 24;
      return d == 1 ? 'day' : '$d days';
    }
    return '$hours hours';
  }

  static String _dueText(DateTime due) {
    final now = DateTime.now();
    final diff = due.difference(now);
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final hour = due.hour % 12 == 0 ? 12 : due.hour % 12;
    final ampm = due.hour >= 12 ? 'PM' : 'AM';
    final min = due.minute.toString().padLeft(2, '0');
    final stamp = '${months[due.month - 1]} ${due.day}, $hour:$min $ampm';
    if (diff.isNegative) {
      final late = now.difference(due);
      final ago = late.inHours < 1 ? '${late.inMinutes} min' : late.inDays < 1 ? '${late.inHours} h' : '${late.inDays} d';
      return 'Due $stamp • overdue by $ago';
    }
    final inText = diff.inHours < 1 ? '${diff.inMinutes} min' : diff.inDays < 1 ? '${diff.inHours} h' : '${diff.inDays} d';
    return 'Due $stamp • in $inText';
  }
}

class _AddScheduleSheet extends StatefulWidget {
  const _AddScheduleSheet({required this.tank});
  final Tank tank;
  @override
  State<_AddScheduleSheet> createState() => _AddScheduleSheetState();
}

class _AddScheduleSheetState extends State<_AddScheduleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _interval = TextEditingController(text: '24');
  ScheduleType _type = ScheduleType.feeding;

  @override
  void dispose() {
    _title.dispose();
    _interval.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final hours = int.parse(_interval.text);
    final now = DateTime.now();
    final schedule = MaintenanceSchedule(
      id: AquapetRepository.newId(),
      tankId: widget.tank.id,
      title: _title.text.trim(),
      type: _type,
      intervalHours: hours,
      nextDueAt: now.add(Duration(hours: hours)),
      lastCompletedAt: now,
    );
    Navigator.of(context).pop(schedule);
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
            Text('Add care task', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('For ${widget.tank.name}', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Task name', hintText: 'e.g. Partial water change (25%)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a task name' : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<ScheduleType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Task type'),
              items: const [
                DropdownMenuItem(value: ScheduleType.waterChange, child: Text('Partial water change')),
                DropdownMenuItem(value: ScheduleType.feeding, child: Text('Feeding')),
              ],
              onChanged: (v) => setState(() {
                _type = v ?? ScheduleType.feeding;
                if (_title.text.trim().isEmpty) {
                  _title.text = _type == ScheduleType.waterChange ? 'Partial water change (25%)' : 'Feeding';
                }
                _interval.text = _type == ScheduleType.waterChange ? '168' : '24';
              }),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _interval,
              decoration: const InputDecoration(labelText: 'Repeat every (hours)', helperText: 'Examples: 24 = daily, 168 = weekly'),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Enter a positive number of hours';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.check), label: const Text('Save schedule'))),
          ]),
        ),
      ),
    );
  }
}
