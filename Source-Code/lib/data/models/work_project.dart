/// Represents a project category for organizing tasks.
class WorkProject {
  const WorkProject({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;
}
