import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Full task and project organizer screen (placeholder for M1/M4).
class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: const Center(child: Text('Workora — Tasks')),
    );
  }
}
