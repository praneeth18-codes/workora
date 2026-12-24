import 'package:material_ui/material_ui.dart';

/// Daily completion and focus minutes summary card (stub for M3).
class ProgressSummaryCard extends StatelessWidget {
  const ProgressSummaryCard({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text('$completedCount / $totalCount tasks completed'),
      ),
    );
  }
}
