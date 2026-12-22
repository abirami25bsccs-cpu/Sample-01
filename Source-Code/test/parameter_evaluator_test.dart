import 'package:aquapet/models/alert_item.dart';
import 'package:aquapet/models/tank.dart';
import 'package:aquapet/models/water_reading.dart';
import 'package:aquapet/services/parameter_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const evaluator = ParameterEvaluator();
  const tank = Tank(
    id: 't1',
    name: 'Test Tank',
    volumeLiters: 100,
    waterType: WaterType.freshwater,
    minPh: 6.5,
    maxPh: 7.5,
    minTempC: 24,
    maxTempC: 27,
  );

  WaterReading reading({
    double ph = 7.0,
    double ammonia = 0.0,
    double nitrite = 0.0,
    double nitrate = 10,
    double temp = 25,
  }) {
    return WaterReading(
      id: 'r1',
      tankId: 't1',
      timestamp: DateTime(2026, 1, 1),
      ph: ph,
      ammoniaPpm: ammonia,
      nitritePpm: nitrite,
      nitratePpm: nitrate,
      temperatureC: temp,
    );
  }

  test('flags safe reading as safe', () {
    final result = evaluator.evaluate(reading(), tank);
    expect(result.status, AlertSeverity.safe);
    expect(result.alerts, isEmpty);
  });

  test('flags high ammonia as danger', () {
    final result = evaluator.evaluate(reading(ammonia: 0.5), tank);
    expect(result.status, AlertSeverity.danger);
    expect(result.alerts.any((a) => a.parameter == 'Ammonia'), isTrue);
  });

  test('flags out-of-range pH as danger', () {
    final result = evaluator.evaluate(reading(ph: 8.2), tank);
    expect(result.status, AlertSeverity.danger);
    expect(result.alerts.any((a) => a.parameter == 'pH'), isTrue);
  });

  test('flags elevated nitrate as warning', () {
    final result = evaluator.evaluate(reading(nitrate: 30), tank);
    expect(result.status, AlertSeverity.warning);
    expect(result.alerts.any((a) => a.parameter == 'Nitrate'), isTrue);
  });
}
