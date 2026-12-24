import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'state/workora_controller.dart';
import 'ui/shell/app_shell.dart';

/// Root Material 3 application widget for Workora.
class WorkoraApp extends StatelessWidget {
  const WorkoraApp({super.key, required this.controller});

  final WorkoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Workora',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.themeMode,
          home: AppShell(controller: controller),
        );
      },
    );
  }
}
