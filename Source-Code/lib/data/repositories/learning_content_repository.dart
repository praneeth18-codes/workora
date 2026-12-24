import '../models/rights_topic.dart';
import '../storage/seed_data.dart';

/// Offline-only repository contract for educational workplace-rights content.
abstract class LearningContentRepository {
  Future<List<RightsTopic>> loadTopics();
  Future<RightsTopic?> findTopicById(String id);
}

/// Local, offline-first implementation backed by bundled [SeedData].
///
/// Performs no network calls and collects no personal data.
class LocalLearningContentRepository implements LearningContentRepository {
  LocalLearningContentRepository({List<RightsTopic>? topics})
      : _topics = topics ?? SeedData.defaultRightsTopics();

  final List<RightsTopic> _topics;

  @override
  Future<List<RightsTopic>> loadTopics() async => List.unmodifiable(_topics);

  @override
  Future<RightsTopic?> findTopicById(String id) async {
    for (final topic in _topics) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
