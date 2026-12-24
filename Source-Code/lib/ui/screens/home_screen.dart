import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Workora Home screen with theme preference selector and section navigation.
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentMode = controller.themeMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workora'),
        actions: [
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
                    avatar: Icon(
                      Icons.offline_pin_outlined,
                      size: 18,
                      color: scheme.primary,
                    ),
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
