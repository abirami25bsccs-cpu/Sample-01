# Implementation Plan — Aquapet

## 1. Goal
Build **Aquapet**, an offline-first Flutter mobile application for fish keepers to:
- Track key water parameters (**pH**, **ammonia**, **nitrite**, **nitrate**, and **temperature**) per tank.
- Schedule recurring **partial water changes** and **feeding** routines with overdue tracking.
- Receive immediate, clear **alerts** when water readings enter caution or dangerous ranges.
- Use an offline **Fish Compatibility Checker** to verify whether selected species can safely share a tank (checking temperament, fin-nipping risk, tank size, and shared pH/temperature ranges).

Outcome: Fish keepers maintain healthy aquariums by spotting dangerous water quality trends early and avoiding harmful species combinations.

---

## 2. Screens & Bottom Navigation

The app uses a Material 3 `NavigationBar` with **4 primary destinations**:

1. **Dashboard** (`lib/features/dashboard/dashboard_screen.dart`) — Tank health summary, active dangerous-reading alerts, latest water readings, and next due maintenance tasks.
2. **Parameters** (`lib/features/parameters/parameters_screen.dart`) — Log pH, ammonia, nitrite, nitrate, and temperature readings; view historical entries and safety-threshold badges.
3. **Schedules** (`lib/features/schedules/schedules_screen.dart`) — Manage recurring partial water change and feeding schedules, mark tasks complete, and highlight overdue items.
4. **Compatibility** (`lib/features/compatibility/compatibility_screen.dart`) — Pick 2+ fish species from the offline catalog to evaluate tankmate compatibility, shared parameter overlap, and behavioral warnings.

Supporting UI:
- **Tank Selector Sheet** (`lib/widgets/tank_selector_sheet.dart`) — Switch between tanks or add a new tank (volume, water type, target ranges).
- **Theme Toggle** — Quick light/dark mode switch in the top app bar.

---

## 3. Data Model & Offline-First Persistence

### Models (`lib/models/`)
- `Tank`: `id`, `name`, `volumeLiters`, `waterType` (`freshwater` | `saltwater`), `minPh`, `maxPh`, `minTempC`, `maxTempC`
- `WaterReading`: `id`, `tankId`, `timestamp`, `ph`, `ammoniaPpm`, `nitritePpm`, `nitratePpm`, `temperatureC`, `notes`
- `MaintenanceSchedule`: `id`, `tankId`, `title`, `type` (`waterChange` | `feeding`), `intervalHours`, `nextDueAt`, `lastCompletedAt`, `isEnabled`
- `FishSpecies`: `id`, `commonName`, `scientificName`, `minPh`, `maxPh`, `minTempC`, `maxTempC`, `minTankLiters`, `temperament` (`peaceful` | `semiAggressive` | `aggressive`), `finNipper`, `incompatibleTags`
- `AlertItem`: `id`, `tankId`, `severity` (`warning` | `danger`), `parameter`, `message`, `readingValue`

### Persistence Approach
- **Offline-first** using `shared_preferences` storing JSON-serialized tanks, readings, and schedules behind `AquapetRepository` (`lib/services/aquapet_repository.dart`).
- Bundled offline **Species Catalog** (`lib/core/constants/species_catalog.dart`) with 15+ common aquarium species so the compatibility checker works immediately without network access.
- First-launch seed data creates a default tank with sample readings and schedules so every screen is meaningful out of the box.

---

## 4. Theme & Folder Structure (`Source-Code/lib/`)

### Theme (`lib/core/theme/app_theme.dart`)
- **Material 3** (`useMaterial3: true`)
- Seed color: Aquatic Teal-Blue (`Color(0xFF0077B6)`)
- Full **Light** and **Dark** `ThemeData` with semantic status colors for Safe (green), Caution (amber), and Danger (red).

### `lib/` Structure
```text
lib/
  main.dart
  app.dart
  core/
    constants/
      species_catalog.dart
    theme/
      app_theme.dart
  models/
    alert_item.dart
    fish_species.dart
    maintenance_schedule.dart
    tank.dart
    water_reading.dart
  services/
    aquapet_repository.dart
    compatibility_checker.dart
    parameter_evaluator.dart
  features/
    compatibility/
      compatibility_screen.dart
    dashboard/
      dashboard_screen.dart
    parameters/
      parameters_screen.dart
    schedules/
      schedules_screen.dart
  widgets/
    alert_banner.dart
    reading_card.dart
    tank_selector_sheet.dart
```

---

## 5. Milestones & Screenshots

| Milestone | Scope & Deliverables | Screenshot |
| :--- | :--- | :--- |
| **M1** | App shell, Material 3 light/dark theme, 4-tab `NavigationBar`, domain models, `ParameterEvaluator` & `CompatibilityChecker` logic + unit tests | `assets/screenshots/01-dashboard-shell.png` |
| **M2** | Offline `AquapetRepository` (`shared_preferences`), seeded tank/species data, `TankSelectorSheet` (switch/add tanks) | `assets/screenshots/02-tank-overview.png` |
| **M3** | **Parameters** screen: log pH, ammonia, nitrite, nitrate, temperature; history list & danger/caution alert evaluation | `assets/screenshots/03-water-parameters.png` |
| **M4** | **Schedules** screen: create/complete/reschedule partial water changes & feeding tasks with overdue indicators | `assets/screenshots/04-schedules.png` |
| **M5** | **Compatibility** screen: multi-species picker, Safe/Caution/Incompatible verdict, pH/temp overlap & aggression warnings | `assets/screenshots/05-compatibility-checker.png` |
| **M6** | **Dashboard** aggregation (health status, active danger alerts, next due tasks), dark mode & widget tests polish | `assets/screenshots/06-dashboard-complete.png` |

---

## 6. Verification Per Milestone
At the end of every milestone (M1–M6):
1. Run `flutter analyze` inside `Source-Code/` -> must report **0 errors**.
2. Run `flutter test` inside `Source-Code/` -> all unit and widget tests must **pass**.
3. Run `flutter run -d chrome --web-port=8080` and capture the milestone screenshot into `assets/screenshots/`.
4. Commit via `commit-progression-changelog-builder` (2 commits per checkpoint: feature commit + `docs(changelog)` commit) and push to `origin`.

---

## 7. Risks & Open Questions
- **Toolchain availability**: During Step 1 audit, `flutter`, `python`, and `adb` were not on `PATH` in this environment. Flutter SDK (and Chrome/Android SDK for screenshots and APK/AAB builds) must be available on `PATH` before Step 3–5 execution.
- **Repository nesting**: `Source-Code/`, `assets/`, `setup/`, and `CHANGELOG.md` live inside `test-application/` (which has its own `.git` pointing to `Common-Template.git`), while the outer workspace `d:/mobile-app/Sample-01/` points to `Sample-01.git`. Confirm which remote/repo should receive the progression commits before Step 3 push.
