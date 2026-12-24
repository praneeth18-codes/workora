import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Workora Home placeholder screen with quick navigation cards.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
  });

  final WorkoraController controller;
  final ValueChanged<int>? onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () {
              controller.setThemeMode(
                isDark ? ThemeMode.light : ThemeMode.dark,
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    avatar: Icon(Icons.offline_pin_outlined, size: 18, color: scheme.primary),
                    label: const Text('Offline-First Workspace'),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to Workora',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Build workplace skills with structured lessons, quick knowledge checks, and concise reference guides.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Explore Sections', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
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
                      subtitle: 'Guided modules and practical lessons.',
                      onTap: () => onNavigateTab?.call(1),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _SectionTile(
                      icon: Icons.quiz_outlined,
                      title: 'Quiz',
                      subtitle: 'Practice questions with instant feedback.',
                      onTap: () => onNavigateTab?.call(2),
                    ),
                  ),
                  SizedBox(
                    width: cardWidth,
                    child: _SectionTile(
                      icon: Icons.library_books_outlined,
                      title: 'Reference',
                      subtitle: 'Quick-lookup templates and checklists.',
                      onTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
    );
  }
}
