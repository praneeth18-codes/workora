import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Workora Settings screen for theme selection, accessibility-friendly display
/// information, local-storage transparency, and progress/saved-content reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final WorkoraController controller;

  Future<void> _confirmResetAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset local progress & saved items?'),
        content: const Text(
          'This clears your completed topics, quiz attempt history, and saved/bookmarked topics on this device. Your theme preference stays saved.',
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
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetProgress();
      for (final id in controller.savedTopicIds.toList()) {
        await controller.toggleSavedTopic(id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final currentMode = controller.themeMode;
        final hasLocalData = controller.completedTopicsCount > 0 ||
            controller.quizAttemptsCount > 0 ||
            controller.savedTopicIds.isNotEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('Workora Settings')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 1. Theme Selection
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Choose System, Light, or Dark appearance. Saved locally on this device.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Semantics(
                        container: true,
                        explicitChildNodes: true,
                        label: 'Settings theme selector',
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
              const SizedBox(height: 12),

              // 2. Accessibility-Friendly Display
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accessibility-Friendly Display',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Workora respects your device text-scaling settings, uses high-contrast Material 3 surfaces, and enforces >= 48dp touch targets.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 3. What is Stored on This Device
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What Is Stored on This Device',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Theme preference (${currentMode.name})\n'
                        '• Saved topic IDs (${controller.savedTopicIds.length} saved)\n'
                        '• Completed topic IDs (${controller.completedTopicsCount} completed)\n'
                        '• Quiz attempt count & last score (${controller.quizAttemptsCount} attempts)\n\n'
                        'No account, personal identity, or network sync data is collected.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: hasLocalData
                            ? () => _confirmResetAll(context)
                            : null,
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: const Text('Reset Progress & Saved Content'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
