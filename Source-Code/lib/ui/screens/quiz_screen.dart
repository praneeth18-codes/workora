import 'package:material_ui/material_ui.dart';

import '../../data/models/quiz_models.dart';
import '../../data/models/rights_topic.dart';
import '../../data/storage/seed_data.dart';
import '../../state/workora_controller.dart';
import 'topic_detail_screen.dart';

class _MissedQuestionRecord {
  const _MissedQuestionRecord({
    required this.question,
    required this.selectedOptionText,
    required this.correctOptionText,
  });

  final QuizQuestion question;
  final String selectedOptionText;
  final String correctOptionText;
}

/// Interactive Workora Quiz experience with question progress, answer selection,
/// submit/next controls, completion summary, missed-question explanations,
/// topic review links, and graceful zero-question/interrupted states.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.controller,
    this.questions,
  });

  final WorkoraController controller;
  final List<QuizQuestion>? questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions;
  final List<_MissedQuestionRecord> _missed = <_MissedQuestionRecord>[];
  int _currentIndex = 0;
  String? _selectedOptionId;
  bool _submitted = false;
  int _score = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.questions ?? SeedData.defaultQuizQuestions();
  }

  String _optionText(QuizQuestion q, String optionId) {
    for (final o in q.options) {
      if (o.id == optionId) return o.text;
    }
    return '';
  }

  RightsTopic? _findTopic(String topicId) {
    for (final t in widget.controller.topics) {
      if (t.id == topicId) return t;
    }
    return null;
  }

  void _submit() {
    if (_selectedOptionId == null || _submitted) return;
    final current = _questions[_currentIndex];
    setState(() {
      _submitted = true;
      if (_selectedOptionId == current.correctOptionId) {
        _score++;
      } else {
        _missed.add(
          _MissedQuestionRecord(
            question: current,
            selectedOptionText: _optionText(current, _selectedOptionId!),
            correctOptionText: _optionText(current, current.correctOptionId),
          ),
        );
      }
    });
  }

  void _next() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOptionId = null;
        _submitted = false;
      });
    } else {
      setState(() {
        _completed = true;
      });
      widget.controller.recordQuizAttempt(
        score: _score,
        totalQuestions: _questions.length,
      );
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedOptionId = null;
      _submitted = false;
      _score = 0;
      _completed = false;
      _missed.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workora Quiz')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 40,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  'No quiz questions available yet.',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Check back once local learning topics and questions are loaded.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_completed) {
      final percent = ((_score / _questions.length) * 100).round();
      return Scaffold(
        appBar: AppBar(title: const Text('Workora Quiz')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.emoji_events_outlined,
                        size: 36, color: scheme.primary),
                    const SizedBox(height: 12),
                    Text('Quiz Complete', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Score: $_score / ${_questions.length} ($percent%)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _missed.isEmpty
                          ? 'Great job—you answered every question correctly.'
                          : 'Review the missed question explanations below and revisit related topics.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.replay),
                      label: const Text('Retake Quiz'),
                    ),
                  ],
                ),
              ),
            ),
            if (_missed.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Missed Questions', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              for (final item in _missed) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.question.prompt,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Your answer: ${item.selectedOptionText}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Correct answer: ${item.correctOptionText}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.question.explanation,
                          style: theme.textTheme.bodyMedium,
                        ),
                        if (_findTopic(item.question.topicId) != null) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              final topic = _findTopic(item.question.topicId)!;
                              widget.controller.markTopicViewed(topic.id);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TopicDetailScreen(
                                    topic: topic,
                                    controller: widget.controller,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.menu_book_outlined),
                            label: Text(
                              'Review: ${_findTopic(item.question.topicId)!.title}',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ),
      );
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;
    final isCorrect = _selectedOptionId == question.correctOptionId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora Quiz'),
        actions: [
          if (_currentIndex > 0 || _submitted)
            IconButton(
              tooltip: 'Restart quiz',
              icon: const Icon(Icons.refresh),
              onPressed: _restart,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Semantics(
            label:
                'Question ${_currentIndex + 1} of ${_questions.length}',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Question ${_currentIndex + 1} of ${_questions.length}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                question.prompt,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 12),
          RadioGroup<String>(
            groupValue: _selectedOptionId,
            onChanged: (value) {
              if (_submitted || value == null) return;
              setState(() => _selectedOptionId = value);
            },
            child: Column(
              children: [
                for (final option in question.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: RadioListTile<String>(
                        value: option.id,
                        enabled: !_submitted,
                        title: Text(option.text),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_submitted) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Card(
                color: isCorrect
                    ? scheme.primaryContainer
                    : scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect ? 'Correct!' : 'Not quite',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isCorrect
                              ? scheme.onPrimaryContainer
                              : scheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        question.explanation,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isCorrect
                              ? scheme.onPrimaryContainer
                              : scheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: _submitted
                      ? _next
                      : (_selectedOptionId == null ? null : _submit),
                  child: Text(
                    _submitted
                        ? (_currentIndex + 1 < _questions.length
                            ? 'Next Question'
                            : 'Finish Quiz')
                        : 'Submit Answer',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
