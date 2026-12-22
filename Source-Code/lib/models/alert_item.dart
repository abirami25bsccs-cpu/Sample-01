enum AlertSeverity { safe, warning, danger }

class AlertItem {
  const AlertItem({
    required this.id,
    required this.tankId,
    required this.severity,
    required this.parameter,
    required this.message,
    required this.readingValue,
  });

  final String id;
  final String tankId;
  final AlertSeverity severity;
  final String parameter;
  final String message;
  final double readingValue;
}
