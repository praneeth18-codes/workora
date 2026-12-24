/// A single answer choice for a [QuizQuestion].
class QuizAnswerOption {
  const QuizAnswerOption({
    required this.id,
    required this.text,
  });

  final String id;
  final String text;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'text': text,
      };

  factory QuizAnswerOption.fromJson(Map<String, dynamic> json) {
    return QuizAnswerOption(
      id: (json['id'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
    );
  }
}

/// A straightforward educational quiz question tied to a [RightsTopic].
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topicId,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
  });

  final String id;
  final String topicId;
  final String prompt;
  final List<QuizAnswerOption> options;
  final String correctOptionId;
  final String explanation;

  /// Returns true when the question has valid IDs, >= 2 unique options,
  /// a matching [correctOptionId], and a non-empty [explanation].
  bool isValid() {
    if (id.trim().isEmpty ||
        topicId.trim().isEmpty ||
        prompt.trim().isEmpty ||
        explanation.trim().isEmpty) {
      return false;
    }
    if (options.length < 2) return false;
    final optionIds = <String>{};
    for (final option in options) {
      if (option.id.trim().isEmpty || option.text.trim().isEmpty) {
        return false;
      }
      if (!optionIds.add(option.id)) return false;
    }
    return optionIds.contains(correctOptionId);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'topicId': topicId,
        'prompt': prompt,
        'options': options.map((o) => o.toJson()).toList(),
        'correctOptionId': correctOptionId,
        'explanation': explanation,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? const [];
    return QuizQuestion(
      id: (json['id'] as String?) ?? '',
      topicId: (json['topicId'] as String?) ?? '',
      prompt: (json['prompt'] as String?) ?? '',
      options: rawOptions
          .whereType<Map<String, dynamic>>()
          .map(QuizAnswerOption.fromJson)
          .toList(),
      correctOptionId: (json['correctOptionId'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

/// A collection of [QuizQuestion] items for a practice session.
class QuizDeck {
  const QuizDeck({
    required this.id,
    required this.title,
    required this.questions,
  });

  final String id;
  final String title;
  final List<QuizQuestion> questions;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'questions': questions.map((q) => q.toJson()).toList(),
      };

  factory QuizDeck.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];
    return QuizDeck(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(QuizQuestion.fromJson)
          .toList(),
    );
  }
}
