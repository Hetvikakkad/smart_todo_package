import '../../domain/entities/task_type.dart';
import '../../domain/entities/todo_entity.dart';

/// Data model for Todo with JSON serialization.
class TodoModel {
  const TodoModel({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.priority,
    this.taskType = TaskType.self,
    this.createdBy,
    this.createdByName,
    this.assignedTo,
    this.assignedToName,
  });

  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String? priority;
  final TaskType taskType;
  final String? createdBy;
  final String? createdByName;
  final String? assignedTo;
  final String? assignedToName;

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      isCompleted: json['isCompleted'] as bool? ??
          json['is_completed'] as bool? ??
          false,
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']) ??
          DateTime.now(),
      dueDate: _parseDateTime(json['dueDate'] ?? json['due_date']),
      priority: json['priority'] as String?,
      taskType: TaskType.fromValue(
        json['taskType'] as String? ?? json['task_type'] as String?,
      ),
      createdBy:
          json['createdBy']?.toString() ?? json['created_by']?.toString(),
      createdByName: json['createdByName'] as String? ??
          json['created_by_name'] as String?,
      assignedTo: json['assignedTo']?.toString() ??
          json['assigned_to']?.toString(),
      assignedToName: json['assignedToName'] as String? ??
          json['assigned_to_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'priority': priority,
        'taskType': taskType.value,
        if (createdBy != null) 'createdBy': createdBy,
        if (createdByName != null) 'createdByName': createdByName,
        if (assignedTo != null) 'assignedTo': assignedTo,
        if (assignedToName != null) 'assignedToName': assignedToName,
      };

  TodoEntity toEntity() => TodoEntity(
        id: id,
        title: title,
        description: description,
        isCompleted: isCompleted,
        createdAt: createdAt,
        dueDate: dueDate,
        priority: priority,
        taskType: taskType,
        createdBy: createdBy,
        createdByName: createdByName,
        assignedTo: assignedTo,
        assignedToName: assignedToName,
      );

  factory TodoModel.fromEntity(TodoEntity entity) => TodoModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        isCompleted: entity.isCompleted,
        createdAt: entity.createdAt,
        dueDate: entity.dueDate,
        priority: entity.priority,
        taskType: entity.taskType,
        createdBy: entity.createdBy,
        createdByName: entity.createdByName,
        assignedTo: entity.assignedTo,
        assignedToName: entity.assignedToName,
      );

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
