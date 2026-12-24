import 'package:material_ui/material_ui.dart';

import '../../data/models/rights_topic.dart';
import '../../state/workora_controller.dart';

/// Detail view for a [RightsTopic] showing plain-language explanation,
/// practical examples, key takeaways, and an educational-not-legal-advice note.
class TopicDetailScreen extends StatelessWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    required this.controller,
  });

  final RightsTopic topic;
  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isCompleted = controller.completedTopicIds.contains(topic.id);
        final isSaved = controller.isTopicSaved(topic.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(topic.title),
            leading: IconButton(
              tooltip: 'Back to catalog',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                tooltip: isSaved ? 'Remove from saved' : 'Save topic',
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? scheme.primary : null,
                ),
                onPressed: () => controller.toggleSavedTopic(topic.id),
              ),
              IconButton(
                tooltip:
                    isCompleted ? 'Mark as incomplete' : 'Mark as completed',
                icon: Icon(
                  isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                  color: isCompleted ? scheme.primary : null,
                ),
                onPressed: () => controller.toggleTopicCompleted(topic.id),
              ),
            ],
          ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Educational-not-legal-advice note
          Card(
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: scheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Educational Information — Not Legal Advice',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          topic.localLawNotice,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Plain-language explanation
          Text('Plain-Language Explanation', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                topic.explanation,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Practical examples
          Text('Practical Example', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final example in topic.examples) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(example.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(
                      example.scenario,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),

          // Key takeaways
          Text('Key Takeaways', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final example in topic.examples)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 20,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              example.takeaway,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Catalog'),
          ),
        ],
      ),
        );
      },
    );
  }
}
