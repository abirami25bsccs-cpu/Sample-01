import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/compatibility/compatibility_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/parameters/parameters_screen.dart';
import 'features/schedules/schedules_screen.dart';
import 'models/alert_item.dart';
import 'models/maintenance_schedule.dart';
import 'models/tank.dart';
import 'models/water_reading.dart';
import 'services/aquapet_repository.dart';
import 'services/compatibility_checker.dart';
import 'services/parameter_evaluator.dart';
import 'widgets/tank_selector_sheet.dart';

class AquapetApp extends StatefulWidget {
  const AquapetApp({super.key, required this.repository});

  final AquapetRepository repository;

  @override
  State<AquapetApp> createState() => _AquapetAppState();
}

class _AquapetAppState extends State<AquapetApp> {
  ThemeMode _themeMode = ThemeMode.light;
  int _index = 0;

  late List<Tank> _tanks;
  late String _selectedTankId;
  late List<WaterReading> _readings;
  late List<MaintenanceSchedule> _schedules;

  final _evaluator = const ParameterEvaluator();
  final _checker = const CompatibilityChecker();

  Tank get _selectedTank => _tanks.firstWhere((t) => t.id == _selectedTankId);

  @override
  void initState() {
    super.initState();
    _tanks = widget.repository.loadTanks();
    _selectedTankId = widget.repository.selectedTankId() ?? _tanks.first.id;
    _reloadForTank();
  }

  void _reloadForTank() {
    _readings = widget.repository.loadReadings(_selectedTankId);
    _schedules = widget.repository.loadSchedules(_selectedTankId);
  }

  void _selectTank(String id) {
    setState(() {
      _selectedTankId = id;
      widget.repository.setSelectedTankId(id);
      _reloadForTank();
    });
  }

  Future<void> _addTank(TankDraft draft) async {
    final tank = await widget.repository.addTank(
      name: draft.name,
      volumeLiters: draft.volumeLiters,
      waterType: draft.waterType,
      minPh: draft.minPh,
      maxPh: draft.maxPh,
      minTempC: draft.minTempC,
      maxTempC: draft.maxTempC,
    );
    setState(() {
      _tanks = widget.repository.loadTanks();
      _selectedTankId = tank.id;
      _reloadForTank();
    });
  }

  Future<void> _addReading(WaterReading reading) async {
    await widget.repository.addReading(reading);
    setState(_reloadForTank);
  }

  Future<void> _addSchedule(MaintenanceSchedule schedule) async {
    await widget.repository.addSchedule(schedule);
    setState(_reloadForTank);
  }

  Future<void> _completeSchedule(String id) async {
    await widget.repository.completeSchedule(id);
    setState(_reloadForTank);
  }

  Future<void> _deleteSchedule(String id) async {
    await widget.repository.deleteSchedule(id);
    setState(_reloadForTank);
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _openTankSelector() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => TankSelectorSheet(
        tanks: _tanks,
        selectedTankId: _selectedTankId,
        onSelect: (id) {
          Navigator.of(context).pop();
          _selectTank(id);
        },
        onAdd: (draft) async {
          await _addTank(draft);
          if (context.mounted) Navigator.of(context).pop();
        },
      ),
    );
  }

  List<AlertItem> get _activeAlerts {
    if (_readings.isEmpty) return const [];
    return _evaluator.evaluate(_readings.first, _selectedTank).alerts;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        tank: _selectedTank,
        readings: _readings,
        schedules: _schedules,
        alerts: _activeAlerts,
        evaluator: _evaluator,
        onOpenParameters: () => setState(() => _index = 1),
        onOpenSchedules: () => setState(() => _index = 2),
      ),
      ParametersScreen(
        tank: _selectedTank,
        readings: _readings,
        evaluator: _evaluator,
        onAddReading: _addReading,
      ),
      SchedulesScreen(
        tank: _selectedTank,
        schedules: _schedules,
        onAdd: _addSchedule,
        onComplete: _completeSchedule,
        onDelete: _deleteSchedule,
      ),
      CompatibilityScreen(
        tank: _selectedTank,
        checker: _checker,
      ),
    ];

    return MaterialApp(
      title: 'Aquapet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        appBar: AppBar(
          titleSpacing: 20,
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/logo.jpg',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aquapet',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      _selectedTank.name,
                      style: Theme.of(context).textTheme.labelMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Switch tank',
              onPressed: _openTankSelector,
              icon: const Icon(Icons.water_damage_outlined),
            ),
            IconButton(
              tooltip: _themeMode == ThemeMode.light
                  ? 'Switch to dark mode'
                  : 'Switch to light mode',
              onPressed: _toggleTheme,
              icon: Icon(
                _themeMode == ThemeMode.light
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(
              key: ValueKey('tab-$_index-${_selectedTank.id}'),
              child: pages[_index],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.science_outlined),
              selectedIcon: Icon(Icons.science_rounded),
              label: 'Parameters',
            ),
            NavigationDestination(
              icon: Icon(Icons.schedule_outlined),
              selectedIcon: Icon(Icons.schedule_rounded),
              label: 'Schedules',
            ),
            NavigationDestination(
              icon: Icon(Icons.set_meal_outlined),
              selectedIcon: Icon(Icons.set_meal_rounded),
              label: 'Compatibility',
            ),
          ],
        ),
      ),
    );
  }
}

class TankDraft {
  const TankDraft({
    required this.name,
    required this.volumeLiters,
    required this.waterType,
    required this.minPh,
    required this.maxPh,
    required this.minTempC,
    required this.maxTempC,
  });

  final String name;
  final double volumeLiters;
  final WaterType waterType;
  final double minPh;
  final double maxPh;
  final double minTempC;
  final double maxTempC;
}
