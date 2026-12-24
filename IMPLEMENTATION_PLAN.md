# Implementation Plan — Workora

## 1. Goal & User Outcomes

- **App Name:** Workora (`com.example.workora`)
- **Statement:** Workora is an offline-first personal work and focus companion built with Flutter for individuals who want to plan daily priorities, organize tasks by project, run distraction-free focus sessions, and track daily progress without accounts or cloud lock-in.
- **User Outcomes (What "Done" Looks Like):**
  - Opening the app immediately lands on a clean **Today** dashboard showing daily progress, active focus status, and prioritized tasks—with zero login wall.
  - Users can create, edit, filter, complete, and organize tasks into projects completely offline, with changes persisting across app restarts on both Android and Web.
  - Users can start, pause, reset, and log Pomodoro-style focus sessions linked to tasks, and review completed work streaks/totals.
  - Users can switch between Material 3 Light, Dark, and System themes and manage local data (export/reset sample data) from Settings.
- **Authentication Policy:** **No login** unless a real product need emerges (such as multi-device cloud sync). All data lives locally on the device.

---

## 2. Screens & Bottom Navigation

Workora uses a Material 3 `NavigationBar` with 4 top-level destinations:

| Tab | Icon (M3) | Screen | One-Line Purpose |
|---|---|---|---|
| 1 | `today_outlined` / `today` | **TodayScreen** | Daily command center showing greeting, completion ring/progress, quick-add task, and today's priority tasks. |
| 2 | `checklist_outlined` / `checklist` | **TasksScreen** | Full task & project organizer with search, status/priority/project filters, and task creation/edit bottom sheet. |
| 3 | `timer_outlined` / `timer` | **FocusScreen** | Distraction-free focus timer (25/50 min presets + custom), task binding, and recent session log. |
| 4 | `settings_outlined` / `settings` | **SettingsScreen** | Appearance (Light / Dark / System theme), default focus duration, local storage summary, and data reset/seed controls. |

Secondary modal/sheet views (no extra bottom nav tabs):
- **TaskEditorSheet:** Modal bottom sheet for creating or editing a task (title, notes, project, priority, due date).
- **ProjectManagerDialog:** Lightweight dialog/sheet to add or remove custom project tags.

---

## 3. Data Model & Offline-First Persistence

### Core Entities

1. **`WorkProject`**
   - `id`: `String` (UUID/timestamp key)
   - `name`: `String` (e.g., `"General"`, `"Design"`, `"Engineering"`)
   - `colorValue`: `int` (ARGB color int for project badge)
   - `createdAt`: `DateTime`

2. **`WorkTask`**
   - `id`: `String`
   - `title`: `String`
   - `notes`: `String`
   - `projectId`: `String` (references `WorkProject.id`)
   - `priority`: `TaskPriority` enum (`low`, `medium`, `high`)
   - `isCompleted`: `bool`
   - `dueDate`: `DateTime?`
   - `createdAt`: `DateTime`
   - `completedAt`: `DateTime?`

3. **`FocusSession`**
   - `id`: `String`
   - `taskId`: `String?` (optional linked `WorkTask.id`)
   - `durationMinutes`: `int`
   - `completedAt`: `DateTime`

4. **`AppSettings`**
   - `themeMode`: `ThemeMode` (`system`, `light`, `dark`)
   - `defaultFocusMinutes`: `int` (default `25`)
   - `hasSeededDemoData`: `bool`

### Offline-First Persistence Approach
- **Storage Engine:** `shared_preferences` storing versioned JSON payloads (`workora_tasks_v1`, `workora_projects_v1`, `workora_sessions_v1`, `workora_settings_v1`) behind an abstract `LocalStorageService` repository interface.
- **Why `shared_preferences` + JSON:** Works identically out-of-the-box on **Android** and **Flutter Web (Chrome)** without native SQLite/WASM configuration, ensuring reliable offline-first persistence and smooth screenshot verification on Chrome.
- **State Management:** Flutter built-in `ChangeNotifier` + `ListenableBuilder` / `AnimatedBuilder` (or lightweight `WorkoraController` injected at the root) to keep dependencies minimal, testable, and fast.
- **First-Run Experience:** Seeds 3 starter projects and 4 sample tasks on first launch (only when `hasSeededDemoData` is false) so the app feels immediately useful while remaining 100% editable/clearable.

---

## 4. Material 3 Theme (Light + Dark)

- **Design System:** `useMaterial3: true` with `ColorScheme.fromSeed(seedColor: Color(0xFF2563EB))` (Indigo/Cobalt productivity palette) for both `Brightness.light` and `Brightness.dark`.
- **Light Theme:** Crisp off-white surface (`#F8FAFC`), elevated white cards (`#FFFFFF`), high-contrast slate text, subtle `1px` outline borders.
- **Dark Theme:** Deep slate surface (`#0F172A`), elevated card containers (`#1E293B`), soft indigo accents, comfortable contrast without pure-black harshness.
- **Components:** Rounded `16dp` cards, `NavigationBar` with M3 indicator pill, `FloatingActionButton` on task/today views, priority chips (`High`, `Medium`, `Low`), and clean tabular numerals for the focus timer.

---

## 5. `lib/` Folder-by-Folder Structure

