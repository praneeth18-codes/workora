import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Workora Quiz placeholder screen.
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Workora Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.quiz_outlined,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text('Practice Quizzes', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Timed and untimed self-assessments will appear here.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
