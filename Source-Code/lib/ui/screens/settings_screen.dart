import 'package:material_ui/material_ui.dart';

import '../../state/workora_controller.dart';

/// App preferences and local storage settings screen (placeholder for M1/M6).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(child: Text('Workora — Settings')),
    );
  }
}
