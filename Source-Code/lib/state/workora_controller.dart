import 'package:material_ui/material_ui.dart';

import '../data/models/app_settings.dart';
import '../data/storage/local_storage_service.dart';

/// Central state controller for Workora.
class WorkoraController extends ChangeNotifier {
  WorkoraController({required this.storage});

  final LocalStorageService storage;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;

  /// Loads persisted user preferences from local storage.
  Future<void> init() async {
    _settings = await storage.loadSettings();
    notifyListeners();
  }

  /// Updates and persists the selected [ThemeMode].
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await storage.saveSettings(_settings);
  }
}
