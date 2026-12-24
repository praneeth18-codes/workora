# Workora

**Application Name:** Workora  
**Application ID:** `com.example.workora`  
**Platforms:** Android & Web (Flutter Material 3)  
**Repository:** `https://github.com/praneeth18-codes/workora.git`

Workora is an offline-first workplace rights learning, practice quiz, and reference companion. It provides general educational information with clear reminders to check applicable local law, and requires **no login** or network connection.

---

## Features & End Users

- **End Users:** Workers, students, and early-career professionals looking for plain-language explanations of workplace terms, pay records, safety, and rest/leave concepts.
- **Home Dashboard:** Purpose statement, Featured Learning Topic, Continue Learning area, Saved Topics, local Progress Summary (`Completed Topics`, `Quiz Attempts`, `Last Score`, confirmed `Reset Progress`), and Navigation Shortcuts.
- **Learn Catalog & Topic Details:** Searchable catalog with `#category` and `Saved` filters, loading/empty states, plain-language explanations, practical examples, key takeaways, bookmarking, completion tracking, and an **Educational Information — Not Legal Advice** banner.
- **Practice Quiz:** Progress indicator (`Question X of Y`), accessible `RadioGroup`/`RadioListTile` options, `Submit Answer`/`Next Question`/`Finish Quiz`, live-region feedback, completion score summary, missed-question explanations with `Review: <topic>` links, and `Retake Quiz`.
- **Reference & About:** Browsable concepts, practical next-step reminders, retained source metadata, jurisdiction-aware banner, and `About & Content Info` (version `1.0.0`, reviewed `2026-12-24`, limitations, local verification steps).
- **App-Wide Search:** `WorkoraSearchDelegate` matching topic titles, summaries, tags, and reference/source terms.
- **Settings & Accessibility:** `System` / `Light` / `Dark` theme persistence, `1.6x` text-scaling support, `>= 48dp` touch targets, high-contrast Material 3 themes, local-storage transparency, and confirmed reset.

---

## Technical Flow & Offline Behavior

- **Architecture:** `WorkoraApp` → `AppShell` (responsive `NavigationBar` < 640px, `NavigationRail` >= 640px) → `WorkoraController` (`ChangeNotifier`) → `LocalLearningContentRepository` + `WorkoraPreferencesRepository` → `SharedPreferencesStorageService`.
- **Offline-First:** All educational topics (`SeedData.defaultRightsTopics()`) and quiz questions (`SeedData.defaultQuizQuestions()`) are bundled locally. User preferences (`themeMode`), `savedTopicIds`, `completedTopicIds`, and minimal quiz stats (`attempts`, `lastScore`, `lastTotal`) are persisted locally via `shared_preferences` with `try/catch` fallbacks. No remote APIs or personal-data collection exist.

---

## Setup, Run & Test

From `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
flutter run   # on a connected Android device
```

### Verified Check Results (`Source-Code/`)
- `flutter analyze`: **No issues found!** (`2.8s`)
- `flutter test`: **33/33 passed!** (`quiz_models_test.dart`, `repository_test.dart`, `rights_topic_test.dart`, `widget_test.dart`)

---

## Release APK / AAB & Artifacts

- **Debug APK (verified on disk):** `Source-Code/build/app/outputs/flutter-apk/app-debug.apk` (`163,425,444` bytes / ~155.85 MB)
- **Release APK / AAB (`apk/workora-1.0.0.apk`, `apk/workora-1.0.0.aab`):** Not generated on this machine because Windows Application Control / Smart App Control blocked `gen_snapshot.EXE` during `flutter build apk --release`. See [apk/README.md](apk/README.md) for build/copy commands once `C:\src\flutter` is excluded or built on CI.
- **Screenshots (`assets/screenshots/`):**
  - `assets/screenshots/01-app-shell.png` (59,631 bytes)
  - `assets/screenshots/02-theme-accessibility.png` (77,415 bytes)
