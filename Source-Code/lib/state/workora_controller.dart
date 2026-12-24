import 'package:material_ui/material_ui.dart';

import '../data/models/app_settings.dart';
import '../data/models/rights_topic.dart';
import '../data/repositories/learning_content_repository.dart';
import '../data/repositories/workora_preferences_repository.dart';
import '../data/storage/local_storage_service.dart';
import '../data/storage/seed_data.dart';

/// Central state controller for Workora.
class WorkoraController extends ChangeNotifier {
  WorkoraController({
    required this.storage,
    List<RightsTopic>? initialTopics,
    LearningContentRepository? contentRepository,
    WorkoraPreferencesRepository? preferencesRepository,
  })  : _topics = initialTopics ?? SeedData.defaultRightsTopics(),
        _contentRepository = contentRepository ??
            LocalLearningContentRepository(topics: initialTopics),
        _preferencesRepository = preferencesRepository ??
            WorkoraPreferencesRepository(storage: storage);

  final LocalStorageService storage;
  final LearningContentRepository _contentRepository;
  final WorkoraPreferencesRepository _preferencesRepository;
  List<RightsTopic> _topics;
  Set<String> _completedTopicIds = <String>{};
  Set<String> _savedTopicIds = <String>{};
  int _quizAttemptsCount = 0;
  int? _lastQuizScore;
  int? _lastQuizTotal;
  String? _lastViewedTopicId;
  bool _isLoadingTopics = false;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  List<RightsTopic> get topics => List.unmodifiable(_topics);
  Set<String> get completedTopicIds => Set.unmodifiable(_completedTopicIds);
  Set<String> get savedTopicIds => Set.unmodifiable(_savedTopicIds);
  int get completedTopicsCount => _completedTopicIds.length;
  int get quizAttemptsCount => _quizAttemptsCount;
  int? get lastQuizScore => _lastQuizScore;
  int? get lastQuizTotal => _lastQuizTotal;
  bool get isLoadingTopics => _isLoadingTopics;

  /// Returns saved topics that still exist in local content, safely ignoring
  /// any missing/removed topic IDs.
  List<RightsTopic> get savedTopics =>
      _topics.where((t) => _savedTopicIds.contains(t.id)).toList();

  bool isTopicSaved(String topicId) => _savedTopicIds.contains(topicId);

  /// Unique sorted category tags across all local topics.
  List<String> get availableCategories {
    final tags = <String>{};
    for (final topic in _topics) {
      tags.addAll(topic.tags);
    }
    final sorted = tags.toList()..sort();
    return sorted;
  }

  /// Filters local topics by search [query] and optional [category] tag.
  List<RightsTopic> filterTopics({String query = '', String? category}) {
    final normalized = query.trim().toLowerCase();
    return _topics.where((topic) {
      final matchesCategory =
          category == null || category.isEmpty || topic.tags.contains(category);
      if (!matchesCategory) return false;
      if (normalized.isEmpty) return true;
      return topic.title.toLowerCase().contains(normalized) ||
          topic.summary.toLowerCase().contains(normalized) ||
          topic.explanation.toLowerCase().contains(normalized) ||
          topic.tags.any((t) => t.toLowerCase().contains(normalized)) ||
          topic.sources.any(
            (s) =>
                s.label.toLowerCase().contains(normalized) ||
                s.publisher.toLowerCase().contains(normalized) ||
                s.scopeNote.toLowerCase().contains(normalized),
          );
    }).toList();
  }

  /// Updates loading state for local topic data.
  void setLoadingTopics(bool loading) {
    if (_isLoadingTopics == loading) return;
    _isLoadingTopics = loading;
    notifyListeners();
  }

  /// Returns the featured learning topic, or null if no topics exist.
  RightsTopic? get featuredTopic => _topics.isEmpty ? null : _topics.first;

  /// Returns the most recently viewed topic for the Continue Learning area.
  RightsTopic? get continueLearningTopic {
    if (_lastViewedTopicId == null) return null;
    for (final topic in _topics) {
      if (topic.id == _lastViewedTopicId) return topic;
    }
    return null;
  }

  /// Loads local content, user preferences, and saved topic IDs.
  Future<void> init() async {
    _isLoadingTopics = true;
    notifyListeners();
    try {
      _topics = await _contentRepository.loadTopics();
    } catch (_) {
      // Keep existing/seeded topics if repository read fails.
    } finally {
      _isLoadingTopics = false;
    }
    _settings = await _preferencesRepository.loadSettings();
    _savedTopicIds = await _preferencesRepository.loadSavedTopicIds();
    _completedTopicIds = await _preferencesRepository.loadCompletedTopicIds();
    final quizProgress = await _preferencesRepository.loadQuizProgress();
    _quizAttemptsCount = quizProgress.attempts;
    _lastQuizScore = quizProgress.lastScore;
    _lastQuizTotal = quizProgress.lastTotal;
    notifyListeners();
  }

  /// Toggles saved/bookmarked state for [topicId] and persists it locally.
  Future<void> toggleSavedTopic(String topicId) async {
    if (_savedTopicIds.contains(topicId)) {
      _savedTopicIds.remove(topicId);
    } else {
      _savedTopicIds.add(topicId);
    }
    notifyListeners();
    await _preferencesRepository.saveSavedTopicIds(_savedTopicIds);
  }

  /// Updates and persists the selected [ThemeMode].
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _preferencesRepository.saveSettings(_settings);
  }

  /// Records a topic as recently viewed for Continue Learning.
  void markTopicViewed(String topicId) {
    if (_lastViewedTopicId == topicId) return;
    _lastViewedTopicId = topicId;
    notifyListeners();
  }

  /// Toggles completion state for a learning topic and persists it locally.
  Future<void> toggleTopicCompleted(String topicId) async {
    if (_completedTopicIds.contains(topicId)) {
      _completedTopicIds.remove(topicId);
    } else {
      _completedTopicIds.add(topicId);
    }
    _lastViewedTopicId ??= topicId;
    notifyListeners();
    await _preferencesRepository.saveCompletedTopicIds(_completedTopicIds);
  }

  /// Records a completed quiz attempt using minimal non-sensitive data.
  Future<void> recordQuizAttempt({
    required int score,
    required int totalQuestions,
  }) async {
    _quizAttemptsCount++;
    _lastQuizScore = score;
    _lastQuizTotal = totalQuestions;
    notifyListeners();
    await _preferencesRepository.saveQuizProgress(
      attempts: _quizAttemptsCount,
      lastScore: _lastQuizScore,
      lastTotal: _lastQuizTotal,
    );
  }

  /// Resets locally tracked completed topics and quiz attempt stats.
  Future<void> resetProgress() async {
    _completedTopicIds.clear();
    _quizAttemptsCount = 0;
    _lastQuizScore = null;
    _lastQuizTotal = null;
    notifyListeners();
    await _preferencesRepository.saveCompletedTopicIds(_completedTopicIds);
    await _preferencesRepository.saveQuizProgress(
      attempts: 0,
      lastScore: null,
      lastTotal: null,
    );
  }
}
