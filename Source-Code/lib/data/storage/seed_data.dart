import '../models/quiz_models.dart';
import '../models/rights_topic.dart';
import '../models/work_project.dart';
import '../models/work_task.dart';

/// Starter offline sample data for Workora.
class SeedData {
  const SeedData._();

  static List<WorkProject> defaultProjects() => const [];
  static List<WorkTask> defaultTasks() => const [];

  /// General educational workplace-rights topics.
  ///
  /// These topics avoid presenting jurisdiction-specific legal claims as
  /// universal and remind users to check applicable local law.
  static List<RightsTopic> defaultRightsTopics() => const [
        RightsTopic(
          id: 'written-terms',
          title: 'Written Terms & Clear Expectations',
          summary:
              'Why keeping written copies of role terms, schedules, and policies helps prevent misunderstandings.',
          explanation:
              'In many workplaces, key expectations—such as role duties, pay schedule, notice periods, and probation terms—are set out in an offer letter, contract, or handbook. Requirements for written contracts vary by jurisdiction, so check applicable local law and keep a personal copy of any signed terms.',
          examples: [
            RightsExample(
              title: 'Clarifying a role change',
              scenario:
                  'Your manager asks you to take on new recurring duties that were not in your original role description.',
              takeaway:
                  'Ask for the updated responsibilities and any compensation or schedule changes in writing.',
            ),
          ],
          tags: ['contracts', 'onboarding', 'documentation'],
          sources: [
            RightsSourceReference(
              label: 'General Employment Documentation Guide',
              publisher: 'Workora Educational Reference',
              scopeNote:
                  'General educational summary; statutory contract rules depend on local law.',
            ),
          ],
        ),
        RightsTopic(
          id: 'fair-pay-records',
          title: 'Pay Transparency & Wage Records',
          summary:
              'Tracking hours worked, pay stubs, and deductions so you can verify compensation accurately.',
          explanation:
              'Pay cycles, overtime thresholds, and mandatory deductions differ widely across regions and employment types. Keeping your own log of hours worked alongside pay statements makes it easier to spot payroll errors early and compare them against applicable local law.',
          examples: [
            RightsExample(
              title: 'Reviewing an unexpected deduction',
              scenario:
                  'A monthly pay stub shows a deduction you do not recognize.',
              takeaway:
                  'Compare the item against your written agreement and ask payroll for a written breakdown.',
            ),
          ],
          tags: ['pay', 'records', 'hours'],
          sources: [
            RightsSourceReference(
              label: 'Workplace Pay & Recordkeeping Basics',
              publisher: 'Workora Educational Reference',
              scopeNote:
                  'Educational overview only; minimum wage and overtime rules vary by jurisdiction.',
            ),
          ],
        ),
        RightsTopic(
          id: 'safe-workplace',
          title: 'Safe & Respectful Working Conditions',
          summary:
              'Recognizing physical safety hazards, reporting channels, and respectful workplace standards.',
          explanation:
              'Many regions require employers to take reasonable steps to maintain a safe physical and psychological environment. Specific reporting procedures, protective equipment rules, and anti-harassment protections depend on applicable local law and company policy.',
          examples: [
            RightsExample(
              title: 'Reporting an unsafe setup',
              scenario:
                  'A piece of shared equipment has a damaged power cord in a common work area.',
              takeaway:
                  'Stop using the equipment if unsafe, alert a supervisor, and log the report in writing.',
            ),
          ],
          tags: ['safety', 'health', 'respect'],
          sources: [
            RightsSourceReference(
              label: 'Occupational Safety Principles',
              publisher: 'Workora Educational Reference',
              scopeNote:
                  'General guidance; inspect applicable local occupational health and safety regulations.',
            ),
          ],
        ),
        RightsTopic(
          id: 'leave-and-rest',
          title: 'Rest Breaks & Time Off',
          summary:
              'Understanding how rest breaks, sick leave, and annual time off are typically structured.',
          explanation:
              'Entitlements to meal breaks, rest periods, paid sick days, and annual leave vary significantly by country, state, and employment status. Review your written policy and check applicable local law to know what applies to your situation.',
          examples: [
            RightsExample(
              title: 'Requesting planned time off',
              scenario:
                  'You need to schedule personal leave during a busy project sprint.',
              takeaway:
                  'Submit the request early through your workplace channel and keep confirmation of approval.',
            ),
          ],
          tags: ['breaks', 'leave', 'wellbeing'],
          sources: [
            RightsSourceReference(
              label: 'Time Off & Rest Policy Overview',
              publisher: 'Workora Educational Reference',
              scopeNote:
                  'Educational summary only; statutory leave minimums differ by local law.',
            ),
          ],
        ),
      ];

