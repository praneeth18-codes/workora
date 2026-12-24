import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Daily command center screen (placeholder for M1/M3).
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: const Center(child: Text('Workora — Today')),
    );
  }
}
