/// Practical workplace example illustrating a [RightsTopic].
class RightsExample {
  const RightsExample({
    required this.title,
    required this.scenario,
    required this.takeaway,
  });

  final String title;
  final String scenario;
  final String takeaway;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'scenario': scenario,
        'takeaway': takeaway,
      };

  factory RightsExample.fromJson(Map<String, dynamic> json) {
    return RightsExample(
      title: (json['title'] as String?) ?? '',
      scenario: (json['scenario'] as String?) ?? '',
      takeaway: (json['takeaway'] as String?) ?? '',
    );
  }
}

/// Source or reference metadata for a [RightsTopic].
class RightsSourceReference {
  const RightsSourceReference({
    required this.label,
    required this.publisher,
    required this.scopeNote,
    this.url,
  });

  final String label;
  final String publisher;
  final String scopeNote;
  final String? url;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'label': label,
        'publisher': publisher,
        'scopeNote': scopeNote,
        if (url != null) 'url': url,
      };

  factory RightsSourceReference.fromJson(Map<String, dynamic> json) {
    return RightsSourceReference(
      label: (json['label'] as String?) ?? '',
      publisher: (json['publisher'] as String?) ?? '',
      scopeNote: (json['scopeNote'] as String?) ?? '',
      url: json['url'] as String?,
    );
  }
}

/// Typed, local educational content model for workplace rights topics.
class RightsTopic {
  static const String defaultLocalLawNotice =
      'General educational information only. Workplace rules and protections '
      'vary by country, state, and contract—always check applicable local law.';

  const RightsTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.explanation,
    required this.examples,
    required this.tags,
    required this.sources,
    this.localLawNotice = defaultLocalLawNotice,
  });

  final String id;
  final String title;
  final String summary;
  final String explanation;
  final List<RightsExample> examples;
  final List<String> tags;
  final List<RightsSourceReference> sources;
  final String localLawNotice;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'summary': summary,
        'explanation': explanation,
        'examples': examples.map((e) => e.toJson()).toList(),
        'tags': tags,
        'sources': sources.map((s) => s.toJson()).toList(),
        'localLawNotice': localLawNotice,
      };

  factory RightsTopic.fromJson(Map<String, dynamic> json) {
    final rawExamples = json['examples'] as List<dynamic>? ?? const [];
    final rawTags = json['tags'] as List<dynamic>? ?? const [];
    final rawSources = json['sources'] as List<dynamic>? ?? const [];

    return RightsTopic(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
      examples: rawExamples
          .whereType<Map<String, dynamic>>()
          .map(RightsExample.fromJson)
          .toList(),
      tags: rawTags.whereType<String>().toList(),
      sources: rawSources
          .whereType<Map<String, dynamic>>()
          .map(RightsSourceReference.fromJson)
          .toList(),
      localLawNotice:
          (json['localLawNotice'] as String?) ?? defaultLocalLawNotice,
    );
  }
}
