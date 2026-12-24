import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// Distraction-free focus timer screen (placeholder for M1/M5).
class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: const Center(child: Text('Workora — Focus')),
    );
  }
}
