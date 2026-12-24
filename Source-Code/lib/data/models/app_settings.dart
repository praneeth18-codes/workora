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

  AppSettings copyWith({
    ThemeMode? themeMode,
    int? defaultFocusMinutes,
    bool? hasSeededDemoData,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultFocusMinutes: defaultFocusMinutes ?? this.defaultFocusMinutes,
      hasSeededDemoData: hasSeededDemoData ?? this.hasSeededDemoData,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeMode': themeMode.name,
        'defaultFocusMinutes': defaultFocusMinutes,
        'hasSeededDemoData': hasSeededDemoData,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawMode = json['themeMode'] as String?;
    final parsedMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == rawMode,
      orElse: () => ThemeMode.system,
    );
    final rawMinutes = json['defaultFocusMinutes'];
    final parsedMinutes = rawMinutes is int && rawMinutes > 0 ? rawMinutes : 25;
    final seeded = json['hasSeededDemoData'] == true;

    return AppSettings(
      themeMode: parsedMode,
      defaultFocusMinutes: parsedMinutes,
      hasSeededDemoData: seeded,
    );
  }
}
