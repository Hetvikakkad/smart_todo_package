import '../entities/assignee_entity.dart';
import '../entities/task_message.dart';
import '../entities/todo_entity.dart';

/// Contract for Todo data operations.
abstract class TodoRepository {
  Future<List<TodoEntity>> getTasks();

  Future<TodoEntity> createTask(TodoEntity task);

  Future<TodoEntity> updateTask(TodoEntity task);

  Future<void> deleteTask(String id);

  Future<List<TodoEntity>> searchTasks(String query);

  Future<List<TodoEntity>> filterTasks({
    bool? isCompleted,
    String? priority,
    String? assignedTo,
    String? taskType,
  });

  Future<List<Assignee>> getAssignees();

  Future<List<TaskMessage>> getTaskMessages(String taskId);

  Future<TaskMessage> sendTaskMessage({
    required String taskId,
    required String message,
  });

  Future<void> syncPendingActions();
}
