import 'package:material_ui/material_ui.dart';

import '../../data/models/rights_topic.dart';
import '../../state/workora_controller.dart';
import '../widgets/workora_search_delegate.dart';
import 'about_content_screen.dart';
import 'topic_detail_screen.dart';

/// Workora Reference screen: concise, browsable list of key concepts,
/// practical next-step reminders, retained source metadata, and topic links.
class ReferenceScreen extends StatelessWidget {
  const ReferenceScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final topics = controller.topics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora Reference'),
        actions: [
          IconButton(
            tooltip: 'Search topics and references',
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch<RightsTopic?>(
                context: context,
                delegate: WorkoraSearchDelegate(controller: controller),
              );
            },
          ),
          IconButton(
            tooltip: 'About & Content Info',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AboutContentScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: topics.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No reference items available yet.',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.public_outlined,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Jurisdiction-Aware Reference: Rules vary by country, state, and contract. Use these reminders as general guidance and check applicable local law.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (final topic in topics) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            topic.title,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            topic.summary,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          if (topic.examples.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Practical Next Step',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              topic.examples.first.takeaway,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                          if (topic.sources.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            for (final source in topic.sources)
                              Text(
                                'Source: ${source.label} (${source.publisher}) — ${source.scopeNote}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              controller.markTopicViewed(topic.id);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TopicDetailScreen(
                                    topic: topic,
                                    controller: controller,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: const Text('Open Topic'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}
