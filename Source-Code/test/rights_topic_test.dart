import 'package:flutter_test/flutter_test.dart';
import 'package:workora/data/models/rights_topic.dart';
import 'package:workora/data/storage/seed_data.dart';

void main() {
  test('RightsTopic serializes and deserializes with nested models', () {
    const topic = RightsTopic(
      id: 'sample-topic',
      title: 'Sample Topic',
      summary: 'Short summary.',
      explanation: 'Detailed explanation.',
      examples: [
        RightsExample(
          title: 'Example 1',
          scenario: 'A workplace scenario.',
          takeaway: 'A practical takeaway.',
        ),
      ],
      tags: ['tag-a', 'tag-b'],
      sources: [
        RightsSourceReference(
          label: 'Reference Label',
          publisher: 'Workora',
          scopeNote: 'Educational only; check local law.',
          url: 'https://example.com/guide',
        ),
      ],
    );

    final restored = RightsTopic.fromJson(topic.toJson());
    expect(restored.id, 'sample-topic');
    expect(restored.title, 'Sample Topic');
    expect(restored.examples, hasLength(1));
    expect(restored.examples.first.takeaway, 'A practical takeaway.');
    expect(restored.tags, ['tag-a', 'tag-b']);
    expect(restored.sources, hasLength(1));
    expect(restored.sources.first.url, 'https://example.com/guide');
    expect(restored.localLawNotice.toLowerCase(), contains('local law'));
  });

  test('SeedData.defaultRightsTopics provides valid non-universal topics', () {
    final topics = SeedData.defaultRightsTopics();
    expect(topics.length, greaterThanOrEqualTo(3));

    final ids = topics.map((t) => t.id).toSet();
    expect(ids.length, topics.length);

    for (final topic in topics) {
      expect(topic.id, isNotEmpty);
      expect(topic.title, isNotEmpty);
      expect(topic.summary, isNotEmpty);
      expect(topic.explanation, isNotEmpty);
      expect(topic.examples, isNotEmpty);
      expect(topic.tags, isNotEmpty);
      expect(topic.sources, isNotEmpty);
      expect(topic.localLawNotice.toLowerCase(), contains('local law'));
    }
  });
}
