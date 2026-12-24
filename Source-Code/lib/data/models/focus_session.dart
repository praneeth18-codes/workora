/// Represents a completed focus timer session.
class FocusSession {
  const FocusSession({
    required this.id,
    this.taskId,
    required this.durationMinutes,
    required this.completedAt,
  });

  final String id;
  final String? taskId;
  final int durationMinutes;
  final DateTime completedAt;
}
