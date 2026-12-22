enum ScheduleType { waterChange, feeding }

extension ScheduleTypeLabel on ScheduleType {
  String get label => switch (this) {
        ScheduleType.waterChange => 'Water change',
        ScheduleType.feeding => 'Feeding',
      };
}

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

  bool get isDue => !nextDueAt.isAfter(DateTime.now());
  bool get isOverdue =>
      nextDueAt.isBefore(DateTime.now().subtract(const Duration(hours: 1)));

  MaintenanceSchedule copyWith({
    String? id,
    String? tankId,
    String? title,
    ScheduleType? type,
    int? intervalHours,
    DateTime? nextDueAt,
    DateTime? lastCompletedAt,
    bool clearLastCompletedAt = false,
    bool? isEnabled,
  }) {
    return MaintenanceSchedule(
      id: id ?? this.id,
      tankId: tankId ?? this.tankId,
      title: title ?? this.title,
      type: type ?? this.type,
      intervalHours: intervalHours ?? this.intervalHours,
      nextDueAt: nextDueAt ?? this.nextDueAt,
      lastCompletedAt:
          clearLastCompletedAt ? null : (lastCompletedAt ?? this.lastCompletedAt),
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'title': title,
        'type': type.name,
        'intervalHours': intervalHours,
        'nextDueAt': nextDueAt.toIso8601String(),
        'lastCompletedAt': lastCompletedAt?.toIso8601String(),
        'isEnabled': isEnabled,
      };

  factory MaintenanceSchedule.fromJson(Map<String, dynamic> json) {
    return MaintenanceSchedule(
      id: json['id'] as String,
      tankId: json['tankId'] as String,
      title: json['title'] as String,
      type: ScheduleType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ScheduleType.waterChange,
      ),
      intervalHours: (json['intervalHours'] as num).toInt(),
      nextDueAt: DateTime.parse(json['nextDueAt'] as String),
      lastCompletedAt: json['lastCompletedAt'] == null
          ? null
          : DateTime.parse(json['lastCompletedAt'] as String),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }
}