```text
Source-Code/lib/
├── main.dart                          # App entry point, storage init, root controller wiring
├── app.dart                           # MaterialApp with M3 light/dark ThemeData & ThemeMode
├── core/
│   ├── theme/
│   │   └── app_theme.dart             # Material 3 light & dark ColorScheme, typography, card/input themes
│   └── utils/
│       └── date_utils.dart            # Today/overdue formatting & duration helpers
├── data/
│   ├── models/
│   │   ├── work_project.dart          # WorkProject model + JSON serialization
│   │   ├── work_task.dart             # WorkTask model, TaskPriority enum + JSON serialization
│   │   ├── focus_session.dart         # FocusSession model + JSON serialization
│   │   └── app_settings.dart          # AppSettings model + JSON serialization
│   └── storage/
│       ├── local_storage_service.dart # Abstract storage interface + SharedPreferences implementation
│       └── seed_data.dart             # Initial offline sample projects & tasks
├── state/
│   └── workora_controller.dart        # ChangeNotifier managing tasks, projects, focus timer & settings
├── ui/
│   ├── shell/
│   │   └── app_shell.dart             # Scaffold + M3 NavigationBar (4 tabs)
│   ├── screens/
│   │   ├── today_screen.dart          # Today dashboard (progress summary, quick add, priority list)
│   │   ├── tasks_screen.dart          # Task & project organizer (search, filters, task list)
│   │   ├── focus_screen.dart          # Focus timer, presets, linked task selector, session history
│   │   └── settings_screen.dart       # Theme switcher, focus defaults, local data management
│   └── widgets/
│       ├── task_card.dart             # Reusable task row with checkbox, priority chip, project badge
│       ├── task_editor_sheet.dart     # Modal bottom sheet to add/edit tasks
│       └── progress_summary_card.dart # Daily completion & focus minutes summary card
```

---

## 6. Milestones (M1 – M6) & Screenshot Targets

| Milestone | Scope & Deliverables | Screenshot Target | Verification |
|---|---|---|---|
| **M1 — Foundation & M3 Shell** | Material 3 Light/Dark theme (`app_theme.dart`), 4-tab `NavigationBar` shell (`app_shell.dart`), placeholder screens, and app branding for Workora. | `assets/screenshots/01-m1-shell.png` | `flutter analyze` (0 errors) & `flutter test` (widget test for 4 nav tabs) |
| **M2 — Offline Models & Storage** | `WorkTask`, `WorkProject`, `FocusSession`, `AppSettings` models, `LocalStorageService` (`shared_preferences`), `seed_data.dart`, and `WorkoraController` unit tests. | `assets/screenshots/02-m2-today-seeded.png` | `flutter analyze` & `flutter test` (model JSON round-trip + controller tests) |
| **M3 — Today Dashboard & Quick Capture** | Full `TodayScreen` with `ProgressSummaryCard`, today's prioritized tasks, completion toggling, and `TaskEditorSheet` for creating/editing tasks. | `assets/screenshots/03-m3-today-dashboard.png` | `flutter analyze` & `flutter test` (create/toggle task widget & controller tests) |
| **M4 — Tasks & Project Organizer** | Full `TasksScreen` with search bar, status filter (`All` / `Active` / `Done`), priority & project filter chips, delete/undo snackbar, and project creation. | `assets/screenshots/04-m4-tasks-organizer.png` | `flutter analyze` & `flutter test` (filter & search tests) |
| **M5 — Focus Timer & Session Log** | Full `FocusScreen` with countdown timer (start/pause/reset), duration presets (15/25/50 min), optional task binding, and persisted `FocusSession` history. | `assets/screenshots/05-m5-focus-timer.png` | `flutter analyze` & `flutter test` (timer state & session logging tests) |
| **M6 — Settings, Dark Mode & Polish** | Full `SettingsScreen` with persisted Light/Dark/System theme toggle, default focus duration, local data stats, clear/re-seed option, and responsive layout polish. | `assets/screenshots/06-m6-settings-dark.png` | `flutter analyze` & `flutter test` (theme toggle & persistence tests) |

---

## 7. Verification & Checks at Every Milestone

1. Run `flutter analyze` from `Source-Code/` — must report **0 errors** (and clean warnings).
2. Run `flutter test` from `Source-Code/` — all unit and widget tests must pass.
3. Run `flutter run -d chrome --web-port=8080` from `Source-Code/` and capture a real screenshot into `assets/screenshots/NN-...png`.
4. Commit the milestone changes and update `CHANGELOG.md` via the two-commit progression workflow.

---

## 8. Risks & Open Questions

- **Toolchain `PATH` Configuration (from Audit):** `flutter` (`C:\src\flutter\bin\flutter.bat`) and `adb` (`%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`) are installed on disk but not currently on `PATH`. Java (JDK) was also missing on `PATH`, which will be needed in Step 5 for `flutter build apk --release` and `flutter build appbundle --release`.
- **Android Build Environment:** If JDK / Android SDK licenses are not yet configured, Web (`chrome`) verification will still work for M1–M6, while Android APK/AAB builds in Step 5 will require JDK + Android SDK setup.
- **Persistence Choice:** Using `shared_preferences` JSON storage keeps Android and Web identical and dependency-light; if the dataset ever grows to thousands of tasks, migrating `LocalStorageService` to `sqflite`/`drift` later is isolated behind the repository interface.
- **No Login Scope:** No authentication is included. If cloud sync or team workspaces are requested later, an optional auth/sync layer can be added without rewriting the local models.
