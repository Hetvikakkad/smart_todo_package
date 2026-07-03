import 'package:equatable/equatable.dart';

import 'task_type.dart';

/// Domain entity representing a Todo task.
class TodoEntity extends Equatable {
  const TodoEntity({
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

  bool get isAssignedTask => taskType == TaskType.assigned;

  TodoEntity copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    String? priority,
    TaskType? taskType,
    String? createdBy,
    String? createdByName,
    String? assignedTo,
    String? assignedToName,
    bool clearAssignedTo = false,
  }) {
    return TodoEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      taskType: taskType ?? this.taskType,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      assignedTo: clearAssignedTo ? null : (assignedTo ?? this.assignedTo),
      assignedToName:
          clearAssignedTo ? null : (assignedToName ?? this.assignedToName),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        isCompleted,
        createdAt,
        dueDate,
        priority,
        taskType,
        createdBy,
        createdByName,
        assignedTo,
        assignedToName,
      ];
}
