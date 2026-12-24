import 'package:flutter_test/flutter_test.dart';
import 'package:workora/app.dart';
import 'package:workora/data/storage/local_storage_service.dart';
import 'package:workora/state/workora_controller.dart';

void main() {
  testWidgets('WorkoraApp renders 4-tab navigation shell', (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
