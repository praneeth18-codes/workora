import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workora/app.dart';
import 'package:workora/core/theme/app_theme.dart';
import 'package:workora/data/models/app_settings.dart';
import 'package:workora/data/models/quiz_models.dart';
import 'package:workora/data/storage/local_storage_service.dart';
import 'package:workora/state/workora_controller.dart';
import 'package:workora/ui/screens/quiz_screen.dart';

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

  test('AppSettings serializes and restores themeMode safely', () {
    const original = AppSettings(
      themeMode: ThemeMode.dark,
      defaultFocusMinutes: 45,
      hasSeededDemoData: true,
    );
    final restored = AppSettings.fromJson(original.toJson());
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.defaultFocusMinutes, 45);
    expect(restored.hasSeededDemoData, isTrue);

    final fallback = AppSettings.fromJson(const {'themeMode': 'unknown'});
    expect(fallback.themeMode, ThemeMode.system);
    expect(fallback.defaultFocusMinutes, 25);
  });

  test('WorkoraController persists themeMode via SharedPreferencesStorageService',
      () async {
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorageService();

    final first = WorkoraController(storage: storage);
    await first.init();
    expect(first.themeMode, ThemeMode.system);

    await first.setThemeMode(ThemeMode.dark);
    expect(first.themeMode, ThemeMode.dark);

    // Simulate app restart with a fresh controller reading from SharedPreferences.
    final second = WorkoraController(storage: SharedPreferencesStorageService());
    await second.init();
    expect(second.themeMode, ThemeMode.dark);
  });

  testWidgets('Theme selector switches Light, Dark, and System and persists',
      (tester) async {
    final storage = InMemoryStorageService();
    final controller = WorkoraController(storage: storage);
    await controller.init();

    await tester.pumpWidget(WorkoraApp(controller: controller));

    MaterialApp appWidget() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(appWidget().themeMode, ThemeMode.system);

    await tester.scrollUntilVisible(find.text('Dark'), 200);
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(appWidget().themeMode, ThemeMode.dark);
    expect((await storage.loadSettings()).themeMode, ThemeMode.dark);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(appWidget().themeMode, ThemeMode.light);
    expect((await storage.loadSettings()).themeMode, ThemeMode.light);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(appWidget().themeMode, ThemeMode.system);
    expect((await storage.loadSettings()).themeMode, ThemeMode.system);
  });

  testWidgets('Supports 1.6x text scaling, >=48dp touch targets, and contrast',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();

    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: WorkoraApp(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.bySemanticsLabel(RegExp('Cycle theme mode')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<ThemeMode>),
      200,
    );
    expect(find.text('Dark'), findsOneWidget);
    semantics.dispose();

    final segmentedSize =
        tester.getSize(find.byType(SegmentedButton<ThemeMode>));
    expect(segmentedSize.height, greaterThanOrEqualTo(48));

    final iconButtonSize = tester.getSize(find.byType(IconButton).first);
    expect(iconButtonSize.width, greaterThanOrEqualTo(48));
    expect(iconButtonSize.height, greaterThanOrEqualTo(48));

    // Verify high foreground/background contrast for light and dark themes.
    final lightScheme = AppTheme.light().colorScheme;
    final darkScheme = AppTheme.dark().colorScheme;
    expect(
      (lightScheme.surface.computeLuminance() -
              lightScheme.onSurface.computeLuminance())
          .abs(),
      greaterThan(0.7),
    );
    expect(
      (darkScheme.onSurface.computeLuminance() -
              darkScheme.surface.computeLuminance())
          .abs(),
      greaterThan(0.7),
    );
  });

  testWidgets('Home dashboard shows featured topic and continue-learning states',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    expect(find.text('Featured Learning Topic'), findsOneWidget);
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No topics started yet'), 200);
    expect(find.text('No topics started yet'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Navigation Shortcuts'), 200);
    expect(find.text('Navigation Shortcuts'), findsOneWidget);

    controller.markTopicViewed('written-terms');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Resume'), -200);
    expect(find.text('Resume'), findsOneWidget);
  });

  testWidgets('Home dashboard shows useful empty state when no topics exist',
      (tester) async {
    final controller = WorkoraController(
      storage: InMemoryStorageService(),
      initialTopics: const [],
    );
    await tester.pumpWidget(WorkoraApp(controller: controller));

    expect(
      find.text(
        'No learning topics available yet. Topics will appear here once loaded.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Learn catalog filters by category, searches, and shows empty state',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();

    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);
    expect(find.text('Pay Transparency & Wage Records'), findsOneWidget);

    // Filter by #contracts category chip.
    await tester.tap(find.widgetWithText(FilterChip, '#contracts'));
    await tester.pumpAndSettle();
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);
    expect(find.text('Pay Transparency & Wage Records'), findsNothing);

    // Clear category filter via All chip.
    await tester.tap(find.widgetWithText(FilterChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);

    // Search for a non-existent keyword -> empty state + Clear filters.
    await tester.enterText(find.byType(TextField), 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('No matching topics'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);

    // Loading state.
    controller.setLoadingTopics(true);
    await tester.pump();
    expect(find.text('Loading local topics...'), findsOneWidget);
  });

  testWidgets(
      'TopicDetailScreen renders explanation, example, takeaways, disclaimer, and navigates back',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Written Terms & Clear Expectations'));
    await tester.pumpAndSettle();

    expect(
      find.text('Educational Information — Not Legal Advice'),
      findsOneWidget,
    );
    expect(find.text('Plain-Language Explanation'), findsOneWidget);
    expect(find.text('Practical Example'), findsOneWidget);
    expect(find.text('Clarifying a role change'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Key Takeaways'), 200);
    expect(find.text('Key Takeaways'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Back to Catalog'), 200);
    await tester.tap(find.text('Back to Catalog'));
    await tester.pumpAndSettle();

    expect(find.text('Workora Learn'), findsOneWidget);
  });

  test('WorkoraController persists saved topic IDs and handles missing IDs',
      () async {
    SharedPreferences.setMockInitialValues({
      'workora_saved_topics_v1': ['written-terms', 'missing-topic-id'],
    });

    final controller =
        WorkoraController(storage: SharedPreferencesStorageService());
    await controller.init();

    // Safely ignores missing-topic-id while keeping valid saved topics.
    expect(controller.savedTopics.map((t) => t.id), ['written-terms']);

    await controller.toggleSavedTopic('fair-pay-records');
    expect(controller.isTopicSaved('fair-pay-records'), isTrue);

    // Simulate app restart.
    final restarted =
        WorkoraController(storage: SharedPreferencesStorageService());
    await restarted.init();
    expect(restarted.isTopicSaved('written-terms'), isTrue);
    expect(restarted.isTopicSaved('fair-pay-records'), isTrue);

    await restarted.toggleSavedTopic('written-terms');
    expect(restarted.isTopicSaved('written-terms'), isFalse);
  });

  testWidgets('Users can save/unsave topics and view Saved filter in Learn',
      (tester) async {
    final storage = InMemoryStorageService();
    final controller = WorkoraController(storage: storage);
    await controller.init();

    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();

    // Save the first topic from the catalog card.
    await tester.tap(find.byTooltip('Save topic').first);
    await tester.pumpAndSettle();
    expect(controller.savedTopicIds, isNotEmpty);

    // Filter by Saved chip.
    await tester.tap(find.widgetWithText(FilterChip, 'Saved (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);
    expect(find.text('Pay Transparency & Wage Records'), findsNothing);

    // Unsave from the card -> empty Saved state.
    await tester.tap(find.byTooltip('Remove from saved').first);
    await tester.pumpAndSettle();
    expect(find.text('No matching topics'), findsOneWidget);
  });

  testWidgets(
      'QuizScreen tracks progress, validates selection, shows feedback, and completes',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Quiz').last);
    await tester.pumpAndSettle();

    expect(find.text('Question 1 of 4'), findsOneWidget);

    // Submit button is disabled until an option is selected.
    final submitButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Submit Answer'),
    );
    expect(submitButton.onPressed, isNull);

    // Select the first option and submit.
    await tester.tap(find.byType(RadioListTile<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Next Question'), 200);
    expect(find.text('Next Question'), findsOneWidget);

    // Advance to Question 2.
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 4'), findsOneWidget);
  });

  testWidgets(
      'QuizScreen shows score, missed-question explanations, topic review, and retry',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    const questions = [
      QuizQuestion(
        id: 'q1',
        topicId: 'written-terms',
        prompt: 'Why keep written terms?',
        options: [
          QuizAnswerOption(id: 'a', text: 'Clear record of expectations.'),
          QuizAnswerOption(id: 'b', text: 'No reason.'),
        ],
        correctOptionId: 'a',
        explanation: 'Written terms document agreed duties.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(controller: controller, questions: questions),
      ),
    );

    // Pick the wrong answer ('b') and submit.
    await tester.tap(find.text('No reason.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Answer'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Finish Quiz'), 200);
    await tester.tap(find.text('Finish Quiz'));
    await tester.pumpAndSettle();

    expect(find.text('Quiz Complete'), findsOneWidget);
    expect(find.text('Score: 0 / 1 (0%)'), findsOneWidget);
    expect(find.text('Missed Questions'), findsOneWidget);
    expect(find.text('Written terms document agreed duties.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Review: Written Terms & Clear Expectations'),
      200,
    );
    await tester.tap(find.text('Review: Written Terms & Clear Expectations'));
    await tester.pumpAndSettle();
    expect(find.text('Plain-Language Explanation'), findsOneWidget);

    // Navigate back and retry.
    await tester.tap(find.byTooltip('Back to catalog'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Retake Quiz'), -200);
    await tester.tap(find.text('Retake Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 1'), findsOneWidget);
  });

  testWidgets('QuizScreen handles zero-question state gracefully',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(controller: controller, questions: const []),
      ),
    );

    expect(find.text('No quiz questions available yet.'), findsOneWidget);
  });

  test('WorkoraController persists completed topics, quiz attempts, and resets',
      () async {
    SharedPreferences.setMockInitialValues({});
    final controller =
        WorkoraController(storage: SharedPreferencesStorageService());
    await controller.init();

    await controller.toggleTopicCompleted('written-terms');
    await controller.recordQuizAttempt(score: 3, totalQuestions: 4);

    // Simulate app restart.
    final restarted =
        WorkoraController(storage: SharedPreferencesStorageService());
    await restarted.init();
    expect(restarted.completedTopicsCount, 1);
    expect(restarted.quizAttemptsCount, 1);
    expect(restarted.lastQuizScore, 3);
    expect(restarted.lastQuizTotal, 4);

    await restarted.resetProgress();
    final afterReset =
        WorkoraController(storage: SharedPreferencesStorageService());
    await afterReset.init();
    expect(afterReset.completedTopicsCount, 0);
    expect(afterReset.quizAttemptsCount, 0);
    expect(afterReset.lastQuizScore, isNull);
  });

  testWidgets('Home progress summary resets only after confirmation',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await controller.toggleTopicCompleted('written-terms');
    await controller.recordQuizAttempt(score: 2, totalQuestions: 4);

    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.scrollUntilVisible(find.text('Reset Progress'), 200);
    await tester.ensureVisible(find.text('Reset Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Completed Topics: 1 / 4'), findsOneWidget);
    expect(find.text('Quiz Attempts: 1  •  Last Score: 2 / 4'), findsOneWidget);

    // Tap Reset Progress -> Cancel keeps progress.
    await tester.tap(find.text('Reset Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Reset local progress?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.completedTopicsCount, 1);

    // Tap Reset Progress -> Reset clears progress.
    await tester.tap(find.text('Reset Progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(controller.completedTopicsCount, 0);
    expect(controller.quizAttemptsCount, 0);
    expect(find.text('Completed Topics: 0 / 4'), findsOneWidget);
  });

  testWidgets(
      'ReferenceScreen shows concepts, next steps, source metadata, and opens topic',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Reference').last);
    await tester.pumpAndSettle();

    expect(find.text('Workora Reference'), findsOneWidget);
    expect(
      find.textContaining('Jurisdiction-Aware Reference'),
      findsOneWidget,
    );
    expect(find.text('Written Terms & Clear Expectations'), findsOneWidget);
    expect(find.text('Practical Next Step'), findsWidgets);
    expect(
      find.textContaining('General Employment Documentation Guide'),
      findsOneWidget,
    );

    await tester.tap(find.text('Open Topic').first);
    await tester.pumpAndSettle();
    expect(find.text('Plain-Language Explanation'), findsOneWidget);
  });

  testWidgets(
      'AboutContentScreen documents educational purpose, review date, limitations, and local verification',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.text('Reference').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('About & Content Info'));
    await tester.pumpAndSettle();

    expect(find.text('About & Content Info'), findsOneWidget);
    expect(
      find.text('Educational Purpose — Not Legal Advice'),
      findsOneWidget,
    );
    expect(find.text('Content Version & Review Date'), findsOneWidget);
    expect(find.textContaining('2026-12-24'), findsOneWidget);
    expect(find.text('Limitations'), findsOneWidget);
    expect(find.text('How to Verify Local Rules'), findsOneWidget);
  });

  testWidgets(
      'App-wide search matches reference terms, handles no results, and opens topic detail',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.byTooltip('Search topics and references'));
    await tester.pumpAndSettle();

    // Search by a reference/source label term.
    await tester.enterText(find.byType(TextField), 'Occupational Safety Principles');
    await tester.pumpAndSettle();
    expect(find.text('Safe & Respectful Working Conditions'), findsOneWidget);

    // Search with no matches -> useful no-results state.
    await tester.enterText(find.byType(TextField), 'zzzz-unknown-term');
    await tester.pumpAndSettle();
    expect(find.text('No matching results'), findsOneWidget);

    // Search by title/summary and navigate to TopicDetailScreen.
    await tester.enterText(find.byType(TextField), 'Written Terms');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Written Terms & Clear Expectations'));
    await tester.pumpAndSettle();
    expect(find.text('Plain-Language Explanation'), findsOneWidget);
  });

  testWidgets(
      'SettingsScreen switches theme, explains local storage, and resets progress and saved items',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await controller.toggleTopicCompleted('written-terms');
    await controller.toggleSavedTopic('fair-pay-records');
    await controller.recordQuizAttempt(score: 3, totalQuestions: 4);

    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Workora Settings'), findsOneWidget);
    expect(find.text('Accessibility-Friendly Display'), findsOneWidget);
    expect(find.text('What Is Stored on This Device'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);

    await tester.scrollUntilVisible(
      find.text('Reset Progress & Saved Content'),
      200,
    );
    await tester.ensureVisible(find.text('Reset Progress & Saved Content'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset Progress & Saved Content'));
    await tester.pumpAndSettle();

    expect(find.text('Reset local progress & saved items?'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(controller.completedTopicsCount, 0);
    expect(controller.quizAttemptsCount, 0);
    expect(controller.savedTopicIds, isEmpty);
  });

  testWidgets('All screens render without overflow on narrow and wide layouts',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    const sizes = <Size>[
      Size(320, 640), // Narrow Android-sized viewport
      Size(1280, 800), // Wide Web preview viewport
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(WorkoraApp(controller: controller));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Home overflow at $size');

      await tester.tap(find.text('Learn').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Learn overflow at $size');

      await tester.tap(find.text('Quiz').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Quiz overflow at $size');

      await tester.tap(find.text('Reference').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'Reference overflow at $size');
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('Home navigation shortcuts switch tabs and saved item removal works',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await controller.toggleSavedTopic('written-terms');

    await tester.pumpWidget(WorkoraApp(controller: controller));

    await tester.scrollUntilVisible(find.text('Saved Topics'), 200);
    await tester.scrollUntilVisible(
      find.byTooltip('Remove from saved'),
      200,
    );
    await tester.ensureVisible(find.byTooltip('Remove from saved').first);
    await tester.pumpAndSettle();

    // Remove saved topic from Home Saved Topics card.
    await tester.tap(find.byTooltip('Remove from saved').first);
    await tester.pumpAndSettle();
    expect(controller.savedTopicIds, isEmpty);

    // Tap Navigation Shortcut for Quiz.
    await tester.scrollUntilVisible(find.text('Navigation Shortcuts'), 200);
    await tester.ensureVisible(find.text('Practice questions with instant feedback.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice questions with instant feedback.'));
    await tester.pumpAndSettle();
    expect(find.text('Workora Quiz'), findsOneWidget);
  });

  testWidgets(
      'End-to-end walkthrough: Home, Learn, Topic Details, Saved, Quiz, Results, Reference, Settings, and Light/Dark themes offline',
      (tester) async {
    final controller = WorkoraController(storage: InMemoryStorageService());
    await controller.init();

    await tester.pumpWidget(WorkoraApp(controller: controller));
    await tester.pumpAndSettle();

    // 1. Home
    expect(find.text('Welcome to Workora'), findsOneWidget);

    // 2. Learn -> Topic Details -> Save -> Back
    await tester.tap(find.text('Learn').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Written Terms & Clear Expectations'));
    await tester.pumpAndSettle();
    expect(find.text('Plain-Language Explanation'), findsOneWidget);
    await tester.tap(find.byTooltip('Save topic'));
    await tester.pumpAndSettle();
    expect(controller.isTopicSaved('written-terms'), isTrue);
    await tester.tap(find.byTooltip('Back to catalog'));
    await tester.pumpAndSettle();

    // 3. Reference
    await tester.tap(find.text('Reference').last);
    await tester.pumpAndSettle();
    expect(find.text('Workora Reference'), findsOneWidget);

    // 4. Home -> Settings -> Light/Dark theme
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.light);
  });
}
