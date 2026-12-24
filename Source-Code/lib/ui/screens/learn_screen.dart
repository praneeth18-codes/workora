import 'package:material_ui/material_ui.dart';

import '../../data/models/rights_topic.dart';
import '../../state/workora_controller.dart';
import '../widgets/workora_search_delegate.dart';
import 'topic_detail_screen.dart';

/// Workora Learn catalog with searchable topic cards, category filters,
/// loading/empty states, and accessible controls.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
      _savedOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = widget.controller;
    final categories = controller.availableCategories;
    final filteredByQueryAndCategory = controller.filterTopics(
      query: _query,
      category: _selectedCategory,
    );
    final filtered = _savedOnly
        ? filteredByQueryAndCategory
            .where((t) => controller.isTopicSaved(t.id))
            .toList()
        : filteredByQueryAndCategory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora Learn'),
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Semantics(
              textField: true,
              label: 'Search learning topics',
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search topics, tags, or keywords...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
          if (categories.isNotEmpty)
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: _selectedCategory == null && !_savedOnly,
                      onSelected: (_) => setState(() {
                        _selectedCategory = null;
                        _savedOnly = false;
                      }),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(
                        _savedOnly ? Icons.bookmark : Icons.bookmark_border,
                        size: 16,
                      ),
                      label: Text('Saved (${controller.savedTopics.length})'),
                      selected: _savedOnly,
                      onSelected: (selected) =>
                          setState(() => _savedOnly = selected),
                    ),
                  ),
                  for (final category in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text('#$category'),
                        selected: _selectedCategory == category,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? category : null;
                          });
                        },
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: controller.isLoadingTopics
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Loading local topics...'),
                      ],
                    ),
                  )
                : filtered.isEmpty
                    ? _EmptyCatalogState(
                        hasActiveFilters: _query.isNotEmpty ||
                            _selectedCategory != null ||
                            _savedOnly,
                        onClearFilters: _clearFilters,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final topic = filtered[index];
                          final isCompleted =
                              controller.completedTopicIds.contains(topic.id);
                          final isSaved = controller.isTopicSaved(topic.id);
                          return _TopicCatalogCard(
                            topic: topic,
                            isCompleted: isCompleted,
                            isSaved: isSaved,
                            onToggleSave: () =>
                                controller.toggleSavedTopic(topic.id),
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
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              'General educational info only — check applicable local law.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicCatalogCard extends StatelessWidget {
  const _TopicCatalogCard({
    required this.topic,
    required this.isCompleted,
    required this.isSaved,
    required this.onToggleSave,
    required this.onTap,
  });

  final RightsTopic topic;
  final bool isCompleted;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: '${topic.title}. ${topic.summary}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          topic.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (isCompleted)
                        Icon(
                          Icons.check_circle,
                          color: scheme.primary,
                          semanticLabel: 'Completed',
                        ),
                      IconButton(
                        tooltip: isSaved ? 'Remove from saved' : 'Save topic',
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: isSaved ? scheme.primary : null,
                        ),
                        onPressed: onToggleSave,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    topic.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final tag in topic.tags)
                        Chip(
                          label: Text('#$tag'),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCatalogState extends StatelessWidget {
  const _EmptyCatalogState({
    required this.hasActiveFilters,
    required this.onClearFilters,
  });

  final bool hasActiveFilters;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasActiveFilters
                  ? Icons.search_off_outlined
                  : Icons.menu_book_outlined,
              size: 40,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              hasActiveFilters
                  ? 'No matching topics'
                  : 'No topics available locally',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              hasActiveFilters
                  ? 'Try a different keyword or clear the active category filter.'
                  : 'Local educational topics will appear here once loaded.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasActiveFilters) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
