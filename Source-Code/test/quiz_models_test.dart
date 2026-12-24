import 'package:flutter_test/flutter_test.dart';
import 'package:workora/data/models/quiz_models.dart';
import 'package:workora/data/storage/seed_data.dart';

void main() {
  test('QuizDeck and QuizQuestion serialize and deserialize cleanly', () {
    const deck = QuizDeck(
      id: 'deck-1',
      title: 'Workplace Basics',
      questions: [
        QuizQuestion(
          id: 'q-1',
          topicId: 'written-terms',
          prompt: 'Why keep written terms?',
          options: [
            QuizAnswerOption(id: 'a', text: 'Clear record of expectations.'),
            QuizAnswerOption(id: 'b', text: 'No reason.'),
          ],
          correctOptionId: 'a',
          explanation: 'Written terms document agreed duties and schedules.',
        ),
      ],
    );

    final restored = QuizDeck.fromJson(deck.toJson());
    expect(restored.id, 'deck-1');
    expect(restored.title, 'Workplace Basics');
    expect(restored.questions, hasLength(1));
    expect(restored.questions.first.isValid(), isTrue);
    expect(restored.questions.first.correctOptionId, 'a');
  });

  test('QuizQuestion.isValid rejects missing explanations or invalid answers',
      () {
    const missingExplanation = QuizQuestion(
      id: 'q-bad-1',
      topicId: 'written-terms',
      prompt: 'Prompt',
      options: [
        QuizAnswerOption(id: 'a', text: 'Option A'),
        QuizAnswerOption(id: 'b', text: 'Option B'),
      ],
      correctOptionId: 'a',
      explanation: '   ',
    );
    expect(missingExplanation.isValid(), isFalse);

    const invalidAnswerId = QuizQuestion(
      id: 'q-bad-2',
      topicId: 'written-terms',
      prompt: 'Prompt',
      options: [
        QuizAnswerOption(id: 'a', text: 'Option A'),
        QuizAnswerOption(id: 'b', text: 'Option B'),
      ],
      correctOptionId: 'z',
      explanation: 'Valid explanation.',
    );
    expect(invalidAnswerId.isValid(), isFalse);
  });

  test('SeedData.defaultQuizQuestions are valid and tied to existing topics',
      () {
    final topicIds = SeedData.defaultRightsTopics().map((t) => t.id).toSet();
    final questions = SeedData.defaultQuizQuestions();
    expect(questions.length, greaterThanOrEqualTo(3));

    final questionIds = <String>{};
    for (final q in questions) {
      expect(q.isValid(), isTrue, reason: 'Invalid question: ${q.id}');
      expect(questionIds.add(q.id), isTrue, reason: 'Duplicate id: ${q.id}');
      expect(
        topicIds.contains(q.topicId),
        isTrue,
        reason: 'Unknown topicId: ${q.topicId}',
      );
    }
  });
}
