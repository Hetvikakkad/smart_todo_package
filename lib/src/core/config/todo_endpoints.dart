/// Configuration for API endpoints used by the Todo package.
class TodoEndpoints {
  const TodoEndpoints({
    required this.getTasks,
    required this.createTask,
    required this.updateTask,
    required this.deleteTask,
    this.getAssignees,
    this.assignTask,
    this.getTaskMessages,
    this.sendTaskMessage,
  });

  final String getTasks;
  final String createTask;
  final String updateTask;
  final String deleteTask;
  final String? getAssignees;
  final String? assignTask;

  /// Base path for task messages. Appended with `/{taskId}/messages`.
  final String? getTaskMessages;

  /// Base path to send a message. Appended with `/{taskId}/messages`.
  final String? sendTaskMessage;
}
