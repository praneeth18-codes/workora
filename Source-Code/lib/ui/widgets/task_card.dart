import 'package:material_ui/material_ui.dart';

import '../../data/models/work_task.dart';

/// Reusable task card widget (stub for M3/M4).
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task});

  final WorkTask task;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(task.title));
  }
}
