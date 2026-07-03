/// Task ownership type.
enum TaskType {
  self('self'),
  assigned('assigned');

  const TaskType(this.value);
  final String value;

  static TaskType fromValue(String? value) {
    return TaskType.values.firstWhere(
      (t) => t.value == value,
      orElse: () => TaskType.self,
    );
  }
}
