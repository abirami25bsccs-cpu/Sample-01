enum ScheduleType { waterChange, feeding }

class MaintenanceSchedule {
  const MaintenanceSchedule({
    required this.id,
    required this.tankId,
    required this.title,
    required this.type,
    required this.intervalHours,
    required this.nextDueAt,
    this.lastCompletedAt,
    this.isEnabled = true,
  });

  final String id;
  final String tankId;
  final String title;
  final ScheduleType type;
  final int intervalHours;
  final DateTime nextDueAt;
  final DateTime? lastCompletedAt;
  final bool isEnabled;
}
