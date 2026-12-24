import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/storage/local_storage_service.dart';
import 'state/workora_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = WorkoraController(storage: InMemoryStorageService());
  runApp(WorkoraApp(controller: controller));
}
