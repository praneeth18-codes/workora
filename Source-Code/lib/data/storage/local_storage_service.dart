import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/focus_session.dart';
import '../models/work_project.dart';
import '../models/work_task.dart';

/// Offline-first persistence contract for Workora.
abstract class LocalStorageService {
  Future<List<WorkTask>> loadTasks();
  Future<void> saveTasks(List<WorkTask> tasks);
  Future<List<WorkProject>> loadProjects();
  Future<void> saveProjects(List<WorkProject> projects);
  Future<List<FocusSession>> loadSessions();
  Future<void> saveSessions(List<FocusSession> sessions);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
}

/// SharedPreferences-backed persistence for Workora.
class SharedPreferencesStorageService implements LocalStorageService {
  static const String _settingsKey = 'workora_settings_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<List<WorkTask>> loadTasks() async => const [];

  @override
  Future<void> saveTasks(List<WorkTask> tasks) async {}

  @override
  Future<List<WorkProject>> loadProjects() async => const [];

  @override
  Future<void> saveProjects(List<WorkProject> projects) async {}

  @override
  Future<List<FocusSession>> loadSessions() async => const [];

  @override
  Future<void> saveSessions(List<FocusSession> sessions) async {}

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to default settings if stored JSON is corrupted.
    }
    return const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _getPrefs();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }
}

/// Minimal in-memory storage used in fast unit and widget tests.
class InMemoryStorageService implements LocalStorageService {
  InMemoryStorageService({AppSettings initialSettings = const AppSettings()})
      : _settings = initialSettings;

  List<WorkTask> _tasks = [];
  List<WorkProject> _projects = [];
  List<FocusSession> _sessions = [];
  AppSettings _settings;

  @override
  Future<List<WorkTask>> loadTasks() async => _tasks;

  @override
  Future<void> saveTasks(List<WorkTask> tasks) async => _tasks = tasks;

  @override
  Future<List<WorkProject>> loadProjects() async => _projects;

  @override
  Future<void> saveProjects(List<WorkProject> projects) async =>
      _projects = projects;

  @override
  Future<List<FocusSession>> loadSessions() async => _sessions;

  @override
  Future<void> saveSessions(List<FocusSession> sessions) async =>
      _sessions = sessions;

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async =>
      _settings = settings;
}
