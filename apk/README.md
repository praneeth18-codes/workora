# apk/

Release APKs and AABs are copied here after a build. Large binaries (`*.apk`, `*.aab`) are excluded from Git via `.gitignore` — do not commit them unless explicitly required.

## Build & Copy Commands

From `Source-Code/`:

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\workora-1.0.0.apk -Force

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\workora-1.0.0.aab -Force
```

## Install on a Connected Device

```powershell
adb install -r apk\workora-1.0.0.apk
# or from Source-Code/:
flutter install
```

Release builds currently use the Flutter debug signing config. Configure a production keystore before publishing to a store.
