import 'package:material_ui/material_ui.dart';

/// Persisted application preferences for Workora.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultFocusMinutes = 25,
    this.hasSeededDemoData = false,
  });

  final ThemeMode themeMode;
  final int defaultFocusMinutes;
  final bool hasSeededDemoData;
}