  /// Modest local question bank tied to [defaultRightsTopics].
  static List<QuizQuestion> defaultQuizQuestions() => const [
        QuizQuestion(
          id: 'q-written-terms-1',
          topicId: 'written-terms',
          prompt:
              'Why is it helpful to keep a personal copy of your signed offer letter or contract?',
          options: [
            QuizAnswerOption(
              id: 'a',
              text:
                  'It gives you a clear record of agreed duties, pay schedule, and notice terms.',
            ),
            QuizAnswerOption(
              id: 'b',
              text:
                  'It automatically overrides all applicable local workplace laws.',
            ),
            QuizAnswerOption(
              id: 'c',
              text: 'It removes the need to ever check pay statements.',
            ),
          ],
          correctOptionId: 'a',
          explanation:
              'Keeping your own copy of written terms helps you verify role expectations and agreed conditions if questions come up later.',
        ),
        QuizQuestion(
          id: 'q-fair-pay-1',
          topicId: 'fair-pay-records',
          prompt:
              'What is a practical first step if you notice an unfamiliar deduction on a pay stub?',
          options: [
            QuizAnswerOption(
              id: 'a',
              text:
                  'Compare it against your written agreement and ask payroll for a written breakdown.',
            ),
            QuizAnswerOption(
              id: 'b',
              text:
                  'Ignore it because payroll deductions are identical in every region.',
            ),
            QuizAnswerOption(
              id: 'c',
              text: 'Discard your pay stub so it does not cause confusion.',
            ),
          ],
          correctOptionId: 'a',
          explanation:
              'Comparing the deduction with your written terms and requesting a written breakdown from payroll helps clarify or correct errors early.',
        ),
        QuizQuestion(
          id: 'q-safe-workplace-1',
          topicId: 'safe-workplace',
          prompt:
              'If you spot damaged electrical equipment in a shared work area, what should you do?',
          options: [
            QuizAnswerOption(
              id: 'a',
              text:
                  'Stop using it if unsafe, alert a supervisor, and log the report in writing.',
            ),
            QuizAnswerOption(
              id: 'b',
              text: 'Continue using it until someone else notices.',
            ),
            QuizAnswerOption(
              id: 'c',
              text: 'Hide the equipment without telling anyone.',
            ),
          ],
          correctOptionId: 'a',
          explanation:
              'Stopping unsafe use, alerting a supervisor, and keeping a written record helps get the hazard fixed promptly.',
        ),
        QuizQuestion(
          id: 'q-leave-rest-1',
          topicId: 'leave-and-rest',
          prompt:
              'How should you check which rest breaks and leave entitlements apply to your job?',
          options: [
            QuizAnswerOption(
              id: 'a',
              text:
                  'Review your written workplace policy and check applicable local law.',
            ),
            QuizAnswerOption(
              id: 'b',
              text:
                  'Assume every country and state has the exact same break rules.',
            ),
            QuizAnswerOption(
              id: 'c',
              text: 'Only rely on informal rumors from coworkers.',
            ),
          ],
          correctOptionId: 'a',
          explanation:
              'Break and leave entitlements vary by country, state, and employment status, so checking both your written policy and local law is essential.',
        ),
      ];
}
