import 'package:material_ui/material_ui.dart';

import '../../data/models/rights_topic.dart';
import '../../state/workora_controller.dart';
import '../widgets/workora_search_delegate.dart';
import 'settings_screen.dart';

/// Workora Home dashboard with purpose statement, featured topic,
/// continue-learning area, navigation shortcuts, and theme controls.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
  });

  final WorkoraController controller;
  final ValueChanged<int>? onNavigateTab;

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  ThemeMode _nextThemeMode(ThemeMode current) {
    switch (current) {
      case ThemeMode.system:
        return ThemeMode.light;
      case ThemeMode.light:
        return ThemeMode.dark;
      case ThemeMode.dark:
        return ThemeMode.system;
    }
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset local progress?'),
        content: const Text(
          'This clears your completed topics count and quiz attempt history on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: controller),
                ),
              );
            },
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentMode = controller.themeMode;
    final featured = controller.featuredTopic;
    final continueTopic = controller.continueLearningTopic;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora'),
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
          Semantics(
            button: true,
            label: 'Cycle theme mode, currently ${_themeLabel(currentMode)}',
            child: IconButton(
              tooltip: 'Theme: ${_themeLabel(currentMode)} (tap to switch)',
              icon: Icon(
                currentMode == ThemeMode.dark
                    ? Icons.dark_mode
                    : currentMode == ThemeMode.light
                        ? Icons.light_mode
                        : Icons.brightness_auto,
              ),
              onPressed: () =>
                  controller.setThemeMode(_nextThemeMode(currentMode)),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: controller),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // 1. Purpose Statement
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    avatar: Icon(
                      Icons.offline_pin_outlined,
                      size: 18,
                      color: scheme.primary,
                    ),
                    label: const Text('Offline-First • No Login'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to Workora',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Understand workplace rights, pay records, safety, and leave basics at your own pace. General educational info only—always check applicable local law.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Featured Learning Topic
          Text('Featured Learning Topic', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          _FeaturedTopicCard(
            topic: featured,
            onStart: featured == null
                ? null
                : () {
                    controller.markTopicViewed(featured.id);
                    onNavigateTab?.call(1);
                  },
          ),
          const SizedBox(height: 16),

          // 3. Continue Learning Area
          Text('Continue Learning', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          _ContinueLearningCard(
            topic: continueTopic,
            completedCount: controller.completedTopicsCount,
            totalCount: controller.topics.length,
            onBrowseLearn: () => onNavigateTab?.call(1),
          ),
          const SizedBox(height: 16),

          // 3b. Local Progress Summary
          Text('Your Progress', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          _ProgressSummaryCard(
            completedCount: controller.completedTopicsCount,
            totalTopics: controller.topics.length,
            quizAttempts: controller.quizAttemptsCount,
            lastQuizScore: controller.lastQuizScore,
            lastQuizTotal: controller.lastQuizTotal,
            onResetPressed: () => _confirmResetProgress(context),
          ),
          const SizedBox(height: 16),

          // 4. Saved Topics
          Text('Saved Topics', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          _SavedTopicsCard(
            savedTopics: controller.savedTopics,
            onBrowseLearn: () => onNavigateTab?.call(1),
            onRemoveSaved: (id) => controller.toggleSavedTopic(id),
          ),
          const SizedBox(height: 16),

          // 4. Navigation Shortcuts
          Text('Navigation Shortcuts', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 3 : 1;
              final cardWidth = columns == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: cardWidth,
                    child: _SectionTile(
                      icon: Icons.menu_book_outlined,
                      title: 'Learn',
                      subtitle:
                          '${controller.topics.length} workplace rights topics.',
                      semanticHint: 'Open Learn tab',
                      onTap: () => onNavigateTab?.call(1),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _SectionTile(
                      icon: Icons.quiz_outlined,
                      title: 'Quiz',
                      subtitle: 'Practice questions with instant feedback.',
                      semanticHint: 'Open Quiz tab',
                      onTap: () => onNavigateTab?.call(2),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _SectionTile(
                      icon: Icons.library_books_outlined,
                      title: 'Reference',
                      subtitle: 'Quick-lookup templates and checklists.',
                      semanticHint: 'Open Reference tab',
                      onTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // 5. Appearance & Accessibility
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Appearance & Accessibility',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Theme preference is saved locally on this device (${_themeLabel(currentMode)} active).',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    label: 'Theme mode selector',
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto),
                          label: Text('System'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Light'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: <ThemeMode>{currentMode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          controller.setThemeMode(selection.first);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: controller),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeaturedTopicCard extends StatelessWidget {
  const _FeaturedTopicCard({
    required this.topic,
    required this.onStart,
  });

  final RightsTopic? topic;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (topic == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.auto_stories_outlined, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No learning topics available yet. Topics will appear here once loaded.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final tag in topic!.tags.take(3))
                  Chip(
                    label: Text('#$tag'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(topic!.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              topic!.summary,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start Topic'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueLearningCard extends StatelessWidget {
  const _ContinueLearningCard({
    required this.topic,
    required this.completedCount,
    required this.totalCount,
    required this.onBrowseLearn,
  });

  final RightsTopic? topic;
  final int completedCount;
  final int totalCount;
  final VoidCallback onBrowseLearn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (topic == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No topics started yet',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Start with the featured topic above or browse all $totalCount topics in Learn.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onBrowseLearn,
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Browse Learn'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'In Progress • $completedCount/$totalCount completed',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(topic!.title, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.tonal(
              onPressed: onBrowseLearn,
              child: const Text('Resume'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({
    required this.completedCount,
    required this.totalTopics,
    required this.quizAttempts,
    required this.lastQuizScore,
    required this.lastQuizTotal,
    required this.onResetPressed,
  });

  final int completedCount;
  final int totalTopics;
  final int quizAttempts;
  final int? lastQuizScore;
  final int? lastQuizTotal;
  final VoidCallback onResetPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasProgress = completedCount > 0 || quizAttempts > 0;
    final lastScoreLabel = (lastQuizScore != null && lastQuizTotal != null)
        ? '$lastQuizScore / $lastQuizTotal'
        : '—';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Completed Topics: $completedCount / $totalTopics',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Quiz Attempts: $quizAttempts  •  Last Score: $lastScoreLabel',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: hasProgress ? onResetPressed : null,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset Progress'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedTopicsCard extends StatelessWidget {
  const _SavedTopicsCard({
    required this.savedTopics,
    required this.onBrowseLearn,
    required this.onRemoveSaved,
  });

  final List<RightsTopic> savedTopics;
  final VoidCallback onBrowseLearn;
  final ValueChanged<String> onRemoveSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (savedTopics.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(Icons.bookmark_border, color: scheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No saved topics yet. Bookmark any topic in Learn to keep it handy here.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final topic in savedTopics)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.bookmark, color: scheme.primary),
                title: Text(topic.title),
                subtitle: Text(
                  topic.summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Remove from saved',
                  icon: const Icon(Icons.close),
                  onPressed: () => onRemoveSaved(topic.id),
                ),
                onTap: onBrowseLearn,
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.semanticHint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String semanticHint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      hint: semanticHint,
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
                  Icon(icon, color: scheme.primary, size: 28),
                  const SizedBox(height: 12),
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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
