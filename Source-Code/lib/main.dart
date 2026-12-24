import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/storage/local_storage_service.dart';
import 'state/workora_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = WorkoraController(
    storage: SharedPreferencesStorageService(),
  );
  await controller.init();
  runApp(WorkoraApp(controller: controller));
}
