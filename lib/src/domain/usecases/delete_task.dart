import '../repositories/todo_repository.dart';

/// Use case: delete a task by id.
class DeleteTask {
  const DeleteTask(this._repository);

  final TodoRepository _repository;

  Future<void> call(String id) => _repository.deleteTask(id);
}
