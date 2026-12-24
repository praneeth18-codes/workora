import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workora/app.dart';
import 'package:workora/data/storage/local_storage_service.dart';
import 'package:workora/state/workora_controller.dart';

void main() {
  testWidgets('WorkoraApp renders Home, Learn, Quiz, Reference navigation',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Welcome to Workora'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsWidgets);
    expect(find.text('Quiz'), findsWidgets);
    expect(find.text('Reference'), findsWidgets);

    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();
    expect(find.text('Workora Learn'), findsOneWidget);

    await tester.tap(find.text('Quiz').last);
    await tester.pumpAndSettle();
    expect(find.text('Workora Quiz'), findsOneWidget);

    await tester.tap(find.text('Reference').last);
    await tester.pumpAndSettle();
    expect(find.text('Workora Reference'), findsOneWidget);
  });

  testWidgets('WorkoraApp uses NavigationRail on wide screens', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
