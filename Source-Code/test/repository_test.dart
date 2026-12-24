import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workora/data/models/app_settings.dart';
import 'package:workora/data/models/focus_session.dart';
import 'package:workora/data/models/rights_topic.dart';
import 'package:workora/data/models/work_project.dart';
import 'package:workora/data/models/work_task.dart';
import 'package:workora/data/repositories/learning_content_repository.dart';
import 'package:workora/data/repositories/workora_preferences_repository.dart';
import 'package:workora/data/storage/local_storage_service.dart';
import 'package:workora/state/workora_controller.dart';

class _ThrowingStorageService implements LocalStorageService {
  @override
  Future<AppSettings> loadSettings() async => throw Exception('read error');

  @override
  Future<void> saveSettings(AppSettings settings) async =>
      throw Exception('write error');

  @override
  Future<Set<String>> loadSavedTopicIds() async =>
      throw Exception('read error');

  @override
  Future<void> saveSavedTopicIds(Set<String> ids) async =>
      throw Exception('write error');

  @override
  Future<Set<String>> loadCompletedTopicIds() async =>
      throw Exception('read error');

  @override
  Future<void> saveCompletedTopicIds(Set<String> ids) async =>
      throw Exception('write error');

  @override
  Future<({int attempts, int? lastScore, int? lastTotal})>
      loadQuizProgress() async => throw Exception('read error');

  @override
  Future<void> saveQuizProgress({
    required int attempts,
    int? lastScore,
    int? lastTotal,
  }) async =>
      throw Exception('write error');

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
}

class _ThrowingContentRepository implements LearningContentRepository {
  @override
  Future<List<RightsTopic>> loadTopics() async =>
      throw Exception('content load error');

  @override
  Future<RightsTopic?> findTopicById(String id) async =>
      throw Exception('content lookup error');
}

void main() {
  test('LocalLearningContentRepository loads topics and finds by ID offline',
      () async {
    final repo = LocalLearningContentRepository();
    final topics = await repo.loadTopics();
    expect(topics, isNotEmpty);

    final found = await repo.findTopicById('written-terms');
    expect(found, isNotNull);
    expect(found!.id, 'written-terms');

    final missing = await repo.findTopicById('does-not-exist');
    expect(missing, isNull);
  });

  test('WorkoraPreferencesRepository reads and writes settings and saved IDs',
      () async {
    final storage = InMemoryStorageService();
    final repo = WorkoraPreferencesRepository(storage: storage);

    expect((await repo.loadSettings()).themeMode, ThemeMode.system);
    expect(await repo.saveSettings(const AppSettings(themeMode: ThemeMode.dark)),
        isTrue);
    expect((await repo.loadSettings()).themeMode, ThemeMode.dark);

    expect(await repo.loadSavedTopicIds(), isEmpty);
    expect(await repo.saveSavedTopicIds({'written-terms'}), isTrue);
    expect(await repo.loadSavedTopicIds(), {'written-terms'});
  });

  test('WorkoraPreferencesRepository handles storage read/write errors safely',
      () async {
    final repo =
        WorkoraPreferencesRepository(storage: _ThrowingStorageService());

    final settings = await repo.loadSettings();
    expect(settings.themeMode, ThemeMode.system);

    final savedIds = await repo.loadSavedTopicIds();
    expect(savedIds, isEmpty);

    expect(await repo.saveSettings(const AppSettings(themeMode: ThemeMode.light)),
        isFalse);
    expect(await repo.saveSavedTopicIds({'written-terms'}), isFalse);
  });

  test('WorkoraController stays usable when repositories throw errors',
      () async {
    final throwingStorage = _ThrowingStorageService();
    final controller = WorkoraController(
      storage: throwingStorage,
      contentRepository: _ThrowingContentRepository(),
      preferencesRepository:
          WorkoraPreferencesRepository(storage: throwingStorage),
    );

    await controller.init();
    expect(controller.isLoadingTopics, isFalse);
    expect(controller.topics, isNotEmpty);
    expect(controller.themeMode, ThemeMode.system);
    expect(controller.savedTopicIds, isEmpty);

    await controller.setThemeMode(ThemeMode.dark);
    expect(controller.themeMode, ThemeMode.dark);
  });
}
