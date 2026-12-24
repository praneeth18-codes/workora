import 'package:material_ui/material_ui.dart';

import '../../data/models/rights_topic.dart';
import '../../state/workora_controller.dart';
import '../screens/topic_detail_screen.dart';

/// App-wide search delegate across topic titles, summaries, tags,
/// and reference/source terms.
class WorkoraSearchDelegate extends SearchDelegate<RightsTopic?> {
  WorkoraSearchDelegate({required this.controller})
      : super(searchFieldLabel: 'Search topics, summaries, or references...');

  final WorkoraController controller;

  @override
  List<Widget>? buildActions(BuildContext context) {
    if (query.isEmpty) return null;
    return [
      IconButton(
        tooltip: 'Clear search',
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
          showSuggestions(context);
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildBody(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildBody(context);

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final results = controller.filterTopics(query: query);

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_outlined,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'No matching results',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                query.trim().isEmpty
                    ? 'Type a topic title, summary keyword, or reference term.'
                    : 'No topics or references matched "${query.trim()}". Try a broader keyword.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final topic = results[index];
        final sourceLabel =
            topic.sources.isNotEmpty ? topic.sources.first.label : null;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            title: Text(topic.title),
            subtitle: Text(
              sourceLabel == null
                  ? topic.summary
                  : '${topic.summary}\nRef: $sourceLabel',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: sourceLabel != null,
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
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
          ),
        );
      },
    );
  }
}
