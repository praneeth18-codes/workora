/// Priority levels for a [WorkTask].
enum TaskPriority { low, medium, high }

/// Represents a user task stored locally in Workora.
class WorkTask {
  const WorkTask({
    required this.id,
    required this.title,
    this.notes = '',
    required this.projectId,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    this.dueDate,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final String projectId;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime? completedAt;
}
