import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/alert_item.dart';

class AlertBanner extends StatelessWidget {
  const AlertBanner({super.key, required this.alert});

  final AlertItem alert;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (alert.severity) {
      AlertSeverity.danger => (AppTheme.danger, Icons.error_rounded),
      AlertSeverity.warning => (AppTheme.caution, Icons.warning_amber_rounded),
      AlertSeverity.safe => (AppTheme.safe, Icons.check_circle_rounded),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.parameter,
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                const SizedBox(height: 2),
                Text(alert.message, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
