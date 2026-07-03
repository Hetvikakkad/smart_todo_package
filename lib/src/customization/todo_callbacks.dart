import '../domain/entities/todo_entity.dart';

/// Callback hooks for host app integration.
class TodoCallbacks {
  const TodoCallbacks({
    this.onTaskCreated,
    this.onTaskUpdated,
    this.onTaskDeleted,
    this.onTaskTapped,
    this.onTaskCompleted,
  });

  final void Function(TodoEntity task)? onTaskCreated;
  final void Function(TodoEntity task)? onTaskUpdated;
  final void Function(String taskId)? onTaskDeleted;
  final void Function(TodoEntity task)? onTaskTapped;
  final void Function(TodoEntity task)? onTaskCompleted;
}
