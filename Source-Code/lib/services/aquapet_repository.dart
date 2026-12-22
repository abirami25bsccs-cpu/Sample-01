import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/maintenance_schedule.dart';
import '../models/tank.dart';
import '../models/water_reading.dart';

class AquapetRepository {
  AquapetRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _tanksKey = 'aquapet.tanks';
  static const _readingsKey = 'aquapet.readings';
  static const _schedulesKey = 'aquapet.schedules';
  static const _selectedTankKey = 'aquapet.selectedTankId';

  static Future<AquapetRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    final repo = AquapetRepository(prefs);
    await repo._ensureSeeded();
    return repo;
  }

  Future<void> _ensureSeeded() async {
    if (_prefs.containsKey(_tanksKey)) return;
    final now = DateTime.now();
    final tank = Tank(
      id: _id(),
      name: 'Living Room Community',
      volumeLiters: 120,
      waterType: WaterType.freshwater,
      minPh: 6.6,
      maxPh: 7.4,
      minTempC: 24,
      maxTempC: 27,
    );
    final readings = <WaterReading>[
      WaterReading(
        id: _id(),
        tankId: tank.id,
        timestamp: now.subtract(const Duration(days: 2, hours: 3)),
        ph: 7.0,
        ammoniaPpm: 0.0,
        nitritePpm: 0.0,
        nitratePpm: 12,
        temperatureC: 25.5,
        notes: 'After routine check',
      ),
      WaterReading(
        id: _id(),
        tankId: tank.id,
        timestamp: now.subtract(const Duration(hours: 6)),
        ph: 6.8,
        ammoniaPpm: 0.1,
        nitritePpm: 0.0,
        nitratePpm: 18,
        temperatureC: 25.8,
        notes: 'Slight ammonia detected',
      ),
    ];
    final schedules = <MaintenanceSchedule>[
      MaintenanceSchedule(
        id: _id(),
        tankId: tank.id,
        title: 'Partial water change (25%)',
        type: ScheduleType.waterChange,
        intervalHours: 24 * 7,
        nextDueAt: now.add(const Duration(days: 2)),
        lastCompletedAt: now.subtract(const Duration(days: 5)),
      ),
      MaintenanceSchedule(
        id: _id(),
        tankId: tank.id,
        title: 'Morning feeding',
        type: ScheduleType.feeding,
        intervalHours: 24,
        nextDueAt: now.subtract(const Duration(hours: 1)),
        lastCompletedAt: now.subtract(const Duration(days: 1, hours: 1)),
      ),
      MaintenanceSchedule(
        id: _id(),
        tankId: tank.id,
        title: 'Evening feeding',
        type: ScheduleType.feeding,
        intervalHours: 24,
        nextDueAt: now.add(const Duration(hours: 8)),
        lastCompletedAt: now.subtract(const Duration(hours: 16)),
      ),
    ];
    await _saveTanks([tank]);
    await _saveReadings(readings);
    await _saveSchedules(schedules);
    await _prefs.setString(_selectedTankKey, tank.id);
  }

  List<Tank> loadTanks() {
    final raw = _prefs.getString(_tanksKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(Tank.fromJson).toList();
  }

  Future<void> _saveTanks(List<Tank> tanks) async {
    await _prefs.setString(
      _tanksKey,
      jsonEncode(tanks.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> _saveReadings(List<WaterReading> readings) async {
    await _prefs.setString(
      _readingsKey,
      jsonEncode(readings.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> _saveSchedules(List<MaintenanceSchedule> schedules) async {
    await _saveAllSchedules(schedules);
  }

  String? selectedTankId() => _prefs.getString(_selectedTankKey);

  Future<void> setSelectedTankId(String id) async {
    await _prefs.setString(_selectedTankKey, id);
  }

  Future<Tank> addTank({
    required String name,
    required double volumeLiters,
    required WaterType waterType,
    required double minPh,
    required double maxPh,
    required double minTempC,
    required double maxTempC,
  }) async {
    final tanks = loadTanks();
    final tank = Tank(
      id: _id(),
      name: name,
      volumeLiters: volumeLiters,
      waterType: waterType,
      minPh: minPh,
      maxPh: maxPh,
      minTempC: minTempC,
      maxTempC: maxTempC,
    );
    tanks.add(tank);
    await _saveTanks(tanks);
    await setSelectedTankId(tank.id);
    return tank;
  }

  List<WaterReading> loadReadings(String tankId) {
    final raw = _prefs.getString(_readingsKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final readings = list.map(WaterReading.fromJson).where((r) => r.tankId == tankId).toList();
    readings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return readings;
  }

  Future<void> addReading(WaterReading reading) async {
    final raw = _prefs.getString(_readingsKey);
    final list = raw == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    list.add(reading.toJson());
    await _prefs.setString(_readingsKey, jsonEncode(list));
  }

  List<MaintenanceSchedule> loadSchedules(String tankId) {
    final raw = _prefs.getString(_schedulesKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final items = list
        .map(MaintenanceSchedule.fromJson)
        .where((s) => s.tankId == tankId)
        .toList();
    items.sort((a, b) => a.nextDueAt.compareTo(b.nextDueAt));
    return items;
  }

  Future<void> _saveAllSchedules(List<MaintenanceSchedule> schedules) async {
    await _prefs.setString(
      _schedulesKey,
      jsonEncode(schedules.map((s) => s.toJson()).toList()),
    );
  }

  List<MaintenanceSchedule> _loadAllSchedules() {
    final raw = _prefs.getString(_schedulesKey);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(MaintenanceSchedule.fromJson).toList();
  }

  Future<void> addSchedule(MaintenanceSchedule schedule) async {
    final all = _loadAllSchedules();
    all.add(schedule);
    await _saveAllSchedules(all);
  }

  Future<void> completeSchedule(String scheduleId) async {
    final all = _loadAllSchedules();
    final now = DateTime.now();
    final updated = all.map((s) {
      if (s.id != scheduleId) return s;
      return s.copyWith(
        lastCompletedAt: now,
        nextDueAt: now.add(Duration(hours: s.intervalHours)),
      );
    }).toList();
    await _saveAllSchedules(updated);
  }

  Future<void> deleteSchedule(String scheduleId) async {
    final all = _loadAllSchedules()..removeWhere((s) => s.id == scheduleId);
    await _saveAllSchedules(all);
  }

  static String newId() => _id();

  static String _id() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final rand = Random().nextInt(0xFFFF).toRadixString(16);
    return '${now.toRadixString(16)}$rand';
  }
}
