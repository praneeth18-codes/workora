import '../models/app_settings.dart';
import '../storage/local_storage_service.dart';

/// Repository for local user preferences and saved topic IDs.
///
/// Handles storage read/write errors safely so the app remains usable offline
/// without crashing or collecting personal data.
class WorkoraPreferencesRepository {
  WorkoraPreferencesRepository({required this.storage});

  final LocalStorageService storage;

  Future<AppSettings> loadSettings() async {
    try {
      return await storage.loadSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<bool> saveSettings(AppSettings settings) async {
    try {
      await storage.saveSettings(settings);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Set<String>> loadSavedTopicIds() async {
    try {
      return await storage.loadSavedTopicIds();
    } catch (_) {
      return <String>{};
    }
  }

  Future<bool> saveSavedTopicIds(Set<String> ids) async {
    try {
      await storage.saveSavedTopicIds(ids);
      return true;
    } catch (_) {
      return false;
    }
  }
}
