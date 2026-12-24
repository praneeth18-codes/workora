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
}
