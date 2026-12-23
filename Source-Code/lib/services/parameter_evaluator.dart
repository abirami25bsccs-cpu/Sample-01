import '../models/alert_item.dart';
import '../models/water_reading.dart';
import '../models/tank.dart';

class ParameterEvaluation {
  const ParameterEvaluation({
    required this.status,
    required this.alerts,
  });

  final AlertSeverity status;
  final List<AlertItem> alerts;
}

class ParameterEvaluator {
  const ParameterEvaluator();

  static const double _ammoniaWarn = 0.0;
  static const double _ammoniaDanger = 0.25;
  static const double _nitriteWarn = 0.0;
  static const double _nitriteDanger = 0.25;
  static const double _nitrateWarn = 20.0;
  static const double _nitrateDanger = 40.0;
  static const double _phMargin = 0.3;
  static const double _tempMargin = 0.5;

  ParameterEvaluation evaluate(WaterReading reading, Tank tank) {
    final alerts = <AlertItem>[];
    void add(AlertSeverity severity, String parameter, String message, double value) {
      if (severity == AlertSeverity.safe) return;
      alerts.add(AlertItem(
        id: '${reading.id}_$parameter',
        tankId: reading.tankId,
        severity: severity,
        parameter: parameter,
        message: message,
        readingValue: value,
      ));
    }

    final phSeverity = _rangeSeverity(reading.ph, tank.minPh, tank.maxPh, _phMargin);
    add(
      phSeverity,
      'pH',
      phSeverity == AlertSeverity.danger
          ? 'pH ${reading.ph.toStringAsFixed(1)} is outside the safe range (${tank.minPh}-${tank.maxPh}).'
          : 'pH ${reading.ph.toStringAsFixed(1)} is drifting near the edge of the safe range.',
      reading.ph,
    );

    final tempSeverity = _rangeSeverity(
      reading.temperatureC,
      tank.minTempC,
      tank.maxTempC,
      _tempMargin,
    );
    add(
      tempSeverity,
      'Temperature',
      tempSeverity == AlertSeverity.danger
          ? 'Temperature ${reading.temperatureC.toStringAsFixed(1)}°C is outside ${tank.minTempC}-${tank.maxTempC}°C.'
          : 'Temperature ${reading.temperatureC.toStringAsFixed(1)}°C is close to the limit.',
      reading.temperatureC,
    );

    final ammoniaSeverity = _highSeverity(reading.ammoniaPpm, _ammoniaWarn, _ammoniaDanger);
    add(
      ammoniaSeverity,
      'Ammonia',
      ammoniaSeverity == AlertSeverity.danger
          ? 'Ammonia ${reading.ammoniaPpm.toStringAsFixed(2)} ppm is dangerous. Do a partial water change now.'
          : 'Ammonia is detectable. Monitor closely and refresh water.',
      reading.ammoniaPpm,
    );

    final nitriteSeverity = _highSeverity(reading.nitritePpm, _nitriteWarn, _nitriteDanger);
    add(
      nitriteSeverity,
      'Nitrite',
      nitriteSeverity == AlertSeverity.danger
          ? 'Nitrite ${reading.nitritePpm.toStringAsFixed(2)} ppm is dangerous for fish.'
          : 'Nitrite is detectable. Check filtration and water quality.',
      reading.nitritePpm,
    );

    final nitrateSeverity = _highSeverity(reading.nitratePpm, _nitrateWarn, _nitrateDanger);
    add(
      nitrateSeverity,
      'Nitrate',
      nitrateSeverity == AlertSeverity.danger
          ? 'Nitrate ${reading.nitratePpm.toStringAsFixed(0)} ppm is high. Schedule a water change.'
          : 'Nitrate ${reading.nitratePpm.toStringAsFixed(0)} ppm is elevated.',
      reading.nitratePpm,
    );

    final status = alerts.any((a) => a.severity == AlertSeverity.danger)
        ? AlertSeverity.danger
        : alerts.isNotEmpty
            ? AlertSeverity.warning
            : AlertSeverity.safe;
    return ParameterEvaluation(status: status, alerts: alerts);
  }

  AlertSeverity _rangeSeverity(double value, double min, double max, double margin) {
    if (value < min || value > max) return AlertSeverity.danger;
    if (value < min + margin || value > max - margin) return AlertSeverity.warning;
    return AlertSeverity.safe;
  }

  AlertSeverity _highSeverity(double value, double warn, double danger) {
    if (value > danger) return AlertSeverity.danger;
    if (value > warn) return AlertSeverity.warning;
    return AlertSeverity.safe;
  }

  static String statusLabel(AlertSeverity severity) => switch (severity) {
        AlertSeverity.safe => 'Safe',
        AlertSeverity.warning => 'Caution',
        AlertSeverity.danger => 'Danger',
      };
}
