import 'package:material_ui/material_ui.dart';

import '../data/models/app_settings.dart';
import '../data/models/rights_topic.dart';
import '../data/storage/local_storage_service.dart';
import '../data/storage/seed_data.dart';

/// Central state controller for Workora.
class WorkoraController extends ChangeNotifier {
  WorkoraController({
    required this.storage,
    List<RightsTopic>? initialTopics,
  }) : _topics = initialTopics ?? SeedData.defaultRightsTopics();

  final LocalStorageService storage;
  final List<RightsTopic> _topics;
  final Set<String> _completedTopicIds = <String>{};
  String? _lastViewedTopicId;
  AppSettings _settings = const AppSettings();

  AppSettings get settings => _settings;
  ThemeMode get themeMode => _settings.themeMode;
  List<RightsTopic> get topics => List.unmodifiable(_topics);
  Set<String> get completedTopicIds => Set.unmodifiable(_completedTopicIds);
  int get completedTopicsCount => _completedTopicIds.length;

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

  /// Records a topic as recently viewed for Continue Learning.
  void markTopicViewed(String topicId) {
    if (_lastViewedTopicId == topicId) return;
    _lastViewedTopicId = topicId;
    notifyListeners();
  }

  /// Toggles completion state for a learning topic.
  void toggleTopicCompleted(String topicId) {
    if (_completedTopicIds.contains(topicId)) {
      _completedTopicIds.remove(topicId);
    } else {
      _completedTopicIds.add(topicId);
    }
    _lastViewedTopicId ??= topicId;
    notifyListeners();
  }
}
