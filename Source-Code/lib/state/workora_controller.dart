import 'package:material_ui/material_ui.dart';

import '../data/models/app_settings.dart';
import '../data/storage/local_storage_service.dart';

/// Central state controller for Workora.
class WorkoraController extends ChangeNotifier {
  WorkoraController({required this.storage});

  final LocalStorageService storage;
  AppSettings _settings = const AppSettings();

  ThemeMode get themeMode => _settings.themeMode;

  void setThemeMode(ThemeMode mode) {
    _settings = AppSettings(
      themeMode: mode,
      defaultFocusMinutes: _settings.defaultFocusMinutes,
      hasSeededDemoData: _settings.hasSeededDemoData,
    );
    notifyListeners();
  }
}
