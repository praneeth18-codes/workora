# Repository Audit — Common-Template

- **Audit date (IST):** 2026-12-24
- **Repository path:** `Common-Template/`
- **App code status:** No application code modified; no keylogger configured, built, or run.

---

## 1. Files-Only Tree

Filtered to files only, excluding `.dart_tool/`, `build/`, `.idea/`, `*.iml`, and `android/local.properties`.

> Note: On disk the source directory is capitalized as `Source-Code/` (Windows paths are case-insensitive, so `source-code/` resolves to `Source-Code/`).

### `Source-Code/`
```text
Source-Code/README.md
```

### `apk/`
```text
apk/README.md
```

### `setup/`
```text
setup/.agents/skills/commit-progression-changelog-builder/SKILL.md
setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py
setup/AGENTS.md
setup/COMMIT_COMMAND.md
setup/keylogger/README.md
setup/keylogger/Windows/build.ps1
setup/keylogger/Windows/check.ps1
setup/keylogger/Windows/klog_main.cpp
setup/keylogger/Windows/klog_main.exe
setup/keylogger/Windows/logs/.gitkeep
setup/keylogger/Windows/logs/2026-12-24__11-35-14.log
setup/keylogger/Windows/run.ps1
setup/README.md
```

*(Local-only gitignored files present inside `setup/`: `setup/keylogger/Windows/klog_main.exe` and `setup/keylogger/Windows/logs/2026-12-24__11-35-14.log`. Neither is tracked by Git. No keylogger was configured, built, or run during this audit.)*

### Additional root context (`assets/`)
```text
assets/README.md
assets/screenshots/.gitkeep
```

---

## 2. Toolchain Check

| Tool | Status (`PATH`) | Real Result & Notes |
|---|---|---|
| **Flutter** | **MISSING** (not on `PATH`) | Not in User or Machine `PATH`. SDK exists at `C:\src\flutter\bin\flutter.bat` — **Flutter 3.50.3** (channel `stable`, revision `493b58a7f9`, Dart `3.14.3`, DevTools `2.61.0`). Add `C:\src\flutter\bin` to `PATH` before running `flutter` directly. |
| **Dart** | **MISSING** (not on `PATH`) | Not in `PATH`; bundled with Flutter SDK at `C:\src\flutter\bin\dart.bat` (Dart `3.14.3`). |
| **Git** | **PASS** | `git version 2.56.1.windows.2` at `C:\Program Files\Git\cmd\git.exe`. |
| **Python (`python` / `py`)** | **MISSING** | `python` resolves to the 0-byte Microsoft Store stub (`C:\Users\Praneeth\AppData\Local\Microsoft\WindowsApps\python.exe`); `py` is not found. Working interpreters exist separately: `python3.15.exe` (**Python 3.15.3**) at `C:\Users\Praneeth\.local\bin\python3.15.exe` (on `PATH`), and **Python 3.14.4** bundled with Thonny at `C:\Users\Praneeth\AppData\Local\Programs\Thonny\python.exe`. |
| **ADB** | **MISSING** (not on `PATH`) | Not in `PATH`. Binary exists at `C:\Users\Praneeth\AppData\Local\Android\Sdk\platform-tools\adb.exe` — **Android Debug Bridge 1.0.41** (`Version 37.0.3-16887417`). `adb devices` returned **0 attached devices**. Add `%LOCALAPPDATA%\Android\Sdk\platform-tools` to `PATH`. |
| **Java** | **MISSING** | `java` not found on `PATH`. |
| **OpenCode CLI** | **PASS** | Installed via npm as `opencode-ai@1.19.6` (`C:\Users\Praneeth\AppData\Roaming\npm\opencode.ps1`). Verified version `1.19.6` (note: running in a sandboxed session without write access to `%USERPROFILE%\.config\opencode` raises `EPERM`; passing `XDG_CONFIG_HOME` works). |
| **OpenCode global config** | **MISSING** | `C:\Users\Praneeth\.config\opencode` does not exist. |
| **OpenCode repo config (`opencode.json`)** | **PASS** | Valid JSON matching `https://opencode.ai/config.json`. |

---

## 3. Template Wiring & Files Check

| File / Path | Status | Verification Details |
|---|---|---|
| `opencode.json` | **PASS** | Valid JSON; `skills: ["./setup/.agents/skills"]`, `instructions: ["setup/AGENTS.md"]`, `commands.commit.template: "{file:setup/COMMIT_COMMAND.md}"`. All referenced paths exist. |
| `setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` | **PASS** | Present and readable. |
| `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py` | **PASS** | Present. |
| `setup/AGENTS.md` | **PASS** | Present; documents mandatory two-commit changelog workflow. |
| `setup/COMMIT_COMMAND.md` | **PASS** | Present; referenced by `/commit` in `opencode.json`. |
| `setup/keylogger/Windows/logs/.gitkeep` | **PASS** | Present and tracked by Git. |
| `PROMPT.md` | **PASS** | Present at repo root. |
| `CHANGELOG.md` | **PASS** | Present at repo root; latest documented entry before this audit is `a2b4a70`. |
| `.gitignore` | **PASS** | Ignores `.dart_tool/`, `build/`, `.idea/`, `*.iml`, `android/local.properties`, `*.log` (except `.gitkeep`), and keylogger binaries. |
| `Source-Code/` Flutter project | **MISSING** | Contains only `Source-Code/README.md` (not yet scaffolded with `flutter create`). |
| `apk/` release artifacts | **MISSING** | Contains only `apk/README.md` (expected prior to Step 5 release build). |
| `assets/screenshots/` images | **MISSING** | Contains only `.gitkeep` (expected prior to milestone screenshots). |

---

## 4. Git Repository State (Pre-Audit)

| Check | Result |
|---|---|
| **Current branch** | `main` (tracking `origin/main`) |
| **HEAD commit** | `0bc95d4` — `Merge remote-tracking branch 'origin/main'` |
| **Origin remote (fetch)** | `https://github.com/SOCS-Elite-WR-2027/Common-Template.git` |
| **Origin remote (push)** | `https://github.com/SOCS-Elite-WR-2027/Common-Template.git` |
| **Staged files** | None |
| **Uncommitted changes** | None (working tree clean) |
| **Ignored local files** | `setup/keylogger/Windows/klog_main.exe`, `setup/keylogger/Windows/logs/2026-12-24__11-35-14.log` |

Recent commit history:
```text
0bc95d4 Merge remote-tracking branch 'origin/main'
1c1c08b Initial commit
85e0a69 docs(changelog): record progression for a2b4a70
a2b4a70 chore(template): single-copy agent layout and 5-step build prompt
57bde24 docs(changelog): record progression for a46535e
```

---

## 5. Keylogger Safety Note

Per instruction, **no keylogger was configured, built, or run** during this audit. Only directory presence and `git status --ignored` state were inspected. No keylogger log content was read or generated.

---

## 6. Recommended Fixes Before App Work

1. Add `C:\src\flutter\bin` to `PATH` so `flutter` and `dart` work directly from terminals.
2. Add `%LOCALAPPDATA%\Android\Sdk\platform-tools` to `PATH` so `adb` works directly from terminals.
3. Either install Python (with `python` / `py` launcher) or invoke `python3.15` when running `update_changelog.py`.
4. Install/configure Java (JDK) if required for Android builds.
5. Create `C:\Users\Praneeth\.config\opencode` (or run `opencode` once outside a restricted sandbox) if global OpenCode configuration is needed.
