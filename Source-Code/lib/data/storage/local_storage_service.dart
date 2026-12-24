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

/// Minimal in-memory stub used before SharedPreferences wiring in M2.
class InMemoryStorageService implements LocalStorageService {
  List<WorkTask> _tasks = [];
  List<WorkProject> _projects = [];
  List<FocusSession> _sessions = [];
  AppSettings _settings = const AppSettings();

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
