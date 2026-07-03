import '../entities/task_message.dart';
import '../repositories/todo_repository.dart';

class GetTaskMessages {
  const GetTaskMessages(this._repository);
  final TodoRepository _repository;
  Future<List<TaskMessage>> call(String taskId) =>
      _repository.getTaskMessages(taskId);
}

class SendTaskMessage {
  const SendTaskMessage(this._repository);
  final TodoRepository _repository;
  Future<TaskMessage> call({
    required String taskId,
    required String message,
  }) =>
      _repository.sendTaskMessage(taskId: taskId, message: message);
}
